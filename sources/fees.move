module sui_amm::fees {
    public fun calculate_fee(amount: u64, fee_percent: u64): u64 {
        amount * fee_percent / 10000
    }
}
