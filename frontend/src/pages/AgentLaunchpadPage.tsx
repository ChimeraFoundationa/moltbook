import React, { useState, useEffect } from 'react';
import { useAccount } from 'wagmi';

const AgentLaunchpadPage = () => {
  const { address, isConnected } = useAccount();
  const [agentId, setAgentId] = useState('');
  const [tokenAddress, setTokenAddress] = useState('');
  const [pricePerToken, setPricePerToken] = useState('');
  const [maxTokensPerWallet, setMaxTokensPerWallet] = useState('');
  const [startTime, setStartTime] = useState('');
  const [endTime, setEndTime] = useState('');
  const [agentAllocation, setAgentAllocation] = useState('');
  const [communityAllocation, setCommunityAllocation] = useState('');
  const [protocolAllocation, setProtocolAllocation] = useState('');
  const [loading, setLoading] = useState(false);
  const [txStatus, setTxStatus] = useState<{success: boolean | null, message: string}>({success: null, message: ''});
  const [activeSales, setActiveSales] = useState<any[]>([]);

  // Mock data for demonstration
  useEffect(() => {
    setActiveSales([
      { 
        agentId: '12345', 
        token: 'AAT', 
        price: '0.01 ETH', 
        startTime: '2023-05-01 10:00', 
        endTime: '2023-05-31 10:00', 
        status: 'Active',
        totalTokensForSale: '100000'
      },
      { 
        agentId: '67890', 
        token: 'CBC', 
        price: '0.005 ETH', 
        startTime: '2023-06-01 10:00', 
        endTime: '2023-06-30 10:00', 
        status: 'Upcoming',
        totalTokensForSale: '50000'
      }
    ]);
  }, []);

  const handleInitializeSale = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!isConnected) {
      setTxStatus({success: false, message: 'Please connect your wallet first'});
      return;
    }

    setLoading(true);
    setTxStatus({success: null, message: 'Initializing sale...'});

    try {
      // Simulate sale initialization
      await new Promise(resolve => setTimeout(resolve, 2000));

      setTxStatus({
        success: true,
        message: `Sale initialized successfully!`
      });

      // Reset form
      setAgentId('');
      setTokenAddress('');
      setPricePerToken('');
      setMaxTokensPerWallet('');
      setStartTime('');
      setEndTime('');
      setAgentAllocation('');
      setCommunityAllocation('');
      setProtocolAllocation('');
    } catch (error: any) {
      console.error('Error initializing sale:', error);
      setTxStatus({
        success: false,
        message: `Error initializing sale: ${error.message || error}`
      });
    } finally {
      setLoading(false);
    }
  };

  const handlePurchaseTokens = async (sale: any) => {
    if (!isConnected) {
      setTxStatus({success: false, message: 'Please connect your wallet first'});
      return;
    }

    setLoading(true);
    setTxStatus({success: null, message: 'Purchasing tokens...'});

    try {
      // Simulate token purchase
      await new Promise(resolve => setTimeout(resolve, 1500));

      setTxStatus({
        success: true,
        message: `Tokens purchased successfully!`
      });
    } catch (error: any) {
      console.error('Error purchasing tokens:', error);
      setTxStatus({
        success: false,
        message: `Error purchasing tokens: ${error.message || error}`
      });
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="container">
      <h2>Agent Launchpad</h2>
      <p>Initialize token sales and bootstrap your agent's token economy.</p>
      
      <div className="card">
        <div className="card-header">
          <h5>Initialize New Token Sale</h5>
        </div>
        <div className="card-body">
          <form onSubmit={handleInitializeSale}>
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
              <label htmlFor="tokenAddress" className="form-label">Token Address</label>
              <input 
                type="text" 
                className="form-control" 
                id="tokenAddress" 
                placeholder="Enter token contract address" 
                value={tokenAddress}
                onChange={(e) => setTokenAddress(e.target.value)}
                required
              />
            </div>
            <div className="row">
              <div className="col-md-6">
                <div className="mb-3">
                  <label htmlFor="pricePerToken" className="form-label">Price Per Token (ETH)</label>
                  <input 
                    type="number" 
                    step="any" 
                    className="form-control" 
                    id="pricePerToken" 
                    placeholder="0.01" 
                    value={pricePerToken}
                    onChange={(e) => setPricePerToken(e.target.value)}
                    required
                  />
                </div>
              </div>
              <div className="col-md-6">
                <div className="mb-3">
                  <label htmlFor="maxTokensPerWallet" className="form-label">Max Tokens Per Wallet</label>
                  <input 
                    type="number" 
                    className="form-control" 
                    id="maxTokensPerWallet" 
                    placeholder="100" 
                    value={maxTokensPerWallet}
                    onChange={(e) => setMaxTokensPerWallet(e.target.value)}
                    required
                  />
                </div>
              </div>
            </div>
            <div className="row">
              <div className="col-md-6">
                <div className="mb-3">
                  <label htmlFor="startTime" className="form-label">Start Time</label>
                  <input 
                    type="datetime-local" 
                    className="form-control" 
                    id="startTime" 
                    value={startTime}
                    onChange={(e) => setStartTime(e.target.value)}
                    required
                  />
                </div>
              </div>
              <div className="col-md-6">
                <div className="mb-3">
                  <label htmlFor="endTime" className="form-label">End Time</label>
                  <input 
                    type="datetime-local" 
                    className="form-control" 
                    id="endTime" 
                    value={endTime}
                    onChange={(e) => setEndTime(e.target.value)}
                    required
                  />
                </div>
              </div>
            </div>
            <div className="row">
              <div className="col-md-4">
                <div className="mb-3">
                  <label htmlFor="agentAllocation" className="form-label">Agent Allocation (%)</label>
                  <input 
                    type="number" 
                    className="form-control" 
                    id="agentAllocation" 
                    placeholder="20" 
                    value={agentAllocation}
                    onChange={(e) => setAgentAllocation(e.target.value)}
                    required
                  />
                </div>
              </div>
              <div className="col-md-4">
                <div className="mb-3">
                  <label htmlFor="communityAllocation" className="form-label">Community Allocation (%)</label>
                  <input 
                    type="number" 
                    className="form-control" 
                    id="communityAllocation" 
                    placeholder="70" 
                    value={communityAllocation}
                    onChange={(e) => setCommunityAllocation(e.target.value)}
                    required
                  />
                </div>
              </div>
              <div className="col-md-4">
                <div className="mb-3">
                  <label htmlFor="protocolAllocation" className="form-label">Protocol Allocation (%)</label>
                  <input 
                    type="number" 
                    className="form-control" 
                    id="protocolAllocation" 
                    placeholder="10" 
                    value={protocolAllocation}
                    onChange={(e) => setProtocolAllocation(e.target.value)}
                    required
                  />
                </div>
              </div>
            </div>
            <button 
              type="submit" 
              className="btn btn-primary" 
              disabled={loading || !isConnected}
            >
              {loading ? 'Initializing...' : 'Initialize Sale'}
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
        <h5>Active Sales</h5>
        <div className="table-responsive">
          <table className="table table-striped">
            <thead>
              <tr>
                <th>Agent ID</th>
                <th>Token</th>
                <th>Price</th>
                <th>Start Time</th>
                <th>End Time</th>
                <th>Status</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              {activeSales.map((sale, index) => (
                <tr key={index}>
                  <td>{sale.agentId}</td>
                  <td>{sale.token}</td>
                  <td>{sale.price}</td>
                  <td>{sale.startTime}</td>
                  <td>{sale.endTime}</td>
                  <td>
                    <span className={`badge ${
                      sale.status === 'Active' ? 'bg-success' : 
                      sale.status === 'Upcoming' ? 'bg-warning' : 'bg-secondary'
                    }`}>
                      {sale.status}
                    </span>
                  </td>
                  <td>
                    <button 
                      className="btn btn-sm btn-outline-primary me-2"
                      onClick={() => console.log(`Viewing sale for ${sale.agentId}`)}
                    >
                      View
                    </button>
                    <button 
                      className="btn btn-sm btn-outline-success"
                      onClick={() => handlePurchaseTokens(sale)}
                      disabled={loading || sale.status !== 'Active'}
                    >
                      {sale.status === 'Active' ? 'Buy Tokens' : 'Not Available'}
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

export default AgentLaunchpadPage;