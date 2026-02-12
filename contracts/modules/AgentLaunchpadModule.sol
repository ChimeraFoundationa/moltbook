// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/utils/math/Math.sol";
import "../interfaces/IAgentLaunchpad.sol";
import "../interfaces/IAgentToken.sol";
import "../interfaces/IIdentityRegistry.sol";
import "../base/MoltbookBase.sol";

/**
 * @title AgentLaunchpadModule
 * @dev Module for allowing AI agents to bootstrap their token economy
 * Handles initial token sales with configurable models
 */
contract AgentLaunchpadModule is IAgentLaunchpad, MoltbookBase, ReentrancyGuard {
    using SafeERC20 for IERC20;

    // Constants for basis points (100% = 10000 basis points)
    uint256 private constant BASIS_POINTS = 10000;

    struct SaleInfo {
        address tokenAddress;
        SaleConfig config;
        uint256 tokensSold;
        mapping(address => uint256) purchasedAmount;
        bool proceedsDistributed;
        bool isActive;
    }

    mapping(uint256 => SaleInfo) private _sales;

    /**
     * @dev Modifier to ensure the caller is the agent owner
     */
    modifier onlyAgentOwner(uint256 agentId) {
        require(agentTokenModule != address(0), "AgentLaunchpadModule: agent token module not set");
        address tokenAddress = IAgentToken(agentTokenModule).getAgentToken(agentId);
        require(tokenAddress != address(0), "AgentLaunchpadModule: agent token does not exist");
        
        // Get the agent token module to access the Identity Registry contract
        AgentTokenModule agentTokenMod = AgentTokenModule(agentTokenModule);
        require(agentTokenMod.identityRegistryContract() != address(0), "AgentLaunchpadModule: Identity Registry contract not set");
        
        address agentOwner = IIdentityRegistry(agentTokenMod.identityRegistryContract()).ownerOf(agentId);
        require(
            msg.sender == agentOwner,
            "AgentLaunchpadModule: caller is not the agent owner"
        );
        _;
    }

    /**
     * @dev Modifier to ensure a sale is active
     */
    modifier saleActive(bytes32 agentId) {
        require(_sales[agentId].isActive, "AgentLaunchpadModule: sale is not active");
        require(
            block.timestamp >= _sales[agentId].config.startTime &&
            block.timestamp <= _sales[agentId].config.endTime,
            "AgentLaunchpadModule: sale is not within the active time window"
        );
        _;
    }

    /**
     * @inheritdoc IAgentLaunchpad
     */
    function initializeSale(
        bytes32 agentId,
        address tokenAddress,
        SaleConfig calldata config
    ) external override onlyAgentOwner(agentId) {
        require(tokenAddress != address(0), "AgentLaunchpadModule: invalid token address");
        require(!_sales[agentId].isActive, "AgentLaunchpadModule: sale already initialized");
        require(config.pricePerToken > 0, "AgentLaunchpadModule: price must be greater than 0");
        require(
            config.agentAllocation + config.communityAllocation + config.protocolAllocation == BASIS_POINTS,
            "AgentLaunchpadModule: allocation percentages must sum to 100%"
        );
        require(
            block.timestamp < config.startTime,
            "AgentLaunchpadModule: start time must be in the future"
        );
        require(
            config.startTime < config.endTime,
            "AgentLaunchpadModule: end time must be after start time"
        );
        require(
            config.maxTokensPerWallet > 0,
            "AgentLaunchpadModule: max tokens per wallet must be greater than 0"
        );

        // Calculate total tokens for sale based on community allocation
        uint256 totalSupply = IERC20(tokenAddress).totalSupply();
        uint256 totalTokensForSale = (totalSupply * config.communityAllocation) / BASIS_POINTS;
        require(totalTokensForSale > 0, "AgentLaunchpadModule: community allocation results in 0 tokens");

        // Transfer community allocation tokens from agent to this contract
        IERC20(tokenAddress).safeTransferFrom(msg.sender, address(this), totalTokensForSale);

        _sales[agentId].tokenAddress = tokenAddress;
        _sales[agentId].config = config;
        _sales[agentId].tokensSold = 0;
        _sales[agentId].proceedsDistributed = false;
        _sales[agentId].isActive = true;

        emit SaleInitialized(
            agentId,
            tokenAddress,
            config.pricePerToken,
            totalTokensForSale,
            config.startTime,
            config.endTime
        );
    }

    /**
     * @inheritdoc IAgentLaunchpad
     */
    function purchaseTokens(
        bytes32 agentId,
        uint256 amount
    ) external payable override saleActive(agentId) nonReentrant {
        SaleInfo storage sale = _sales[agentId];
        SaleConfig memory config = sale.config;

        require(amount > 0, "AgentLaunchpadModule: amount must be greater than 0");
        require(
            sale.tokensSold + amount <= (IERC20(sale.tokenAddress).totalSupply() * config.communityAllocation) / BASIS_POINTS,
            "AgentLaunchpadModule: not enough tokens available for sale"
        );
        require(
            sale.purchasedAmount[msg.sender] + amount <= config.maxTokensPerWallet,
            "AgentLaunchpadModule: exceeds maximum tokens per wallet"
        );

        uint256 totalPrice = amount * config.pricePerToken;
        require(msg.value == totalPrice, "AgentLaunchpadModule: incorrect payment amount");

        // Transfer tokens to the buyer
        IERC20(sale.tokenAddress).safeTransfer(msg.sender, amount);

        // Update state
        sale.tokensSold += amount;
        sale.purchasedAmount[msg.sender] += amount;

        emit TokensPurchased(agentId, msg.sender, amount, totalPrice);
    }

    /**
     * @inheritdoc IAgentLaunchpad
     */
    function distributeProceeds(bytes32 agentId) external override onlyAgentOwner(agentId) {
        SaleInfo storage sale = _sales[agentId];
        require(sale.isActive, "AgentLaunchpadModule: sale not initialized");
        require(block.timestamp > sale.config.endTime, "AgentLaunchpadModule: sale has not ended yet");
        require(!sale.proceedsDistributed, "AgentLaunchpadModule: proceeds already distributed");

        uint256 totalProceeds = sale.tokensSold * sale.config.pricePerToken;
        require(totalProceeds > 0, "AgentLaunchpadModule: no proceeds to distribute");

        // Calculate allocations
        uint256 agentAmount = (totalProceeds * sale.config.agentAllocation) / BASIS_POINTS;
        uint256 protocolAmount = (totalProceeds * sale.config.protocolAllocation) / BASIS_POINTS;
        uint256 remainingAmount = totalProceeds - agentAmount - protocolAmount; // treasury amount

        // Send funds to respective parties
        if (agentAmount > 0) {
            address agentOwner = AgentToken(sale.tokenAddress).agentOwner();
            payable(agentOwner).transfer(agentAmount);
        }

        if (protocolAmount > 0) {
            payable(owner()).transfer(protocolAmount); // Send to protocol treasury (contract owner)
        }

        if (remainingAmount > 0) {
            // For now, sending to agent owner as treasury - could be configurable in future
            address agentOwner = AgentToken(sale.tokenAddress).agentOwner();
            payable(agentOwner).transfer(remainingAmount);
        }

        sale.proceedsDistributed = true;

        emit SaleProceedsDistributed(
            agentId,
            AgentToken(sale.tokenAddress).agentOwner(),
            owner(),
            agentAmount,
            protocolAmount
        );
    }

    /**
     * @inheritdoc IAgentLaunchpad
     */
    function getSaleConfig(bytes32 agentId) external view override returns (SaleConfig memory) {
        return _sales[agentId].config;
    }

    /**
     * @dev Function to get sale information
     */
    function getSaleInfo(bytes32 agentId) external view returns (
        address tokenAddress,
        uint256 tokensSold,
        uint256 totalTokensForSale,
        bool isActive,
        bool proceedsDistributed
    ) {
        SaleInfo storage sale = _sales[agentId];
        uint256 totalSupply = IERC20(sale.tokenAddress).totalSupply();
        uint256 totalTokensForSaleCalculated = (totalSupply * sale.config.communityAllocation) / BASIS_POINTS;

        return (
            sale.tokenAddress,
            sale.tokensSold,
            totalTokensForSaleCalculated,
            sale.isActive,
            sale.proceedsDistributed
        );
    }

    /**
     * @dev Function to check how many tokens a user has purchased
     */
    function getPurchasedAmount(bytes32 agentId, address buyer) external view returns (uint256) {
        return _sales[agentId].purchasedAmount[buyer];
    }

    /**
     * @dev Function to check if a sale has ended
     */
    function isSaleEnded(bytes32 agentId) external view returns (bool) {
        SaleInfo storage sale = _sales[agentId];
        return !sale.isActive || block.timestamp > sale.config.endTime;
    }

    /**
     * @dev Emergency function to withdraw stuck ETH
     * Only callable by owner in emergency situations
     */
    function emergencyWithdrawETH() external onlyOwner {
        payable(owner()).transfer(address(this).balance);
    }

    /**
     * @dev Emergency function to withdraw stuck ERC20 tokens
     * Only callable by owner in emergency situations
     */
    function emergencyWithdrawERC20(address tokenAddress) external onlyOwner {
        IERC20(tokenAddress).safeTransfer(owner(), IERC20(tokenAddress).balanceOf(address(this)));
    }
}

/**
 * @title AgentToken (for interface purposes)
 * @dev Interface for the AgentToken contract to access agent owner
 */
interface AgentToken {
    function agentOwner() external view returns (address);
    function agentId() external view returns (bytes32);
}