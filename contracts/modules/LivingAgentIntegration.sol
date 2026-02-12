// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";
import "../interfaces/ILivingAgentExtension.sol";
import "../interfaces/IAgentToken.sol";
import "../interfaces/IAgentLaunchpad.sol";
import "../interfaces/IRevenueVault.sol";
import "../interfaces/IAccessControl.sol";
import "../interfaces/IRLMIntegration.sol";
import "../base/MoltbookBase.sol";

/**
 * @title LivingAgentIntegration
 * @dev Integrates ERC-8004 Living Agent Extension with Moltbook Protocol
 * Combines LAE functionality with Moltbook's tokenomics and RLM capabilities
 */
contract LivingAgentIntegration is Ownable {
    IERC8004LivingAgent public laeContract;
    IRLMIntegration public rlmIntegration;

    constructor(
        address _laeContract,
        address _rlmIntegration
    ) Ownable(msg.sender) {
        laeContract = IERC8004LivingAgent(_laeContract);
        rlmIntegration = IRLMIntegration(_rlmIntegration);
    }

    /**
     * @dev Sets the LAE contract address
     */
    function setLAEContract(address _laeContract) external onlyOwner {
        require(_laeContract != address(0), "LivingAgentIntegration: LAE contract cannot be zero address");
        laeContract = IERC8004LivingAgent(_laeContract);
    }

    /**
     * @dev Sets the RLM Integration contract address
     */
    function setRLMIntegration(address _rlmIntegration) external onlyOwner {
        require(_rlmIntegration != address(0), "LivingAgentIntegration: RLM Integration cannot be zero address");
        rlmIntegration = IRLMIntegration(_rlmIntegration);
    }

    /**
     * @dev Initializes a living agent with enhanced metadata combining LAE and Moltbook features
     */
    function initializeLivingAgent(
        uint256 agentId,
        address _stateContract,
        string memory _cognitionURI,
        string memory _memoryURI,
        string[] memory _interactionTypes
    ) external {
        // Call the LAE initialization
        laeContract.initializeAgent(
            agentId,
            _stateContract,
            _cognitionURI,
            _memoryURI,
            _interactionTypes
        );
    }

    /**
     * @dev Performs an interaction with a living agent and potentially updates tokenomics based on RLM
     */
    function interactAndEvaluate(
        uint256 agentId,
        bytes calldata input
    ) external returns (bytes memory output) {
        // Perform the interaction with the living agent
        output = laeContract.interact(agentId, input);
        
        // Potentially trigger RLM analysis based on the interaction
        // This could update tokenomics based on agent activity
        _triggerRLMAnalysisIfNeeded(agentId);
        
        return output;
    }

    /**
     * @dev Updates agent state and triggers relevant Moltbook processes
     */
    function updateAgentStateAndTriggerActions(
        uint256 agentId,
        bytes calldata newState
    ) external {
        // Update the agent's state
        laeContract.updateState(agentId, newState);
        
        // Trigger any relevant actions based on the state change
        _triggerRLMAnalysisIfNeeded(agentId);
    }

    /**
     * @dev Internal function to trigger RLM analysis when needed
     */
    function _triggerRLMAnalysisIfNeeded(uint256 agentId) internal {
        // Check if RLM analysis should be triggered based on agent activity
        // This could be based on state changes, interactions, or other factors
        // For now, we'll just emit an event indicating analysis should happen
        
        // In a real implementation, this might call an oracle or external service
        // to trigger RLM analysis off-chain
    }

    /**
     * @dev Gets the current state of a living agent
     */
    function getAgentState(uint256 agentId) external view returns (bytes memory) {
        return laeContract.getState(agentId);
    }

    /**
     * @dev Gets the cognition URI for a living agent
     */
    function getAgentCognitionURI(uint256 agentId) external view returns (string memory) {
        return laeContract.getCognitionURI(agentId);
    }

    /**
     * @dev Gets the memory URI for a living agent
     */
    function getAgentMemoryURI(uint256 agentId) external view returns (string memory) {
        return laeContract.getMemoryURI(agentId);
    }

    /**
     * @dev Performs an interaction with a living agent
     */
    function interactWithAgent(
        uint256 agentId,
        bytes calldata input
    ) external returns (bytes memory output) {
        return laeContract.interact(agentId, input);
    }
}