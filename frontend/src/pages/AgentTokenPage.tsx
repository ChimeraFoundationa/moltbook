import React, { useState, useEffect } from 'react';
import { useAccount, useSigner } from 'wagmi';
import { ethers } from 'ethers';

const AgentTokenPage = () => {
  const { address, isConnected } = useAccount();
  const [agentId, setAgentId] = useState('');
  const [tokenName, setTokenName] = useState('');
  const [tokenSymbol, setTokenSymbol] = useState('');
  const [initialSupply, setInitialSupply] = useState('');
  const [revenueSharing, setRevenueSharing] = useState(false);
  const [loading, setLoading] = useState(false);
  const [txStatus, setTxStatus] = useState<{success: boolean | null, message: string}>({success: null, message: ''});
  const [agentTokens, setAgentTokens] = useState<any[]>([]);

  // Mock data for demonstration
  useEffect(() => {
    setAgentTokens([
      { agentId: '12345', name: 'AI Assistant Token', symbol: 'AAT', supply: '1,000,000', revenueSharing: true },
      { agentId: '67890', name: 'ChatBot Coin', symbol: 'CBC', supply: '500,000', revenueSharing: false }
    ]);
  }, []);

  const handleCreateToken = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!isConnected) {
      setTxStatus({success: false, message: 'Please connect your wallet first'});
      return;
    }

    setLoading(true);
    setTxStatus({success: null, message: 'Creating token...'});

    try {
      // Simulate token creation
      await new Promise(resolve => setTimeout(resolve, 2000));
      
      setTxStatus({
        success: true,
        message: `Token created successfully!`
      });

      // Reset form
      setAgentId('');
      setTokenName('');
      setTokenSymbol('');
      setInitialSupply('');
      setRevenueSharing(false);
    } catch (error: any) {
      console.error('Error creating token:', error);
      setTxStatus({
        success: false,
        message: `Error creating token: ${error.message || error}`
      });
    } finally {
      setLoading(false);
    }
  };

  const handleToggleRevenueSharing = async (tokenId: string, currentStatus: boolean) => {
    if (!isConnected) {
      setTxStatus({success: false, message: 'Please connect your wallet first'});
      return;
    }

    setLoading(true);
    setTxStatus({success: null, message: 'Updating revenue sharing...'});

    try {
      // Simulate updating revenue sharing
      await new Promise(resolve => setTimeout(resolve, 1500));
      
      setTxStatus({
        success: true,
        message: `Revenue sharing updated successfully!`
      });

      // Update local state
      setAgentTokens(prev => prev.map(token => 
        token.agentId === tokenId 
          ? {...token, revenueSharing: !currentStatus} 
          : token
      ));
    } catch (error: any) {
      console.error('Error updating revenue sharing:', error);
      setTxStatus({
        success: false,
        message: `Error updating revenue sharing: ${error.message || error}`
      });
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="container">
      <h2>Agent Token Management</h2>
      <p>Create and manage tokens representing participation in your AI agent's economy.</p>
      
      <div className="card">
        <div className="card-header">
          <h5>Create New Agent Token</h5>
        </div>
        <div className="card-body">
          <form onSubmit={handleCreateToken}>
            <div className="mb-3">
              <label htmlFor="agentId" className="form-label">Agent ID</label>
              <input 
                type="text" 
                className="form-control" 
                id="agentId" 
                placeholder="Enter ERC-8004 Agent ID" 
                value={agentId}
                onChange={(e) => setAgentId(e.target.value)}
                required
              />
            </div>
            <div className="mb-3">
              <label htmlFor="tokenName" className="form-label">Token Name</label>
              <input 
                type="text" 
                className="form-control" 
                id="tokenName" 
                placeholder="Enter token name" 
                value={tokenName}
                onChange={(e) => setTokenName(e.target.value)}
                required
              />
            </div>
            <div className="mb-3">
              <label htmlFor="tokenSymbol" className="form-label">Token Symbol</label>
              <input 
                type="text" 
                className="form-control" 
                id="tokenSymbol" 
                placeholder="Enter token symbol" 
                value={tokenSymbol}
                onChange={(e) => setTokenSymbol(e.target.value)}
                required
              />
            </div>
            <div className="mb-3">
              <label htmlFor="initialSupply" className="form-label">Initial Supply</label>
              <input 
                type="number" 
                className="form-control" 
                id="initialSupply" 
                placeholder="Enter initial supply" 
                value={initialSupply}
                onChange={(e) => setInitialSupply(e.target.value)}
                required
              />
            </div>
            <div className="mb-3 form-check">
              <input 
                type="checkbox" 
                className="form-check-input" 
                id="revenueSharing" 
                checked={revenueSharing}
                onChange={(e) => setRevenueSharing(e.target.checked)}
              />
              <label className="form-check-label" htmlFor="revenueSharing">Enable Revenue Sharing</label>
            </div>
            <button 
              type="submit" 
              className="btn btn-primary" 
              disabled={loading || !isConnected}
            >
              {loading ? 'Creating...' : 'Create Token'}
            </button>
            {isConnected ? (
              <span className="ms-2 text-success">Connected: {address?.slice(0, 6)}...{address?.slice(-4)}</span>
            ) : (
              <span className="ms-2 text-danger">Please connect your wallet</span>
            )}
          </form>
          
          {txStatus.success !== null && (
            <div className={`alert mt-3 ${txStatus.success ? 'alert-success' : 'alert-danger'}`} role="alert">
              {txStatus.message}
            </div>
          )}
        </div>
      </div>
      
      <div className="mt-4">
        <h5>Your Agent Tokens</h5>
        <div className="table-responsive">
          <table className="table table-striped">
            <thead>
              <tr>
                <th>Agent ID</th>
                <th>Token Name</th>
                <th>Symbol</th>
                <th>Supply</th>
                <th>Revenue Sharing</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              {agentTokens.map((token, index) => (
                <tr key={index}>
                  <td>{token.agentId}</td>
                  <td>{token.name}</td>
                  <td>{token.symbol}</td>
                  <td>{token.supply}</td>
                  <td>
                    <span className={`badge ${token.revenueSharing ? 'bg-success' : 'bg-secondary'}`}>
                      {token.revenueSharing ? 'Enabled' : 'Disabled'}
                    </span>
                  </td>
                  <td>
                    <button 
                      className="btn btn-sm btn-outline-primary me-2"
                      onClick={() => console.log(`Viewing token ${token.agentId}`)}
                    >
                      View
                    </button>
                    <button 
                      className={`btn btn-sm ${token.revenueSharing ? 'btn-outline-warning' : 'btn-outline-success'}`}
                      onClick={() => handleToggleRevenueSharing(token.agentId, token.revenueSharing)}
                      disabled={loading}
                    >
                      {token.revenueSharing ? 'Disable' : 'Enable'}
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
};

export default AgentTokenPage;