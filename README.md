# Mocha-Mesh

A service mesh implementation with a chocolatey layer of policies built on Stacks blockchain using Clarity smart contracts.

## Overview

Mocha-Mesh is a decentralized service mesh solution that provides secure, policy-driven communication between microservices. By leveraging blockchain technology, Mocha-Mesh ensures transparency, immutability, and trust in service-to-service interactions.

## Description

Service mesh with a chocolatey layer of policies - Mocha-Mesh brings the rich, layered functionality of modern service mesh architectures to the blockchain space. Just like how mocha combines the best of chocolate and coffee, this project combines the best of service mesh patterns with blockchain-based policy enforcement.

## Core Features

### 🔒 Mutual TLS (mTLS) Management
- Zero-configuration certificate rotation
- Automated certificate lifecycle management
- Sweet, seamless security without the complexity
- Decentralized certificate authority on-chain

### 🌐 Intelligent Traffic Management
- Sticky session support for consistent routing
- Layered traffic shaping capabilities
- Traffic shadowing for safe deployments
- Dynamic routing rules based on policies

## Smart Contracts

Mocha-Mesh consists of two primary smart contracts:

### 1. cocoa-mtls
**Purpose**: Adds sweet mutual TLS with zero-config cert rotation

The `cocoa-mtls` contract manages certificate lifecycle and mTLS policies:
- Certificate registration and validation
- Automatic rotation scheduling
- Identity verification for services
- Trust chain management

### 2. whipped-routing
**Purpose**: Sticky, layered traffic shaping and shadowing

The `whipped-routing` contract handles all routing and traffic management:
- Service registration and discovery
- Route configuration and updates
- Traffic splitting and mirroring
- Session affinity management

## Architecture

```
┌─────────────────────────────────────────────┐
│           Mocha-Mesh Service Mesh           │
├─────────────────────────────────────────────┤
│                                             │
│  ┌──────────────┐      ┌─────────────────┐ │
│  │  cocoa-mtls  │      │ whipped-routing │ │
│  │              │      │                 │ │
│  │ • Certs      │      │ • Routes        │ │
│  │ • Identity   │      │ • Traffic       │ │
│  │ • Rotation   │      │ • Shadowing     │ │
│  └──────────────┘      └─────────────────┘ │
│                                             │
└─────────────────────────────────────────────┘
          ↓                    ↓
    Services with            Routing
    mTLS enabled            Policies
```

## Technology Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Version Control**: Git/GitHub

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (for testing)
- Git

### Installation

1. Clone the repository:
```bash
git clone https://github.com/kasimbala376-art/Mocha-Mesh.git
cd Mocha-Mesh
```

2. Install dependencies:
```bash
npm install
```

3. Check contracts:
```bash
clarinet check
```

### Development

Run tests:
```bash
npm test
```

Check contract syntax:
```bash
clarinet check
```

Start local development environment:
```bash
clarinet console
```

## Contract Details

### cocoa-mtls Contract

**Key Functions:**
- `register-certificate`: Register a new service certificate
- `rotate-certificate`: Perform certificate rotation
- `verify-identity`: Verify service identity
- `get-certificate-status`: Check certificate validity

### whipped-routing Contract

**Key Functions:**
- `register-service`: Register a new service endpoint
- `configure-route`: Set up routing rules
- `enable-shadowing`: Configure traffic mirroring
- `get-route-config`: Retrieve routing configuration

## Use Cases

1. **Microservices Security**: Ensure all service-to-service communication is encrypted and authenticated
2. **Zero-Trust Architecture**: Implement identity-based access control at the mesh level
3. **Safe Deployments**: Use traffic shadowing to test new versions without risk
4. **Compliance**: Maintain immutable audit logs of all mesh policies and changes

## Benefits

- **Decentralized**: No single point of failure or control
- **Transparent**: All policies and configurations are on-chain and auditable
- **Automated**: Zero-config certificate rotation and policy enforcement
- **Flexible**: Layered traffic management for complex deployment scenarios

## Roadmap

- [x] Basic mTLS certificate management
- [x] Route configuration system
- [ ] Advanced traffic splitting algorithms
- [ ] Integration with popular service mesh data planes
- [ ] Metrics and observability features
- [ ] Multi-chain support

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is open source and available under the MIT License.

## Contact

- GitHub: [@kasimbala376-art](https://github.com/kasimbala376-art)
- Project Link: [https://github.com/kasimbala376-art/Mocha-Mesh](https://github.com/kasimbala376-art/Mocha-Mesh)

## Acknowledgments

- Stacks blockchain community
- Clarinet development team
- Service mesh architecture pioneers

---

Built with ☕🍫 by the Mocha-Mesh team
