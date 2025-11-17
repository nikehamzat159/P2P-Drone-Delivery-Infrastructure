# P2P Drone Delivery Infrastructure Smart Contract

A robust Clarity smart contract for managing decentralized peer-to-peer drone delivery services on the Stacks blockchain.

## Overview

This contract enables users to request drone deliveries, operators to register and manage their drone fleets, and automated payment processing with platform commission splitting. The system includes rating mechanisms, earnings tracking, and comprehensive error handling.

## Features

- **Drone Registration**: Operators can register drones with specified cargo capacity
- **Delivery Requests**: Users can request deliveries specifying receiver, distance, and payment amount
- **Delivery Acceptance**: Drone operators can accept pending delivery requests
- **Delivery Completion**: Operators confirm delivery completion and receive earnings
- **Rating System**: Users can rate completed deliveries (1-5 stars) with automatic average calculation
- **Earnings Tracking**: Automatic commission splitting (5% platform, 95% operator)
- **Platform Analytics**: Monitor total deliveries, earnings, and system statistics
- **Commission Management**: Admin controls to adjust platform commission (max 20%)
- **Input Validation**: All untrusted inputs validated before map operations

## Data Structures

### Drones Map
Stores drone operator information:
- `owner`: Principal address of the drone operator
- `capacity`: Maximum cargo capacity
- `available`: Availability status
- `rating`: Average delivery rating (0-5)
- `deliveries`: Total completed deliveries
- `earnings`: Accumulated operator earnings

### Deliveries Map
Tracks delivery requests and status:
- `id`: Unique delivery identifier
- `sender`: Customer requesting delivery
- `receiver`: Delivery recipient
- `drone-owner`: Assigned drone operator
- `amount`: Payment amount in microSTX
- `status`: Delivery state (pending, in-transit, completed)
- `distance`: Delivery distance in kilometers
- `rating`: Optional user rating (1-5)
- `timestamp`: Block height when created

### Operators Map
Stores operator performance data:
- `principal`: Operator's wallet address
- `total-earned`: Cumulative earnings
- `total-deliveries`: Completion count
- `rating`: Overall operator rating
- `active`: Operator status

## Public Functions

### Register Drone
```clarity
(register-drone (capacity uint))
