module sui_amm::slippage {
    const ESlippageExceeded: u64 = 100;

    public fun check_slippage(
        output_amount: u64,
        min_output: u64
    ) {
        assert!(output_amount >= min_output, ESlippageExceeded);
    }
}
