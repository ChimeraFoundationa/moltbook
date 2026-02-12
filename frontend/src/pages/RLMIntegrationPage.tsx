import React, { useState, useEffect } from 'react';
import { useAccount } from 'wagmi';

const RLMIntegrationPage = () => {
  const { address, isConnected } = useAccount();
  const [agentId, setAgentId] = useState('');
  const [operatorAllocation, setOperatorAllocation] = useState('');
  const [communityAllocation, setCommunityAllocation] = useState('');
  const [treasuryAllocation, setTreasuryAllocation] = useState('');
  const [optimalPrice, setOptimalPrice] = useState('');
  const [riskScore, setRiskScore] = useState('');
  const [recommendation, setRecommendation] = useState('');
  const [operatorShare, setOperatorShare] = useState('');
  const [treasuryShare, setTreasuryShare] = useState('');
  const [tokenHolderShare, setTokenHolderShare] = useState('');
  const [loading, setLoading] = useState(false);
  const [txStatus, setTxStatus] = useState<{success: boolean | null, message: string}>({success: null, message: ''});
  const [rlmRecommendations, setRlmRecommendations] = useState<any[]>([]);

  // Mock data for demonstration
  useEffect(() => {
    setRlmRecommendations([
      { 
        agentId: '12345', 
        tokenAllocation: '20/70/10', 
        optimalPrice: '0.015 ETH', 
        riskScore: 'Low (25)', 
        revenueDistribution: '50/30/20', 
        lastUpdated: '2023-05-15 14:30' 
      },
      { 
        agentId: '67890', 
        tokenAllocation: '15/75/10', 
        optimalPrice: '0.008 ETH', 
        riskScore: 'Medium (65)', 
        revenueDistribution: '60/25/15', 
        lastUpdated: '2023-06-10 09:15' 
      }
    ]);
  }, []);

  const handleUpdateTokenAllocation = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!isConnected) {
      setTxStatus({success: false, message: 'Please connect your wallet first'});
      return;
    }

    setLoading(true);
    setTxStatus({success: null, message: 'Updating token allocation...'});

    try {
      // Simulate updating token allocation
      await new Promise(resolve => setTimeout(resolve, 2000));

      setTxStatus({
        success: true,
        message: `Token allocation updated successfully!`
      });

      // Reset form
      setAgentId('');
      setOperatorAllocation('');
      setCommunityAllocation('');
      setTreasuryAllocation('');
    } catch (error: any) {
      console.error('Error updating token allocation:', error);
      setTxStatus({
        success: false,
        message: `Error updating token allocation: ${error.message || error}`
      });
    } finally {
      setLoading(false);
    }
  };

  const handleUpdatePrice = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!isConnected) {
      setTxStatus({success: false, message: 'Please connect your wallet first'});
      return;
    }

    setLoading(true);
    setTxStatus({success: null, message: 'Updating optimal price...'});

    try {
      // Simulate updating optimal price
      await new Promise(resolve => setTimeout(resolve, 1500));

      setTxStatus({
        success: true,
        message: `Optimal price updated successfully!`
      });

      // Reset form
      setAgentId('');
      setOptimalPrice('');
    } catch (error: any) {
      console.error('Error updating optimal price:', error);
      setTxStatus({
        success: false,
        message: `Error updating optimal price: ${error.message || error}`
      });
    } finally {
      setLoading(false);
    }
  };

  const handleUpdateRiskAssessment = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!isConnected) {
      setTxStatus({success: false, message: 'Please connect your wallet first'});
      return;
    }

    setLoading(true);
    setTxStatus({success: null, message: 'Updating risk assessment...'});

    try {
      // Simulate updating risk assessment
      await new Promise(resolve => setTimeout(resolve, 1500));

      setTxStatus({
        success: true,
        message: `Risk assessment updated successfully!`
      });

      // Reset form
      setAgentId('');
      setRiskScore('');
      setRecommendation('');
    } catch (error: any) {
      console.error('Error updating risk assessment:', error);
      setTxStatus({
        success: false,
        message: `Error updating risk assessment: ${error.message || error}`
      });
    } finally {
      setLoading(false);
    }
  };

  const handleUpdateRevenueDistribution = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!isConnected) {
      setTxStatus({success: false, message: 'Please connect your wallet first'});
      return;
    }

    setLoading(true);
    setTxStatus({success: null, message: 'Updating revenue distribution ratio...'});

    try {
      // Simulate updating revenue distribution ratio
      await new Promise(resolve => setTimeout(resolve, 1500));

      setTxStatus({
        success: true,
        message: `Revenue distribution ratio updated successfully!`
      });

      // Reset form
      setAgentId('');
      setOperatorShare('');
      setTreasuryShare('');
      setTokenHolderShare('');
    } catch (error: any) {
      console.error('Error updating revenue distribution ratio:', error);
      setTxStatus({
        success: false,
        message: `Error updating revenue distribution ratio: ${error.message || error}`
      });
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="container">
      <h2>RLM Integration</h2>
      <p>Integrate Recursive Language Models for intelligent decision-making and tokenomics optimization.</p>
      
      <div className="row">
        <div className="col-md-6">
          <div className="card">
            <div className="card-header">
              <h5>Update Optimal Token Allocation</h5>
            </div>
            <div className="card-body">
              <form onSubmit={handleUpdateTokenAllocation}>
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
                <div className="row">
                  <div className="col-md-4">
                    <div className="mb-3">
                      <label htmlFor="operatorAllocation" className="form-label">Operator Allocation (%)</label>
                      <input 
                        type="number" 
                        className="form-control" 
                        id="operatorAllocation" 
                        placeholder="20" 
                        value={operatorAllocation}
                        onChange={(e) => setOperatorAllocation(e.target.value)}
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
                      <label htmlFor="treasuryAllocation" className="form-label">Treasury Allocation (%)</label>
                      <input 
                        type="number" 
                        className="form-control" 
                        id="treasuryAllocation" 
                        placeholder="10" 
                        value={treasuryAllocation}
                        onChange={(e) => setTreasuryAllocation(e.target.value)}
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
                  {loading ? 'Updating...' : 'Update Allocation'}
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
        </div>
        
        <div className="col-md-6">
          <div className="card">
            <div className="card-header">
              <h5>Update Optimal Price</h5>
            </div>
            <div className="card-body">
              <form onSubmit={handleUpdatePrice}>
                <div className="mb-3">
                  <label htmlFor="priceAgentId" className="form-label">Agent ID</label>
                  <input 
                    type="text" 
                    className="form-control" 
                    id="priceAgentId" 
                    placeholder="Enter ERC-8004 Agent ID" 
                    value={agentId}
                    onChange={(e) => setAgentId(e.target.value)}
                    required
                  />
                </div>
                <div className="mb-3">
                  <label htmlFor="optimalPrice" className="form-label">Optimal Price (ETH)</label>
                  <input 
                    type="number" 
                    step="any" 
                    className="form-control" 
                    id="optimalPrice" 
                    placeholder="0.01" 
                    value={optimalPrice}
                    onChange={(e) => setOptimalPrice(e.target.value)}
                    required
                  />
                </div>
                <button 
                  type="submit" 
                  className="btn btn-primary" 
                  disabled={loading || !isConnected}
                >
                  {loading ? 'Updating...' : 'Update Price'}
                </button>
              </form>
            </div>
          </div>
        </div>
      </div>
      
      <div className="row mt-4">
        <div className="col-md-6">
          <div className="card">
            <div className="card-header">
              <h5>Update Risk Assessment</h5>
            </div>
            <div className="card-body">
              <form onSubmit={handleUpdateRiskAssessment}>
                <div className="mb-3">
                  <label htmlFor="riskAgentId" className="form-label">Agent ID</label>
                  <input 
                    type="text" 
                    className="form-control" 
                    id="riskAgentId" 
                    placeholder="Enter ERC-8004 Agent ID" 
                    value={agentId}
                    onChange={(e) => setAgentId(e.target.value)}
                    required
                  />
                </div>
                <div className="mb-3">
                  <label htmlFor="riskScore" className="form-label">Risk Score (0-100)</label>
                  <input 
                    type="number" 
                    className="form-control" 
                    id="riskScore" 
                    placeholder="75" 
                    value={riskScore}
                    onChange={(e) => setRiskScore(e.target.value)}
                    required
                  />
                </div>
                <div className="mb-3">
                  <label htmlFor="recommendation" className="form-label">Recommendation</label>
                  <textarea 
                    className="form-control" 
                    id="recommendation" 
                    rows={3} 
                    placeholder="Enter RLM recommendation..."
                    value={recommendation}
                    onChange={(e) => setRecommendation(e.target.value)}
                    required
                  ></textarea>
                </div>
                <button 
                  type="submit" 
                  className="btn btn-primary" 
                  disabled={loading || !isConnected}
                >
                  {loading ? 'Updating...' : 'Update Risk Assessment'}
                </button>
              </form>
            </div>
          </div>
        </div>
        
        <div className="col-md-6">
          <div className="card">
            <div className="card-header">
              <h5>Update Revenue Distribution Ratio</h5>
            </div>
            <div className="card-body">
              <form onSubmit={handleUpdateRevenueDistribution}>
                <div className="mb-3">
                  <label htmlFor="distAgentId" className="form-label">Agent ID</label>
                  <input 
                    type="text" 
                    className="form-control" 
                    id="distAgentId" 
                    placeholder="Enter ERC-8004 Agent ID" 
                    value={agentId}
                    onChange={(e) => setAgentId(e.target.value)}
                    required
                  />
                </div>
                <div className="row">
                  <div className="col-md-4">
                    <div className="mb-3">
                      <label htmlFor="operatorShare" className="form-label">Operator Share (%)</label>
                      <input 
                        type="number" 
                        className="form-control" 
                        id="operatorShare" 
                        placeholder="50" 
                        value={operatorShare}
                        onChange={(e) => setOperatorShare(e.target.value)}
                        required
                      />
                    </div>
                  </div>
                  <div className="col-md-4">
                    <div className="mb-3">
                      <label htmlFor="treasuryShare" className="form-label">Treasury Share (%)</label>
                      <input 
                        type="number" 
                        className="form-control" 
                        id="treasuryShare" 
                        placeholder="30" 
                        value={treasuryShare}
                        onChange={(e) => setTreasuryShare(e.target.value)}
                        required
                      />
                    </div>
                  </div>
                  <div className="col-md-4">
                    <div className="mb-3">
                      <label htmlFor="tokenHolderShare" className="form-label">Token Holder Share (%)</label>
                      <input 
                        type="number" 
                        className="form-control" 
                        id="tokenHolderShare" 
                        placeholder="20" 
                        value={tokenHolderShare}
                        onChange={(e) => setTokenHolderShare(e.target.value)}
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
                  {loading ? 'Updating...' : 'Update Distribution Ratio'}
                </button>
              </form>
            </div>
          </div>
        </div>
      </div>
      
      <div className="mt-4">
        <h5>RLM Recommendations</h5>
        <div className="table-responsive">
          <table className="table table-striped">
            <thead>
              <tr>
                <th>Agent ID</th>
                <th>Token Allocation</th>
                <th>Optimal Price</th>
                <th>Risk Score</th>
                <th>Revenue Distribution</th>
                <th>Last Updated</th>
              </tr>
            </thead>
            <tbody>
              {rlmRecommendations.map((rec, index) => (
                <tr key={index}>
                  <td>{rec.agentId}</td>
                  <td>{rec.tokenAllocation}</td>
                  <td>{rec.optimalPrice}</td>
                  <td>
                    {rec.riskScore.includes('Low') ? (
                      <span className="badge bg-success">{rec.riskScore}</span>
                    ) : rec.riskScore.includes('Medium') ? (
                      <span className="badge bg-warning">{rec.riskScore}</span>
                    ) : (
                      <span className="badge bg-danger">{rec.riskScore}</span>
                    )}
                  </td>
                  <td>{rec.revenueDistribution}</td>
                  <td>{rec.lastUpdated}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
};

export default RLMIntegrationPage;