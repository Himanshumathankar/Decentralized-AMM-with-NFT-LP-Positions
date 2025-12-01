#[test_only]
module sui_amm::pool_tests {
    use sui::test_scenario;
    use sui::coin::{Self, Coin};
    use sui::balance;
    use sui_amm::pool::{Self, Pool};
    use sui_amm::factory;
    use sui::sui::SUI;
    use std::option;
    use std::u64;

    public struct USDC has drop {}
    public struct ETH has drop {}

    #[test]
    fun test_create_pool() {
        let mut scenario = test_scenario::begin(@0x1);
        let ctx = test_scenario::ctx(&mut scenario);

        pool::create<USDC, ETH>(ctx);

        test_scenario::next_tx(&mut scenario, @0x1);
        {
            let pool_wrapper = test_scenario::take_shared<Pool<USDC, ETH>>(&scenario);
            test_scenario::return_shared(pool_wrapper);
        };
        test_scenario::end(scenario);
    }

    #[test]
    fun test_add_liquidity() {
        let mut scenario = test_scenario::begin(@0x1);
        
        // Create pool
        {
            let ctx = test_scenario::ctx(&mut scenario);
            pool::create<USDC, ETH>(ctx);
        };

        test_scenario::next_tx(&mut scenario, @0x1);
        {
            let mut pool = test_scenario::take_shared<Pool<USDC, ETH>>(&scenario);
            let ctx = test_scenario::ctx(&mut scenario);

            let coin_a = coin::mint_for_testing<USDC>(1000000, ctx);
            let coin_b = coin::mint_for_testing<ETH>(1000000, ctx);

            let lp_pos = pool::add_liquidity(&mut pool, coin_a, coin_b, ctx);
            
            assert!(sui_amm::lp_position::liquidity(&lp_pos) == 1000000, 0);
            
            let dummy_address = @0xCAFE;
            sui::transfer::public_transfer(lp_pos, dummy_address);
            test_scenario::return_shared(pool);
        };
        test_scenario::end(scenario);
    }

    #[test]
    fun test_swap() {
        let mut scenario = test_scenario::begin(@0x1);
        
        // Create pool and add liquidity
        {
            let ctx = test_scenario::ctx(&mut scenario);
            pool::create<USDC, ETH>(ctx);
        };

        test_scenario::next_tx(&mut scenario, @0x1);
        {
            let mut pool = test_scenario::take_shared<Pool<USDC, ETH>>(&scenario);
            let ctx = test_scenario::ctx(&mut scenario);

            let coin_a = coin::mint_for_testing<USDC>(1000000, ctx);
            let coin_b = coin::mint_for_testing<ETH>(1000000, ctx);

            let lp_pos = pool::add_liquidity(&mut pool, coin_a, coin_b, ctx);
            sui::transfer::public_transfer(lp_pos, @0x1);
            test_scenario::return_shared(pool);
        };

        // Swap
        test_scenario::next_tx(&mut scenario, @0x1);
        {
            let mut pool = test_scenario::take_shared<Pool<USDC, ETH>>(&scenario);
            let ctx = test_scenario::ctx(&mut scenario);

            let coin_in = coin::mint_for_testing<USDC>(1000, ctx);
            // 1000 USDC in. Reserves are 1,000,000 each.
            // Fee is 0.3% -> 3 USDC. Amount in after fee = 997.
            // Output = (997 * 1,000,000) / (1,000,000 + 997) = 997000000 / 1000997 = 996.006... -> 996
            
            let coin_out = pool::swap_a_to_b(&mut pool, coin_in, 0, ctx);
            
            assert!(coin::value(&coin_out) == 996, 0);
            
            coin::burn_for_testing(coin_out);
            test_scenario::return_shared(pool);
        };
        test_scenario::end(scenario);
    }

    #[test]
    fun test_swap_and_claim_fees() {
        let mut scenario = test_scenario::begin(@0x1);
        
        // Create pool and add liquidity
        {
            let ctx = test_scenario::ctx(&mut scenario);
            pool::create<USDC, ETH>(ctx);
        };

        test_scenario::next_tx(&mut scenario, @0x1);
        {
            let mut pool = test_scenario::take_shared<Pool<USDC, ETH>>(&scenario);
            let ctx = test_scenario::ctx(&mut scenario);

            let coin_a = coin::mint_for_testing<USDC>(1000000, ctx);
            let coin_b = coin::mint_for_testing<ETH>(1000000, ctx);

            let lp_pos = pool::add_liquidity(&mut pool, coin_a, coin_b, ctx);
            sui::transfer::public_transfer(lp_pos, @0x1);
            test_scenario::return_shared(pool);
        };

        // Swap
        test_scenario::next_tx(&mut scenario, @0x2);
        {
            let mut pool = test_scenario::take_shared<Pool<USDC, ETH>>(&scenario);
            let ctx = test_scenario::ctx(&mut scenario);

            let coin_in = coin::mint_for_testing<USDC>(10000, ctx);
            // 10000 USDC in. Fee 0.3% = 30 USDC.
            // Pool fee reserves should increase by 30 USDC.
            
            let coin_out = pool::swap_a_to_b(&mut pool, coin_in, 0, ctx);
            
            coin::burn_for_testing(coin_out);
            test_scenario::return_shared(pool);
        };

        // Claim Fees
        test_scenario::next_tx(&mut scenario, @0x1);
        {
            let mut pool = test_scenario::take_shared<Pool<USDC, ETH>>(&scenario);
            let mut lp_pos = test_scenario::take_from_sender<sui_amm::lp_position::LPPosition>(&scenario);
            let ctx = test_scenario::ctx(&mut scenario);

            let (fee_a, fee_b) = pool::claim_fees(&mut pool, &mut lp_pos, ctx);
            
            // Fee A should be 30 (approx, depending on precision)
            // Due to integer division, it might be 29.
            
            let val_a = coin::value(&fee_a);
            assert!(val_a >= 29 && val_a <= 30, 0);
            assert!(coin::value(&fee_b) == 0, 1);

            coin::burn_for_testing(fee_a);
            coin::burn_for_testing(fee_b);
            
            test_scenario::return_to_sender(&scenario, lp_pos);
            test_scenario::return_shared(pool);
        };
        test_scenario::end(scenario);
    }
}
