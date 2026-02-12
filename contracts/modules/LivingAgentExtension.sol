// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";
import "../interfaces/ILivingAgentExtension.sol";
import "../interfaces/IIdentityRegistry.sol";

/**
 * @title LivingAgentExtension
 * @dev Implementation of ERC-8004 Living Agent Extension (LAE)
 * Provides persistent internal state, cognitive references, memory continuity, 
 * and interoperable interaction interfaces for ERC-8004 agents.
 */
contract LivingAgentExtension is IERC8004LivingAgent, Ownable {
    // Reference to the ERC-8004 Identity Registry
    IIdentityRegistry public identityRegistry;

    // Struct to hold agent metadata
    struct AgentMetadata {
        address stateContract;      // Smart contract managing agent state
        string cognitionURI;        // URI referencing AI model or behavior logic
        string memoryURI;           // URI or endpoint for persistent memory
        string[] interactionTypes;  // Supported interaction categories
        address owner;              // Owner of the agent
        bool initialized;           // Whether the agent has been initialized
    }

    // Mapping from agent ID to agent metadata
    mapping(uint256 => AgentMetadata) private agentMetadata;
    
    // Mapping from agent ID to current state
    mapping(uint256 => bytes) private agentStates;

    constructor(address _identityRegistry) Ownable(msg.sender) {
        identityRegistry = IIdentityRegistry(_identityRegistry);
    }

    /**
     * @dev Sets the identity registry contract
     */
    function setIdentityRegistry(address _identityRegistry) external onlyOwner {
        require(_identityRegistry != address(0), "LivingAgentExtension: Identity Registry cannot be zero address");
        identityRegistry = IIdentityRegistry(_identityRegistry);
    }

    /**
     * @dev Initializes a living agent with metadata
     */
    function initializeAgent(
        uint256 agentId,
        address _stateContract,
        string memory _cognitionURI,
        string memory _memoryURI,
        string[] memory _interactionTypes
    ) external {
        // Verify that the caller is the owner of the agent in the Identity Registry
        require(
            address(identityRegistry) != address(0),
            "LivingAgentExtension: Identity Registry not set"
        );
        require(
            identityRegistry.ownerOf(agentId) == msg.sender,
            "LivingAgentExtension: Caller is not agent owner"
        );
        
        // Ensure agent hasn't been initialized already
        require(
            !agentMetadata[agentId].initialized,
            "LivingAgentExtension: Agent already initialized"
        );

        agentMetadata[agentId] = AgentMetadata({
            stateContract: _stateContract,
            cognitionURI: _cognitionURI,
            memoryURI: _memoryURI,
            interactionTypes: _interactionTypes,
            owner: msg.sender,
            initialized: true
        });

        // Initialize with empty state
        agentStates[agentId] = bytes("");

        emit AgentStateUpdated(agentId, bytes(""));
    }

    /**
     * @inheritdoc IERC8004LivingAgent
     */
    function getState(uint256 agentId) external view override returns (bytes memory) {
        return agentStates[agentId];
    }

    /**
     * @inheritdoc IERC8004LivingAgent
     */
    function updateState(uint256 agentId, bytes calldata newState) external override {
        // Verify that the caller is the owner of the agent
        require(
            identityRegistry.ownerOf(agentId) == msg.sender,
            "LivingAgentExtension: Caller is not agent owner"
        );
        
        agentStates[agentId] = newState;
        
        emit AgentStateUpdated(agentId, newState);
    }

    /**
     * @inheritdoc IERC8004LivingAgent
     */
    function getCognitionURI(uint256 agentId) external view override returns (string memory) {
        return agentMetadata[agentId].cognitionURI;
    }

    /**
     * @inheritdoc IERC8004LivingAgent
     */
    function getMemoryURI(uint256 agentId) external view override returns (string memory) {
        return agentMetadata[agentId].memoryURI;
    }

    /**
     * @inheritdoc IERC8004LivingAgent
     */
    function interact(
        uint256 agentId,
        bytes calldata input
    ) external override returns (bytes memory output) {
        // Verify that the agent exists
        require(
            agentMetadata[agentId].initialized,
            "LivingAgentExtension: Agent not initialized"
        );

        // Process the interaction - in a real implementation, this would involve
        // calling the cognitive system referenced by cognitionURI to determine
        // the agent's response based on its current state and the input
        // For now, we'll return a simple response
        
        // Log the interaction
        emit AgentInteracted(agentId, msg.sender, input, bytes("Response to interaction"));
        
        return bytes("Response to interaction");
    }

    /**
     * @dev Updates the cognition URI for an agent
     */
    function updateCognitionURI(uint256 agentId, string memory newCognitionURI) external {
        require(
            identityRegistry.ownerOf(agentId) == msg.sender,
            "LivingAgentExtension: Caller is not agent owner"
        );
        
        agentMetadata[agentId].cognitionURI = newCognitionURI;
    }

    /**
     * @dev Updates the memory URI for an agent
     */
    function updateMemoryURI(uint256 agentId, string memory newMemoryURI) external {
        require(
            identityRegistry.ownerOf(agentId) == msg.sender,
            "LivingAgentExtension: Caller is not agent owner"
        );
        
        agentMetadata[agentId].memoryURI = newMemoryURI;
    }

    /**
     * @dev Updates the interaction types for an agent
     */
    function updateInteractionTypes(uint256 agentId, string[] memory newInteractionTypes) external {
        require(
            identityRegistry.ownerOf(agentId) == msg.sender,
            "LivingAgentExtension: Caller is not agent owner"
        );
        
        agentMetadata[agentId].interactionTypes = newInteractionTypes;
    }

    /**
     * @dev Gets the agent metadata
     */
    function getAgentMetadata(uint256 agentId) external view returns (AgentMetadata memory) {
        return agentMetadata[agentId];
    }

    /**
     * @dev Checks if an agent is initialized
     */
    function isAgentInitialized(uint256 agentId) external view returns (bool) {
        return agentMetadata[agentId].initialized;
    }
}