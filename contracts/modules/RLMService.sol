// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";
import "../interfaces/IIdentityRegistry.sol";
import "./RLMIntegrationModule.sol";

/**
 * @title RLMService
 * @dev Contract to manage the RLM service that interacts with the Moltbook Protocol
 */
contract RLMService is Ownable {
    IIdentityRegistry public identityRegistry;
    IRLMIntegration public rlmIntegration;

    // Address of the entity authorized to trigger RLM analysis
    address public authorizedCaller;

    modifier onlyAuthorized() {
        require(
            msg.sender == authorizedCaller || msg.sender == owner(),
            "Not authorized to call this function"
        );
        _;
    }

    constructor(
        address _identityRegistry,
        address _rlmIntegration
    ) Ownable(msg.sender) {
        identityRegistry = IIdentityRegistry(_identityRegistry);
        rlmIntegration = IRLMIntegration(_rlmIntegration);
    }

    /**
     * @dev Sets the authorized caller address
     */
    function setAuthorizedCaller(address _authorizedCaller) external onlyOwner {
        authorizedCaller = _authorizedCaller;
    }

    /**
     * @dev Triggers RLM analysis for an agent
     * This would typically be called by an off-chain service that has processed
     * RLM recommendations
     */
    function submitRLMRecommendations(
        uint256 agentId,
        uint256 operatorAllocation,
        uint256 communityAllocation,
        uint256 treasuryAllocation,
        uint256 optimalPrice,
        uint256 riskScore,
        string calldata recommendation,
        uint256 operatorShare,
        uint256 treasuryShare,
        uint256 tokenHolderShare
    ) external onlyAuthorized {
        // Verify that the caller owns the agent
        require(
            identityRegistry.ownerOf(agentId) == msg.sender,
            "Only agent owner can submit RLM recommendations"
        );

        // Submit all RLM recommendations to the integration module
        rlmIntegration.updateOptimalTokenAllocation(
            agentId,
            operatorAllocation,
            communityAllocation,
            treasuryAllocation
        );

        rlmIntegration.updateOptimalPrice(agentId, optimalPrice);

        rlmIntegration.updateRiskAssessment(agentId, riskScore, recommendation);

        rlmIntegration.updateRevenueDistributionRatio(
            agentId,
            operatorShare,
            treasuryShare,
            tokenHolderShare
        );
    }

    /**
     * @dev Allows the owner to submit RLM recommendations without agent ownership verification
     * Useful for system-wide adjustments or emergency situations
     */
    function ownerSubmitRLMRecommendations(
        uint256 agentId,
        uint256 operatorAllocation,
        uint256 communityAllocation,
        uint256 treasuryAllocation,
        uint256 optimalPrice,
        uint256 riskScore,
        string calldata recommendation,
        uint256 operatorShare,
        uint256 treasuryShare,
        uint256 tokenHolderShare
    ) external onlyOwner {
        rlmIntegration.updateOptimalTokenAllocation(
            agentId,
            operatorAllocation,
            communityAllocation,
            treasuryAllocation
        );

        rlmIntegration.updateOptimalPrice(agentId, optimalPrice);

        rlmIntegration.updateRiskAssessment(agentId, riskScore, recommendation);

        rlmIntegration.updateRevenueDistributionRatio(
            agentId,
            operatorShare,
            treasuryShare,
            tokenHolderShare
        );
    }
}