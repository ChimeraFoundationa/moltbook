// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title IAgentLaunchpad
 * @dev Interface for Agent Launchpad module
 * Allows AI agents to bootstrap their token economy
 */
interface IAgentLaunchpad {
    struct SaleConfig {
        uint256 pricePerToken;       // Price per token in wei
        uint256 maxTokensPerWallet;  // Maximum tokens a single wallet can purchase
        uint256 startTime;           // Timestamp when sale begins
        uint256 endTime;             // Timestamp when sale ends
        uint256 agentAllocation;     // Percentage of tokens allocated to agent (in basis points)
        uint256 communityAllocation; // Percentage of tokens allocated to community sale (in basis points)
        uint256 protocolAllocation;  // Percentage of tokens allocated to protocol (in basis points)
    }

    /**
     * @dev Emitted when a new token sale is initialized
     */
    event SaleInitialized(
        uint256 indexed agentId,
        address indexed tokenAddress,
        uint256 pricePerToken,
        uint256 totalTokensForSale,
        uint256 startTime,
        uint256 endTime
    );

    /**
     * @dev Emitted when tokens are purchased
     */
    event TokensPurchased(
        uint256 indexed agentId,
        address indexed buyer,
        uint256 amount,
        uint256 totalPrice
    );

    /**
     * @dev Emitted when sale proceeds are distributed
     */
    event SaleProceedsDistributed(
        uint256 indexed agentId,
        address agentTreasury,
        address protocolTreasury,
        uint256 agentAmount,
        uint256 protocolAmount
    );

    /**
     * @notice Initializes a new token sale for an agent
     * @param agentId The unique identifier for the AI agent
     * @param tokenAddress Address of the agent's token contract
     * @param config Sale configuration parameters
     */
    function initializeSale(
        uint256 agentId,
        address tokenAddress,
        SaleConfig calldata config
    ) external;

    /**
     * @notice Purchases tokens in an active sale
     * @param agentId The unique identifier for the AI agent
     * @param amount Number of tokens to purchase
     */
    function purchaseTokens(
        uint256 agentId,
        uint256 amount
    ) external payable;

    /**
     * @notice Distributes sale proceeds after sale completion
     * @param agentId The unique identifier for the AI agent
     */
    function distributeProceeds(uint256 agentId) external;

    /**
     * @notice Gets the sale configuration for an agent
     * @param agentId The unique identifier for the AI agent
     * @return Sale configuration struct
     */
    function getSaleConfig(uint256 agentId) external view returns (SaleConfig memory);
}