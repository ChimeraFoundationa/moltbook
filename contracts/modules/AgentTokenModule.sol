// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "../interfaces/IAgentToken.sol";
import "../interfaces/IIdentityRegistry.sol";
import "../interfaces/IRLMIntegration.sol";
import "../interfaces/ILivingAgentExtension.sol";
import "../base/MoltbookBase.sol";
import "../tokens/AgentToken.sol";

/**
 * @title AgentTokenModule
 * @dev Main module for managing agent tokens
 * Creates and manages tokens representing participation in an AI agent's economy
 * Integrates with existing ERC-8004 agent identity contracts
 * Enhanced with RLM integration for intelligent tokenomics
 * Enhanced with LAE integration for living agent capabilities
 */
contract AgentTokenModule is IAgentToken, MoltbookBase {
    constructor(address initialOwner) MoltbookBase(initialOwner) {
    }
    // Address of the deployed Identity Registry contract (ERC-8004)
    address public identityRegistryContract;
    
    // Address of the RLM Integration contract
    IRLMIntegration public rlmIntegrationContract;
    
    // Address of the LAE contract
    IERC8004LivingAgent public laeContract;


    mapping(uint256 => address) private _agentTokens;
    mapping(uint256 => bool) private _revenueSharingEnabled;

    // Events
    event OptimalTokenAllocationApplied(
        uint256 indexed agentId,
        uint256 operatorAllocation,
        uint256 communityAllocation,
        uint256 treasuryAllocation
    );
    
    event LivingAgentTokenCreated(
        uint256 indexed agentId,
        address tokenAddress
    );

    /**
     * @inheritdoc IAgentToken
     */
    function setIdentityRegistryContract(address _identityRegistryContract) external override {
        require(_identityRegistryContract != address(0), "AgentTokenModule: Identity Registry contract cannot be zero address");
        identityRegistryContract = _identityRegistryContract;
    }

    /**
     * @dev Sets the RLM Integration contract address
     * @param _rlmIntegrationContract Address of the RLM Integration contract
     */
    function setRLMIntegrationContract(address _rlmIntegrationContract) external onlyOwner {
        require(_rlmIntegrationContract != address(0), "AgentTokenModule: RLM Integration contract cannot be zero address");
        rlmIntegrationContract = IRLMIntegration(_rlmIntegrationContract);
    }

    /**
     * @dev Sets the LAE contract address
     * @param _laeContract Address of the LAE contract
     */
    function setLAEContract(address _laeContract) external onlyOwner {
        require(_laeContract != address(0), "AgentTokenModule: LAE contract cannot be zero address");
        laeContract = IERC8004LivingAgent(_laeContract);
    }

    /**
     * @dev Ensures that only the agent owner can call certain functions
     * Uses ERC-8004 standard to verify agent ownership
     */
    modifier onlyAgentOwner(uint256 agentId) {
        require(identityRegistryContract != address(0), "AgentTokenModule: Identity Registry contract not set");
        address agentOwner = IIdentityRegistry(identityRegistryContract).ownerOf(agentId);
        require(
            msg.sender == agentOwner,
            "AgentTokenModule: caller is not the agent owner"
        );
        _;
    }

    /**
     * @inheritdoc IAgentToken
     */
    function createAgentToken(
        uint256 agentId,
        string calldata name,
        string calldata symbol,
        uint256 initialSupply,
        address owner
    ) external onlyOwner returns (address tokenAddress) {
        require(_agentTokens[agentId] == address(0), "AgentTokenModule: agent token already exists");
        require(initialSupply > 0, "AgentTokenModule: initial supply must be greater than 0");
        require(bytes(name).length > 0, "AgentTokenModule: name cannot be empty");
        require(bytes(symbol).length > 0, "AgentTokenModule: symbol cannot be empty");

        // Check if RLM has provided optimal token allocation
        IRLMIntegration.TokenAllocation memory optimalAllocation;
        bool hasOptimalAllocation = false;
        
        if (address(rlmIntegrationContract) != address(0)) {
            optimalAllocation = rlmIntegrationContract.getOptimalTokenAllocation(agentId);
            // Check if allocation has been set by checking if timestamp is non-zero
            if (optimalAllocation.timestamp > 0) {
                hasOptimalAllocation = true;
            }
        }

        // Check if the agent is a living agent and get its state
        bytes memory agentState;
        bool isLivingAgent = false;
        
        if (address(laeContract) != address(0)) {
            try laeContract.getState(agentId) returns (bytes memory state) {
                agentState = state;
                isLivingAgent = true;
            } catch {
                // If the call fails, the agent is not a living agent
                isLivingAgent = false;
            }
        }

        // Deploy a new AgentToken contract
        AgentToken newToken = new AgentToken(
            agentId,
            name,
            symbol,
            initialSupply,
            owner
        );

        tokenAddress = address(newToken);
        _agentTokens[agentId] = tokenAddress;

        emit AgentTokenCreated(agentId, tokenAddress, initialSupply, name, symbol);
        
        // Emit event if RLM provided optimal allocation
        if (hasOptimalAllocation) {
            emit OptimalTokenAllocationApplied(
                agentId,
                optimalAllocation.operatorAllocation,
                optimalAllocation.communityAllocation,
                optimalAllocation.treasuryAllocation
            );
        }
        
        // Emit event if the agent is a living agent
        if (_isLivingAgent(agentId)) {
            emit LivingAgentTokenCreated(agentId, tokenAddress);
        }
        
        return tokenAddress;
    }
    
    /**
     * @dev Internal function to check if an agent is a living agent
     */
    function _isLivingAgent(uint256 agentId) internal view returns (bool) {
        if (address(laeContract) != address(0)) {
            try laeContract.getState(agentId) returns (bytes memory) {
                return true;
            } catch {
                // If the call fails, the agent is not a living agent
                return false;
            }
        }
        return false;
    }

    /**
     * @inheritdoc IAgentToken
     */
    function getAgentToken(uint256 agentId) external view override returns (address tokenAddress) {
        return _getAgentToken(agentId);
    }

    /**
     * @inheritdoc IAgentToken
     */
    function isRevenueSharingEnabled(uint256 agentId) external view override returns (bool) {
        return _revenueSharingEnabled[agentId];
    }

    /**
     * @inheritdoc IAgentToken
     */
    function setRevenueSharing(uint256 agentId, bool enabled) external override onlyAgentOwner(agentId) {
        _revenueSharingEnabled[agentId] = enabled;
        emit RevenueSharingToggled(agentId, enabled);
    }

    /**
     * @dev Internal function to get agent token address with validation
     */
    function _getAgentToken(uint256 agentId) internal view returns (address) {
        address tokenAddress = _agentTokens[agentId];
        require(tokenAddress != address(0), "AgentTokenModule: agent token does not exist");
        return tokenAddress;
    }

    /**
     * @inheritdoc IAgentToken
     */
    function getAgentTokenModule() external view override(IAgentToken, MoltbookBase) returns (address) {
        return address(this);
    }
    
    /**
     * @inheritdoc IAgentToken
     */
    function getIdentityRegistryContract() external view override returns (address) {
        return identityRegistryContract;
    }

    /**
     * @dev Function to get the owner of an agent token
     */
    function getAgentTokenOwner(uint256 agentId) external view returns (address) {
        address tokenAddress = _getAgentToken(agentId);
        return AgentToken(tokenAddress).agentOwner();
    }

    /**
     * @dev Function to get the total supply of an agent token
     */
    function getAgentTokenSupply(uint256 agentId) external view returns (uint256) {
        address tokenAddress = _getAgentToken(agentId);
        return AgentToken(tokenAddress).totalSupply();
    }

    /**
     * @dev Function to get the balance of an account for an agent token
     */
    function getAgentTokenBalance(uint256 agentId, address account) external view returns (uint256) {
        address tokenAddress = _getAgentToken(agentId);
        return AgentToken(tokenAddress).balanceOf(account);
    }
}