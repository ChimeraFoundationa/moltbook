// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/utils/Context.sol";

/**
 * @title MoltbookBase
 * @dev Base contract for all Moltbook modules
 * Provides common functionality and storage patterns with enhanced security
 */
abstract contract MoltbookBase is Ownable {
    constructor(address initialOwner) Ownable(initialOwner) {
    }
    // Event emitted when the agent token module address is updated
    event AgentTokenModuleUpdated(address indexed previous, address indexed current);
    
    // Event emitted when the revenue vault module address is updated
    event RevenueVaultModuleUpdated(address indexed previous, address indexed current);
    
    // Event emitted when the access control module address is updated
    event AccessControlModuleUpdated(address indexed previous, address indexed current);

    // Address of the agent token module
    address public agentTokenModule;
    
    // Address of the revenue vault module
    address public revenueVaultModule;
    
    // Address of the access control module
    address public accessControlModule;

    /**
     * @dev Modifier to restrict function access to the agent token module
     */
    modifier onlyAgentTokenModule() {
        require(msg.sender == agentTokenModule, "MoltbookBase: caller is not the agent token module");
        _;
    }

    /**
     * @dev Modifier to restrict function access to the revenue vault module
     */
    modifier onlyRevenueVaultModule() {
        require(msg.sender == revenueVaultModule, "MoltbookBase: caller is not the revenue vault module");
        _;
    }

    /**
     * @dev Modifier to restrict function access to the access control module
     */
    modifier onlyAccessControlModule() {
        require(msg.sender == accessControlModule, "MoltbookBase: caller is not the access control module");
        _;
    }

    /**
     * @dev Modifier to restrict function access to authorized modules
     */
    modifier onlyAuthorizedModule() {
        require(
            msg.sender == agentTokenModule || 
            msg.sender == revenueVaultModule || 
            msg.sender == accessControlModule,
            "MoltbookBase: caller is not an authorized module"
        );
        _;
    }

    /**
     * @notice Updates the agent token module address
     * @param _agentTokenModule New address for the agent token module
     */
    function setAgentTokenModule(address _agentTokenModule) external onlyOwner {
        emit AgentTokenModuleUpdated(agentTokenModule, _agentTokenModule);
        agentTokenModule = _agentTokenModule;
    }

    /**
     * @notice Updates the revenue vault module address
     * @param _revenueVaultModule New address for the revenue vault module
     */
    function setRevenueVaultModule(address _revenueVaultModule) external onlyOwner {
        emit RevenueVaultModuleUpdated(revenueVaultModule, _revenueVaultModule);
        revenueVaultModule = _revenueVaultModule;
    }

    /**
     * @notice Updates the access control module address
     * @param _accessControlModule New address for the access control module
     */
    function setAccessControlModule(address _accessControlModule) external onlyOwner {
        emit AccessControlModuleUpdated(accessControlModule, _accessControlModule);
        accessControlModule = _accessControlModule;
    }
    
    /**
     * @notice Gets the agent token module address
     * @return Address of the agent token module
     */
    function getAgentTokenModule() external view virtual returns (address) {
        return agentTokenModule;
    }
    
    /**
     * @notice Gets the revenue vault module address
     * @return Address of the revenue vault module
     */
    function getRevenueVaultModule() external view virtual returns (address) {
        return revenueVaultModule;
    }
    
    /**
     * @notice Gets the access control module address
     * @return Address of the access control module
     */
    function getAccessControlModule() external view virtual returns (address) {
        return accessControlModule;
    }
}