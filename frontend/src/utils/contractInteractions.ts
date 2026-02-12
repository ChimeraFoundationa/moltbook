// utils/contractInteractions.ts
import { ethers } from 'ethers';

// Placeholder addresses - these should be replaced with actual deployed contract addresses
export const MOLTBOOK_PROTOCOL_ADDRESS = '0xYourMoltbookProtocolAddress';
export const AGENT_TOKEN_MODULE_ADDRESS = '0xYourAgentTokenModuleAddress';
export const AGENT_LAUNCHPAD_MODULE_ADDRESS = '0xYourAgentLaunchpadModuleAddress';
export const REVENUE_VAULT_MODULE_ADDRESS = '0xYourRevenueVaultModuleAddress';
export const ACCESS_CONTROL_MODULE_ADDRESS = '0xYourAccessControlModuleAddress';
export const RLM_INTEGRATION_MODULE_ADDRESS = '0xYourRLMIntegrationModuleAddress';
export const LAE_MODULE_ADDRESS = '0xYourLAEModuleAddress';

// ABI imports - these will be imported from the contracts directory
import MoltbookProtocolABI from '../contracts/MoltbookProtocol.json';
import AgentTokenABI from '../contracts/IAgentToken.json';
import AgentLaunchpadABI from '../contracts/IAgentLaunchpad.json';
import RevenueVaultABI from '../contracts/IRevenueVault.json';
import AccessControlABI from '../contracts/IAccessControl.json';
import RLMIntegrationABI from '../contracts/IRLMIntegration.json';
import LAEABI from '../contracts/ILivingAgentExtension.json';

// Initialize contract instances
export let moltbookProtocolContract: ethers.Contract | null = null;
export let agentTokenContract: ethers.Contract | null = null;
export let agentLaunchpadContract: ethers.Contract | null = null;
export let revenueVaultContract: ethers.Contract | null = null;
export let accessControlContract: ethers.Contract | null = null;
export let rlmIntegrationContract: ethers.Contract | null = null;
export let laeContract: ethers.Contract | null = null;

// Function to initialize contracts with provider/signer
export const initializeContracts = (signerOrProvider: ethers.Signer | ethers.providers.Provider) => {
  moltbookProtocolContract = new ethers.Contract(MOLTBOOK_PROTOCOL_ADDRESS, MoltbookProtocolABI, signerOrProvider);
  agentTokenContract = new ethers.Contract(AGENT_TOKEN_MODULE_ADDRESS, AgentTokenABI, signerOrProvider);
  agentLaunchpadContract = new ethers.Contract(AGENT_LAUNCHPAD_MODULE_ADDRESS, AgentLaunchpadABI, signerOrProvider);
  revenueVaultContract = new ethers.Contract(REVENUE_VAULT_MODULE_ADDRESS, RevenueVaultABI, signerOrProvider);
  accessControlContract = new ethers.Contract(ACCESS_CONTROL_MODULE_ADDRESS, AccessControlABI, signerOrProvider);
  rlmIntegrationContract = new ethers.Contract(RLM_INTEGRATION_MODULE_ADDRESS, RLMIntegrationABI, signerOrProvider);
  laeContract = new ethers.Contract(LAE_MODULE_ADDRESS, LAEABI, signerOrProvider);
  
  return {
    moltbookProtocol: moltbookProtocolContract,
    agentToken: agentTokenContract,
    agentLaunchpad: agentLaunchpadContract,
    revenueVault: revenueVaultContract,
    accessControl: accessControlContract,
    rlmIntegration: rlmIntegrationContract,
    lae: laeContract
  };
};

// Function to connect to MetaMask or other wallet
export const connectWallet = async (): Promise<{ address: string; signer: ethers.Signer } | null> => {
  if (typeof window !== 'undefined' && (window as any).ethereum) {
    try {
      // Request account access
      const accounts = await (window as any).ethereum.request({ method: 'eth_requestAccounts' });
      const address = accounts[0];
      
      // Create provider and signer
      const provider = new ethers.providers.Web3Provider((window as any).ethereum);
      const signer = provider.getSigner();
      
      // Initialize contracts with signer
      initializeContracts(signer);
      
      return { address, signer };
    } catch (error) {
      console.error('Error connecting to wallet:', error);
      return null;
    }
  } else {
    console.error('MetaMask not detected');
    return null;
  }
};

