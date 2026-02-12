// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title IAgentTokenInternal
 * @dev Internal interface for the AgentToken contract to access agent owner
 * Used by other modules to interact with AgentToken contracts
 */
interface IAgentTokenInternal {
    function agentOwner() external view returns (address);
    function agentId() external view returns (uint256);
}