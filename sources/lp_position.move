module sui_amm::lp_position {


    public struct LPPosition has key, store {
        id: UID,
        pool_id: address,
        liquidity: u64,
        fee_growth_inside_a: u128,
        fee_growth_inside_b: u128,
        tokens_owed_a: u64,
        tokens_owed_b: u64,
    }

    public(package) fun mint(
        pool_id: address,
        liquidity: u64,
        fee_growth_inside_a: u128,
        fee_growth_inside_b: u128,
        ctx: &mut TxContext
    ): LPPosition {
        LPPosition {
            id: object::new(ctx),
            pool_id,
            liquidity,
            fee_growth_inside_a,
            fee_growth_inside_b,
            tokens_owed_a: 0,
            tokens_owed_b: 0,
        }
    }

    public(package) fun burn(position: LPPosition) {
        let LPPosition { 
            id, 
            pool_id: _, 
            liquidity: _, 
            fee_growth_inside_a: _, 
            fee_growth_inside_b: _,
            tokens_owed_a: _,
            tokens_owed_b: _
        } = position;
        object::delete(id);
    }

    // Getters
    public fun liquidity(pos: &LPPosition): u64 { pos.liquidity }
    public fun pool_id(pos: &LPPosition): address { pos.pool_id }
    public fun fee_growth_inside_a(pos: &LPPosition): u128 { pos.fee_growth_inside_a }
    public fun fee_growth_inside_b(pos: &LPPosition): u128 { pos.fee_growth_inside_b }
    public fun tokens_owed_a(pos: &LPPosition): u64 { pos.tokens_owed_a }
    public fun tokens_owed_b(pos: &LPPosition): u64 { pos.tokens_owed_b }

    // Setters (only callable by package)
    public(package) fun update(
        pos: &mut LPPosition,
        liquidity: u64,
        fee_growth_inside_a: u128,
        fee_growth_inside_b: u128,
        tokens_owed_a: u64,
        tokens_owed_b: u64
    ) {
        pos.liquidity = liquidity;
        pos.fee_growth_inside_a = fee_growth_inside_a;
        pos.fee_growth_inside_b = fee_growth_inside_b;
        pos.tokens_owed_a = tokens_owed_a;
        pos.tokens_owed_b = tokens_owed_b;
    }
}
