#!/bin/bash

# Moltbook Protocol Deployment Script for Avalanche Fuji
# This script deploys all Moltbook modules to the Avalanche Fuji testnet

# Load environment variables
if [ -f .env ]; then
    export $(cat .env | xargs)
fi

echo "Starting Moltbook Protocol deployment to Avalanche Fuji..."

# Verify that required environment variables are set
if [ -z "$PRIVATE_KEY" ] || [ -z "$AVALANCHE_FUJI_RPC_URL" ] || [ -z "$SNOWTRACE_API_KEY" ]; then
    echo "Error: Required environment variables are not set."
    echo "Please set PRIVATE_KEY, AVALANCHE_FUJI_RPC_URL, and SNOWTRACE_API_KEY in the .env file."
    exit 1
fi

echo "Environment variables loaded successfully."

# Get deployer address from private key
DEPLOYER_ADDRESS=$(cast wallet address --private-key $PRIVATE_KEY)
echo "Deployer address: $DEPLOYER_ADDRESS"

# Deploy the contracts using forge
echo "Deploying Moltbook Protocol contracts..."

# Deploy individual modules first
echo "Deploying RLMIntegrationModule..."
RLM_DEPLOY_OUTPUT=$(forge create ./contracts/modules/RLMIntegrationModule.sol:RLMIntegrationModule \
    --rpc-url $AVALANCHE_FUJI_RPC_URL \
    --private-key $PRIVATE_KEY \
    --broadcast \
    --chain-id 43113)

RLM_ADDRESS=$(echo "$RLM_DEPLOY_OUTPUT" | grep "Deployed to:" | awk '{print $3}')
echo "RLMIntegrationModule deployed at: $RLM_ADDRESS"

# Deploy LivingAgentExtension (with the actual ERC-8004 Identity Registry address)
echo "Deploying LivingAgentExtension with ERC-8004 Identity Registry address: $ERC8004_IDENTITY_REGISTRY..."
LAE_DEPLOY_OUTPUT=$(forge create ./contracts/modules/LivingAgentExtension.sol:LivingAgentExtension \
    --rpc-url $AVALANCHE_FUJI_RPC_URL \
    --private-key $PRIVATE_KEY \
    --broadcast \
    --constructor-args $ERC8004_IDENTITY_REGISTRY \
    --chain-id 43113)

LAE_ADDRESS=$(echo "$LAE_DEPLOY_OUTPUT" | grep "Deployed to:" | awk '{print $3}')
echo "LivingAgentExtension deployed at: $LAE_ADDRESS"

# Deploy other modules
echo "Deploying AgentTokenModule..."
TOKEN_DEPLOY_OUTPUT=$(forge create ./contracts/modules/AgentTokenModule.sol:AgentTokenModule \
    --rpc-url $AVALANCHE_FUJI_RPC_URL \
    --private-key $PRIVATE_KEY \
    --broadcast \
    --constructor-args $DEPLOYER_ADDRESS \
    --chain-id 43113)

TOKEN_ADDRESS=$(echo "$TOKEN_DEPLOY_OUTPUT" | grep "Deployed to:" | awk '{print $3}')
echo "AgentTokenModule deployed at: $TOKEN_ADDRESS"

echo "Deploying AgentLaunchpadModule..."
LAUNCHPAD_DEPLOY_OUTPUT=$(forge create ./contracts/modules/AgentLaunchpadModule.sol:AgentLaunchpadModule \
    --rpc-url $AVALANCHE_FUJI_RPC_URL \
    --private-key $PRIVATE_KEY \
    --broadcast \
    --constructor-args $DEPLOYER_ADDRESS \
    --chain-id 43113)

LAUNCHPAD_ADDRESS=$(echo "$LAUNCHPAD_DEPLOY_OUTPUT" | grep "Deployed to:" | awk '{print $3}')
echo "AgentLaunchpadModule deployed at: $LAUNCHPAD_ADDRESS"

echo "Deploying RevenueVaultModule..."
REVENUE_DEPLOY_OUTPUT=$(forge create ./contracts/modules/RevenueVaultModule.sol:RevenueVaultModule \
    --rpc-url $AVALANCHE_FUJI_RPC_URL \
    --private-key $PRIVATE_KEY \
    --broadcast \
    --constructor-args $DEPLOYER_ADDRESS \
    --chain-id 43113)

REVENUE_ADDRESS=$(echo "$REVENUE_DEPLOY_OUTPUT" | grep "Deployed to:" | awk '{print $3}')
echo "RevenueVaultModule deployed at: $REVENUE_ADDRESS"

echo "Deploying AccessControlModule..."
ACCESS_DEPLOY_OUTPUT=$(forge create ./contracts/modules/AccessControlModule.sol:AccessControlModule \
    --rpc-url $AVALANCHE_FUJI_RPC_URL \
    --private-key $PRIVATE_KEY \
    --broadcast \
    --constructor-args $DEPLOYER_ADDRESS \
    --chain-id 43113)

ACCESS_ADDRESS=$(echo "$ACCESS_DEPLOY_OUTPUT" | grep "Deployed to:" | awk '{print $3}')
echo "AccessControlModule deployed at: $ACCESS_ADDRESS"

