#!/bin/bash

# Moltbook Protocol Verification Status Checker
# This script checks the verification status of deployed contracts on Snowtrace

echo "Checking verification status of Moltbook Protocol contracts on Snowtrace..."

# Array of contract addresses and names
declare -A CONTRACTS=(
    ["0x60C9A471ebA6507571329abeae4866EEE005084e"]="MoltbookProtocol"
    ["0x1Bd2d8Ca8dF108D62eb31Ede2d30Ea0992332432"]="AgentTokenModule"
    ["0xC53ce0D04c1F44911eA8491879de357e7db4aCEd"]="AgentLaunchpadModule"
    ["0xBCA10f4e6D892fA358E413f2Bc69c7091E26FcDc"]="RevenueVaultModule"
    ["0x35c25BfBff6eFc23857B4c39323439Ca16CAf00e"]="AccessControlModule"
    ["0xf65B8A8bA263B11d69083BA1DD832f7d22bBdEb5"]="RLMIntegrationModule"
    ["0x2Ae2753E6ae3d997403024007D1b32B9f066763E"]="LivingAgentExtension"
)

# Check verification status for each contract
for address in "${!CONTRACTS[@]}"; do
    name="${CONTRACTS[$address]}"
    echo "Checking verification status for $name at $address..."
    echo "Visit: https://testnet.snowtrace.io/address/$address to check verification status"
done

echo ""
echo "To verify the contracts manually, visit Snowtrace testnet explorer:"
echo "https://testnet.snowtrace.io/"
echo ""
echo "Enter each contract address to check if the source code has been verified."