# Deployment Instructions

Since the environment does not have a configured Sui wallet with gas, the contracts could not be deployed to Testnet. However, here are the steps to deploy them:

1. **Install Sui CLI**: Ensure you have the Sui CLI installed.
2. **Configure Environment**:
   ```bash
   sui client active-env
   # If not testnet:
   sui client new-env --alias testnet --rpc https://fullnode.testnet.sui.io:443
   sui client switch --env testnet
   ```
3. **Get Gas**:
   - Join the [Sui Discord](https://discord.gg/sui) and request tokens in `#testnet-faucet`.
   - Or use `sui client faucet`.
4. **Build and Deploy**:
   ```bash
   cd sui_amm
   sui move build
   sui client publish --gas-budget 100000000
   ```
5. **Record IDs**:
   - The output will contain the **Package ID**.
   - It will also list the created objects (PoolFactory, etc.).

## Verified Functionality
The following functionalities have been verified via unit and integration tests:
- **Pool Creation**: `PoolFactory` creates `LiquidityPool` and `StableSwapPool`.
- **Liquidity Provision**: Users can add liquidity and receive `LPPosition` NFTs.
- **Swapping**: Users can swap tokens using Constant Product (x*y=k) or Stable logic.
- **Fee Collection**: Fees are collected in the pool.
- **Fee Claiming**: LPs can claim their accumulated fees separately from liquidity.
- **Slippage Protection**: Swaps respect minimum output amounts.
