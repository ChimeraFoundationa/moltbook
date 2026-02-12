// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/utils/math/Math.sol";
import "../interfaces/IAccessControl.sol";
import "../interfaces/IAgentToken.sol";
import "../interfaces/IIdentityRegistry.sol";
import "../base/MoltbookBase.sol";

/**
 * @title AccessControlModule
 * @dev Module for enabling token-gated access to agent services
 * Verifies whether a wallet holds required Agent Tokens
 */
contract AccessControlModule is IAccessControl, MoltbookBase {
    struct AccessRequirement {
        address tokenAddress;      // Address of the required token contract
        uint256 minTokenBalance;  // Minimum token balance required for access
    }

    mapping(uint256 => AccessRequirement) private _accessRequirements;

    /**
     * @dev Modifier to ensure the caller is the agent owner
     */
    modifier onlyAgentOwner(uint256 agentId) {
        require(agentTokenModule != address(0), "AccessControlModule: agent token module not set");
        address tokenAddress = IAgentToken(agentTokenModule).getAgentToken(agentId);
        require(tokenAddress != address(0), "AccessControlModule: agent token does not exist");
        
        // Get the agent token module to access the Identity Registry contract
        AgentTokenModule agentTokenMod = AgentTokenModule(agentTokenModule);
        require(agentTokenMod.identityRegistryContract() != address(0), "AccessControlModule: Identity Registry contract not set");
        
        address agentOwner = IIdentityRegistry(agentTokenMod.identityRegistryContract()).ownerOf(agentId);
        require(
            msg.sender == agentOwner,
            "AccessControlModule: caller is not the agent owner"
        );
        _;
    }

    /**
     * @inheritdoc IAccessControl
     */
    function setAccessRequirements(
        bytes32 agentId,
        address tokenAddress,
        uint256 minTokenBalance
    ) external override onlyAgentOwner(agentId) {
        require(tokenAddress != address(0), "AccessControlModule: invalid token address");
        require(minTokenBalance > 0, "AccessControlModule: minimum balance must be greater than 0");

        _accessRequirements[agentId] = AccessRequirement({
            tokenAddress: tokenAddress,
            minTokenBalance: minTokenBalance
        });

        emit AccessRequirementsSet(agentId, tokenAddress, minTokenBalance);
    }

    /**
     * @inheritdoc IAccessControl
     */
    function hasAccess(bytes32 agentId, address account) external view override returns (bool) {
        AccessRequirement memory requirement = _accessRequirements[agentId];
        
        // If no access requirements are set, anyone has access
        if (requirement.tokenAddress == address(0)) {
            return true;
        }

        // Check if the account has sufficient token balance
        IERC20 token = IERC20(requirement.tokenAddress);
        uint256 balance = token.balanceOf(account);
        
        return balance >= requirement.minTokenBalance;
    }

    /**
     * @inheritdoc IAccessControl
     */
    function getAccessRequirements(bytes32 agentId) external view override returns (address tokenAddress, uint256 minTokenBalance) {
        AccessRequirement memory requirement = _accessRequirements[agentId];
        return (requirement.tokenAddress, requirement.minTokenBalance);
    }

    /**
     * @dev Function to check access and revert if not granted
     * Can be used internally by other modules or by external contracts
     */
    function requireAccess(bytes32 agentId, address account) external view {
        require(hasAccess(agentId, account), "AccessControlModule: insufficient access rights");
    }

    /**
     * @dev Function to get the current token balance of an account for an agent
     */
    function getTokenBalance(bytes32 agentId, address account) external view returns (uint256) {
        AccessRequirement memory requirement = _accessRequirements[agentId];
        if (requirement.tokenAddress == address(0)) {
            return 0;
        }
        
        IERC20 token = IERC20(requirement.tokenAddress);
        return token.balanceOf(account);
    }

    /**
     * @dev Function to check if access requirements are set for an agent
     */
    function isAccessControlled(bytes32 agentId) external view returns (bool) {
        return _accessRequirements[agentId].tokenAddress != address(0);
    }

    /**
     * @dev Function to remove access requirements (set to allow all)
     */
    function removeAccessRequirements(bytes32 agentId) external onlyAgentOwner(agentId) {
        delete _accessRequirements[agentId];
        emit AccessRequirementsSet(agentId, address(0), 0);
    }
}

/**
 * @title AgentToken (for interface purposes)
 * @dev Interface for the AgentToken contract to access agent owner
 */
interface AgentToken {
    function agentOwner() external view returns (address);
    function agentId() external view returns (bytes32);
}