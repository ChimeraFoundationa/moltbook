// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/**
 * @title AgentToken
 * @dev Implementation of an individual agent token
 * This is the actual ERC-20 token contract for each agent
 */
contract AgentToken is ERC20, ReentrancyGuard {
    uint256 public immutable agentId;
    address public immutable agentOwner;
    bool public transferable; // Flag to control if transfers are enabled

    constructor(
        uint256 _agentId,
        string memory _name,
        string memory _symbol,
        uint256 _initialSupply,
        address _owner
    ) ERC20(_name, _symbol) {
        require(_initialSupply > 0, "AgentToken: initial supply must be greater than 0");
        require(_owner != address(0), "AgentToken: owner cannot be zero address");
        require(bytes(_name).length > 0, "AgentToken: name cannot be empty");
        require(bytes(_symbol).length > 0, "AgentToken: symbol cannot be empty");

        agentId = _agentId;
        agentOwner = _owner;
        transferable = false; // Initially non-transferable

        // Mint initial supply to the agent owner
        _mint(_owner, _initialSupply);
    }

    /**
     * @dev Allows the agent owner to enable/disable transfers
     * @param _transferable Whether transfers should be enabled
     */
    function setTransferable(bool _transferable) external {
        require(msg.sender == agentOwner, "AgentToken: only agent owner can set transferability");
        transferable = _transferable;
    }

    /**
     * @dev Prevents token transfers - initially tokens are non-transferable
     * This can be overridden if transferability is desired in future versions
     */
    function _update(
        address from,
        address to,
        uint256 amount
    ) internal virtual override {
        // Allow minting (from address(0)) and burning (to address(0))
        if (from == address(0) || to == address(0)) {
            super._update(from, to, amount);
            return;
        }

        // If transfers are enabled, allow all transfers
        if (transferable) {
            super._update(from, to, amount);
            return;
        }

        // Otherwise, prevent transfers
        revert("AgentToken: transfers disabled");
    }
}