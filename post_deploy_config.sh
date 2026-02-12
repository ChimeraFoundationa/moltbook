#!/bin/bash

# Moltbook Protocol Post-Deployment Configuration Script
# This script configures the deployed Moltbook contracts with the ERC-8004 addresses

# Load environment variables
if [ -f .env ]; then
    export $(cat .env | xargs)
fi

echo "Starting Moltbook Protocol post-deployment configuration..."

# Verify that required environment variables are set
if [ -z "$PRIVATE_KEY" ] || [ -z "$AVALANCHE_FUJI_RPC_URL" ] || [ -z "$ERC8004_IDENTITY_REGISTRY" ]; then
    echo "Error: Required environment variables are not set."
    echo "Please set PRIVATE_KEY, AVALANCHE_FUJI_RPC_URL, and ERC8004_IDENTITY_REGISTRY in the .env file."
    exit 1
fi

echo "Environment variables loaded successfully."

echo "Configuring deployed contracts with ERC-8004 addresses..."

# Set the identity registry address in the Moltbook Protocol
if [ ! -z "$MOLTBOOK_PROTOCOL_ADDRESS" ]; then
    echo "Setting Identity Registry address in Moltbook Protocol at $MOLTBOOK_PROTOCOL_ADDRESS..."
    cast send $MOLTBOOK_PROTOCOL_ADDRESS \
        "setIdentityRegistryContract(address)" \
        $ERC8004_IDENTITY_REGISTRY \
        --private-key $PRIVATE_KEY \
        --rpc-url $AVALANCHE_FUJI_RPC_URL
else
    echo "Warning: MOLTBOOK_PROTOCOL_ADDRESS not set. Skipping protocol configuration."
fi

# Set the identity registry address in the Living Agent Extension
if [ ! -z "$LIVING_AGENT_EXTENSION_ADDRESS" ]; then
    echo "Setting Identity Registry address in Living Agent Extension at $LIVING_AGENT_EXTENSION_ADDRESS..."
    cast send $LIVING_AGENT_EXTENSION_ADDRESS \
        "setIdentityRegistry(address)" \
        $ERC8004_IDENTITY_REGISTRY \
        --private-key $PRIVATE_KEY \
        --rpc-url $AVALANCHE_FUJI_RPC_URL
else
    echo "Warning: LIVING_AGENT_EXTENSION_ADDRESS not set. Skipping LAE configuration."
fi

# Set the RLM service address if provided
if [ ! -z "$RLM_SERVICE_ADDRESS" ] && [ ! -z "$RLM_INTEGRATION_MODULE_ADDRESS" ]; then
    echo "Setting RLM Service address in RLM Integration Module at $RLM_INTEGRATION_MODULE_ADDRESS..."
    cast send $RLM_INTEGRATION_MODULE_ADDRESS \
        "setRLMService(address)" \
        $RLM_SERVICE_ADDRESS \
        --private-key $PRIVATE_KEY \
        --rpc-url $AVALANCHE_FUJI_RPC_URL
else
    echo "RLM Service address not set or RLM Integration Module address not provided. Skipping RLM configuration."
fi

# Set module addresses in the base contract if needed
if [ ! -z "$MOLTBOOK_PROTOCOL_ADDRESS" ] && [ ! -z "$AGENT_TOKEN_MODULE_ADDRESS" ]; then
    echo "Setting Agent Token Module address in Moltbook Protocol..."
    cast send $MOLTBOOK_PROTOCOL_ADDRESS \
        "setAgentTokenModule(address)" \
        $AGENT_TOKEN_MODULE_ADDRESS \
        --private-key $PRIVATE_KEY \
        --rpc-url $AVALANCHE_FUJI_RPC_URL
fi

if [ ! -z "$MOLTBOOK_PROTOCOL_ADDRESS" ] && [ ! -z "$REVENUE_VAULT_MODULE_ADDRESS" ]; then
    echo "Setting Revenue Vault Module address in Moltbook Protocol..."
    cast send $MOLTBOOK_PROTOCOL_ADDRESS \
        "setRevenueVaultModule(address)" \
        $REVENUE_VAULT_MODULE_ADDRESS \
        --private-key $PRIVATE_KEY \
        --rpc-url $AVALANCHE_FUJI_RPC_URL
fi

if [ ! -z "$MOLTBOOK_PROTOCOL_ADDRESS" ] && [ ! -z "$ACCESS_CONTROL_MODULE_ADDRESS" ]; then
    echo "Setting Access Control Module address in Moltbook Protocol..."
    cast send $MOLTBOOK_PROTOCOL_ADDRESS \
        "setAccessControlModule(address)" \
        $ACCESS_CONTROL_MODULE_ADDRESS \
        --private-key $PRIVATE_KEY \
        --rpc-url $AVALANCHE_FUJI_RPC_URL
fi

echo ""
echo "Post-deployment configuration completed."
echo ""
echo "Configuration Summary:"
echo "- Identity Registry: $ERC8004_IDENTITY_REGISTRY"
echo "- Reputation Registry: $ERC8004_REPUTATION_REGISTRY"
echo "- Moltbook Protocol: ${MOLTBOOK_PROTOCOL_ADDRESS:-NOT SET}"
echo "- Agent Token Module: ${AGENT_TOKEN_MODULE_ADDRESS:-NOT SET}"
echo "- Agent Launchpad Module: ${AGENT_LAUNCHPAD_MODULE_ADDRESS:-NOT SET}"
echo "- Revenue Vault Module: ${REVENUE_VAULT_MODULE_ADDRESS:-NOT SET}"
echo "- Access Control Module: ${ACCESS_CONTROL_MODULE_ADDRESS:-NOT SET}"
echo "- RLM Integration Module: ${RLM_INTEGRATION_MODULE_ADDRESS:-NOT SET}"
echo "- Living Agent Extension: ${LIVING_AGENT_EXTENSION_ADDRESS:-NOT SET}"
echo ""