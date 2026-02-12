// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title IRLMIntegration
 * @dev Interface for integrating Recursive Language Models (RLM) with Moltbook Protocol
 */
interface IRLMIntegration {
    struct TokenAllocation {
        uint256 operatorAllocation;
        uint256 communityAllocation;
        uint256 treasuryAllocation;
        uint256 timestamp;
    }

    struct PriceInfo {
        uint256 optimalPrice;
        uint256 timestamp;
    }

    struct RiskAssessment {
        uint256 riskScore;
        string recommendation;
        uint256 timestamp;
    }

    struct RevenueDistribution {
        uint256 operatorShare;
        uint256 treasuryShare;
        uint256 tokenHolderShare;
        uint256 timestamp;
    }
    /**
     * @dev Emitted when RLM provides an optimal token allocation
     */
    event OptimalTokenAllocationSet(
        uint256 indexed agentId,
        uint256 operatorAllocation,
        uint256 communityAllocation,
        uint256 treasuryAllocation,
        uint256 timestamp
    );

    /**
     * @dev Emitted when RLM provides an optimal price for token launch
     */
    event OptimalPriceSet(
        uint256 indexed agentId,
        uint256 optimalPrice,
        uint256 timestamp
    );

    /**
     * @dev Emitted when RLM provides risk assessment for an agent launch
     */
    event RiskAssessmentSet(
        uint256 indexed agentId,
        uint256 riskScore,
        string recommendation,
        uint256 timestamp
    );

    /**
     * @dev Emitted when RLM provides revenue distribution ratio
     */
    event RevenueDistributionRatioSet(
        uint256 indexed agentId,
        uint256 operatorShare,
        uint256 treasuryShare,
        uint256 tokenHolderShare,
        uint256 timestamp
    );

    /**
     * @dev Sets the RLM service address that can make updates
     */
    function setRLMService(address _rlmService) external;

    /**
     * @dev Gets the RLM service address
     */
    function getRLMService() external view returns (address);

    /**
     * @dev Updates optimal token allocation based on RLM analysis
     */
    function updateOptimalTokenAllocation(
        uint256 agentId,
        uint256 operatorAllocation,
        uint256 communityAllocation,
        uint256 treasuryAllocation
    ) external;

    /**
     * @dev Updates optimal price for token launch based on RLM analysis
     */
    function updateOptimalPrice(
        uint256 agentId,
        uint256 optimalPrice
    ) external;

    /**
     * @dev Updates risk assessment for an agent launch based on RLM analysis
     */
    function updateRiskAssessment(
        uint256 agentId,
        uint256 riskScore,
        string calldata recommendation
    ) external;

    /**
     * @dev Updates revenue distribution ratio based on RLM analysis
     */
    function updateRevenueDistributionRatio(
        uint256 agentId,
        uint256 operatorShare,
        uint256 treasuryShare,
        uint256 tokenHolderShare
    ) external;

    /**
     * @dev Gets optimal token allocation for an agent
     */
    function getOptimalTokenAllocation(uint256 agentId) external view returns (TokenAllocation memory);

    /**
     * @dev Gets optimal price for an agent
     */
    function getOptimalPrice(uint256 agentId) external view returns (PriceInfo memory);

    /**
     * @dev Gets risk assessment for an agent
     */
    function getRiskAssessment(uint256 agentId) external view returns (RiskAssessment memory);

    /**
     * @dev Gets revenue distribution ratio for an agent
     */
    function getRevenueDistributionRatio(uint256 agentId) external view returns (RevenueDistribution memory);
}