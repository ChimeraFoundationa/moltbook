// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../contracts/modules/AgentTokenModule.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract AgentTokenModuleTest is Test {
    AgentTokenModule public agentTokenModule;
    address public agentOwner = address(0x1234);
    uint256 public agentId = 1;

    function setUp() public {
        agentTokenModule = new AgentTokenModule(address(this));
        // Transfer ownership to the test contract so we can call owner-only functions
        vm.prank(agentTokenModule.owner());
        agentTokenModule.transferOwnership(address(this));
    }

    function testCreateAgentToken() public {
        vm.prank(address(this)); // Call as owner (simulating protocol contract)
        address tokenAddress = agentTokenModule.createAgentToken(
            agentId,
            "Test Agent Token",
            "TAT",
            1000 ether,
            agentOwner
        );

        assertNotEq(tokenAddress, address(0));
        assertEq(agentTokenModule.getAgentToken(agentId), tokenAddress);

        // Check token properties
        IERC20 token = IERC20(tokenAddress);
        assertEq(AgentToken(address(token)).name(), "Test Agent Token");
        assertEq(AgentToken(address(token)).symbol(), "TAT");
        assertEq(token.totalSupply(), 1000 ether);
        assertEq(token.balanceOf(agentOwner), 1000 ether);
    }

    function testOnlyAgentOwnerCanSetRevenueSharing() public {
        vm.prank(address(this)); // Call as owner to create token (simulating protocol contract)
        agentTokenModule.createAgentToken(
            agentId,
            "Test Agent Token",
            "TAT",
            1000 ether,
            agentOwner
        );

        // Set up the identity registry contract for proper agent ownership verification
        vm.prank(address(this));
        agentTokenModule.setIdentityRegistryContract(address(0x1234)); // Mock address

        // Should succeed when called by agent owner (this will be verified through the identity registry)
        vm.mockCall(
            address(0x1234), // Mock identity registry address
            abi.encodeWithSelector(IIdentityRegistry.ownerOf.selector, agentId),
            abi.encode(agentOwner)
        );

        vm.prank(agentOwner);
        agentTokenModule.setRevenueSharing(agentId, true);
        assertTrue(agentTokenModule.isRevenueSharingEnabled(agentId));

        // Should fail when called by someone else
        vm.prank(address(0x5678));
        vm.expectRevert("AgentTokenModule: caller is not the agent owner");
        agentTokenModule.setRevenueSharing(agentId, false);
    }

    function testCannotCreateDuplicateTokens() public {
        vm.prank(address(this)); // Call as owner (simulating protocol contract)
        agentTokenModule.createAgentToken(
            agentId,
            "Test Agent Token",
            "TAT",
            1000 ether,
            agentOwner
        );

        vm.prank(address(this)); // Call as owner (simulating protocol contract)
        vm.expectRevert("AgentTokenModule: agent token already exists");
        agentTokenModule.createAgentToken(
            agentId,
            "Test Agent Token 2",
            "TAT2",
            1000 ether,
            agentOwner
        );
    }

    function testGetAgentTokenOwner() public {
        vm.prank(address(this)); // Call as owner (simulating protocol contract)
        agentTokenModule.createAgentToken(
            agentId,
            "Test Agent Token",
            "TAT",
            1000 ether,
            agentOwner
        );

        address tokenAddress = agentTokenModule.getAgentToken(agentId);
        AgentToken tokenContract = AgentToken(tokenAddress);
        assertEq(tokenContract.agentOwner(), agentOwner);
    }

    function testGetAgentTokenBalance() public {
        vm.prank(address(this)); // Call as owner (simulating protocol contract)
        agentTokenModule.createAgentToken(
            agentId,
            "Test Agent Token",
            "TAT",
            1000 ether,
            agentOwner
        );

        assertEq(agentTokenModule.getAgentTokenBalance(agentId, agentOwner), 1000 ether);
    }
}