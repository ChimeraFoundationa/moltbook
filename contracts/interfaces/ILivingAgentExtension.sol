// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title IERC8004LivingAgent
 * @dev Interface for ERC-8004 Living Agent Extension (LAE)
 * Defines standardized extension for ERC-8004 agents that enables 
 * persistent internal state, cognitive references, memory continuity, 
 * and interoperable interaction interfaces.
 */
interface IERC8004LivingAgent {
    /// @notice Emitted when agent state is updated
    event AgentStateUpdated(uint256 indexed agentId, bytes newState);
    
    /// @notice Emitted when agent interacts with external entity
    event AgentInteracted(
        uint256 indexed agentId,
        address indexed caller,
        bytes input,
        bytes output
    );

    /// @notice Returns encoded current internal state
    function getState(uint256 agentId) external view returns (bytes memory);

    /// @notice Updates internal state (access control defined by implementation)
    function updateState(uint256 agentId, bytes calldata newState) external;

    /// @notice Returns URI for cognition or behavior logic
    function getCognitionURI(uint256 agentId) external view returns (string memory);

    /// @notice Returns URI for persistent memory storage
    function getMemoryURI(uint256 agentId) external view returns (string memory);

    /// @notice Standardized interaction entry point
    function interact(
        uint256 agentId,
        bytes calldata input
    ) external returns (bytes memory output);

    /// @notice Initializes a living agent with metadata
    function initializeAgent(
        uint256 agentId,
        address _stateContract,
        string memory _cognitionURI,
        string memory _memoryURI,
        string[] memory _interactionTypes
    ) external;

    /// @notice Updates the cognition URI for an agent
    function updateCognitionURI(uint256 agentId, string memory newCognitionURI) external;

    /// @notice Updates the memory URI for an agent
    function updateMemoryURI(uint256 agentId, string memory newMemoryURI) external;

    /// @notice Updates the interaction types for an agent
    function updateInteractionTypes(uint256 agentId, string[] memory newInteractionTypes) external;

    /// @notice Checks if an agent is initialized
    function isAgentInitialized(uint256 agentId) external view returns (bool);
}