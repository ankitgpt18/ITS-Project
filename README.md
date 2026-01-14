# Intelligent Traffic System

A blockchain-based traffic violation management system for autonomous vehicles with integrated speed detection capabilities.

## Overview

This project combines smart contract technology with computer vision to create an automated traffic violation detection and management system. The system records violations, issues chalans, and manages payments through blockchain technology.

## Components

### Smart Contract
- **AutonomousVehicleTrafficViolation.sol**: Solidity smart contract for managing traffic violations
- Handles vehicle registration, violation recording, chalan issuance, and fine payments
- Supports multiple violation types including speeding, red light violations, wrong lane usage, and more
- Implements authority management and dispute resolution mechanisms

### Speed Detection Module
- Computer vision-based speed detection system
- Real-time vehicle tracking and speed calculation
- Integration with smart contract for automated violation recording

## Features

- Vehicle registration and management
- Automated violation detection and recording
- Smart chalan generation with dynamic fine calculation
- Blockchain-based payment processing
- Authority access control
- Dispute resolution system
- Evidence storage using IPFS hashes

## Violation Types

- Speeding
- Red light violation
- Wrong lane usage
- Illegal parking
- No entry violation
- Overloading
- Signal violation
- Lane cutting

## Technical Stack

- Solidity ^0.8.19
- Ethereum blockchain
- Computer vision for speed detection
- IPFS for evidence storage

## Getting Started

### Prerequisites
- Ethereum wallet
- Solidity compiler
- Node.js and npm (for deployment scripts)

### Deployment
1. Compile the smart contract
2. Deploy to your preferred Ethereum network
3. Configure authority addresses
4. Set up speed detection module

## Usage

### For Authorities
- Register vehicles
- Record violations
- Issue chalans
- Manage disputes

### For Vehicle Owners
- View violations and chalans
- Pay fines
- Dispute chalans

## License

MIT License
