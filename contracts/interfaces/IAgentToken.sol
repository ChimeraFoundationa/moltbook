// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title IAgentToken
 * @dev Interface for Agent Token module
 * Agent Tokens represent participation in an AI agent's economy
 * Integrates with ERC-8004 agent identity standard (using uint256 agent IDs)
 */
interface IAgentToken {
    /**
     * @dev Emitted when a new agent token is deployed
     */
    event AgentTokenCreated(
        uint256 indexed agentId,
        address indexed tokenAddress,
        uint256 initialSupply,
        string name,
        string symbol
    );

    /**
     * @dev Emitted when revenue sharing is enabled/disabled for an agent
     */
    event RevenueSharingToggled(
        uint256 indexed agentId,
        bool enabled
    );

    /**
     * @notice Creates a new agent token
     * @param agentId The unique identifier for the AI agent (from ERC-8004 or similar)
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
    ) external returns (address tokenAddress);

    /**
     * @notice Gets the token address associated with an agent ID
     * @param agentId The unique identifier for the AI agent
     * @return tokenAddress Address of the agent's token contract
     */
    function getAgentToken(uint256 agentId) external view returns (address tokenAddress);

    /**
     * @notice Checks if revenue sharing is enabled for an agent
     * @param agentId The unique identifier for the AI agent
     * @return True if revenue sharing is enabled, false otherwise
     */
    function isRevenueSharingEnabled(uint256 agentId) external view returns (bool);

    /**
     * @notice Enables or disables revenue sharing for an agent
     * @param agentId The unique identifier for the AI agent
     * @param enabled Whether to enable or disable revenue sharing
     */
    function setRevenueSharing(uint256 agentId, bool enabled) external;
    
    /**
     * @notice Gets the address of the agent token module
     * @return Address of the agent token module
     */
    function getAgentTokenModule() external view returns (address);

    /**
     * @notice Sets the address of the deployed Identity Registry contract (ERC-8004)
     * @param _identityRegistryContract Address of the already deployed Identity Registry contract
     */
    function setIdentityRegistryContract(address _identityRegistryContract) external;
    
    /**
     * @notice Gets the address of the Identity Registry contract
     * @return Address of the Identity Registry contract
     */
    function getIdentityRegistryContract() external view returns (address);
}