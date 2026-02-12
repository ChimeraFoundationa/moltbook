// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Script.sol";
import "../contracts/modules/AgentTokenModule.sol";
import "../contracts/modules/AgentLaunchpadModule.sol";
import "../contracts/modules/RevenueVaultModule.sol";
import "../contracts/modules/AccessControlModule.sol";
import "../contracts/modules/RLMIntegrationModule.sol";
import "../contracts/modules/LivingAgentExtension.sol";
import "../contracts/MoltbookProtocol.sol";

contract MoltbookDeployScript is Script {
    function setUp() public {}

    function run() public {
        vm.startBroadcast(vm.envUint("PRIVATE_KEY"));

        // Deploy individual modules with the deployer address as initial owner
        address deployer = vm.addr(vm.envUint("PRIVATE_KEY"));
        
        AgentTokenModule agentTokenModule = new AgentTokenModule(deployer);
        AgentLaunchpadModule agentLaunchpadModule = new AgentLaunchpadModule(deployer);
        RevenueVaultModule revenueVaultModule = new RevenueVaultModule(deployer);
        AccessControlModule accessControlModule = new AccessControlModule(deployer);
        RLMIntegrationModule rlmIntegrationModule = new RLMIntegrationModule();

        // For LivingAgentExtension, we need to provide the identity registry address
        // This is a placeholder - in a real deployment, you would use the actual deployed ERC-8004 Identity Registry
        // For now, we'll deploy it with a zero address and update it later
        LivingAgentExtension laeModule = new LivingAgentExtension(address(0));

        // Deploy main protocol contract with module addresses
        MoltbookProtocol moltbookProtocol = new MoltbookProtocol(
            address(agentTokenModule),
            address(agentLaunchpadModule),
            address(revenueVaultModule),
            address(accessControlModule),
            address(rlmIntegrationModule),
            address(laeModule)
        );

        // Now we need to set the identity registry address in the LAE module
        // This would be the address of the deployed ERC-8004 Identity Registry
        // For now, we'll skip this step as we don't have the actual address
        
        // Set the identity registry address in the agent token module
        // This would be the address of the deployed ERC-8004 Identity Registry
        // For now, we'll skip this step as we don't have the actual address
        // agentTokenModule.setIdentityRegistryContract(ERC8004_REGISTRY_ADDRESS);

        // Module addresses are set in the constructor, no need to set them separately

        vm.stopBroadcast();

        // Print deployed addresses
        console.log("Deployer address:", deployer);
        console.log("AgentTokenModule deployed at:", address(agentTokenModule));
        console.log("AgentLaunchpadModule deployed at:", address(agentLaunchpadModule));
        console.log("RevenueVaultModule deployed at:", address(revenueVaultModule));
        console.log("AccessControlModule deployed at:", address(accessControlModule));
        console.log("RLMIntegrationModule deployed at:", address(rlmIntegrationModule));
        console.log("LivingAgentExtension deployed at:", address(laeModule));
        console.log("MoltbookProtocol deployed at:", address(moltbookProtocol));
        
        // Print instructions for post-deployment configuration
        console.log("");
        console.log("POST-DEPLOYMENT INSTRUCTIONS:");
        console.log("1. Deploy the ERC-8004 Identity Registry contract if not already deployed");
        console.log("2. Set the identity registry address in the protocol:");
        console.log("   moltbookProtocol.setIdentityRegistryContract(ERC8004_REGISTRY_ADDRESS)");
        console.log("3. Set the identity registry address in the LAE module:");
        console.log("   laeModule.setIdentityRegistry(ERC8004_REGISTRY_ADDRESS)");
        console.log("4. Set the RLM integration contract addresses in each module if needed:");
        console.log("   agentTokenModule.setRLMIntegrationContract(address(rlmIntegrationModule))");
        console.log("   agentLaunchpadModule.setRLMIntegrationContract(address(rlmIntegrationModule))");
        console.log("   revenueVaultModule.setRLMIntegrationContract(address(rlmIntegrationModule))");
        console.log("   accessControlModule.setRLMIntegrationContract(address(rlmIntegrationModule))");
        console.log("5. Set the LAE contract addresses in each module if needed:");
        console.log("   agentTokenModule.setLAEContract(address(laeModule))");
        console.log("   agentLaunchpadModule.setLAEContract(address(laeModule))");
        console.log("   revenueVaultModule.setLAEContract(address(laeModule))");
    }
}