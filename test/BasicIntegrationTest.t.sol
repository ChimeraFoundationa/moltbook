// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../contracts/MoltbookProtocol.sol";
import "../contracts/modules/AgentTokenModule.sol";
import "../contracts/modules/AgentLaunchpadModule.sol";
import "../contracts/modules/RevenueVaultModule.sol";
import "../contracts/modules/AccessControlModule.sol";
import "../contracts/modules/RLMIntegrationModule.sol";
import "../contracts/modules/LivingAgentExtension.sol";

contract BasicIntegrationTest is Test {
    MoltbookProtocol public moltbookProtocol;
    AgentTokenModule public agentTokenModule;
    AgentLaunchpadModule public agentLaunchpadModule;
    RevenueVaultModule public revenueVaultModule;
    AccessControlModule public accessControlModule;
    RLMIntegrationModule public rlmIntegrationModule;
    LivingAgentExtension public laeModule;

    address public owner;
    address public agentOwner;
    address public rlmService;

    function setUp() public {
        owner = address(this);
        agentOwner = vm.addr(1);
        rlmService = vm.addr(2);

        // Deploy modules with correct owner
        agentTokenModule = new AgentTokenModule(address(this));
        agentLaunchpadModule = new AgentLaunchpadModule(address(this));
        revenueVaultModule = new RevenueVaultModule(address(this));
        accessControlModule = new AccessControlModule(address(this));
        rlmIntegrationModule = new RLMIntegrationModule();
        laeModule = new LivingAgentExtension(address(0)); // Identity registry to be set later

        // Deploy main protocol
        moltbookProtocol = new MoltbookProtocol(
            address(agentTokenModule),
            address(agentLaunchpadModule),
            address(revenueVaultModule),
            address(accessControlModule),
            address(rlmIntegrationModule),
            address(laeModule)
        );

        // Transfer ownership of protocol to test contract
        vm.prank(moltbookProtocol.owner());
        moltbookProtocol.transferOwnership(address(this));

        // Transfer ownership of LAE module to test contract
        vm.prank(laeModule.owner());
        laeModule.transferOwnership(address(this));

        // Set RLM service
        vm.prank(rlmIntegrationModule.owner());
        rlmIntegrationModule.transferOwnership(address(this));
        rlmIntegrationModule.setRLMService(rlmService);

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
    }

    function testRLMRecommendationsStorage() public {
        uint256 agentId = 1;
        uint256 operatorAllocation = 4000;  // 40%
        uint256 communityAllocation = 4500; // 45%
        uint256 treasuryAllocation = 1500;  // 15%
        uint256 optimalPrice = 100000000000000000; // 0.1 ETH
        uint256 riskScore = 75;
        string memory recommendation = "Good investment opportunity";
        uint256 operatorShare = 5000;      // 50%
        uint256 treasuryShare = 2000;      // 20%
        uint256 tokenHolderShare = 3000;   // 30%

        // Simulate RLM service setting recommendations
        vm.prank(rlmService);
        rlmIntegrationModule.updateOptimalTokenAllocation(
            agentId,
            operatorAllocation,
            communityAllocation,
            treasuryAllocation
        );

        vm.prank(rlmService);
        rlmIntegrationModule.updateOptimalPrice(agentId, optimalPrice);

        vm.prank(rlmService);
        rlmIntegrationModule.updateRiskAssessment(agentId, riskScore, recommendation);

        vm.prank(rlmService);
        rlmIntegrationModule.updateRevenueDistributionRatio(
            agentId,
            operatorShare,
            treasuryShare,
            tokenHolderShare
        );

        // Verify the recommendations were stored
        IRLMIntegration.TokenAllocation memory tokenAlloc = rlmIntegrationModule.getOptimalTokenAllocation(agentId);
        assertEq(tokenAlloc.operatorAllocation, operatorAllocation);
        assertEq(tokenAlloc.communityAllocation, communityAllocation);
        assertEq(tokenAlloc.treasuryAllocation, treasuryAllocation);

        IRLMIntegration.PriceInfo memory priceInfo = rlmIntegrationModule.getOptimalPrice(agentId);
        assertEq(priceInfo.optimalPrice, optimalPrice);

        IRLMIntegration.RiskAssessment memory riskAssessment = rlmIntegrationModule.getRiskAssessment(agentId);
        assertEq(riskAssessment.riskScore, riskScore);
        assertEq(riskAssessment.recommendation, recommendation);

        IRLMIntegration.RevenueDistribution memory revDist = rlmIntegrationModule.getRevenueDistributionRatio(agentId);
        assertEq(revDist.operatorShare, operatorShare);
        assertEq(revDist.treasuryShare, treasuryShare);
        assertEq(revDist.tokenHolderShare, tokenHolderShare);
    }
}