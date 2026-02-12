import React from 'react';
import { BrowserRouter as Router, Routes, Route, Navigate } from 'react-router-dom';
import { WagmiProvider, createConfig, configureChains } from 'wagmi';
import { mainnet, polygon, optimism, arbitrum } from 'wagmi/chains';
import { publicProvider } from 'wagmi';
import { getDefaultWallets, RainbowKitProvider } from '@rainbow-me/rainbowkit';
import '@rainbow-me/rainbowkit/styles.css';

import Navbar from './components/Navbar';
import Dashboard from './pages/Dashboard';
import AgentTokenPage from './pages/AgentTokenPage';
import AgentLaunchpadPage from './pages/AgentLaunchpadPage';
import RevenueVaultPage from './pages/RevenueVaultPage';
import AccessControlPage from './pages/AccessControlPage';
import RLMIntegrationPage from './pages/RLMIntegrationPage';
import LAEIntegrationPage from './pages/LAEIntegrationPage';

// Configure chains & providers with the public provider.
const { chains, publicClient } = configureChains(
  [mainnet, polygon, optimism, arbitrum],
  [publicProvider()]
);

const { connectors } = getDefaultWallets({
  appName: 'Moltbook Protocol',
  projectId: 'YOUR_PROJECT_ID', // Replace with your WalletConnect project ID
  chains,
});

const config = createConfig({
  autoConnect: true,
  connectors,
  publicClient,
});

function App() {
  return (
    <WagmiProvider config={config}>
      <RainbowKitProvider>
        <Router>
          <div className="App">
            <Navbar />
            <div className="container-fluid mt-4">
              <Routes>
                <Route path="/" element={<Dashboard />} />
                <Route path="/dashboard" element={<Dashboard />} />
                <Route path="/agent-token" element={<AgentTokenPage />} />
                <Route path="/launchpad" element={<AgentLaunchpadPage />} />
                <Route path="/revenue-vault" element={<RevenueVaultPage />} />
                <Route path="/access-control" element={<AccessControlPage />} />
                <Route path="/rlm-integration" element={<RLMIntegrationPage />} />
                <Route path="/lae-integration" element={<LAEIntegrationPage />} />
                <Route path="*" element={<Navigate to="/" replace />} />
              </Routes>
            </div>
          </div>
        </Router>
      </RainbowKitProvider>
    </WagmiProvider>
  );
}

export default App;