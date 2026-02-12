// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/utils/math/Math.sol";
import "../interfaces/IAccessControl.sol";
import "../interfaces/IAgentToken.sol";
import "../interfaces/IIdentityRegistry.sol";
import "../interfaces/IRLMIntegration.sol";
import "../interfaces/ILivingAgentExtension.sol";
import "../interfaces/IAgentTokenInternal.sol";
import "../base/MoltbookBase.sol";

/**
 * @title AccessControlModule
 * @dev Module for enabling token-gated access to agent services
 * Verifies whether a wallet holds required Agent Tokens
 * Enhanced with RLM integration for dynamic access control
 * Enhanced with LAE integration for living agent capabilities
 */
contract AccessControlModule is IAccessControl, MoltbookBase {
    constructor(address initialOwner) MoltbookBase(initialOwner) {
    }
    IRLMIntegration public rlmIntegrationContract;
    IERC8004LivingAgent public laeContract;
    
    struct AccessRequirement {
        address tokenAddress;      // Address of the required token contract
        uint256 minTokenBalance;  // Minimum token balance required for access
    }

    mapping(uint256 => AccessRequirement) private _accessRequirements;

    /**
     * @dev Sets the RLM Integration contract address
     * @param _rlmIntegrationContract Address of the RLM Integration contract
     */
    function setRLMIntegrationContract(address _rlmIntegrationContract) external onlyOwner {
        require(_rlmIntegrationContract != address(0), "AccessControlModule: RLM Integration contract cannot be zero address");
        rlmIntegrationContract = IRLMIntegration(_rlmIntegrationContract);
    }

    /**
     * @dev Sets the LAE contract address
     * @param _laeContract Address of the LAE contract
     */
    function setLAEContract(address _laeContract) external onlyOwner {
        require(_laeContract != address(0), "AccessControlModule: LAE contract cannot be zero address");
        laeContract = IERC8004LivingAgent(_laeContract);
    }

    /**
     * @dev Modifier to ensure the caller is the agent owner
     */
    modifier onlyAgentOwner(uint256 agentId) {
        require(agentTokenModule != address(0), "AccessControlModule: agent token module not set");
        address tokenAddress = IAgentToken(agentTokenModule).getAgentToken(agentId);
        require(tokenAddress != address(0), "AccessControlModule: agent token does not exist");
        
        // Get the agent token module to access the Identity Registry contract
        require(IAgentToken(agentTokenModule).getAgentTokenModule() != address(0), "AccessControlModule: Agent Token Module not set");
        address agentTokenModuleAddr = IAgentToken(agentTokenModule).getAgentTokenModule();
        address identityRegistryContract = IAgentToken(agentTokenModuleAddr).getIdentityRegistryContract();
        require(identityRegistryContract != address(0), "AccessControlModule: Identity Registry contract not set");
        
        address agentOwner = IIdentityRegistry(identityRegistryContract).ownerOf(agentId);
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
        uint256 agentId,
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
    function hasAccess(uint256 agentId, address account) external view override returns (bool) {
        AccessRequirement memory requirement = _accessRequirements[agentId];

        // If no access requirements are set, anyone has access
        if (requirement.tokenAddress == address(0)) {
            return true;
        }

        // Check if the account has sufficient token balance
        IERC20 token = IERC20(requirement.tokenAddress);
        uint256 balance = token.balanceOf(account);

        bool hasBasicAccess = balance >= requirement.minTokenBalance;
        
        // If the agent is a living agent, we might want to check additional conditions
        if (address(laeContract) != address(0)) {
            // Check if the agent is a living agent
            try laeContract.getState(agentId) returns (bytes memory) {
                // For living agents, we could implement additional access logic here
                // For now, we'll just return the basic access check
                return hasBasicAccess;
            } catch {
                // If the call fails, the agent is not a living agent, so return basic access
                return hasBasicAccess;
            }
        }
        
        return hasBasicAccess;
    }

    /**
     * @inheritdoc IAccessControl
     */
    function getAccessRequirements(uint256 agentId) external view override returns (address tokenAddress, uint256 minTokenBalance) {
        AccessRequirement memory requirement = _accessRequirements[agentId];
        return (requirement.tokenAddress, requirement.minTokenBalance);
    }

    /**
     * @dev Function to check access and revert if not granted
     * Can be used internally by other modules or by external contracts
     */
    function requireAccess(uint256 agentId, address account) external view {
        require(_hasAccess(agentId, account), "AccessControlModule: insufficient access rights");
    }
    
    /**
     * @dev Internal function to check access
     */
    function _hasAccess(uint256 agentId, address account) internal view returns (bool) {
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
     * @dev Function to get the current token balance of an account for an agent
     */
    function getTokenBalance(uint256 agentId, address account) external view returns (uint256) {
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
    function isAccessControlled(uint256 agentId) external view returns (bool) {
        return _accessRequirements[agentId].tokenAddress != address(0);
    }

    /**
     * @dev Function to remove access requirements (set to allow all)
     */
    function removeAccessRequirements(uint256 agentId) external onlyAgentOwner(agentId) {
        delete _accessRequirements[agentId];
        emit AccessRequirementsSet(agentId, address(0), 0);
    }
}

