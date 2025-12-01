module sui_amm::pool {

    use sui::coin::{Self, Coin};
    use sui::balance::{Self, Balance};
    use sui::event;
    use sui_amm::lp_position::{Self, LPPosition};

    const EZeroAmount: u64 = 0;
    const EInsufficientLiquidity: u64 = 1;
    const EInsufficientInputAmount: u64 = 2;

    public struct Pool<phantom A, phantom B> has key {
        id: UID,
        reserve_a: Balance<A>,
        reserve_b: Balance<B>,
        fee_reserve_a: Balance<A>,
        fee_reserve_b: Balance<B>,
        fee_growth_global_a: u128,
        fee_growth_global_b: u128,
        total_liquidity: u64,
        fee_percent: u64,
    }

    public struct PoolCreated has copy, drop {
        pool_id: ID,
        creator: address,
    }

    public struct SwapExecuted has copy, drop {
        pool_id: ID,
        sender: address,
        amount_in: u64,
        amount_out: u64,
        is_a_to_b: bool,
    }

    public struct LiquidityAdded has copy, drop {
        pool_id: ID,
        provider: address,
        amount_a: u64,
        amount_b: u64,
        liquidity_minted: u64,
    }

    public struct LiquidityRemoved has copy, drop {
        pool_id: ID,
        provider: address,
        amount_a: u64,
        amount_b: u64,
        liquidity_burned: u64,
    }

    public struct FeesClaimed has copy, drop {
        pool_id: ID,
        provider: address,
        amount_a: u64,
        amount_b: u64,
    }

    const Q64: u128 = 0x10000000000000000;

    public(package) fun create<A, B>(ctx: &mut TxContext): ID {
        let id = object::new(ctx);
        let pool_id = object::uid_to_inner(&id);
        
        let pool = Pool<A, B> {
            id,
            reserve_a: balance::zero(),
            reserve_b: balance::zero(),
            fee_reserve_a: balance::zero(),
            fee_reserve_b: balance::zero(),
            fee_growth_global_a: 0,
            fee_growth_global_b: 0,
            total_liquidity: 0,
            fee_percent: 30, // 0.3%
        };
        
        transfer::share_object(pool);
        
        event::emit(PoolCreated {
            pool_id,
            creator: tx_context::sender(ctx),
        });

        pool_id
    }

    public fun add_liquidity<A, B>(
        pool: &mut Pool<A, B>,
        coin_a: Coin<A>,
        coin_b: Coin<B>,
        ctx: &mut TxContext
    ): LPPosition {
        let amount_a = coin::value(&coin_a);
        let amount_b = coin::value(&coin_b);
        
        assert!(amount_a > 0 && amount_b > 0, EZeroAmount);

        let balance_a = coin::into_balance(coin_a);
        let balance_b = coin::into_balance(coin_b);

        let liquidity_minted;
        if (pool.total_liquidity == 0) {
            liquidity_minted = (amount_a * amount_b).sqrt();
        } else {
            let share_a = (amount_a * pool.total_liquidity) / balance::value(&pool.reserve_a);
            let share_b = (amount_b * pool.total_liquidity) / balance::value(&pool.reserve_b);
            liquidity_minted = share_a.min(share_b);
        };

        assert!(liquidity_minted > 0, EInsufficientLiquidity);

        balance::join(&mut pool.reserve_a, balance_a);
        balance::join(&mut pool.reserve_b, balance_b);
        pool.total_liquidity = pool.total_liquidity + liquidity_minted;

        event::emit(LiquidityAdded {
            pool_id: object::uid_to_inner(&pool.id),
            provider: tx_context::sender(ctx),
            amount_a,
            amount_b,
            liquidity_minted,
        });

        lp_position::mint(
            object::uid_to_address(&pool.id),
            liquidity_minted,
            pool.fee_growth_global_a,
            pool.fee_growth_global_b,
            ctx
        )
    }

    public fun remove_liquidity<A, B>(
        pool: &mut Pool<A, B>,
        mut position: LPPosition,
        ctx: &mut TxContext
    ): (Coin<A>, Coin<B>) {
        let liquidity = lp_position::liquidity(&position);
        assert!(liquidity > 0, EZeroAmount);

        // First claim fees
        let (fee_a, fee_b) = claim_fees_internal(pool, &mut position, ctx);
        let mut coin_a = coin::from_balance(fee_a, ctx);
        let mut coin_b = coin::from_balance(fee_b, ctx);

        let amount_a = (liquidity * balance::value(&pool.reserve_a)) / pool.total_liquidity;
        let amount_b = (liquidity * balance::value(&pool.reserve_b)) / pool.total_liquidity;

        pool.total_liquidity = pool.total_liquidity - liquidity;
        
        let principal_a = coin::take(&mut pool.reserve_a, amount_a, ctx);
        let principal_b = coin::take(&mut pool.reserve_b, amount_b, ctx);

        coin::join(&mut coin_a, principal_a);
        coin::join(&mut coin_b, principal_b);

        event::emit(LiquidityRemoved {
            pool_id: object::uid_to_inner(&pool.id),
            provider: tx_context::sender(ctx),
            amount_a,
            amount_b,
            liquidity_burned: liquidity,
        });

        lp_position::burn(position);
        (coin_a, coin_b)
    }

    public fun claim_fees<A, B>(
        pool: &mut Pool<A, B>,
        position: &mut LPPosition,
        ctx: &mut TxContext
    ): (Coin<A>, Coin<B>) {
        let (fee_a, fee_b) = claim_fees_internal(pool, position, ctx);
        
        event::emit(FeesClaimed {
            pool_id: object::uid_to_inner(&pool.id),
            provider: tx_context::sender(ctx),
            amount_a: balance::value(&fee_a),
            amount_b: balance::value(&fee_b),
        });

        (coin::from_balance(fee_a, ctx), coin::from_balance(fee_b, ctx))
    }

    fun claim_fees_internal<A, B>(
        pool: &mut Pool<A, B>,
        position: &mut LPPosition,
        _ctx: &mut TxContext
    ): (Balance<A>, Balance<B>) {
        let liquidity = lp_position::liquidity(position);
        let fee_growth_inside_a = lp_position::fee_growth_inside_a(position);
        let fee_growth_inside_b = lp_position::fee_growth_inside_b(position);

        let fee_growth_a = pool.fee_growth_global_a - fee_growth_inside_a;
        let fee_growth_b = pool.fee_growth_global_b - fee_growth_inside_b;

        let pending_a = (((fee_growth_a as u256) * (liquidity as u256)) / (Q64 as u256)) as u64;
        let pending_b = (((fee_growth_b as u256) * (liquidity as u256)) / (Q64 as u256)) as u64;

        let tokens_owed_a = lp_position::tokens_owed_a(position) + pending_a;
        let tokens_owed_b = lp_position::tokens_owed_b(position) + pending_b;

        // Update position
        lp_position::update(
            position,
            liquidity,
            pool.fee_growth_global_a,
            pool.fee_growth_global_b,
            0, // Reset owed
            0
        );

        let balance_a = balance::split(&mut pool.fee_reserve_a, tokens_owed_a);
        let balance_b = balance::split(&mut pool.fee_reserve_b, tokens_owed_b);

        (balance_a, balance_b)
    }

    public fun swap_a_to_b<A, B>(
        pool: &mut Pool<A, B>,
        coin_in: Coin<A>,
        min_out: u64,
        ctx: &mut TxContext
    ): Coin<B> {
        let amount_in = coin::value(&coin_in);
        assert!(amount_in > 0, EInsufficientInputAmount);

        let reserve_in = balance::value(&pool.reserve_a);
        let reserve_out = balance::value(&pool.reserve_b);

        let fee = sui_amm::fees::calculate_fee(amount_in, pool.fee_percent);
        let amount_in_after_fee = amount_in - fee;
        
        let numerator = amount_in_after_fee * reserve_out;
        let denominator = reserve_in + amount_in_after_fee;
        let amount_out = numerator / denominator;

        sui_amm::slippage::check_slippage(amount_out, min_out);

        let mut balance_in = coin::into_balance(coin_in);
        let fee_balance = balance::split(&mut balance_in, fee);
        
        balance::join(&mut pool.reserve_a, balance_in);
        balance::join(&mut pool.fee_reserve_a, fee_balance);

        if (pool.total_liquidity > 0) {
            pool.fee_growth_global_a = pool.fee_growth_global_a + (((fee as u128) * Q64) / (pool.total_liquidity as u128));
        };

        let coin_out = coin::take(&mut pool.reserve_b, amount_out, ctx);

        event::emit(SwapExecuted {
            pool_id: object::uid_to_inner(&pool.id),
            sender: tx_context::sender(ctx),
            amount_in,
            amount_out,
            is_a_to_b: true,
        });

        coin_out
    }

    public fun swap_b_to_a<A, B>(
        pool: &mut Pool<A, B>,
        coin_in: Coin<B>,
        min_out: u64,
        ctx: &mut TxContext
    ): Coin<A> {
        let amount_in = coin::value(&coin_in);
        assert!(amount_in > 0, EInsufficientInputAmount);

        let reserve_in = balance::value(&pool.reserve_b);
        let reserve_out = balance::value(&pool.reserve_a);

        let fee = sui_amm::fees::calculate_fee(amount_in, pool.fee_percent);
        let amount_in_after_fee = amount_in - fee;
        
        let numerator = amount_in_after_fee * reserve_out;
        let denominator = reserve_in + amount_in_after_fee;
        let amount_out = numerator / denominator;

        sui_amm::slippage::check_slippage(amount_out, min_out);

        let mut balance_in = coin::into_balance(coin_in);
        let fee_balance = balance::split(&mut balance_in, fee);

        balance::join(&mut pool.reserve_b, balance_in);
        balance::join(&mut pool.fee_reserve_b, fee_balance);

        if (pool.total_liquidity > 0) {
            pool.fee_growth_global_b = pool.fee_growth_global_b + (((fee as u128) * Q64) / (pool.total_liquidity as u128));
        };

        let coin_out = coin::take(&mut pool.reserve_a, amount_out, ctx);

        event::emit(SwapExecuted {
            pool_id: object::uid_to_inner(&pool.id),
            sender: tx_context::sender(ctx),
            amount_in,
            amount_out,
            is_a_to_b: false,
        });

        coin_out
    }
}