# Deploy main protocol contract
echo "Deploying MoltbookProtocol..."
PROTOCOL_DEPLOY_OUTPUT=$(forge create ./contracts/MoltbookProtocol.sol:MoltbookProtocol \
    --rpc-url $AVALANCHE_FUJI_RPC_URL \
    --private-key $PRIVATE_KEY \
    --broadcast \
    --constructor-args $TOKEN_ADDRESS $LAUNCHPAD_ADDRESS $REVENUE_ADDRESS $ACCESS_ADDRESS $RLM_ADDRESS $LAE_ADDRESS \
    --chain-id 43113)

PROTOCOL_ADDRESS=$(echo "$PROTOCOL_DEPLOY_OUTPUT" | grep "Deployed to:" | awk '{print $3}')
echo "MoltbookProtocol deployed at: $PROTOCOL_ADDRESS"

echo ""
echo "========================="
echo "DEPLOYMENT COMPLETED"
echo "========================="
echo "Deployer Address: $DEPLOYER_ADDRESS"
echo "MoltbookProtocol: $PROTOCOL_ADDRESS"
echo "AgentTokenModule: $TOKEN_ADDRESS"
echo "AgentLaunchpadModule: $LAUNCHPAD_ADDRESS"
echo "RevenueVaultModule: $REVENUE_ADDRESS"
echo "AccessControlModule: $ACCESS_ADDRESS"
echo "RLMIntegrationModule: $RLM_ADDRESS"
echo "LivingAgentExtension: $LAE_ADDRESS"
echo "ERC-8004 Identity Registry: $ERC8004_IDENTITY_REGISTRY"
echo "ERC-8004 Reputation Registry: $ERC8004_REPUTATION_REGISTRY"
echo "========================="

echo ""
echo "POST-DEPLOYMENT CONFIGURATION:"
echo "1. Verify contracts on Snowtrace (manual process)"
echo "2. Set the identity registry address in the protocol (already done in constructor):"
echo "   The protocol is already configured with the ERC-8004 Identity Registry address."
echo "3. Set the RLM service address in the RLM module if needed:"
echo "   cast send $RLM_ADDRESS \"setRLMService(address)\" RLM_SERVICE_ADDRESS --private-key $PRIVATE_KEY --rpc-url $AVALANCHE_FUJI_RPC_URL"
echo "4. Set the RLM integration contract addresses in each module if needed:"
echo "   cast send $TOKEN_ADDRESS \"setRLMIntegrationContract(address)\" $RLM_ADDRESS --private-key $PRIVATE_KEY --rpc-url $AVALANCHE_FUJI_RPC_URL"
echo "   cast send $LAUNCHPAD_ADDRESS \"setRLMIntegrationContract(address)\" $RLM_ADDRESS --private-key $PRIVATE_KEY --rpc-url $AVALANCHE_FUJI_RPC_URL"
echo "   cast send $REVENUE_ADDRESS \"setRLMIntegrationContract(address)\" $RLM_ADDRESS --private-key $PRIVATE_KEY --rpc-url $AVALANCHE_FUJI_RPC_URL"
echo "   cast send $ACCESS_ADDRESS \"setRLMIntegrationContract(address)\" $RLM_ADDRESS --private-key $PRIVATE_KEY --rpc-url $AVALANCHE_FUJI_RPC_URL"
echo "5. Set the LAE contract addresses in each module if needed:"
echo "   cast send $TOKEN_ADDRESS \"setLAEContract(address)\" $LAE_ADDRESS --private-key $PRIVATE_KEY --rpc-url $AVALANCHE_FUJI_RPC_URL"
echo "   cast send $LAUNCHPAD_ADDRESS \"setLAEContract(address)\" $LAE_ADDRESS --private-key $PRIVATE_KEY --rpc-url $AVALANCHE_FUJI_RPC_URL"
echo "   cast send $REVENUE_ADDRESS \"setLAEContract(address)\" $LAE_ADDRESS --private-key $PRIVATE_KEY --rpc-url $AVALANCHE_FUJI_RPC_URL"
echo ""

# Save addresses to a separate file for post-deployment configuration
echo "# Moltbook Protocol Deployment Addresses" > .env.addresses
echo "MOLTBOOK_PROTOCOL_ADDRESS=$PROTOCOL_ADDRESS" >> .env.addresses
echo "AGENT_TOKEN_MODULE_ADDRESS=$TOKEN_ADDRESS" >> .env.addresses
echo "AGENT_LAUNCHPAD_MODULE_ADDRESS=$LAUNCHPAD_ADDRESS" >> .env.addresses
echo "REVENUE_VAULT_MODULE_ADDRESS=$REVENUE_ADDRESS" >> .env.addresses
echo "ACCESS_CONTROL_MODULE_ADDRESS=$ACCESS_ADDRESS" >> .env.addresses
echo "RLM_INTEGRATION_MODULE_ADDRESS=$RLM_ADDRESS" >> .env.addresses
echo "LIVING_AGENT_EXTENSION_ADDRESS=$LAE_ADDRESS" >> .env.addresses

echo ""
echo "Addresses saved to .env.addresses file"
echo "To use these addresses in your environment, run: source .env.addresses"