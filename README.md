RescueNet is a blockchain-based emergency response coordination system that provides real-time ambulance tracking and emergency management on the Stacks blockchain. This smart contract system enables transparent, immutable tracking of emergency vehicles, incident management, and resource allocation for emergency services.

## Features

### Core Functionality
- **Ambulance Registration**: Register ambulances with unique identifiers, locations, and status
- **Real-time Status Updates**: Track ambulance availability, location, and current assignments
- **Emergency Incident Management**: Create, assign, and track emergency incidents
- **Response Coordination**: Automatically assign nearest available ambulances to incidents
- **Performance Analytics**: Track response times and service metrics
- **Hospital Integration**: Manage hospital capacity and ambulance routing

### Key Capabilities
- Ambulance fleet management with real-time status tracking
- Emergency incident creation and priority-based assignment
- Geolocation-based ambulance dispatch optimization
- Hospital capacity monitoring and routing
- Response time tracking and analytics
- Emergency service provider authentication
- Incident resolution and reporting

## Smart Contract Architecture

The RescueNet system consists of a single comprehensive smart contract:

- **ambulance-tracker.clar**: Main contract handling all ambulance tracking, incident management, and emergency coordination functionality

## Data Structures

### Ambulance Record
- Unique ambulance ID
- Current location (coordinates)
- Status (available, dispatched, busy, maintenance)
- Equipment level and capabilities
- Assigned incident (if any)
- Last update timestamp

### Emergency Incident
- Incident ID and priority level
- Location coordinates
- Type of emergency
- Creation timestamp
- Assigned ambulance
- Status (pending, dispatched, in-progress, resolved)
- Response time metrics

### Hospital Information
- Hospital ID and location
- Capacity status
- Specialization capabilities
- Current patient load

## Usage

### For Emergency Service Providers
1. Register ambulances in the system
2. Update ambulance locations and status in real-time
3. Create emergency incidents with location and priority
4. Monitor response times and fleet performance

### For Ambulance Crews
1. Update current status and location
2. Accept incident assignments
3. Report arrival and transport status
4. Complete incident resolution

### For Emergency Dispatchers
1. Monitor all available ambulances
2. Create and assign emergency incidents
3. Track response times and performance metrics
4. Coordinate with hospitals for patient routing

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks blockchain development environment

### Installation
```bash
# Clone and navigate to project
cd RescueNet

# Check contract syntax
clarinet check

# Run tests
clarinet test

# Deploy to testnet
clarinet deploy --testnet
```

### Contract Deployment
The contract can be deployed on Stacks testnet or mainnet using Clarinet's deployment tools.

## API Reference

### Public Functions
- `register-ambulance`: Register a new ambulance
- `update-ambulance-status`: Update ambulance location and status
- `create-emergency-incident`: Report new emergency
- `assign-ambulance-to-incident`: Dispatch ambulance to emergency
- `update-incident-status`: Track incident progress
- `register-hospital`: Add hospital to network
- `get-nearest-ambulance`: Find closest available ambulance

### Read-Only Functions
- `get-ambulance-info`: Retrieve ambulance details
- `get-incident-details`: Get emergency incident information
- `get-ambulances-by-status`: Filter ambulances by availability
- `get-active-incidents`: List pending emergencies
- `calculate-response-time`: Measure emergency response performance

## Security Features

- Authentication for emergency service providers
- Immutable incident logging
- Transparent response time tracking
- Secure ambulance status updates
- Protected hospital information

## Contributing

This project is designed for emergency services coordination and public safety improvement. Contributions should focus on:

- Enhanced location tracking accuracy
- Improved dispatch algorithms
- Better hospital integration
- Performance optimization
- Security enhancements

## License

This project is designed for public safety and emergency services coordination.

## Support

For emergency services integration and deployment assistance, please refer to the Stacks blockchain documentation and Clarinet development guides.

# RescueNet - Blockchain Evacuation Coordination System

RescueNet is a decentralized crisis response DAO (Decentralized Autonomous Organization) built on the Stacks blockchain. It provides a transparent, efficient system for coordinating emergency evacuations and disaster response efforts.

## Overview

RescueNet enables communities to:
- Declare and manage emergency situations
- Coordinate evacuation efforts through decentralized governance
- Allocate resources transparently during crisis situations
- Track and verify rescue operations
- Maintain accountability through blockchain immutability

## Key Features

### Emergency Management
- **Emergency Declaration**: Authorized coordinators can declare emergency situations
- **Severity Levels**: Support for different emergency severity levels (Low, Medium, High, Critical)
- **Status Tracking**: Real-time tracking of emergency status and resolution

### Resource Coordination
- **Resource Registration**: Register available rescue resources (vehicles, shelters, supplies)
- **Resource Allocation**: Transparent allocation of resources to emergency situations
- **Capacity Management**: Track resource capacity and availability

### DAO Governance
- **Coordinator Management**: Add/remove emergency coordinators through governance
- **Voting System**: Democratic decision-making for critical operations
- **Proposal System**: Submit and vote on emergency response proposals

### Evacuation Tracking
- **Evacuation Registration**: Register individuals/families for evacuation
- **Priority System**: Manage evacuation priorities based on vulnerability
- **Status Updates**: Track evacuation progress and completion

## Smart Contract Architecture

The RescueNet system consists of a single, comprehensive smart contract (`rescue-net.clar`) that handles:

- Emergency declaration and management
- Resource registration and allocation
- DAO governance and voting
- Evacuation coordination and tracking
- Access control and permissions

## Getting Started

### Prerequisites
- Clarinet CLI tool installed
- Stacks wallet for interaction
- Node.js for running tests

### Installation
```bash
git clone <repository-url>
cd RescueNet
clarinet check
```

### Testing
```bash
clarinet test
```

## Usage

### For Emergency Coordinators
1. Declare emergencies when crisis situations arise
2. Allocate resources to emergency situations
3. Update emergency status as situations evolve

### For Resource Providers
1. Register available resources (vehicles, shelters, supplies)
2. Update resource availability and capacity
3. Respond to resource allocation requests

### For Community Members
1. Register for evacuation assistance when needed
2. Vote on DAO proposals
3. Track emergency situations in your area

## Contract Functions

### Emergency Management
- `declare-emergency`: Declare a new emergency situation
- `update-emergency-status`: Update the status of an existing emergency
- `get-emergency`: Retrieve emergency details

### Resource Management
- `register-resource`: Register a new rescue resource
- `allocate-resource`: Allocate resource to an emergency
- `update-resource-status`: Update resource availability

### DAO Operations
- `add-coordinator`: Add a new emergency coordinator
- `remove-coordinator`: Remove an existing coordinator
- `submit-proposal`: Submit a governance proposal
- `vote-on-proposal`: Vote on active proposals

### Evacuation Services
- `register-for-evacuation`: Register for evacuation assistance
- `update-evacuation-status`: Update evacuation progress
- `get-evacuation-details`: Retrieve evacuation information

## Security Features

- **Multi-signature requirements** for critical operations
- **Role-based access control** for different user types
- **Emergency override mechanisms** for urgent situations
- **Transparent audit trails** for all operations

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests with `clarinet test`
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Emergency Contact

In case of actual emergencies, always contact local emergency services first (911, 112, etc.). RescueNet is a coordination tool and does not replace official emergency response systems.

## Roadmap

- [ ] Integration with IoT sensors for automatic emergency detection
- [ ] Mobile app for easier access during emergencies
- [ ] Integration with existing emergency management systems
- [ ] Multi-language support for global adoption
- [ ] AI-powered resource optimization algorithms