import React, { useState, useEffect } from 'react';
import { useAccount } from 'wagmi';

const AccessControlPage = () => {
  const { address, isConnected } = useAccount();
  const [agentId, setAgentId] = useState('');
  const [tokenAddress, setTokenAddress] = useState('');
  const [minTokenBalance, setMinTokenBalance] = useState('');
  const [checkAgentId, setCheckAgentId] = useState('');
  const [checkAccount, setCheckAccount] = useState('');
  const [accessStatus, setAccessStatus] = useState<{result: boolean | null, loading: boolean}>({result: null, loading: false});
  const [loading, setLoading] = useState(false);
  const [txStatus, setTxStatus] = useState<{success: boolean | null, message: string}>({success: null, message: ''});
  const [accessRequirements, setAccessRequirements] = useState<any[]>([]);

  // Mock data for demonstration
  useEffect(() => {
    setAccessRequirements([
      { agentId: '12345', token: 'AAT', minBalance: '10', status: 'Active' },
      { agentId: '67890', token: 'CBC', minBalance: '5', status: 'Active' }
    ]);
  }, []);

  const handleSetAccessRequirements = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!isConnected) {
      setTxStatus({success: false, message: 'Please connect your wallet first'});
      return;
    }

    setLoading(true);
    setTxStatus({success: null, message: 'Setting access requirements...'});

    try {
      // Simulate setting access requirements
      await new Promise(resolve => setTimeout(resolve, 2000));

      setTxStatus({
        success: true,
        message: `Access requirements set successfully!`
      });

      // Reset form
      setAgentId('');
      setTokenAddress('');
      setMinTokenBalance('');
    } catch (error: any) {
      console.error('Error setting access requirements:', error);
      setTxStatus({
        success: false,
        message: `Error setting access requirements: ${error.message || error}`
      });
    } finally {
      setLoading(false);
    }
  };

  const handleCheckAccess = async (e: React.FormEvent) => {
    e.preventDefault();
    setAccessStatus({result: null, loading: true});

    try {
      // Simulate checking access
      await new Promise(resolve => setTimeout(resolve, 1500));
      
      // Mock result - randomly decide access status
      const result = Math.random() > 0.5;
      setAccessStatus({result, loading: false});
    } catch (error: any) {
      console.error('Error checking access:', error);
      setAccessStatus({result: false, loading: false});
    }
  };

  return (
    <div className="container">
      <h2>Access Control</h2>
      <p>Set token-gated access to your agent's services.</p>
      
      <div className="card">
        <div className="card-header">
          <h5>Configure Access Requirements</h5>
        </div>
        <div className="card-body">
          <form onSubmit={handleSetAccessRequirements}>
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
              <label htmlFor="tokenAddress" className="form-label">Required Token Address</label>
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
            <div className="mb-3">
              <label htmlFor="minTokenBalance" className="form-label">Minimum Token Balance</label>
              <input 
                type="number" 
                className="form-control" 
                id="minTokenBalance" 
                placeholder="10" 
                value={minTokenBalance}
                onChange={(e) => setMinTokenBalance(e.target.value)}
                required
              />
            </div>
            <button 
              type="submit" 
              className="btn btn-primary" 
              disabled={loading || !isConnected}
            >
              {loading ? 'Setting...' : 'Set Access Requirements'}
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
        <h5>Current Access Requirements</h5>
        <div className="table-responsive">
          <table className="table table-striped">
            <thead>
              <tr>
                <th>Agent ID</th>
                <th>Required Token</th>
                <th>Min Balance</th>
                <th>Verification Status</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              {accessRequirements.map((req, index) => (
                <tr key={index}>
                  <td>{req.agentId}</td>
                  <td>{req.token}</td>
                  <td>{req.minBalance}</td>
                  <td>
                    <span className={`badge ${req.status === 'Active' ? 'bg-success' : 'bg-secondary'}`}>
                      {req.status}
                    </span>
                  </td>
                  <td>
                    <button 
                      className="btn btn-sm btn-outline-primary me-2"
                      onClick={() => console.log(`Viewing requirements for ${req.agentId}`)}
                    >
                      View
                    </button>
                    <button 
                      className="btn btn-sm btn-outline-secondary"
                      onClick={() => console.log(`Editing requirements for ${req.agentId}`)}
                    >
                      Edit
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
      
      <div className="mt-4">
        <h5>Check Access</h5>
        <div className="card">
          <div className="card-body">
            <form onSubmit={handleCheckAccess}>
              <div className="row">
                <div className="col-md-4">
                  <div className="mb-3">
                    <label htmlFor="checkAgentId" className="form-label">Agent ID</label>
                    <input 
                      type="text" 
                      className="form-control" 
                      id="checkAgentId" 
                      placeholder="Enter Agent ID" 
                      value={checkAgentId}
                      onChange={(e) => setCheckAgentId(e.target.value)}
                      required
                    />
                  </div>
                </div>
                <div className="col-md-4">
                  <div className="mb-3">
                    <label htmlFor="checkAccount" className="form-label">Account Address</label>
                    <input 
                      type="text" 
                      className="form-control" 
                      id="checkAccount" 
                      placeholder="Enter Account Address" 
                      value={checkAccount}
                      onChange={(e) => setCheckAccount(e.target.value)}
                      required
                    />
                  </div>
                </div>
                <div className="col-md-4">
                  <div className="mb-3">
                    <label className="form-label">&nbsp;</label>
                    <div>
                      <button 
                        type="submit" 
                        className="btn btn-primary" 
                        disabled={accessStatus.loading}
                      >
                        {accessStatus.loading ? 'Checking...' : 'Check Access'}
                      </button>
                    </div>
                  </div>
                </div>
              </div>
            </form>
            {accessStatus.result !== null && (
              <div className={`alert mt-3 ${accessStatus.result ? 'alert-success' : 'alert-danger'}`} role="alert">
                {accessStatus.result ? 'Access granted!' : 'Access denied!'}
              </div>
            )}
            {accessStatus.result === null && !accessStatus.loading && (
              <div className="alert alert-info mt-3" role="alert">
                Access status will appear here after checking...
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  );
};

export default AccessControlPage;