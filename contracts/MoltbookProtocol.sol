// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";
import "./interfaces/IAgentToken.sol";
import "./interfaces/IAgentLaunchpad.sol";
import "./interfaces/IRevenueVault.sol";
import "./interfaces/IAccessControl.sol";
import "./interfaces/IRLMIntegration.sol";
import "./interfaces/ILivingAgentExtension.sol";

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
    IRLMIntegration public rlmIntegrationModule;
    IERC8004LivingAgent public laeModule;

    // Events
    event ModulesUpdated(
        address indexed agentTokenModule,
        address indexed agentLaunchpadModule,
        address indexed revenueVaultModule,
        address accessControlModule,
        address rlmIntegrationModule,
        address laeModule
    );

    constructor(
        address _agentTokenModule,
        address _agentLaunchpadModule,
        address _revenueVaultModule,
        address _accessControlModule,
        address _rlmIntegrationModule,
        address _laeModule
    ) Ownable(msg.sender) {
        require(_agentTokenModule != address(0), "MoltbookProtocol: agent token module cannot be zero address");
        require(_agentLaunchpadModule != address(0), "MoltbookProtocol: agent launchpad module cannot be zero address");
        require(_revenueVaultModule != address(0), "MoltbookProtocol: revenue vault module cannot be zero address");
        require(_accessControlModule != address(0), "MoltbookProtocol: access control module cannot be zero address");
        require(_rlmIntegrationModule != address(0), "MoltbookProtocol: RLM integration module cannot be zero address");
        require(_laeModule != address(0), "MoltbookProtocol: LAE module cannot be zero address");

        agentTokenModule = IAgentToken(_agentTokenModule);
        agentLaunchpadModule = IAgentLaunchpad(_agentLaunchpadModule);
        revenueVaultModule = IRevenueVault(_revenueVaultModule);
        accessControlModule = IAccessControl(_accessControlModule);
        rlmIntegrationModule = IRLMIntegration(_rlmIntegrationModule);
        laeModule = IERC8004LivingAgent(_laeModule);

        emit ModulesUpdated(
            _agentTokenModule,
            _agentLaunchpadModule,
            _revenueVaultModule,
            _accessControlModule,
            _rlmIntegrationModule,
            _laeModule
        );
    }

    /**
     * @notice Updates the module addresses
     * @param _agentTokenModule New address for the agent token module
     * @param _agentLaunchpadModule New address for the agent launchpad module
     * @param _revenueVaultModule New address for the revenue vault module
     * @param _accessControlModule New address for the access control module
     * @param _rlmIntegrationModule New address for the RLM integration module
     * @param _laeModule New address for the LAE module
     */
    function updateModules(
        address _agentTokenModule,
        address _agentLaunchpadModule,
        address _revenueVaultModule,
        address _accessControlModule,
        address _rlmIntegrationModule,
        address _laeModule
    ) external onlyOwner {
        require(_agentTokenModule != address(0), "MoltbookProtocol: agent token module cannot be zero address");
        require(_agentLaunchpadModule != address(0), "MoltbookProtocol: agent launchpad module cannot be zero address");
        require(_revenueVaultModule != address(0), "MoltbookProtocol: revenue vault module cannot be zero address");
        require(_accessControlModule != address(0), "MoltbookProtocol: access control module cannot be zero address");
        require(_rlmIntegrationModule != address(0), "MoltbookProtocol: RLM integration module cannot be zero address");
        require(_laeModule != address(0), "MoltbookProtocol: LAE module cannot be zero address");

        agentTokenModule = IAgentToken(_agentTokenModule);
        agentLaunchpadModule = IAgentLaunchpad(_agentLaunchpadModule);
        revenueVaultModule = IRevenueVault(_revenueVaultModule);
        accessControlModule = IAccessControl(_accessControlModule);
        rlmIntegrationModule = IRLMIntegration(_rlmIntegrationModule);
        laeModule = IERC8004LivingAgent(_laeModule);

        emit ModulesUpdated(
            _agentTokenModule,
            _agentLaunchpadModule,
            _revenueVaultModule,
            _accessControlModule,
            _rlmIntegrationModule,
            _laeModule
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
        uint256 agentId,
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
    function getAgentToken(uint256 agentId) external view returns (address tokenAddress) {
        return agentTokenModule.getAgentToken(agentId);
    }

    /**
     * @notice Checks if revenue sharing is enabled for an agent
     * @param agentId The unique identifier for the AI agent
     * @return True if revenue sharing is enabled, false otherwise
     */
    function isRevenueSharingEnabled(uint256 agentId) external view returns (bool) {
        return agentTokenModule.isRevenueSharingEnabled(agentId);
    }

    /**
     * @notice Enables or disables revenue sharing for an agent
     * @param agentId The unique identifier for the AI agent
     * @param enabled Whether to enable or disable revenue sharing
     */
    function setRevenueSharing(uint256 agentId, bool enabled) external {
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
        uint256 agentId,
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
        uint256 agentId,
        uint256 amount
    ) external payable {
        agentLaunchpadModule.purchaseTokens{value: msg.value}(agentId, amount);
    }

    /**
     * @notice Distributes sale proceeds after sale completion
     * @param agentId The unique identifier for the AI agent
     */
    function distributeProceeds(uint256 agentId) external {
        agentLaunchpadModule.distributeProceeds(agentId);
    }

    /**
     * @notice Gets the sale configuration for an agent
     * @param agentId The unique identifier for the AI agent
     * @return Sale configuration struct
     */
    function getSaleConfig(uint256 agentId) external view returns (IAgentLaunchpad.SaleConfig memory) {
        return agentLaunchpadModule.getSaleConfig(agentId);
    }

    /**
     * @notice Deposits revenue for an agent
     * @param agentId The unique identifier for the AI agent
     * @param amount Amount of revenue to deposit
     */
    function depositRevenue(uint256 agentId, uint256 amount) external payable {
        revenueVaultModule.depositRevenue{value: msg.value}(agentId, amount);
    }

    /**
     * @notice Distributes accumulated revenue to stakeholders
     * @param agentId The unique identifier for the AI agent
     */
    function distributeRevenue(uint256 agentId) external {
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
        uint256 agentId,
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
    function getRevenueDistribution(uint256 agentId) external view returns (IRevenueVault.RevenueDistribution memory) {
        return revenueVaultModule.getRevenueDistribution(agentId);
    }

    /**
     * @notice Gets the claimable amount for an address holding agent tokens
     * @param agentId The unique identifier for the AI agent
     * @param account Address to check claimable amount for
     * @return Amount of revenue claimable by the account
     */
    function getClaimableRevenue(uint256 agentId, address account) external view returns (uint256) {
        return revenueVaultModule.getClaimableRevenue(agentId, account);
    }

    /**
     * @notice Sets the token requirements for accessing an agent's services
     * @param agentId The unique identifier for the AI agent
     * @param tokenAddress Address of the required token contract
     * @param minTokenBalance Minimum token balance required for access
     */
    function setAccessRequirements(
        uint256 agentId,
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
    function hasAccess(uint256 agentId, address account) external view returns (bool) {
        return accessControlModule.hasAccess(agentId, account);
    }

    /**
     * @notice Gets the access requirements for an agent
     * @param agentId The unique identifier for the AI agent
     * @return tokenAddress Address of required token contract, minTokenBalance minimum balance required
     */
    function getAccessRequirements(uint256 agentId) external view returns (address tokenAddress, uint256 minTokenBalance) {
        return accessControlModule.getAccessRequirements(agentId);
    }

    /**
     * @notice Sets the RLM service address that can make updates
     * @param _rlmService Address of the RLM service
     */
    function setRLMService(address _rlmService) external {
        rlmIntegrationModule.setRLMService(_rlmService);
    }

    /**
     * @notice Gets the RLM service address
     * @return Address of the RLM service
     */
    function getRLMService() external view returns (address) {
        return rlmIntegrationModule.getRLMService();
    }

    /**
     * @notice Updates optimal token allocation based on RLM analysis
     * @param agentId The unique identifier for the AI agent
     * @param operatorAllocation Allocation for the agent operator
     * @param communityAllocation Allocation for the community/public sale
     * @param treasuryAllocation Allocation for the treasury
     */
    function updateOptimalTokenAllocation(
        uint256 agentId,
        uint256 operatorAllocation,
        uint256 communityAllocation,
        uint256 treasuryAllocation
    ) external {
        rlmIntegrationModule.updateOptimalTokenAllocation(
            agentId,
            operatorAllocation,
            communityAllocation,
            treasuryAllocation
        );
    }

    /**
     * @notice Updates optimal price for token launch based on RLM analysis
     * @param agentId The unique identifier for the AI agent
     * @param optimalPrice Optimal price for the token
     */
    function updateOptimalPrice(
        uint256 agentId,
        uint256 optimalPrice
    ) external {
        rlmIntegrationModule.updateOptimalPrice(agentId, optimalPrice);
    }

    /**
     * @notice Updates risk assessment for an agent launch based on RLM analysis
     * @param agentId The unique identifier for the AI agent
     * @param riskScore Risk score calculated by RLM
     * @param recommendation Recommendation from RLM
     */
    function updateRiskAssessment(
        uint256 agentId,
        uint256 riskScore,
        string calldata recommendation
    ) external {
        rlmIntegrationModule.updateRiskAssessment(agentId, riskScore, recommendation);
    }

    /**
     * @notice Updates revenue distribution ratio based on RLM analysis
     * @param agentId The unique identifier for the AI agent
     * @param operatorShare Share for the operator (in basis points)
     * @param treasuryShare Share for the treasury (in basis points)
     * @param tokenHolderShare Share for token holders (in basis points)
     */
    function updateRevenueDistributionRatio(
        uint256 agentId,
        uint256 operatorShare,
        uint256 treasuryShare,
        uint256 tokenHolderShare
    ) external {
        rlmIntegrationModule.updateRevenueDistributionRatio(
            agentId,
            operatorShare,
            treasuryShare,
            tokenHolderShare
        );
    }

    /**
     * @notice Gets optimal token allocation for an agent
     * @param agentId The unique identifier for the AI agent
     * @return TokenAllocation struct with allocation details
     */
    function getOptimalTokenAllocation(uint256 agentId) 
        external 
        view 
        returns (IRLMIntegration.TokenAllocation memory) 
    {
        return rlmIntegrationModule.getOptimalTokenAllocation(agentId);
    }

    /**
     * @notice Gets optimal price for an agent
     * @param agentId The unique identifier for the AI agent
     * @return PriceInfo struct with price details
     */
    function getOptimalPrice(uint256 agentId) 
        external 
        view 
        returns (IRLMIntegration.PriceInfo memory) 
    {
        return rlmIntegrationModule.getOptimalPrice(agentId);
    }

    /**
     * @notice Gets risk assessment for an agent
     * @param agentId The unique identifier for the AI agent
     * @return RiskAssessment struct with risk details
     */
    function getRiskAssessment(uint256 agentId) 
        external 
        view 
        returns (IRLMIntegration.RiskAssessment memory) 
    {
        return rlmIntegrationModule.getRiskAssessment(agentId);
    }

    /**
     * @notice Gets revenue distribution ratio for an agent
     * @param agentId The unique identifier for the AI agent
     * @return RevenueDistribution struct with distribution details
     */
    function getRevenueDistributionRatio(uint256 agentId) 
        external 
        view 
        returns (IRLMIntegration.RevenueDistribution memory) 
    {
        return rlmIntegrationModule.getRevenueDistributionRatio(agentId);
    }

    /**
     * @notice Initializes a living agent with metadata
     * @param agentId The unique identifier for the AI agent
     * @param _stateContract Address of the state contract
     * @param _cognitionURI URI for the cognition system
     * @param _memoryURI URI for the memory system
     * @param _interactionTypes Supported interaction types
     */
    function initializeLivingAgent(
        uint256 agentId,
        address _stateContract,
        string memory _cognitionURI,
        string memory _memoryURI,
        string[] memory _interactionTypes
    ) external {
        laeModule.initializeAgent(
            agentId,
            _stateContract,
            _cognitionURI,
            _memoryURI,
            _interactionTypes
        );
    }

    /**
     * @notice Updates the state of a living agent
     * @param agentId The unique identifier for the AI agent
     * @param newState New state for the agent
     */
    function updateLivingAgentState(
        uint256 agentId,
        bytes calldata newState
    ) external {
        laeModule.updateState(agentId, newState);
    }

    /**
     * @notice Performs an interaction with a living agent
     * @param agentId The unique identifier for the AI agent
     * @param input Input data for the interaction
     * @return output Output data from the interaction
     */
    function interactWithLivingAgent(
        uint256 agentId,
        bytes calldata input
    ) external returns (bytes memory output) {
        return laeModule.interact(agentId, input);
    }

    /**
     * @notice Gets the state of a living agent
     * @param agentId The unique identifier for the AI agent
     * @return State of the agent
     */
    function getLivingAgentState(uint256 agentId) external view returns (bytes memory) {
        return laeModule.getState(agentId);
    }

    /**
     * @notice Gets the cognition URI of a living agent
     * @param agentId The unique identifier for the AI agent
     * @return Cognition URI of the agent
     */
    function getLivingAgentCognitionURI(uint256 agentId) external view returns (string memory) {
        return laeModule.getCognitionURI(agentId);
    }

    /**
     * @notice Gets the memory URI of a living agent
     * @param agentId The unique identifier for the AI agent
     * @return Memory URI of the agent
     */
    function getLivingAgentMemoryURI(uint256 agentId) external view returns (string memory) {
        return laeModule.getMemoryURI(agentId);
    }
}