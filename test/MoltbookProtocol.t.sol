// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../contracts/MoltbookProtocol.sol";
import "../contracts/modules/AgentTokenModule.sol";
import "../contracts/modules/AgentLaunchpadModule.sol";
import "../contracts/modules/RevenueVaultModule.sol";
import "../contracts/modules/AccessControlModule.sol";

contract MoltbookProtocolTest is Test {
    MoltbookProtocol public moltbookProtocol;
    AgentTokenModule public agentTokenModule;
    AgentLaunchpadModule public agentLaunchpadModule;
    RevenueVaultModule public revenueVaultModule;
    AccessControlModule public accessControlModule;

    address public agentOwner = address(0x1234);
    address public protocolTreasury = address(0x5678);
    address public buyer1 = address(0x9ABC);
    address public buyer2 = address(0xDEF0);

    uint256 public agentId = 1;
    uint256 public agentId2 = 2;

    function setUp() public {
        agentTokenModule = new AgentTokenModule();
        agentLaunchpadModule = new AgentLaunchpadModule();
        revenueVaultModule = new RevenueVaultModule();
        accessControlModule = new AccessControlModule();

        moltbookProtocol = new MoltbookProtocol(
            address(agentTokenModule),
            address(agentLaunchpadModule),
            address(revenueVaultModule),
            address(accessControlModule)
        );

        // Set module addresses in base contracts
        agentTokenModule.transferOwnership(address(moltbookProtocol));
        agentLaunchpadModule.transferOwnership(address(moltbookProtocol));
        revenueVaultModule.transferOwnership(address(moltbookProtocol));
        accessControlModule.transferOwnership(address(moltbookProtocol));

        moltbookProtocol.updateModules(
            address(agentTokenModule),
            address(agentLaunchpadModule),
            address(revenueVaultModule),
            address(accessControlModule)
        );
    }

    function testCreateAgentToken() public {
        vm.prank(agentOwner);
        address tokenAddress = moltbookProtocol.createAgentToken(
            agentId,
            "Agent Token",
            "AGT",
            1000 ether,
            agentOwner
        );

        assertNotEq(tokenAddress, address(0));
        assertEq(moltbookProtocol.getAgentToken(agentId), tokenAddress);
    }

    function testInitializeAndPurchaseTokens() public {
        // Create agent token
        vm.startPrank(agentOwner);
        address tokenAddress = moltbookProtocol.createAgentToken(
            agentId,
            "Agent Token",
            "AGT",
            1000 ether,
            agentOwner
        );
        vm.stopPrank();

        // Approve tokens for the launchpad
        vm.prank(agentOwner);
        IERC20(tokenAddress).approve(address(agentLaunchpadModule), 500 ether);

        // Initialize sale
        IAgentLaunchpad.SaleConfig memory config = IAgentLaunchpad.SaleConfig({
            pricePerToken: 0.01 ether,
            maxTokensPerWallet: 100 ether,
            startTime: block.timestamp + 1,
            endTime: block.timestamp + 1000,
            agentAllocation: 2000, // 20%
            communityAllocation: 7000, // 70%
            protocolAllocation: 1000 // 10%
        });

        vm.warp(block.timestamp + 1); // Move to after start time
        vm.prank(agentOwner);
        moltbookProtocol.initializeSale(agentId, tokenAddress, config);

        // Purchase tokens
        vm.prank(buyer1);
        moltbookProtocol.purchaseTokens{value: 0.5 ether}(agentId, 50 ether);

        // Verify purchase
        assertEq(IERC20(tokenAddress).balanceOf(buyer1), 50 ether);
    }

    function testDepositAndDistributeRevenue() public {
        // Create agent token
        vm.startPrank(agentOwner);
        address tokenAddress = moltbookProtocol.createAgentToken(
            agentId,
            "Agent Token",
            "AGT",
            1000 ether,
            agentOwner
        );
        vm.stopPrank();

        // Deposit revenue
        vm.prank(buyer1);
        moltbookProtocol.depositRevenue{value: 1 ether}(agentId, 1 ether);

        // Update distribution shares
        vm.prank(agentOwner);
        moltbookProtocol.updateDistributionShares(agentId, 5000, 3000, 2000); // 50%, 30%, 20%

        // Distribute revenue
        vm.prank(agentOwner);
        moltbookProtocol.distributeRevenue(agentId);

        // Verify distribution info
        IRevenueVault.RevenueDistribution memory dist = moltbookProtocol.getRevenueDistribution(agentId);
        assertEq(dist.totalRevenue, 1 ether);
    }

    function testAccessControl() public {
        // Create agent token
        vm.startPrank(agentOwner);
        address tokenAddress = moltbookProtocol.createAgentToken(
            agentId,
            "Agent Token",
            "AGT",
            1000 ether,
            agentOwner
        );
        vm.stopPrank();

        // Mint some tokens to buyer1
        vm.prank(agentOwner);
        IERC20(tokenAddress).transfer(buyer1, 100 ether);

        // Set access requirements
        vm.prank(agentOwner);
        moltbookProtocol.setAccessRequirements(agentId, tokenAddress, 50 ether);

        // Check access
        assertTrue(moltbookProtocol.hasAccess(agentId, buyer1)); // Has 100 > 50
        assertFalse(moltbookProtocol.hasAccess(agentId, buyer2)); // Has 0 < 50
    }

    function testRevenueSharingToggle() public {
        vm.startPrank(agentOwner);
        address tokenAddress = moltbookProtocol.createAgentToken(
            agentId,
            "Agent Token",
            "AGT",
            1000 ether,
            agentOwner
        );
        vm.stopPrank();

        // Initially should be false
        assertFalse(moltbookProtocol.isRevenueSharingEnabled(agentId));

        // Toggle on
        vm.prank(agentOwner);
        moltbookProtocol.setRevenueSharing(agentId, true);
        assertTrue(moltbookProtocol.isRevenueSharingEnabled(agentId));

        // Toggle off
        vm.prank(agentOwner);
        moltbookProtocol.setRevenueSharing(agentId, false);
        assertFalse(moltbookProtocol.isRevenueSharingEnabled(agentId));
    }

    function testSaleProceedsDistribution() public {
        // Create agent token
        vm.startPrank(agentOwner);
        address tokenAddress = moltbookProtocol.createAgentToken(
            agentId,
            "Agent Token",
            "AGT",
            1000 ether,
            agentOwner
        );
        vm.stopPrank();

        // Approve tokens for the launchpad
        vm.prank(agentOwner);
        IERC20(tokenAddress).approve(address(agentLaunchpadModule), 500 ether);

        // Initialize sale
        IAgentLaunchpad.SaleConfig memory config = IAgentLaunchpad.SaleConfig({
            pricePerToken: 0.01 ether,
            maxTokensPerWallet: 100 ether,
            startTime: block.timestamp + 1,
            endTime: block.timestamp + 100,
            agentAllocation: 2000, // 20%
            communityAllocation: 7000, // 70%
            protocolAllocation: 1000 // 10%
        });

        vm.warp(block.timestamp + 1); // Move to after start time
        vm.prank(agentOwner);
        moltbookProtocol.initializeSale(agentId, tokenAddress, config);

        // Purchase tokens
        vm.prank(buyer1);
        moltbookProtocol.purchaseTokens{value: 0.5 ether}(agentId, 50 ether);

        // Warp past end time
        vm.warp(block.timestamp + 1000);

        // Distribute proceeds
        vm.prank(agentOwner);
        moltbookProtocol.distributeProceeds(agentId);
    }
}