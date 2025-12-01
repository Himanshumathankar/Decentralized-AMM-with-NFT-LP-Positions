module sui_amm::stable_pool {

    use sui::coin::{Self, Coin};
    use sui::balance::{Self, Balance};
    use sui::event;
    use sui_amm::lp_position::{Self, LPPosition};
    use sui_amm::fees;
    use sui_amm::slippage;

    const EZeroAmount: u64 = 0;
    const EInsufficientLiquidity: u64 = 1;
    const EInsufficientInputAmount: u64 = 2;

    public struct StablePool<phantom A, phantom B> has key {
        id: UID,
        reserve_a: Balance<A>,
        reserve_b: Balance<B>,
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

    public(package) fun create<A, B>(ctx: &mut TxContext): ID {
        let id = object::new(ctx);
        let pool_id = object::uid_to_inner(&id);
        
        let pool = StablePool<A, B> {
            id,
            reserve_a: balance::zero(),
            reserve_b: balance::zero(),
            fee_growth_global_a: 0,
            fee_growth_global_b: 0,
            total_liquidity: 0,
            fee_percent: 5, // 0.05%
        };
        
        transfer::share_object(pool);
        
        event::emit(PoolCreated {
            pool_id,
            creator: tx_context::sender(ctx),
        });

        pool_id
    }

    public fun add_liquidity<A, B>(
        pool: &mut StablePool<A, B>,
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
        pool: &mut StablePool<A, B>,
        position: LPPosition,
        ctx: &mut TxContext
    ): (Coin<A>, Coin<B>) {
        let liquidity = lp_position::liquidity(&position);
        assert!(liquidity > 0, EZeroAmount);

        let amount_a = (liquidity * balance::value(&pool.reserve_a)) / pool.total_liquidity;
        let amount_b = (liquidity * balance::value(&pool.reserve_b)) / pool.total_liquidity;

        pool.total_liquidity = pool.total_liquidity - liquidity;
        
        let coin_a = coin::take(&mut pool.reserve_a, amount_a, ctx);
        let coin_b = coin::take(&mut pool.reserve_b, amount_b, ctx);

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

    public fun swap_a_to_b<A, B>(
        pool: &mut StablePool<A, B>,
        coin_in: Coin<A>,
        min_out: u64,
        ctx: &mut TxContext
    ): Coin<B> {
        let amount_in = coin::value(&coin_in);
        assert!(amount_in > 0, EInsufficientInputAmount);

        let reserve_in = balance::value(&pool.reserve_a);
        let reserve_out = balance::value(&pool.reserve_b);

        let fee = fees::calculate_fee(amount_in, pool.fee_percent);
        let amount_in_after_fee = amount_in - fee;
        
        let numerator = amount_in_after_fee * reserve_out;
        let denominator = reserve_in + amount_in_after_fee;
        let amount_out = numerator / denominator;

        slippage::check_slippage(amount_out, min_out);

        balance::join(&mut pool.reserve_a, coin::into_balance(coin_in));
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
        pool: &mut StablePool<A, B>,
        coin_in: Coin<B>,
        min_out: u64,
        ctx: &mut TxContext
    ): Coin<A> {
        let amount_in = coin::value(&coin_in);
        assert!(amount_in > 0, EInsufficientInputAmount);

        let reserve_in = balance::value(&pool.reserve_b);
        let reserve_out = balance::value(&pool.reserve_a);

        let fee = fees::calculate_fee(amount_in, pool.fee_percent);
        let amount_in_after_fee = amount_in - fee;
        
        let numerator = amount_in_after_fee * reserve_out;
        let denominator = reserve_in + amount_in_after_fee;
        let amount_out = numerator / denominator;

        slippage::check_slippage(amount_out, min_out);

        balance::join(&mut pool.reserve_b, coin::into_balance(coin_in));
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