// Function to check if wallet is connected
export const isWalletConnected = async (): Promise<boolean> => {
  if (typeof window !== 'undefined' && (window as any).ethereum) {
    try {
      const accounts = await (window as any).ethereum.request({ method: 'eth_accounts' });
      return accounts.length > 0;
    } catch (error) {
      console.error('Error checking wallet connection:', error);
      return false;
    }
  }
  return false;
};

// Function to get current network
export const getCurrentNetwork = async (): Promise<string> => {
  if (typeof window !== 'undefined' && (window as any).ethereum) {
    try {
      const chainId = await (window as any).ethereum.request({ method: 'eth_chainId' });
      // Convert hex to decimal and map to network name
      const chainIdNum = parseInt(chainId, 16);
      
      switch (chainIdNum) {
        case 1: return 'Mainnet';
        case 5: return 'Goerli';
        case 11155111: return 'Sepolia';
        case 137: return 'Polygon';
        case 80001: return 'Polygon Mumbai';
        default: return `Unknown (${chainIdNum})`;
      }
    } catch (error) {
      console.error('Error getting network:', error);
      return 'Unknown';
    }
  }
  return 'Unknown';
};

// Agent Token Functions
export const createAgentToken = async (
  agentId: string,
  name: string,
  symbol: string,
  initialSupply: string,
  owner: string,
  signer: ethers.Signer
) => {
  try {
    // Initialize contracts with signer
    const contracts = initializeContracts(signer);
    
    // Call the createAgentToken function
    const tx = await contracts.agentToken.createAgentToken(
      agentId,
      name,
      symbol,
      ethers.utils.parseEther(initialSupply),
      owner
    );
    
    // Wait for transaction to be mined
    const receipt = await tx.wait();
    return receipt;
  } catch (error) {
    console.error('Error creating agent token:', error);
    throw error;
  }
};

export const getAgentToken = async (agentId: string) => {
  try {
    if (!agentTokenContract) {
      throw new Error('Agent token contract not initialized');
    }
    
    const tokenAddress = await agentTokenContract.getAgentToken(agentId);
    return tokenAddress;
  } catch (error) {
    console.error('Error getting agent token:', error);
    throw error;
  }
};

export const setRevenueSharing = async (
  agentId: string,
  enabled: boolean,
  signer: ethers.Signer
) => {
  try {
    const contracts = initializeContracts(signer);
    const tx = await contracts.agentToken.setRevenueSharing(agentId, enabled);
    const receipt = await tx.wait();
    return receipt;
  } catch (error) {
    console.error('Error setting revenue sharing:', error);
    throw error;
  }
};

// Agent Launchpad Functions
export const initializeSale = async (
  agentId: string,
  tokenAddress: string,
  saleConfig: {
    pricePerToken: string;
    maxTokensPerWallet: string;
    startTime: number;
    endTime: number;
    agentAllocation: number;
    communityAllocation: number;
    protocolAllocation: number;
  },
  signer: ethers.Signer
) => {
  try {
    const contracts = initializeContracts(signer);
    
    const config = {
      pricePerToken: ethers.utils.parseEther(saleConfig.pricePerToken),
      maxTokensPerWallet: ethers.utils.parseEther(saleConfig.maxTokensPerWallet),
      startTime: saleConfig.startTime,
      endTime: saleConfig.endTime,
      agentAllocation: saleConfig.agentAllocation,
      communityAllocation: saleConfig.communityAllocation,
      protocolAllocation: saleConfig.protocolAllocation
    };
    
    const tx = await contracts.agentLaunchpad.initializeSale(agentId, tokenAddress, config);
    const receipt = await tx.wait();
    return receipt;
  } catch (error) {
    console.error('Error initializing sale:', error);
    throw error;
  }
};

export const purchaseTokens = async (
  agentId: string,
  amount: string,
  value: string,
  signer: ethers.Signer
) => {
  try {
    const contracts = initializeContracts(signer);
    
    const tx = await contracts.agentLaunchpad.purchaseTokens(
      agentId,
      ethers.utils.parseEther(amount),
      { value: ethers.utils.parseEther(value) }
    );
    
    const receipt = await tx.wait();
    return receipt;
  } catch (error) {
    console.error('Error purchasing tokens:', error);
    throw error;
  }
};

// Revenue Vault Functions
export const depositRevenue = async (
  agentId: string,
  amount: string,
  signer: ethers.Signer
) => {
  try {
    const contracts = initializeContracts(signer);
    
    const tx = await contracts.revenueVault.depositRevenue(
      agentId,
      ethers.utils.parseEther(amount),
      { value: ethers.utils.parseEther(amount) }
    );
    
    const receipt = await tx.wait();
    return receipt;
  } catch (error) {
    console.error('Error depositing revenue:', error);
    throw error;
  }
};

