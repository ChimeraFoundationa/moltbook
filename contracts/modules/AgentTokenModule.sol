// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "../interfaces/IAgentToken.sol";
import "../interfaces/IIdentityRegistry.sol";
import "../base/MoltbookBase.sol";

/**
 * @title AgentToken
 * @dev Implementation of an individual agent token
 * This is the actual ERC-20 token contract for each agent
 */
contract AgentToken is ERC20, ReentrancyGuard {
    uint256 public immutable agentId;
    address public immutable agentOwner;
    bool public transferable; // Flag to control if transfers are enabled

    constructor(
        uint256 _agentId,
        string memory _name,
        string memory _symbol,
        uint256 _initialSupply,
        address _owner
    ) ERC20(_name, _symbol) {
        require(_initialSupply > 0, "AgentToken: initial supply must be greater than 0");
        require(_owner != address(0), "AgentToken: owner cannot be zero address");
        require(bytes(_name).length > 0, "AgentToken: name cannot be empty");
        require(bytes(_symbol).length > 0, "AgentToken: symbol cannot be empty");

        agentId = _agentId;
        agentOwner = _owner;
        transferable = false; // Initially non-transferable

        // Mint initial supply to the agent owner
        _mint(_owner, _initialSupply);
    }

    /**
     * @dev Allows the agent owner to enable/disable transfers
     * @param _transferable Whether transfers should be enabled
     */
    function setTransferable(bool _transferable) external {
        require(msg.sender == agentOwner, "AgentToken: only agent owner can set transferability");
        transferable = _transferable;
    }

    /**
     * @dev Prevents token transfers - initially tokens are non-transferable
     * This can be overridden if transferability is desired in future versions
     */
    function _beforeTokenTransfer(
        address from,
        address to,
        uint256 amount
    ) internal virtual override {
        super._beforeTokenTransfer(from, to, amount);
        
        // Allow minting (from address(0)) and burning (to address(0))
        if (from == address(0) || to == address(0)) {
            return;
        }
        
        // If transfers are enabled, allow all transfers
        if (transferable) {
            return;
        }
        
        // Otherwise, prevent transfers
        revert("AgentToken: transfers disabled");
    }
}

/**
 * @title AgentTokenModule
 * @dev Main module for managing agent tokens
 * Creates and manages tokens representing participation in an AI agent's economy
 * Integrates with existing ERC-8004 agent identity contracts
 */
contract AgentTokenModule is IAgentToken, MoltbookBase {
    // Address of the deployed Identity Registry contract (ERC-8004)
    address public identityRegistryContract;
    
    // Getter function for other modules to access this contract's address
    function getAgentTokenModule() external view returns (address) {
        return address(this);
    }
    
    mapping(uint256 => address) private _agentTokens;
    mapping(uint256 => bool) private _revenueSharingEnabled;

    /**
     * @inheritdoc IAgentToken
     */
    function setIdentityRegistryContract(address _identityRegistryContract) external override {
        require(_identityRegistryContract != address(0), "AgentTokenModule: Identity Registry contract cannot be zero address");
        identityRegistryContract = _identityRegistryContract;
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
        bytes32 agentId,
        string calldata name,
        string calldata symbol,
        uint256 initialSupply,
        address owner
    ) external onlyOwner returns (address tokenAddress) {
        require(_agentTokens[agentId] == address(0), "AgentTokenModule: agent token already exists");
        require(initialSupply > 0, "AgentTokenModule: initial supply must be greater than 0");
        require(bytes(name).length > 0, "AgentTokenModule: name cannot be empty");
        require(bytes(symbol).length > 0, "AgentTokenModule: symbol cannot be empty");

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
        return tokenAddress;
    }

    /**
     * @inheritdoc IAgentToken
     */
    function getAgentToken(bytes32 agentId) external view override returns (address tokenAddress) {
        return _getAgentToken(agentId);
    }

    /**
     * @inheritdoc IAgentToken
     */
    function isRevenueSharingEnabled(bytes32 agentId) external view override returns (bool) {
        return _revenueSharingEnabled[agentId];
    }

    /**
     * @inheritdoc IAgentToken
     */
    function setRevenueSharing(bytes32 agentId, bool enabled) external override onlyAgentOwner(agentId) {
        _revenueSharingEnabled[agentId] = enabled;
        emit RevenueSharingToggled(agentId, enabled);
    }

    /**
     * @dev Internal function to get agent token address with validation
     */
    function _getAgentToken(bytes32 agentId) internal view returns (address) {
        address tokenAddress = _agentTokens[agentId];
        require(tokenAddress != address(0), "AgentTokenModule: agent token does not exist");
        return tokenAddress;
    }

    /**
     * @inheritdoc IAgentToken
     */
    function getAgentTokenModule() external view override returns (address) {
        return address(this);
    }

    /**
     * @dev Function to get the owner of an agent token
     */
    function getAgentTokenOwner(bytes32 agentId) external view returns (address) {
        address tokenAddress = _getAgentToken(agentId);
        return AgentToken(tokenAddress).agentOwner();
    }

    /**
     * @dev Function to get the total supply of an agent token
     */
    function getAgentTokenSupply(bytes32 agentId) external view returns (uint256) {
        address tokenAddress = _getAgentToken(agentId);
        return AgentToken(tokenAddress).totalSupply();
    }

    /**
     * @dev Function to get the balance of an account for an agent token
     */
    function getAgentTokenBalance(bytes32 agentId, address account) external view returns (uint256) {
        address tokenAddress = _getAgentToken(agentId);
        return AgentToken(tokenAddress).balanceOf(account);
    }
}