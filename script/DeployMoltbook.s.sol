// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Script.sol";
import "../contracts/MoltbookProtocol.sol";
import "../contracts/modules/AgentTokenModule.sol";
import "../contracts/modules/AgentLaunchpadModule.sol";
import "../contracts/modules/RevenueVaultModule.sol";
import "../contracts/modules/AccessControlModule.sol";

contract DeployMoltbook is Script {
    function run() external {
        vm.startBroadcast();

        // Deploy individual modules
        AgentTokenModule agentTokenModule = new AgentTokenModule();
        AgentLaunchpadModule agentLaunchpadModule = new AgentLaunchpadModule();
        RevenueVaultModule revenueVaultModule = new RevenueVaultModule();
        AccessControlModule accessControlModule = new AccessControlModule();

        // Deploy main protocol contract
        MoltbookProtocol moltbookProtocol = new MoltbookProtocol(
            address(agentTokenModule),
            address(agentLaunchpadModule),
            address(revenueVaultModule),
            address(accessControlModule)
        );

        vm.stopBroadcast();

        // Print deployed addresses
        console.log("AgentTokenModule deployed at:", address(agentTokenModule));
        console.log("AgentLaunchpadModule deployed at:", address(agentLaunchpadModule));
        console.log("RevenueVaultModule deployed at:", address(revenueVaultModule));
        console.log("AccessControlModule deployed at:", address(accessControlModule));
        console.log("MoltbookProtocol deployed at:", address(moltbookProtocol));
    }
}