#!/bin/bash

# Moltbook Protocol Verification Script for Snowtrace
# This script verifies the deployed contracts on Snowtrace for public verification

# Load environment variables
if [ -f .env ]; then
    export $(cat .env | xargs)
fi

echo "Starting verification of Moltbook Protocol contracts on Snowtrace..."

# Verify RLMIntegrationModule
echo "Verifying RLMIntegrationModule at 0xf65B8A8bA263B11d69083BA1DD832f7d22bBdEb5..."
forge verify-contract 0xf65B8A8bA263B11d69083BA1DD832f7d22bBdEb5 \
    ./contracts/modules/RLMIntegrationModule.sol:RLMIntegrationModule \
    --chain-id 43113 \
    --compiler-version v0.8.30+commit.73712a01 \
    --verifier-url https://api-testnet.snowtrace.io/api \
    --etherscan-api-key $SNOWTRACE_API_KEY

sleep 30  # Wait for verification to process

# Verify LivingAgentExtension
echo "Verifying LivingAgentExtension at 0x2Ae2753E6ae3d997403024007D1b32B9f066763E..."
forge verify-contract 0x2Ae2753E6ae3d997403024007D1b32B9f066763E \
    ./contracts/modules/LivingAgentExtension.sol:LivingAgentExtension \
    --chain-id 43113 \
    --constructor-args $(cast abi-encode "constructor(address)" 0x8004A818BFB912233c491871b3d84c89A494BD9e) \
    --compiler-version v0.8.30+commit.73712a01 \
    --verifier-url https://api-testnet.snowtrace.io/api \
    --etherscan-api-key $SNOWTRACE_API_KEY

sleep 30  # Wait for verification to process

# Verify AgentTokenModule
echo "Verifying AgentTokenModule at 0x1Bd2d8Ca8dF108D62eb31Ede2d30Ea0992332432..."
forge verify-contract 0x1Bd2d8Ca8dF108D62eb31Ede2d30Ea0992332432 \
    ./contracts/modules/AgentTokenModule.sol:AgentTokenModule \
    --chain-id 43113 \
    --constructor-args $(cast abi-encode "constructor(address)" 0xDc9D44889eD7A98a9a2B976146B2395df25f334d) \
    --compiler-version v0.8.30+commit.73712a01 \
    --verifier-url https://api-testnet.snowtrace.io/api \
    --etherscan-api-key $SNOWTRACE_API_KEY

sleep 30  # Wait for verification to process

# Verify AgentLaunchpadModule
echo "Verifying AgentLaunchpadModule at 0xC53ce0D04c1F44911eA8491879de357e7db4aCEd..."
forge verify-contract 0xC53ce0D04c1F44911eA8491879de357e7db4aCEd \
    ./contracts/modules/AgentLaunchpadModule.sol:AgentLaunchpadModule \
    --chain-id 43113 \
    --constructor-args $(cast abi-encode "constructor(address)" 0xDc9D44889eD7A98a9a2B976146B2395df25f334d) \
    --compiler-version v0.8.30+commit.73712a01 \
    --verifier-url https://api-testnet.snowtrace.io/api \
    --etherscan-api-key $SNOWTRACE_API_KEY

sleep 30  # Wait for verification to process

# Verify RevenueVaultModule
echo "Verifying RevenueVaultModule at 0xBCA10f4e6D892fA358E413f2Bc69c7091E26FcDc..."
forge verify-contract 0xBCA10f4e6D892fA358E413f2Bc69c7091E26FcDc \
    ./contracts/modules/RevenueVaultModule.sol:RevenueVaultModule \
    --chain-id 43113 \
    --constructor-args $(cast abi-encode "constructor(address)" 0xDc9D44889eD7A98a9a2B976146B2395df25f334d) \
    --compiler-version v0.8.30+commit.73712a01 \
    --verifier-url https://api-testnet.snowtrace.io/api \
    --etherscan-api-key $SNOWTRACE_API_KEY

sleep 30  # Wait for verification to process

# Verify AccessControlModule
echo "Verifying AccessControlModule at 0x35c25BfBff6eFc23857B4c39323439Ca16CAf00e..."
forge verify-contract 0x35c25BfBff6eFc23857B4c39323439Ca16CAf00e \
    ./contracts/modules/AccessControlModule.sol:AccessControlModule \
    --chain-id 43113 \
    --constructor-args $(cast abi-encode "constructor(address)" 0xDc9D44889eD7A98a9a2B976146B2395df25f334d) \
    --compiler-version v0.8.30+commit.73712a01 \
    --verifier-url https://api-testnet.snowtrace.io/api \
    --etherscan-api-key $SNOWTRACE_API_KEY

sleep 30  # Wait for verification to process

# Verify MoltbookProtocol
echo "Verifying MoltbookProtocol at 0x60C9A471ebA6507571329abeae4866EEE005084e..."
forge verify-contract 0x60C9A471ebA6507571329abeae4866EEE005084e \
    ./contracts/MoltbookProtocol.sol:MoltbookProtocol \
    --chain-id 43113 \
    --constructor-args $(cast abi-encode "constructor(address,address,address,address,address,address)" 0x1Bd2d8Ca8dF108D62eb31Ede2d30Ea0992332432 0xC53ce0D04c1F44911eA8491879de357e7db4aCEd 0xBCA10f4e6D892fA358E413f2Bc69c7091E26FcDc 0x35c25BfBff6eFc23857B4c39323439Ca16CAf00e 0xf65B8A8bA263B11d69083BA1DD832f7d22bBdEb5 0x2Ae2753E6ae3d997403024007D1b32B9f066763E) \
    --compiler-version v0.8.30+commit.73712a01 \
    --verifier-url https://api-testnet.snowtrace.io/api \
    --etherscan-api-key $SNOWTRACE_API_KEY

echo ""
echo "Verification process initiated for all Moltbook Protocol contracts."
echo "Please check Snowtrace to confirm verification status."
echo "Note: Verification may take a few minutes to complete."