import React, { useState, useEffect } from 'react';
import { useAccount } from 'wagmi';

const LAEIntegrationPage = () => {
  const { address, isConnected } = useAccount();
  const [agentId, setAgentId] = useState('');
  const [stateContract, setStateContract] = useState('');
  const [cognitionURI, setCognitionURI] = useState('');
  const [memoryURI, setMemoryURI] = useState('');
  const [interactionTypes, setInteractionTypes] = useState('');
  const [updateAgentId, setUpdateAgentId] = useState('');
  const [newState, setNewState] = useState('');
  const [interactAgentId, setInteractAgentId] = useState('');
  const [interactionInput, setInteractionInput] = useState('');
  const [interactionOutput, setInteractionOutput] = useState('');
  const [loading, setLoading] = useState(false);
  const [txStatus, setTxStatus] = useState<{success: boolean | null, message: string}>({success: null, message: ''});
  const [livingAgents, setLivingAgents] = useState<any[]>([]);

  // Mock data for demonstration
  useEffect(() => {
    setLivingAgents([
      { 
        agentId: '12345', 
        stateContract: '0x123...abc', 
        cognitionURI: 'ipfs://cognition-data', 
        memoryURI: 'ipfs://memory-data', 
        interactionTypes: 'chat,query,execute', 
        lastUpdated: '2023-05-15 14:30' 
      },
      { 
        agentId: '67890', 
        stateContract: '0x456...def', 
        cognitionURI: 'ipfs://cog-data-2', 
        memoryURI: 'ipfs://mem-data-2', 
        interactionTypes: 'chat,analyze', 
        lastUpdated: '2023-06-10 09:15' 
      }
    ]);
  }, []);

  const handleInitializeLivingAgent = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!isConnected) {
      setTxStatus({success: false, message: 'Please connect your wallet first'});
      return;
    }

    setLoading(true);
    setTxStatus({success: null, message: 'Initializing living agent...'});

    try {
      // Simulate initializing living agent
      await new Promise(resolve => setTimeout(resolve, 2000));

      setTxStatus({
        success: true,
        message: `Living agent initialized successfully!`
      });

      // Reset form
      setAgentId('');
      setStateContract('');
      setCognitionURI('');
      setMemoryURI('');
      setInteractionTypes('');
    } catch (error: any) {
      console.error('Error initializing living agent:', error);
      setTxStatus({
        success: false,
        message: `Error initializing living agent: ${error.message || error}`
      });
    } finally {
      setLoading(false);
    }
  };

  const handleUpdateState = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!isConnected) {
      setTxStatus({success: false, message: 'Please connect your wallet first'});
      return;
    }

    setLoading(true);
    setTxStatus({success: null, message: 'Updating living agent state...'});

    try {
      // Simulate updating living agent state
      await new Promise(resolve => setTimeout(resolve, 1500));

      setTxStatus({
        success: true,
        message: `Living agent state updated successfully!`
      });

      // Reset form
      setUpdateAgentId('');
      setNewState('');
    } catch (error: any) {
      console.error('Error updating living agent state:', error);
      setTxStatus({
        success: false,
        message: `Error updating living agent state: ${error.message || error}`
      });
    } finally {
      setLoading(false);
    }
  };

  const handleInteract = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!isConnected) {
      setTxStatus({success: false, message: 'Please connect your wallet first'});
      return;
    }

    setLoading(true);
    setTxStatus({success: null, message: 'Interacting with living agent...'});

    try {
      // Simulate interaction with living agent
      await new Promise(resolve => setTimeout(resolve, 1500));

      // Mock response
      const mockResponse = `Response to: ${interactionInput.substring(0, 20)}...`;
      setInteractionOutput(mockResponse);

      setTxStatus({
        success: true,
        message: 'Interaction completed successfully!'
      });
    } catch (error: any) {
      console.error('Error interacting with living agent:', error);
      setTxStatus({
        success: false,
        message: `Error interacting with living agent: ${error.message || error}`
      });
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="container">
      <h2>LAE Integration</h2>
      <p>Implement Living Agent Extension for persistent agent capabilities.</p>
      
      <div className="card">
        <div className="card-header">
          <h5>Initialize Living Agent</h5>
        </div>
        <div className="card-body">
          <form onSubmit={handleInitializeLivingAgent}>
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
              <label htmlFor="stateContract" className="form-label">State Contract Address</label>
              <input 
                type="text" 
                className="form-control" 
                id="stateContract" 
                placeholder="Enter state contract address" 
                value={stateContract}
                onChange={(e) => setStateContract(e.target.value)}
                required
              />
            </div>
            <div className="mb-3">
              <label htmlFor="cognitionURI" className="form-label">Cognition URI</label>
              <input 
                type="text" 
                className="form-control" 
                id="cognitionURI" 
                placeholder="Enter URI for cognition system" 
                value={cognitionURI}
                onChange={(e) => setCognitionURI(e.target.value)}
                required
              />
            </div>
            <div className="mb-3">
              <label htmlFor="memoryURI" className="form-label">Memory URI</label>
              <input 
                type="text" 
                className="form-control" 
                id="memoryURI" 
                placeholder="Enter URI for memory system" 
                value={memoryURI}
                onChange={(e) => setMemoryURI(e.target.value)}
                required
              />
            </div>
            <div className="mb-3">
              <label htmlFor="interactionTypes" className="form-label">Supported Interaction Types</label>
              <textarea 
                className="form-control" 
                id="interactionTypes" 
                rows={3} 
                placeholder="Enter supported interaction types (comma separated)"
                value={interactionTypes}
                onChange={(e) => setInteractionTypes(e.target.value)}
                required
              ></textarea>
            </div>
            <button 
              type="submit" 
              className="btn btn-primary" 
              disabled={loading || !isConnected}
            >
              {loading ? 'Initializing...' : 'Initialize Living Agent'}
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
      
      <div className="row mt-4">
        <div className="col-md-6">
          <div className="card">
            <div className="card-header">
              <h5>Update Living Agent State</h5>
            </div>
            <div className="card-body">
              <form onSubmit={handleUpdateState}>
                <div className="mb-3">
                  <label htmlFor="updateAgentId" className="form-label">Agent ID</label>
                  <input 
                    type="text" 
                    className="form-control" 
                    id="updateAgentId" 
                    placeholder="Enter ERC-8004 Agent ID" 
                    value={updateAgentId}
                    onChange={(e) => setUpdateAgentId(e.target.value)}
                    required
                  />
                </div>
                <div className="mb-3">
                  <label htmlFor="newState" className="form-label">New State</label>
                  <textarea 
                    className="form-control" 
                    id="newState" 
                    rows={4} 
                    placeholder="Enter new state data..."
                    value={newState}
                    onChange={(e) => setNewState(e.target.value)}
                    required
                  ></textarea>
                </div>
                <button 
                  type="submit" 
                  className="btn btn-primary" 
                  disabled={loading || !isConnected}
                >
                  {loading ? 'Updating...' : 'Update State'}
                </button>
              </form>
            </div>
          </div>
        </div>
        
        <div className="col-md-6">
          <div className="card">
            <div className="card-header">
              <h5>Interact with Living Agent</h5>
            </div>
            <div className="card-body">
              <form onSubmit={handleInteract}>
                <div className="mb-3">
                  <label htmlFor="interactAgentId" className="form-label">Agent ID</label>
                  <input 
                    type="text" 
                    className="form-control" 
                    id="interactAgentId" 
                    placeholder="Enter ERC-8004 Agent ID" 
                    value={interactAgentId}
                    onChange={(e) => setInteractAgentId(e.target.value)}
                    required
                  />
                </div>
                <div className="mb-3">
                  <label htmlFor="interactionInput" className="form-label">Input Data</label>
                  <textarea 
                    className="form-control" 
                    id="interactionInput" 
                    rows={4} 
                    placeholder="Enter interaction input..."
                    value={interactionInput}
                    onChange={(e) => setInteractionInput(e.target.value)}
                    required
                  ></textarea>
                </div>
                <button 
                  type="submit" 
                  className="btn btn-primary" 
                  disabled={loading || !isConnected}
                >
                  {loading ? 'Interacting...' : 'Perform Interaction'}
                </button>
              </form>
              
              {interactionOutput && (
                <div className="mt-3">
                  <h6>Interaction Output:</h6>
                  <div className="alert alert-info">
                    {interactionOutput}
                  </div>
                </div>
              )}
            </div>
          </div>
        </div>
      </div>
      
      <div className="mt-4">
        <h5>Living Agent Information</h5>
        <div className="table-responsive">
          <table className="table table-striped">
            <thead>
              <tr>
                <th>Agent ID</th>
                <th>State Contract</th>
                <th>Cognition URI</th>
                <th>Memory URI</th>
                <th>Interaction Types</th>
                <th>Last Updated</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              {livingAgents.map((agent, index) => (
                <tr key={index}>
                  <td>{agent.agentId}</td>
                  <td>{agent.stateContract}</td>
                  <td>{agent.cognitionURI}</td>
                  <td>{agent.memoryURI}</td>
                  <td>{agent.interactionTypes}</td>
                  <td>{agent.lastUpdated}</td>
                  <td>
                    <button 
                      className="btn btn-sm btn-outline-primary me-2"
                      onClick={() => console.log(`Viewing agent ${agent.agentId}`)}
                    >
                      View
                    </button>
                    <button 
                      className="btn btn-sm btn-outline-secondary"
                      onClick={() => console.log(`Updating agent ${agent.agentId}`)}
                    >
                      Update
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

export default LAEIntegrationPage;