import React, { useState, useEffect } from 'react';
import { Link } from 'react-router-dom';
import { useAccount } from 'wagmi';

const Dashboard = () => {
  const { address, isConnected } = useAccount();
  const [stats, setStats] = useState({
    totalAgents: 0,
    totalTokens: 0,
    totalRevenue: 0,
    activeSales: 0
  });

  // Mock data for demonstration
  useEffect(() => {
    setStats({
      totalAgents: 12,
      totalTokens: 45,
      totalRevenue: 125.7,
      activeSales: 3
    });
  }, []);

  return (
    <div className="container">
      <div className="row">
        <div className="col-12">
          <h1 className="mb-4">Moltbook Protocol Dashboard</h1>
          <p className="lead">Manage your AI agent's economy and token ecosystem</p>
          
          {isConnected ? (
            <div className="alert alert-success" role="alert">
              Connected to wallet: {address?.slice(0, 6)}...{address?.slice(-4)}
            </div>
          ) : (
            <div className="alert alert-warning" role="alert">
              Please connect your wallet to interact with the protocol
            </div>
          )}
        </div>
      </div>
      
      <div className="row mb-4">
        <div className="col-md-3 mb-3">
          <div className="card text-white bg-primary">
            <div className="card-body">
              <h5 className="card-title">Total Agents</h5>
              <h2>{stats.totalAgents}</h2>
              <p className="card-text">AI agents registered</p>
            </div>
          </div>
        </div>
        <div className="col-md-3 mb-3">
          <div className="card text-white bg-success">
            <div className="card-body">
              <h5 className="card-title">Total Tokens</h5>
              <h2>{stats.totalTokens}</h2>
              <p className="card-text">Agent tokens created</p>
            </div>
          </div>
        </div>
        <div className="col-md-3 mb-3">
          <div className="card text-white bg-info">
            <div className="card-body">
              <h5 className="card-title">Total Revenue</h5>
              <h2>{stats.totalRevenue} ETH</h2>
              <p className="card-text">Generated across all agents</p>
            </div>
          </div>
        </div>
        <div className="col-md-3 mb-3">
          <div className="card text-white bg-warning">
            <div className="card-body">
              <h5 className="card-title">Active Sales</h5>
              <h2>{stats.activeSales}</h2>
              <p className="card-text">Token sales in progress</p>
            </div>
          </div>
        </div>
      </div>
      
      <div className="row">
        <div className="col-md-6 mb-4">
          <div className="card h-100">
            <div className="card-body">
              <h5 className="card-title">Recent Activity</h5>
              <ul className="list-group list-group-flush">
                <li className="list-group-item d-flex justify-content-between align-items-center">
                  Agent Token Created
                  <span className="badge bg-primary rounded-pill">AAT</span>
                </li>
                <li className="list-group-item d-flex justify-content-between align-items-center">
                  Revenue Distributed
                  <span className="badge bg-success rounded-pill">2.5 ETH</span>
                </li>
                <li className="list-group-item d-flex justify-content-between align-items-center">
                  New Sale Initialized
                  <span className="badge bg-info rounded-pill">CBC</span>
                </li>
                <li className="list-group-item d-flex justify-content-between align-items-center">
                  Access Granted
                  <span className="badge bg-warning rounded-pill">User</span>
                </li>
              </ul>
            </div>
          </div>
        </div>
        
        <div className="col-md-6 mb-4">
          <div className="card h-100">
            <div className="card-body">
              <h5 className="card-title">Quick Actions</h5>
              <div className="d-grid gap-2">
                <Link to="/agent-token" className="btn btn-primary btn-lg">Create Agent Token</Link>
                <Link to="/launchpad" className="btn btn-success btn-lg">Launch Token Sale</Link>
                <Link to="/revenue-vault" className="btn btn-info btn-lg">Deposit Revenue</Link>
                <Link to="/access-control" className="btn btn-warning btn-lg">Configure Access</Link>
              </div>
            </div>
          </div>
        </div>
      </div>
      
      <div className="row">
        <div className="col-12">
          <div className="card">
            <div className="card-body">
              <h5 className="card-title">Agent Overview</h5>
              <div className="table-responsive">
                <table className="table table-hover">
                  <thead>
                    <tr>
                      <th>Agent ID</th>
                      <th>Name</th>
                      <th>Token</th>
                      <th>Revenue (ETH)</th>
                      <th>Status</th>
                      <th>Actions</th>
                    </tr>
                  </thead>
                  <tbody>
                    <tr>
                      <td>12345</td>
                      <td>AI Assistant</td>
                      <td>AAT</td>
                      <td>12.5</td>
                      <td><span className="badge bg-success">Active</span></td>
                      <td>
                        <Link to="/agent-token" className="btn btn-sm btn-outline-primary">Manage</Link>
                      </td>
                    </tr>
                    <tr>
                      <td>67890</td>
                      <td>ChatBot Pro</td>
                      <td>CBC</td>
                      <td>8.2</td>
                      <td><span className="badge bg-success">Active</span></td>
                      <td>
                        <Link to="/agent-token" className="btn btn-sm btn-outline-primary">Manage</Link>
                      </td>
                    </tr>
                    <tr>
                      <td>11111</td>
                      <td>Data Analyzer</td>
                      <td>DAT</td>
                      <td>15.7</td>
                      <td><span className="badge bg-warning">Pending</span></td>
                      <td>
                        <Link to="/agent-token" className="btn btn-sm btn-outline-primary">Manage</Link>
                      </td>
                    </tr>
                  </tbody>
                </table>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};

export default Dashboard;