export const distributeRevenue = async (
  agentId: string,
  signer: ethers.Signer
) => {
  try {
    const contracts = initializeContracts(signer);
    
    const tx = await contracts.revenueVault.distributeRevenue(agentId);
    const receipt = await tx.wait();
    return receipt;
  } catch (error) {
    console.error('Error distributing revenue:', error);
    throw error;
  }
};

export const updateDistributionShares = async (
  agentId: string,
  agentShare: number,
  treasuryShare: number,
  tokenHolderShare: number,
  signer: ethers.Signer
) => {
  try {
    const contracts = initializeContracts(signer);
    
    const tx = await contracts.revenueVault.updateDistributionShares(
      agentId,
      agentShare,
      treasuryShare,
      tokenHolderShare
    );
    
    const receipt = await tx.wait();
    return receipt;
  } catch (error) {
    console.error('Error updating distribution shares:', error);
    throw error;
  }
};

// Access Control Functions
export const setAccessRequirements = async (
  agentId: string,
  tokenAddress: string,
  minTokenBalance: string,
  signer: ethers.Signer
) => {
  try {
    const contracts = initializeContracts(signer);
    
    const tx = await contracts.accessControl.setAccessRequirements(
      agentId,
      tokenAddress,
      ethers.utils.parseEther(minTokenBalance)
    );
    
    const receipt = await tx.wait();
    return receipt;
  } catch (error) {
    console.error('Error setting access requirements:', error);
    throw error;
  }
};

export const hasAccess = async (agentId: string, account: string) => {
  try {
    if (!accessControlContract) {
      throw new Error('Access control contract not initialized');
    }
    
    const hasAccessResult = await accessControlContract.hasAccess(agentId, account);
    return hasAccessResult;
  } catch (error) {
    console.error('Error checking access:', error);
    throw error;
  }
};

// RLM Integration Functions
export const updateOptimalTokenAllocation = async (
  agentId: string,
  operatorAllocation: number,
  communityAllocation: number,
  treasuryAllocation: number,
  signer: ethers.Signer
) => {
  try {
    const contracts = initializeContracts(signer);
    
    const tx = await contracts.rlmIntegration.updateOptimalTokenAllocation(
      agentId,
      operatorAllocation,
      communityAllocation,
      treasuryAllocation
    );
    
    const receipt = await tx.wait();
    return receipt;
  } catch (error) {
    console.error('Error updating optimal token allocation:', error);
    throw error;
  }
};

export const updateOptimalPrice = async (
  agentId: string,
  optimalPrice: string,
  signer: ethers.Signer
) => {
  try {
    const contracts = initializeContracts(signer);
    
    const tx = await contracts.rlmIntegration.updateOptimalPrice(
      agentId,
      ethers.utils.parseEther(optimalPrice)
    );
    
    const receipt = await tx.wait();
    return receipt;
  } catch (error) {
    console.error('Error updating optimal price:', error);
    throw error;
  }
};

// LAE Integration Functions
export const initializeLivingAgent = async (
  agentId: string,
  stateContract: string,
  cognitionURI: string,
  memoryURI: string,
  interactionTypes: string[],
  signer: ethers.Signer
) => {
  try {
    const contracts = initializeContracts(signer);
    
    const tx = await contracts.lae.initializeAgent(
      agentId,
      stateContract,
      cognitionURI,
      memoryURI,
      interactionTypes
    );
    
    const receipt = await tx.wait();
    return receipt;
  } catch (error) {
    console.error('Error initializing living agent:', error);
    throw error;
  }
};

export const updateLivingAgentState = async (
  agentId: string,
  newState: string,
  signer: ethers.Signer
) => {
  try {
    const contracts = initializeContracts(signer);
    
    const tx = await contracts.lae.updateState(
      agentId,
      ethers.utils.toUtf8Bytes(newState)
    );
    
    const receipt = await tx.wait();
    return receipt;
  } catch (error) {
    console.error('Error updating living agent state:', error);
    throw error;
  }
};

export const interactWithLivingAgent = async (
  agentId: string,
  input: string,
  signer: ethers.Signer
) => {
  try {
    const contracts = initializeContracts(signer);
    
    const result = await contracts.lae.interact(
      agentId,
      ethers.utils.toUtf8Bytes(input)
    );
    
    return ethers.utils.toUtf8String(result);
  } catch (error) {
    console.error('Error interacting with living agent:', error);
    throw error;
  }
};