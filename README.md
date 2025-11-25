# fashionMark

A Clarity smart contract for the Stacks blockchain that registers unique fashion design blueprints as on-chain IP assets, enabling the detection of counterfeit designs by tracking and verifying registered design hashes.

## Overview

fashionMark provides a decentralized solution for fashion designers to protect their intellectual property by registering design blueprints on-chain. Each design is identified by a unique cryptographic hash, creating an immutable record of ownership and registration timestamp. This system enables designers to prove originality and detect potential knockoffs by comparing suspect designs against the registered database.

## Features

- **Decentralized IP Registration**: Register fashion design blueprints as immutable on-chain assets
- **Design Hash Verification**: Verify if a design hash is already registered in the system
- **Ownership Management**: Transfer design ownership between principals
- **Knockoff Detection**: Check if a suspect design matches any registered design hash
- **Comprehensive Metadata**: Store designer name, design name, description, category, and registration block
- **Owner Tracking**: Track all designs registered by a specific owner
- **Registration Timestamping**: Record the block height at which each design was registered
- **Category Classification**: Organize designs by category for better management

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Clarity Version**: 3
- **Epoch**: Latest
- **Contract Name**: fashionMark
- **Design Hash Format**: 32-byte buffer (buff 32)
- **Maximum Field Lengths**:
  - Designer Name: 100 ASCII characters
  - Design Name: 100 ASCII characters
  - Description: 500 UTF-8 characters
  - Category: 50 ASCII characters

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime and development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- Stacks wallet (for mainnet deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd fashionMark
```

2. Navigate to the contract directory:
```bash
cd fashionMark_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract installation:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Registering a Design

To register a new fashion design, call the `register-design` function with the following parameters:

```clarity
(contract-call? .fashionMark register-design
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef  ;; design-hash
    "Jane Designer"                                                        ;; designer-name
    "Summer Collection Floral Dress"                                       ;; design-name
    u"A lightweight summer dress with custom floral pattern"               ;; description
    "Dress"                                                                ;; category
)
```

### Transferring Design Ownership

Transfer a registered design to a new owner:

```clarity
(contract-call? .fashionMark transfer-design
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef  ;; design-hash
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7                          ;; new-owner
)
```

### Checking if a Design is Registered

Verify if a design hash exists in the registry:

```clarity
(contract-call? .fashionMark is-design-registered
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
)
```

### Detecting Knockoffs

Check if a suspect design matches a registered design:

```clarity
(contract-call? .fashionMark detect-knockoff
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
)
```

### Getting Design Information

Retrieve complete information about a registered design:

```clarity
(contract-call? .fashionMark get-design-info
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
)
```

## Contract Functions Documentation

### Public Functions

#### `register-design`

Registers a new fashion design in the registry.

**Parameters:**
- `design-hash` (buff 32): Unique cryptographic hash of the design
- `designer-name` (string-ascii 100): Name of the designer
- `design-name` (string-ascii 100): Name of the design
- `description` (string-utf8 500): Detailed description of the design
- `category` (string-ascii 50): Design category (e.g., "Dress", "Jacket", "Accessory")

**Returns:** `(ok true)` on success

**Errors:**
- `ERR-DESIGN-ALREADY-REGISTERED (u101)`: Design hash already exists in the registry

#### `transfer-design`

Transfers ownership of a registered design to a new owner.

**Parameters:**
- `design-hash` (buff 32): Hash of the design to transfer
- `new-owner` (principal): Address of the new owner

**Returns:** `(ok true)` on success

**Errors:**
- `ERR-DESIGN-NOT-FOUND (u102)`: Design hash not found in registry
- `ERR-NOT-AUTHORIZED (u100)`: Caller is not the current owner

### Read-Only Functions

#### `is-design-registered`

Checks if a design hash is registered.

**Parameters:**
- `design-hash` (buff 32): Hash to check

**Returns:** `bool` - true if registered, false otherwise

#### `get-design-info`

Retrieves complete information about a design.

**Parameters:**
- `design-hash` (buff 32): Hash of the design

**Returns:** `(optional { owner: principal, designer-name: string-ascii, design-name: string-ascii, description: string-utf8, registration-block: uint, category: string-ascii })`

#### `get-design-owner`

Gets the owner of a registered design.

**Parameters:**
- `design-hash` (buff 32): Hash of the design

**Returns:** `(optional principal)` - Owner address or none

#### `verify-ownership`

Verifies if a claimed owner is the actual owner of a design.

**Parameters:**
- `design-hash` (buff 32): Hash of the design
- `claimed-owner` (principal): Address to verify

**Returns:** `bool` - true if ownership is verified

#### `has-owner-registered-design`

Checks if a specific owner has registered a specific design.

**Parameters:**
- `owner` (principal): Owner address to check
- `design-hash` (buff 32): Design hash to verify

**Returns:** `bool` - true if the owner registered this design

#### `get-total-designs`

Returns the total number of registered designs.

**Returns:** `(ok uint)` - Total count of registered designs

#### `detect-knockoff`

Checks if a suspect design hash matches any registered design and returns details.

**Parameters:**
- `suspect-design-hash` (buff 32): Hash of the suspect design

**Returns:** `(ok { is-registered: bool, original-owner: principal, design-name: string-ascii, registration-block: uint })`

#### `get-registration-block`

Gets the block height at which a design was registered.

**Parameters:**
- `design-hash` (buff 32): Hash of the design

**Returns:** `(optional uint)` - Block height or none

#### `get-design-category`

Retrieves the category of a registered design.

**Parameters:**
- `design-hash` (buff 32): Hash of the design

**Returns:** `(optional string-ascii)` - Category or none

## Deployment Guide

### Local Development (Devnet)

1. Start the Clarinet console:
```bash
clarinet console
```

2. Deploy and interact with the contract in the REPL environment.

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply -p testnet
```

3. Verify the deployment and note the contract address.

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Ensure you have sufficient STX tokens for deployment fees

3. Deploy to mainnet:
```bash
clarinet deployments apply -p mainnet
```

4. Confirm the transaction and save the contract address

**Warning**: Mainnet deployments are permanent and immutable. Test thoroughly on devnet and testnet before deploying to mainnet.

## Security Notes

### Design Hash Generation

- Use a cryptographically secure hash function (e.g., SHA-256) to generate design hashes
- Include sufficient design details in the hash input to ensure uniqueness
- Keep the original design data secure; only the hash is stored on-chain
- Consider including a salt or timestamp in the hash input to prevent rainbow table attacks

### Best Practices

- **Verify Before Registration**: Always check if a design is already registered before attempting to register it
- **Secure Private Keys**: Protect your Stacks wallet private keys; they control design ownership
- **Ownership Transfers**: Only transfer designs to trusted addresses; transfers are immediate and irreversible
- **Design Hash Uniqueness**: Ensure design hashes are truly unique to your design to prevent collisions
- **Off-Chain Storage**: Store full design files off-chain (e.g., IPFS) and only register the hash on-chain

### Error Codes

- `ERR-NOT-AUTHORIZED (u100)`: Caller is not authorized to perform the action
- `ERR-DESIGN-ALREADY-REGISTERED (u101)`: Design hash is already registered
- `ERR-DESIGN-NOT-FOUND (u102)`: Design hash does not exist in the registry
- `ERR-INVALID-DESIGN-HASH (u103)`: Invalid design hash format
- `ERR-TRANSFER-NOT-ALLOWED (u104)`: Transfer operation not permitted

### Limitations

- Design hashes are permanent and cannot be deleted once registered
- Ownership transfers cannot be revoked after execution
- The contract does not validate the actual design content, only the hash
- No built-in dispute resolution mechanism; ownership is solely based on blockchain records

## License

Please refer to the LICENSE file in the repository for licensing information.

## Support and Contribution

For bug reports, feature requests, or contributions, please open an issue or pull request in the repository.

## Disclaimer

This smart contract is provided as-is without warranties. Users are responsible for ensuring the security of their private keys and the accuracy of their design registrations. Always conduct thorough testing before deploying to mainnet.
