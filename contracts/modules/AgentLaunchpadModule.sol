// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/utils/math/Math.sol";
import "../interfaces/IAgentLaunchpad.sol";
import "../interfaces/IAgentToken.sol";
import "../interfaces/IIdentityRegistry.sol";
import "../interfaces/IRLMIntegration.sol";
import "../interfaces/ILivingAgentExtension.sol";
import "../interfaces/IAgentTokenInternal.sol";
import "../base/MoltbookBase.sol";

/**
 * @title AgentLaunchpadModule
 * @dev Module for allowing AI agents to bootstrap their token economy
 * Handles initial token sales with configurable models
 * Enhanced with RLM integration for intelligent pricing and allocation
 * Enhanced with LAE integration for living agent capabilities
 */
contract AgentLaunchpadModule is IAgentLaunchpad, MoltbookBase, ReentrancyGuard {
    constructor(address initialOwner) MoltbookBase(initialOwner) {
    }
    IRLMIntegration public rlmIntegrationContract;
    IERC8004LivingAgent public laeContract;
    
    using SafeERC20 for IERC20;

    // Constants for basis points (100% = 10000 basis points)
    uint256 private constant BASIS_POINTS = 10000;

    // Events
    event OptimalPriceApplied(
        uint256 indexed agentId,
        uint256 optimalPrice
    );
    
    event OptimalAllocationApplied(
        uint256 indexed agentId,
        uint256 agentAllocation,
        uint256 communityAllocation,
        uint256 protocolAllocation
    );
    
    event LivingAgentSaleInitialized(
        uint256 indexed agentId,
        address tokenAddress
    );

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
     * @dev Sets the RLM Integration contract address
     * @param _rlmIntegrationContract Address of the RLM Integration contract
     */
    function setRLMIntegrationContract(address _rlmIntegrationContract) external onlyOwner {
        require(_rlmIntegrationContract != address(0), "AgentLaunchpadModule: RLM Integration contract cannot be zero address");
        rlmIntegrationContract = IRLMIntegration(_rlmIntegrationContract);
    }

    /**
     * @dev Sets the LAE contract address
     * @param _laeContract Address of the LAE contract
     */
    function setLAEContract(address _laeContract) external onlyOwner {
        require(_laeContract != address(0), "AgentLaunchpadModule: LAE contract cannot be zero address");
        laeContract = IERC8004LivingAgent(_laeContract);
    }

    /**
     * @dev Internal function to check if an agent is a living agent
     */
    function _isLivingAgent(uint256 agentId) internal view returns (bool) {
        if (address(laeContract) != address(0)) {
            try laeContract.getState(agentId) returns (bytes memory) {
                return true;
            } catch {
                // If the call fails, the agent is not a living agent
                return false;
            }
        }
        return false;
    }

    /**
     * @dev Modifier to ensure the caller is the agent owner
     */
    modifier onlyAgentOwner(uint256 agentId) {
        require(agentTokenModule != address(0), "AgentLaunchpadModule: agent token module not set");
        address tokenAddress = IAgentToken(agentTokenModule).getAgentToken(agentId);
        require(tokenAddress != address(0), "AgentLaunchpadModule: agent token does not exist");
        
        // Get the agent token module to access the Identity Registry contract
        require(IAgentToken(agentTokenModule).getAgentTokenModule() != address(0), "AgentLaunchpadModule: Agent Token Module not set");
        address agentTokenModuleAddr = IAgentToken(agentTokenModule).getAgentTokenModule();
        address identityRegistryContract = IAgentToken(agentTokenModuleAddr).getIdentityRegistryContract();
        require(identityRegistryContract != address(0), "AgentLaunchpadModule: Identity Registry contract not set");
        
        address agentOwner = IIdentityRegistry(identityRegistryContract).ownerOf(agentId);
        require(
            msg.sender == agentOwner,
            "AgentLaunchpadModule: caller is not the agent owner"
        );
        _;
    }

    /**
     * @dev Modifier to ensure a sale is active
     */
    modifier saleActive(uint256 agentId) {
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
        uint256 agentId,
        address tokenAddress,
        SaleConfig calldata config
    ) external override onlyAgentOwner(agentId) {
        require(tokenAddress != address(0), "AgentLaunchpadModule: invalid token address");
        require(!_sales[agentId].isActive, "AgentLaunchpadModule: sale already initialized");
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

        // Process the sale initialization in a separate internal function to avoid stack too deep
        _processSaleInitialization(agentId, tokenAddress, config);
    }

    /**
     * @dev Internal function to process sale initialization
     */
    function _processSaleInitialization(
        uint256 agentId,
        address tokenAddress,
        SaleConfig calldata config
    ) internal {
        // Get RLM recommendations and apply them
        (uint256 finalPricePerToken, uint256 finalAgentAllocation, uint256 finalCommunityAllocation, uint256 finalProtocolAllocation)
            = _applyRLMRecommendations(agentId, config);

        require(finalPricePerToken > 0, "AgentLaunchpadModule: price must be greater than 0");

        require(
            finalAgentAllocation + finalCommunityAllocation + finalProtocolAllocation == BASIS_POINTS,
            "AgentLaunchpadModule: allocation percentages must sum to 100%"
        );

        // Calculate total tokens for sale based on community allocation
        uint256 totalSupply = IERC20(tokenAddress).totalSupply();
        uint256 totalTokensForSale = (totalSupply * finalCommunityAllocation) / BASIS_POINTS;
        require(totalTokensForSale > 0, "AgentLaunchpadModule: community allocation results in 0 tokens");

        // Transfer community allocation tokens from agent to this contract
        IERC20(tokenAddress).safeTransferFrom(msg.sender, address(this), totalTokensForSale);

        // Create the sale config with potentially updated values
        SaleConfig memory finalConfig = SaleConfig({
            pricePerToken: finalPricePerToken,
            agentAllocation: finalAgentAllocation,
            communityAllocation: finalCommunityAllocation,
            protocolAllocation: finalProtocolAllocation,
            startTime: config.startTime,
            endTime: config.endTime,
            maxTokensPerWallet: config.maxTokensPerWallet
        });

        _sales[agentId].tokenAddress = tokenAddress;
        _sales[agentId].config = finalConfig;
        _sales[agentId].tokensSold = 0;
        _sales[agentId].proceedsDistributed = false;
        _sales[agentId].isActive = true;

        emit SaleInitialized(
            agentId,
            tokenAddress,
            finalConfig.pricePerToken,
            totalTokensForSale,
            finalConfig.startTime,
            finalConfig.endTime
        );

        // Emit events if RLM recommendations were applied
        if (_hasRLMOptimalPrice(agentId)) {
            IRLMIntegration.PriceInfo memory optimalPrice = rlmIntegrationContract.getOptimalPrice(agentId);
            emit OptimalPriceApplied(agentId, optimalPrice.optimalPrice);
        }

        if (_hasRLMOptimalAllocation(agentId)) {
            IRLMIntegration.TokenAllocation memory optimalAllocation = rlmIntegrationContract.getOptimalTokenAllocation(agentId);
            emit OptimalAllocationApplied(
                agentId,
                optimalAllocation.operatorAllocation,
                optimalAllocation.communityAllocation,
                optimalAllocation.treasuryAllocation
            );
        }

        // Emit event if the agent is a living agent
        if (_isLivingAgent(agentId)) {
            emit LivingAgentSaleInitialized(agentId, tokenAddress);
        }
    }
    
    /**
     * @dev Internal function to apply RLM recommendations
     */
    function _applyRLMRecommendations(uint256 agentId, SaleConfig memory config) 
        internal view returns (uint256 pricePerToken, uint256 agentAllocation, uint256 communityAllocation, uint256 protocolAllocation) {
        
        if (address(rlmIntegrationContract) != address(0)) {
            IRLMIntegration.PriceInfo memory optimalPrice = rlmIntegrationContract.getOptimalPrice(agentId);
            if (optimalPrice.timestamp > 0) {
                pricePerToken = optimalPrice.optimalPrice;
            } else {
                pricePerToken = config.pricePerToken;
            }
            
            IRLMIntegration.TokenAllocation memory optimalAllocation = rlmIntegrationContract.getOptimalTokenAllocation(agentId);
            if (optimalAllocation.timestamp > 0) {
                agentAllocation = optimalAllocation.operatorAllocation;
                communityAllocation = optimalAllocation.communityAllocation;
                protocolAllocation = optimalAllocation.treasuryAllocation;
            } else {
                agentAllocation = config.agentAllocation;
                communityAllocation = config.communityAllocation;
                protocolAllocation = config.protocolAllocation;
            }
        } else {
            // If no RLM integration, use original config
            pricePerToken = config.pricePerToken;
            agentAllocation = config.agentAllocation;
            communityAllocation = config.communityAllocation;
            protocolAllocation = config.protocolAllocation;
        }
    }
    
    /**
     * @dev Internal function to check if RLM has optimal price for agent
     */
    function _hasRLMOptimalPrice(uint256 agentId) internal view returns (bool) {
        if (address(rlmIntegrationContract) != address(0)) {
            IRLMIntegration.PriceInfo memory optimalPrice = rlmIntegrationContract.getOptimalPrice(agentId);
            return optimalPrice.timestamp > 0;
        }
        return false;
    }
    
    /**
     * @dev Internal function to check if RLM has optimal allocation for agent
     */
    function _hasRLMOptimalAllocation(uint256 agentId) internal view returns (bool) {
        if (address(rlmIntegrationContract) != address(0)) {
            IRLMIntegration.TokenAllocation memory optimalAllocation = rlmIntegrationContract.getOptimalTokenAllocation(agentId);
            return optimalAllocation.timestamp > 0;
        }
        return false;
    }

    /**
     * @inheritdoc IAgentLaunchpad
     */
    function purchaseTokens(
        uint256 agentId,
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
    function distributeProceeds(uint256 agentId) external override onlyAgentOwner(agentId) {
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
            address agentOwner = IAgentTokenInternal(sale.tokenAddress).agentOwner();
            payable(agentOwner).transfer(agentAmount);
        }

        if (protocolAmount > 0) {
            payable(owner()).transfer(protocolAmount); // Send to protocol treasury (contract owner)
        }

        if (remainingAmount > 0) {
            // For now, sending to agent owner as treasury - could be configurable in future
            address agentOwner = IAgentTokenInternal(sale.tokenAddress).agentOwner();
            payable(agentOwner).transfer(remainingAmount);
        }

        sale.proceedsDistributed = true;

        emit SaleProceedsDistributed(
            agentId,
            IAgentTokenInternal(sale.tokenAddress).agentOwner(),
            owner(),
            agentAmount,
            protocolAmount
        );
    }

    /**
     * @inheritdoc IAgentLaunchpad
     */
    function getSaleConfig(uint256 agentId) external view override returns (SaleConfig memory) {
        return _sales[agentId].config;
    }

    /**
     * @dev Function to get sale information
     */
    function getSaleInfo(uint256 agentId) external view returns (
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
    function getPurchasedAmount(uint256 agentId, address buyer) external view returns (uint256) {
        return _sales[agentId].purchasedAmount[buyer];
    }

    /**
     * @dev Function to check if a sale has ended
     */
    function isSaleEnded(uint256 agentId) external view returns (bool) {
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

