// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title IAccessControl
 * @dev Interface for Access Control module
 * Enables token-gated access to agent services
 */
interface IAccessControl {
    /**
     * @dev Emitted when access requirements are set for an agent
     */
    event AccessRequirementsSet(
        uint256 indexed agentId,
        address indexed tokenAddress,
        uint256 minTokenBalance
    );

    /**
     * @dev Emitted when access is granted or revoked
     */
    event AccessUpdated(
        uint256 indexed agentId,
        address indexed account,
        bool hasAccess
    );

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
    ) external;

    /**
     * @notice Checks if an account has access to an agent's services
     * @param agentId The unique identifier for the AI agent
     * @param account Address to check access for
     * @return True if the account has access, false otherwise
     */
    function hasAccess(uint256 agentId, address account) external view returns (bool);

    /**
     * @notice Gets the access requirements for an agent
     * @param agentId The unique identifier for the AI agent
     * @return tokenAddress Address of required token contract, minTokenBalance minimum balance required
     */
    function getAccessRequirements(uint256 agentId) external view returns (address tokenAddress, uint256 minTokenBalance);
}