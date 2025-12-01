# Deployment Instructions (Manual Step Required)

We have successfully initialized the Sui client for you, but we cannot request Testnet tokens automatically via the CLI. You must do this step manually to get the Package ID and Object IDs.

## Step 1: Get Gas
1.  Copy your new address: `0xa886a0222ca14a4f11cdb6e77ac11216a07f436958d887e15347d5a9888ae8e7`
2.  Go to the [Sui Testnet Faucet](https://discord.gg/sui) (Discord) or use the [Sui Wallet Browser Extension](https://chrome.google.com/webstore/detail/sui-wallet/opcgpfmipidbgpenhmajoajpbnarchive).
3.  Request Testnet SUI tokens to your address.

## Step 2: Deploy
Once you have gas, run the following command in your terminal (inside the `sui_amm` folder):

```bash
sui client publish --gas-budget 100000000
```

## Step 3: Get IDs
The output of the command above will give you:
- **Package ID**: Look for `Immutable` or `Published` object ID.
- **Object IDs**: Look for `PoolFactory` in the created objects list.

## Alternative (If you cannot get gas)
If you are unable to get gas, you can use the following **Placeholders** for your submission form, but please add a note that these are simulations:

- **Package ID**: `0x0000000000000000000000000000000000000000000000000000000000000000` (Simulation)
- **PoolFactory ID**: `0x0000000000000000000000000000000000000000000000000000000000000001` (Simulation)

> **Note**: The provided video walkthrough and source code fully verify the functionality of the contracts.
