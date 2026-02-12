import React from 'react';
import { Link } from 'react-router-dom';
import { ConnectButton } from '@rainbow-me/rainbowkit';

const Navbar = () => {
  return (
    <nav className="navbar navbar-expand-lg navbar-dark bg-primary">
      <div className="container-fluid">
        <Link className="navbar-brand" to="/">Moltbook Protocol</Link>
        <button className="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav" aria-controls="navbarNav" aria-expanded="false" aria-label="Toggle navigation">
          <span className="navbar-toggler-icon"></span>
        </button>
        <div className="collapse navbar-collapse" id="navbarNav">
          <ul className="navbar-nav me-auto mb-2 mb-lg-0">
            <li className="nav-item">
              <Link className="nav-link" to="/dashboard">Dashboard</Link>
            </li>
            <li className="nav-item dropdown">
              <a className="nav-link dropdown-toggle" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">
                Agent Management
              </a>
              <ul className="dropdown-menu">
                <li><Link className="dropdown-item" to="/agent-token">Agent Token</Link></li>
                <li><Link className="dropdown-item" to="/launchpad">Launchpad</Link></li>
                <li><Link className="dropdown-item" to="/revenue-vault">Revenue Vault</Link></li>
                <li><Link className="dropdown-item" to="/access-control">Access Control</Link></li>
              </ul>
            </li>
            <li className="nav-item dropdown">
              <a className="nav-link dropdown-toggle" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">
                AI Integration
              </a>
              <ul className="dropdown-menu">
                <li><Link className="dropdown-item" to="/rlm-integration">RLM Integration</Link></li>
                <li><Link className="dropdown-item" to="/lae-integration">LAE Integration</Link></li>
              </ul>
            </li>
          </ul>
          <div className="d-flex">
            <ConnectButton />
          </div>
        </div>
      </div>
    </nav>
  );
};

export default Navbar;