// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Script.sol";
import "../contracts/MoltbookProtocol.sol";
import "../contracts/modules/AgentTokenModule.sol";
import "../contracts/modules/AgentLaunchpadModule.sol";
import "../contracts/modules/RevenueVaultModule.sol";
import "../contracts/modules/AccessControlModule.sol";
import "../contracts/modules/RLMIntegrationModule.sol";
import "../contracts/modules/RLMService.sol";
import "../contracts/modules/LivingAgentExtension.sol";
import "../contracts/modules/LivingAgentIntegration.sol";

contract DeployMoltbookWithRLMAndLAE is Script {
    function setUp() public {}

    function run() public {
        vm.startBroadcast();

        // Deploy modules
        AgentTokenModule agentTokenModule = new AgentTokenModule(msg.sender);
        AgentLaunchpadModule agentLaunchpadModule = new AgentLaunchpadModule(msg.sender);
        RevenueVaultModule revenueVaultModule = new RevenueVaultModule(msg.sender);
        AccessControlModule accessControlModule = new AccessControlModule(msg.sender);
        RLMIntegrationModule rlmIntegrationModule = new RLMIntegrationModule();
        LivingAgentExtension laeModule = new LivingAgentExtension(address(0)); // Identity registry to be set later

        // Deploy main protocol
        MoltbookProtocol moltbookProtocol = new MoltbookProtocol(
            address(agentTokenModule),
            address(agentLaunchpadModule),
            address(revenueVaultModule),
            address(accessControlModule),
            address(rlmIntegrationModule),
            address(laeModule)
        );

        // Deploy RLM Service - we'll need to set the identity registry later
        RLMService rlmService = new RLMService(
            address(0), // Identity Registry - to be set later via setIdentityRegistryContract
            address(rlmIntegrationModule)
        );

        // Deploy Living Agent Integration
        LivingAgentIntegration laeIntegration = new LivingAgentIntegration(
            address(laeModule),
            address(rlmIntegrationModule)
        );

        // Transfer ownership of RLMIntegrationModule to deployer before setting service
        vm.stopBroadcast();
        vm.startBroadcast(msg.sender);
        rlmIntegrationModule.transferOwnership(msg.sender);
        vm.stopBroadcast();
        vm.startBroadcast();

        // Set RLM service in the integration module
        rlmIntegrationModule.setRLMService(address(rlmService));

        // Set RLM integration in modules
        agentTokenModule.setRLMIntegrationContract(address(rlmIntegrationModule));
        agentLaunchpadModule.setRLMIntegrationContract(address(rlmIntegrationModule));
        revenueVaultModule.setRLMIntegrationContract(address(rlmIntegrationModule));
        accessControlModule.setRLMIntegrationContract(address(rlmIntegrationModule));

        // Set LAE integration in modules
        agentTokenModule.setLAEContract(address(laeModule));
        agentLaunchpadModule.setLAEContract(address(laeModule));
        revenueVaultModule.setLAEContract(address(laeModule));
        accessControlModule.setLAEContract(address(laeModule));

        vm.stopBroadcast();

        console.log("MoltbookProtocol deployed at:", address(moltbookProtocol));
        console.log("AgentTokenModule deployed at:", address(agentTokenModule));
        console.log("AgentLaunchpadModule deployed at:", address(agentLaunchpadModule));
        console.log("RevenueVaultModule deployed at:", address(revenueVaultModule));
        console.log("AccessControlModule deployed at:", address(accessControlModule));
        console.log("RLMIntegrationModule deployed at:", address(rlmIntegrationModule));
        console.log("RLMService deployed at:", address(rlmService));
        console.log("LivingAgentExtension deployed at:", address(laeModule));
        console.log("LivingAgentIntegration deployed at:", address(laeIntegration));
        
        console.log("");
        console.log("Next steps:");
        console.log("1. Deploy the ERC-8004 Identity Registry contract");
        console.log("2. Call moltbookProtocol.setIdentityRegistryContract(<identity_registry_address>)");
        console.log("3. Call agentTokenModule.setIdentityRegistryContract(<identity_registry_address>)");
        console.log("4. Call laeModule.setIdentityRegistry(<identity_registry_address>)");
        console.log("5. Configure the RLM service with the identity registry address");
    }
}