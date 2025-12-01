module sui_amm::factory {

    use sui_amm::pool;

    public struct Factory has key {
        id: UID,
    }

    fun init(ctx: &mut TxContext) {
        transfer::share_object(Factory {
            id: object::new(ctx)
        });
    }

    public fun create_pool<A, B>(
        _factory: &Factory,
        ctx: &mut TxContext
    ) {
        pool::create<A, B>(ctx);
    }
}
