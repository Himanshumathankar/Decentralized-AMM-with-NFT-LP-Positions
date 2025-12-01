#[test_only]
module sui_amm::integration_tests {
    use sui::test_scenario;
    use sui::coin::{Self, Coin};
    use sui_amm::pool::{Self, Pool};
    use sui_amm::stable_pool::{Self, StablePool};
    use sui_amm::lp_position::{Self, LPPosition};

    public struct USDC has drop {}
    public struct USDT has drop {}

    #[test]
    fun test_stable_swap_flow() {
        let mut scenario = test_scenario::begin(@0x1);
        
        // Create Stable Pool
        {
            let ctx = test_scenario::ctx(&mut scenario);
            stable_pool::create<USDC, USDT>(ctx);
        };

        // Add Liquidity
        test_scenario::next_tx(&mut scenario, @0x1);
        {
            let mut pool = test_scenario::take_shared<StablePool<USDC, USDT>>(&scenario);
            let ctx = test_scenario::ctx(&mut scenario);

            let coin_a = coin::mint_for_testing<USDC>(1000000, ctx);
            let coin_b = coin::mint_for_testing<USDT>(1000000, ctx);

            let lp_pos = stable_pool::add_liquidity(&mut pool, coin_a, coin_b, ctx);
            sui::transfer::public_transfer(lp_pos, @0x1);
            test_scenario::return_shared(pool);
        };

        // Swap
        test_scenario::next_tx(&mut scenario, @0x2);
        {
            let mut pool = test_scenario::take_shared<StablePool<USDC, USDT>>(&scenario);
            let ctx = test_scenario::ctx(&mut scenario);

            let coin_in = coin::mint_for_testing<USDC>(1000, ctx);
            // Fee is 0.05% -> 0.5 USDC -> 0 (integer division of 1000 * 5 / 10000 = 0.5 -> 0)
            // Actually 1000 * 5 = 5000 / 10000 = 0.
            // Let's use larger amount to see fee.
            // 10000 * 5 / 10000 = 5.
            
            let coin_out = stable_pool::swap_a_to_b(&mut pool, coin_in, 0, ctx);
            
            // With Constant Product and 0 fee (effectively), output should be close to 1000.
            // 1000 * 1000000 / (1000000 + 1000) = 999.0009... -> 999.
            
            assert!(coin::value(&coin_out) == 999, 0);
            
            coin::burn_for_testing(coin_out);
            test_scenario::return_shared(pool);
        };
        test_scenario::end(scenario);
    }
}
