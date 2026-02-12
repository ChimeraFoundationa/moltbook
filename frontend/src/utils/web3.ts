// utils/web3.ts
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
let moltbookProtocolContract: ethers.Contract | null = null;
let agentTokenContract: ethers.Contract | null = null;
let agentLaunchpadContract: ethers.Contract | null = null;
let revenueVaultContract: ethers.Contract | null = null;
let accessControlContract: ethers.Contract | null = null;
let rlmIntegrationContract: ethers.Contract | null = null;
let laeContract: ethers.Contract | null = null;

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