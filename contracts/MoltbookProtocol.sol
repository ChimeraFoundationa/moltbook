// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";
import "./interfaces/IAgentToken.sol";
import "./interfaces/IAgentLaunchpad.sol";
import "./interfaces/IRevenueVault.sol";
import "./interfaces/IAccessControl.sol";
import "./modules/AgentTokenModule.sol";
import "./modules/AgentLaunchpadModule.sol";
import "./modules/RevenueVaultModule.sol";
import "./modules/AccessControlModule.sol";

/**
 * @title MoltbookProtocol
 * @dev Main protocol contract that coordinates all Moltbook modules
 * This is the main entry point for interacting with the Moltbook protocol
 */
contract MoltbookProtocol is Ownable {
    // Module addresses
    IAgentToken public agentTokenModule;
    IAgentLaunchpad public agentLaunchpadModule;
    IRevenueVault public revenueVaultModule;
    IAccessControl public accessControlModule;

    // Events
    event ModulesUpdated(
        address indexed agentTokenModule,
        address indexed agentLaunchpadModule,
        address indexed revenueVaultModule,
        address accessControlModule
    );

    constructor(
        address _agentTokenModule,
        address _agentLaunchpadModule,
        address _revenueVaultModule,
        address _accessControlModule
    ) {
        require(_agentTokenModule != address(0), "MoltbookProtocol: agent token module cannot be zero address");
        require(_agentLaunchpadModule != address(0), "MoltbookProtocol: agent launchpad module cannot be zero address");
        require(_revenueVaultModule != address(0), "MoltbookProtocol: revenue vault module cannot be zero address");
        require(_accessControlModule != address(0), "MoltbookProtocol: access control module cannot be zero address");

        agentTokenModule = IAgentToken(_agentTokenModule);
        agentLaunchpadModule = IAgentLaunchpad(_agentLaunchpadModule);
        revenueVaultModule = IRevenueVault(_revenueVaultModule);
        accessControlModule = IAccessControl(_accessControlModule);

        emit ModulesUpdated(
            _agentTokenModule,
            _agentLaunchpadModule,
            _revenueVaultModule,
            _accessControlModule
        );
    }

    /**
     * @notice Updates the module addresses
     * @param _agentTokenModule New address for the agent token module
     * @param _agentLaunchpadModule New address for the agent launchpad module
     * @param _revenueVaultModule New address for the revenue vault module
     * @param _accessControlModule New address for the access control module
     */
    function updateModules(
        address _agentTokenModule,
        address _agentLaunchpadModule,
        address _revenueVaultModule,
        address _accessControlModule
    ) external onlyOwner {
        require(_agentTokenModule != address(0), "MoltbookProtocol: agent token module cannot be zero address");
        require(_agentLaunchpadModule != address(0), "MoltbookProtocol: agent launchpad module cannot be zero address");
        require(_revenueVaultModule != address(0), "MoltbookProtocol: revenue vault module cannot be zero address");
        require(_accessControlModule != address(0), "MoltbookProtocol: access control module cannot be zero address");

        agentTokenModule = IAgentToken(_agentTokenModule);
        agentLaunchpadModule = IAgentLaunchpad(_agentLaunchpadModule);
        revenueVaultModule = IRevenueVault(_revenueVaultModule);
        accessControlModule = IAccessControl(_accessControlModule);

        emit ModulesUpdated(
            _agentTokenModule,
            _agentLaunchpadModule,
            _revenueVaultModule,
            _accessControlModule
        );
    }

    /**
     * @notice Creates a new agent token
     * @param agentId The unique identifier for the AI agent
     * @param name Name of the token
     * @param symbol Symbol of the token
     * @param initialSupply Initial supply of tokens
     * @param owner Address that will own the token contract
     * @return tokenAddress Address of the newly created token contract
     */
    function createAgentToken(
        bytes32 agentId,
        string calldata name,
        string calldata symbol,
        uint256 initialSupply,
        address owner
    ) external returns (address tokenAddress) {
        return agentTokenModule.createAgentToken(agentId, name, symbol, initialSupply, owner);
    }

    /**
     * @notice Gets the token address associated with an agent ID
     * @param agentId The unique identifier for the AI agent
     * @return tokenAddress Address of the agent's token contract
     */
    function getAgentToken(bytes32 agentId) external view returns (address tokenAddress) {
        return agentTokenModule.getAgentToken(agentId);
    }

    /**
     * @notice Checks if revenue sharing is enabled for an agent
     * @param agentId The unique identifier for the AI agent
     * @return True if revenue sharing is enabled, false otherwise
     */
    function isRevenueSharingEnabled(bytes32 agentId) external view returns (bool) {
        return agentTokenModule.isRevenueSharingEnabled(agentId);
    }

    /**
     * @notice Enables or disables revenue sharing for an agent
     * @param agentId The unique identifier for the AI agent
     * @param enabled Whether to enable or disable revenue sharing
     */
    function setRevenueSharing(bytes32 agentId, bool enabled) external {
        agentTokenModule.setRevenueSharing(agentId, enabled);
    }

    /**
     * @notice Sets the address of the deployed Identity Registry contract (ERC-8004) in the agent token module
     * @param _identityRegistryContract Address of the already deployed Identity Registry contract
     */
    function setIdentityRegistryContract(address _identityRegistryContract) external onlyOwner {
        IAgentToken(agentTokenModule).setIdentityRegistryContract(_identityRegistryContract);
    }

    /**
     * @notice Initializes a new token sale for an agent
     * @param agentId The unique identifier for the AI agent
     * @param tokenAddress Address of the agent's token contract
     * @param config Sale configuration parameters
     */
    function initializeSale(
        bytes32 agentId,
        address tokenAddress,
        IAgentLaunchpad.SaleConfig calldata config
    ) external {
        agentLaunchpadModule.initializeSale(agentId, tokenAddress, config);
    }

    /**
     * @notice Purchases tokens in an active sale
     * @param agentId The unique identifier for the AI agent
     * @param amount Number of tokens to purchase
     */
    function purchaseTokens(
        bytes32 agentId,
        uint256 amount
    ) external payable {
        agentLaunchpadModule.purchaseTokens{value: msg.value}(agentId, amount);
    }

    /**
     * @notice Distributes sale proceeds after sale completion
     * @param agentId The unique identifier for the AI agent
     */
    function distributeProceeds(bytes32 agentId) external {
        agentLaunchpadModule.distributeProceeds(agentId);
    }

    /**
     * @notice Gets the sale configuration for an agent
     * @param agentId The unique identifier for the AI agent
     * @return Sale configuration struct
     */
    function getSaleConfig(bytes32 agentId) external view returns (IAgentLaunchpad.SaleConfig memory) {
        return agentLaunchpadModule.getSaleConfig(agentId);
    }

    /**
     * @notice Deposits revenue for an agent
     * @param agentId The unique identifier for the AI agent
     * @param amount Amount of revenue to deposit
     */
    function depositRevenue(bytes32 agentId, uint256 amount) external payable {
        revenueVaultModule.depositRevenue{value: msg.value}(agentId, amount);
    }

    /**
     * @notice Distributes accumulated revenue to stakeholders
     * @param agentId The unique identifier for the AI agent
     */
    function distributeRevenue(bytes32 agentId) external {
        revenueVaultModule.distributeRevenue(agentId);
    }

    /**
     * @notice Updates the revenue distribution shares for an agent
     * @param agentId The unique identifier for the AI agent
     * @param agentShare Percentage of revenue for agent operator (in basis points)
     * @param treasuryShare Percentage of revenue for agent treasury (in basis points)
     * @param tokenHolderShare Percentage of revenue for token holders (in basis points)
     */
    function updateDistributionShares(
        bytes32 agentId,
        uint256 agentShare,
        uint256 treasuryShare,
        uint256 tokenHolderShare
    ) external {
        revenueVaultModule.updateDistributionShares(agentId, agentShare, treasuryShare, tokenHolderShare);
    }

    /**
     * @notice Gets the revenue distribution information for an agent
     * @param agentId The unique identifier for the AI agent
     * @return RevenueDistribution struct with distribution details
     */
    function getRevenueDistribution(bytes32 agentId) external view returns (IRevenueVault.RevenueDistribution memory) {
        return revenueVaultModule.getRevenueDistribution(agentId);
    }

    /**
     * @notice Gets the claimable amount for an address holding agent tokens
     * @param agentId The unique identifier for the AI agent
     * @param account Address to check claimable amount for
     * @return Amount of revenue claimable by the account
     */
    function getClaimableRevenue(bytes32 agentId, address account) external view returns (uint256) {
        return revenueVaultModule.getClaimableRevenue(agentId, account);
    }

    /**
     * @notice Sets the token requirements for accessing an agent's services
     * @param agentId The unique identifier for the AI agent
     * @param tokenAddress Address of the required token contract
     * @param minTokenBalance Minimum token balance required for access
     */
    function setAccessRequirements(
        bytes32 agentId,
        address tokenAddress,
        uint256 minTokenBalance
    ) external {
        accessControlModule.setAccessRequirements(agentId, tokenAddress, minTokenBalance);
    }

    /**
     * @notice Checks if an account has access to an agent's services
     * @param agentId The unique identifier for the AI agent
     * @param account Address to check access for
     * @return True if the account has access, false otherwise
     */
    function hasAccess(bytes32 agentId, address account) external view returns (bool) {
        return accessControlModule.hasAccess(agentId, account);
    }

    /**
     * @notice Gets the access requirements for an agent
     * @param agentId The unique identifier for the AI agent
     * @return tokenAddress Address of required token contract, minTokenBalance minimum balance required
     */
    function getAccessRequirements(bytes32 agentId) external view returns (address tokenAddress, uint256 minTokenBalance) {
        return accessControlModule.getAccessRequirements(agentId);
    }
}