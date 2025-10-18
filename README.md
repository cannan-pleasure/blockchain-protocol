# Blockchain Protocol IP Registry

A decentralized intellectual property registry smart contract for blockchain consensus mechanisms and protocol innovation, built on the Stacks blockchain using Clarity.

## Overview

The Blockchain Protocol IP Registry provides a transparent, immutable system for registering and managing intellectual property rights related to blockchain protocols, consensus mechanisms, and related innovations. This smart contract enables creators to establish provable ownership, transfer rights, and maintain a permanent record of their blockchain protocol contributions.

## Features

- **IP Registration**: Register blockchain protocols with detailed metadata including protocol name, type, and consensus mechanism
- **Ownership Management**: Transfer IP ownership between principals with full audit trail
- **Metadata Tracking**: Store technical documentation hashes, GitHub repositories, and patent status
- **Protocol Name Protection**: Prevent duplicate protocol name registrations
- **Active Status Control**: Activate or deactivate IP registrations while maintaining historical records
- **Transparent Lookup**: Query IP details by ID, protocol name, or owner
- **License Type Support**: Specify and track license types for registered IP

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 2)
- **Epoch**: 2.5
- **Contract Name**: blockchain-protocol
- **Version**: 1.0.0

### Data Structures

#### IP Registry Entry
```clarity
{
  owner: principal,
  protocol-name: (string-ascii 100),
  description: (string-utf8 500),
  protocol-type: (string-ascii 50),
  consensus-mechanism: (string-ascii 100),
  timestamp: uint,
  active: bool
}
```

#### IP Metadata
```clarity
{
  license-type: (string-ascii 50),
  technical-paper-hash: (optional (buff 32)),
  github-repository: (optional (string-ascii 200)),
  patent-pending: bool
}
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime and development tool
- [Stacks CLI](https://docs.stacks.co/docs/stacks-cli) - For deployment to testnet/mainnet

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd blockchain-protocol
```

2. Navigate to the contract directory:
```bash
cd blockchain-protocol_contract
```

3. Verify the installation:
```bash
clarinet check
```

4. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Registering a New Protocol IP

```clarity
(contract-call? .blockchain-protocol register-ip
  "ProofOfStake2.0"
  u"Advanced proof-of-stake consensus with improved finality guarantees"
  "Consensus"
  "Proof of Stake with BFT"
  "MIT")
```

### Updating IP Metadata

```clarity
(contract-call? .blockchain-protocol update-metadata
  u1
  (some 0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)
  (some "https://github.com/example/pos2.0")
  true)
```

### Transferring IP Ownership

```clarity
(contract-call? .blockchain-protocol transfer-ip
  u1
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Querying IP Details

```clarity
(contract-call? .blockchain-protocol get-ip-details u1)
```

### Looking Up by Protocol Name

```clarity
(contract-call? .blockchain-protocol get-ip-by-protocol-name "ProofOfStake2.0")
```

## Contract Functions Documentation

### Public Functions

#### `register-ip`
Registers a new blockchain protocol IP in the registry.

**Parameters:**
- `protocol-name` (string-ascii 100): Unique name for the protocol
- `description` (string-utf8 500): Detailed description of the protocol
- `protocol-type` (string-ascii 50): Category of protocol (e.g., "Consensus", "Layer2", "Privacy")
- `consensus-mechanism` (string-ascii 100): Consensus mechanism description
- `license-type` (string-ascii 50): License type (e.g., "MIT", "Apache-2.0", "Proprietary")

**Returns:** `(response uint uint)` - The new IP ID on success

**Errors:**
- `err-invalid-input (u104)`: Invalid or empty input parameters
- `err-already-exists (u102)`: Protocol name already registered

#### `update-metadata`
Updates the metadata for an existing IP registration. Only the owner can update.

**Parameters:**
- `ip-id` (uint): The IP registration ID
- `technical-paper-hash` (optional buff 32): Hash of technical whitepaper
- `github-repository` (optional string-ascii 200): GitHub repository URL
- `patent-pending` (bool): Patent application status

**Returns:** `(response bool uint)` - True on success

**Errors:**
- `err-not-found (u101)`: IP ID does not exist
- `err-unauthorized (u103)`: Caller is not the owner

#### `transfer-ip`
Transfers ownership of an IP registration to a new principal.

**Parameters:**
- `ip-id` (uint): The IP registration ID
- `new-owner` (principal): The new owner's principal address

**Returns:** `(response bool uint)` - True on success

**Errors:**
- `err-not-found (u101)`: IP ID does not exist
- `err-unauthorized (u103)`: Caller is not the current owner

#### `deactivate-ip`
Deactivates an IP registration. Only the owner can deactivate.

**Parameters:**
- `ip-id` (uint): The IP registration ID

**Returns:** `(response bool uint)` - True on success

**Errors:**
- `err-not-found (u101)`: IP ID does not exist
- `err-unauthorized (u103)`: Caller is not the owner

#### `reactivate-ip`
Reactivates a previously deactivated IP registration. Only the owner can reactivate.

**Parameters:**
- `ip-id` (uint): The IP registration ID

**Returns:** `(response bool uint)` - True on success

**Errors:**
- `err-not-found (u101)`: IP ID does not exist
- `err-unauthorized (u103)`: Caller is not the owner

### Read-Only Functions

#### `get-ip-details`
Retrieves the full registration details for an IP.

**Parameters:**
- `ip-id` (uint): The IP registration ID

**Returns:** `(response (optional {...}) uint)` - IP details or none

#### `get-ip-metadata`
Retrieves the metadata for an IP registration.

**Parameters:**
- `ip-id` (uint): The IP registration ID

**Returns:** `(response (optional {...}) uint)` - IP metadata or none

#### `get-ip-by-protocol-name`
Looks up an IP ID by protocol name.

**Parameters:**
- `protocol-name` (string-ascii 100): The protocol name to search

**Returns:** `(response (optional {ip-id: uint}) uint)` - IP ID or none

#### `check-ownership`
Verifies if a principal owns a specific IP registration.

**Parameters:**
- `owner` (principal): The principal address to check
- `ip-id` (uint): The IP registration ID

**Returns:** `(response (optional {exists: bool}) uint)` - Ownership status

#### `get-total-registrations`
Returns the total number of IP registrations in the system.

**Returns:** `(response uint uint)` - Total count of registrations

#### `get-contract-owner`
Returns the contract owner's principal address.

**Returns:** `(response principal uint)` - Contract owner's address

## Deployment Guide

### Deploy to Testnet

1. Configure your Stacks testnet account in Clarinet:
```bash
clarinet integrate
```

2. Deploy the contract:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Deploy to Mainnet

1. Review and test thoroughly on testnet first

2. Update deployment configuration:
```bash
clarinet deployments generate --mainnet
```

3. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

### Using Stacks CLI

Alternatively, deploy using the Stacks CLI:

```bash
stx deploy_contract blockchain-protocol ./contracts/blockchain-protocol.clar \
  --testnet \
  --fee 5000 \
  --nonce <nonce>
```

## Security Notes

### Security Features

- **Access Control**: All write operations include ownership verification
- **Input Validation**: All public functions validate input parameters before processing
- **Immutable Records**: IP registrations create permanent on-chain records
- **Unique Protocol Names**: Prevents duplicate protocol name registrations
- **Owner-Only Operations**: Transfers, updates, and status changes restricted to owners

### Best Practices

1. **Verify Ownership**: Always verify ownership before transferring IP rights
2. **Backup Recovery Phrases**: Ensure secure backup of wallet recovery phrases
3. **Test Thoroughly**: Test all operations on testnet before mainnet deployment
4. **Document Hashes**: Use cryptographic hashes for technical documentation to ensure integrity
5. **Review Transfers**: Double-check recipient addresses before transferring IP ownership
6. **License Clarity**: Clearly specify license types during registration

### Known Limitations

- Protocol names are limited to ASCII characters (100 characters max)
- Descriptions support UTF-8 but are limited to 500 characters
- GitHub repository URLs limited to 200 characters
- Once registered, protocol names cannot be changed (prevents confusion)
- No built-in dispute resolution mechanism

### Audit Status

This contract has not undergone a formal security audit. Users should conduct their own security review and testing before deploying to mainnet or registering valuable IP.

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-found | IP registration not found |
| u102 | err-already-exists | Protocol name already registered |
| u103 | err-unauthorized | Caller not authorized for this operation |
| u104 | err-invalid-input | Invalid input parameters |

## Contributing

Contributions are welcome. Please ensure:

1. All code follows Clarity best practices
2. Changes include appropriate tests
3. Documentation is updated to reflect changes
4. Security implications are considered and documented

## License

This project is provided as-is for use on the Stacks blockchain. Please review the code and conduct your own security assessment before use.

## Support

For questions, issues, or contributions, please open an issue in the repository.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language, enabling secure and transparent IP registration for blockchain innovation.
