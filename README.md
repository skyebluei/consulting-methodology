# Consulting Methodology

A decentralized intellectual property registry smart contract for consulting frameworks, methodologies, and advisory methods on the Stacks blockchain. This contract enables consultants and advisory firms to register, protect, and manage their proprietary methodologies with immutable proof of ownership.

## Overview

The consulting-methodology contract provides a comprehensive solution for registering and managing intellectual property rights for consulting frameworks. It leverages blockchain technology to create tamper-proof records of methodology ownership, licensing terms, and transfer history.

## Features

- **Methodology Registration**: Register consulting frameworks with title, description, category, and content hash for verification
- **Ownership Management**: Transfer methodology ownership between principals with complete audit trail
- **Duplicate Prevention**: Content hash verification prevents registration of duplicate methodologies
- **Licensing System**: Set and manage licensing terms including license type, terms, and royalty percentages
- **Activation Controls**: Deactivate and reactivate methodologies as needed
- **Owner Tracking**: Map owners to their registered methodologies for easy lookup
- **Immutable Timestamps**: Block height tracking for registration and update history
- **Access Control**: Owner-only operations for updates, licensing, and transfers

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Name**: consulting-methodology

### Data Structures

#### Methodologies Map
Stores core methodology information:
- `owner`: Principal who owns the methodology
- `title`: Methodology title (max 256 ASCII characters)
- `description`: Detailed description (max 1024 UTF-8 characters)
- `category`: Classification category (max 64 ASCII characters)
- `registered-at`: Block height at registration
- `updated-at`: Block height of last update
- `active`: Boolean status flag

#### Licenses Map
Stores licensing information:
- `license-type`: Type of license (max 64 ASCII characters)
- `terms`: License terms and conditions (max 512 UTF-8 characters)
- `royalty-percentage`: Royalty percentage (0-100)
- `active`: Boolean license status

#### Methodology Hashes Map
Maps content hash (32-byte buffer) to methodology ID for duplicate prevention.

#### Owner Methodologies Map
Maps owner principals to their methodology IDs for quick ownership lookup.

### Error Codes

- `u100`: Owner-only operation attempted by non-owner
- `u101`: Methodology not found
- `u102`: Methodology already exists (duplicate hash)
- `u103`: Unauthorized operation
- `u104`: Invalid input parameters

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (for testing and deployment scripts)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd consulting-methodology
```

2. Navigate to the contract directory:
```bash
cd consulting-methodology_contract
```

3. Install dependencies (if applicable):
```bash
npm install
```

4. Run tests:
```bash
clarinet test
```

5. Check the contract:
```bash
clarinet check
```

## Usage Examples

### Register a New Methodology

```clarity
(contract-call? .consulting-methodology register-methodology
  "Agile Transformation Framework"
  "A comprehensive framework for enterprise agile transformation with proven success metrics"
  "Agile"
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)
```

Returns: `(ok u1)` where `u1` is the methodology ID.

### Update Methodology Details

```clarity
(contract-call? .consulting-methodology update-methodology
  u1
  "Advanced Agile Transformation Framework"
  "Updated framework with additional DevOps integration strategies"
  "Agile/DevOps")
```

Returns: `(ok true)` on success.

### Set License Terms

```clarity
(contract-call? .consulting-methodology set-license
  u1
  "Commercial"
  "Licensed for use with attribution and 10% royalty on derivative works"
  u10)
```

Returns: `(ok true)` on success.

### Transfer Methodology Ownership

```clarity
(contract-call? .consulting-methodology transfer-methodology
  u1
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

Returns: `(ok true)` on success.

### Query Methodology Details

```clarity
(contract-call? .consulting-methodology get-methodology u1)
```

Returns the complete methodology record or `none` if not found.

### Check Methodology by Content Hash

```clarity
(contract-call? .consulting-methodology get-methodology-by-hash
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)
```

Returns: `(some {methodology-id: u1})` or `none`.

### Verify Ownership

```clarity
(contract-call? .consulting-methodology is-owner
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  u1)
```

Returns: `true` or `false`.

## Contract Functions Documentation

### Public Functions

#### `register-methodology`
Registers a new consulting methodology in the registry.

**Parameters:**
- `title` (string-ascii 256): Methodology title
- `description` (string-utf8 1024): Detailed description
- `category` (string-ascii 64): Category classification
- `content-hash` (buff 32): SHA-256 hash of methodology content

**Returns:** `(ok uint)` with the new methodology ID, or error code.

**Access:** Anyone can register.

---

#### `update-methodology`
Updates an existing methodology's details.

**Parameters:**
- `methodology-id` (uint): ID of methodology to update
- `title` (string-ascii 256): Updated title
- `description` (string-utf8 1024): Updated description
- `category` (string-ascii 64): Updated category

**Returns:** `(ok true)` on success, or error code.

**Access:** Owner only.

---

#### `set-license`
Sets or updates licensing terms for a methodology.

**Parameters:**
- `methodology-id` (uint): ID of methodology
- `license-type` (string-ascii 64): Type of license
- `terms` (string-utf8 512): License terms and conditions
- `royalty-percentage` (uint): Royalty percentage (0-100)

**Returns:** `(ok true)` on success, or error code.

**Access:** Owner only.

---

#### `deactivate-methodology`
Soft-deletes a methodology by setting active status to false.

**Parameters:**
- `methodology-id` (uint): ID of methodology to deactivate

**Returns:** `(ok true)` on success, or error code.

**Access:** Owner only.

---

#### `reactivate-methodology`
Reactivates a previously deactivated methodology.

**Parameters:**
- `methodology-id` (uint): ID of methodology to reactivate

**Returns:** `(ok true)` on success, or error code.

**Access:** Owner only.

---

#### `transfer-methodology`
Transfers ownership of a methodology to a new principal.

**Parameters:**
- `methodology-id` (uint): ID of methodology to transfer
- `new-owner` (principal): Address of new owner

**Returns:** `(ok true)` on success, or error code.

**Access:** Owner only.

---

### Read-Only Functions

#### `get-methodology`
Retrieves complete methodology details.

**Parameters:**
- `methodology-id` (uint): ID of methodology

**Returns:** `(some {methodology-details})` or `none`.

---

#### `get-license`
Retrieves license details for a methodology.

**Parameters:**
- `methodology-id` (uint): ID of methodology

**Returns:** `(some {license-details})` or `none`.

---

#### `is-owner`
Checks if a principal owns a specific methodology.

**Parameters:**
- `owner` (principal): Address to check
- `methodology-id` (uint): ID of methodology

**Returns:** `true` or `false`.

---

#### `get-methodology-by-hash`
Finds a methodology by its content hash.

**Parameters:**
- `content-hash` (buff 32): Content hash to lookup

**Returns:** `(some {methodology-id})` or `none`.

---

#### `get-registry-count`
Returns the total count of registered methodologies.

**Parameters:** None

**Returns:** `(ok uint)` with the count.

---

#### `is-active`
Checks if a methodology is currently active.

**Parameters:**
- `methodology-id` (uint): ID of methodology

**Returns:** `true` or `false`.

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments apply --manifest deployments/default.testnet-plan.yaml
```

3. Verify the deployment:
```bash
clarinet deployments check --manifest deployments/default.testnet-plan.yaml
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml` with production configuration

2. Ensure you have sufficient STX for deployment fees

3. Deploy to mainnet:
```bash
clarinet deployments apply --manifest deployments/default.mainnet-plan.yaml
```

4. Document the deployed contract address for future reference

### Manual Deployment via Stacks CLI

Alternatively, deploy using the Stacks CLI:

```bash
stacks deploy consulting-methodology.clar --network testnet
```

## Security Notes

### Best Practices

1. **Content Hash Verification**: Always generate a SHA-256 hash of your methodology content before registration to ensure uniqueness and integrity.

2. **Ownership Verification**: Before transferring ownership, verify the recipient's address multiple times to prevent irreversible mistakes.

3. **Royalty Limits**: The contract enforces a maximum royalty percentage of 100%. Review royalty terms carefully before setting.

4. **Private Key Security**: Never share or expose private keys. Use hardware wallets for mainnet deployments.

5. **Input Validation**: The contract validates input lengths and non-empty strings, but ensure data quality before submission.

### Security Considerations

- **Immutability**: Once registered, content hashes cannot be changed. Updates only modify metadata (title, description, category).

- **No Built-in Payments**: This contract does not handle royalty payments automatically. Licensing terms are informational and must be enforced off-chain.

- **Transfer Finality**: Ownership transfers are immediate and irreversible. Implement multi-sig wallets for organizational ownership.

- **Deactivation vs Deletion**: Deactivated methodologies remain on-chain but are marked inactive. There is no permanent deletion.

- **Block Height Timestamps**: Registration and update times are recorded as block heights, not Unix timestamps.

### Audit Status

This contract has not undergone a formal security audit. Users should conduct their own security review and testing before production use.

### Responsible Disclosure

If you discover a security vulnerability, please report it responsibly by contacting the project maintainers privately before public disclosure.

## License

This smart contract is provided as-is for consulting methodology IP protection. Review the license file for usage terms and conditions.

## Contributing

Contributions are welcome. Please submit issues and pull requests for bug fixes, improvements, and new features.

## Support

For questions, issues, or feature requests, please open an issue in the project repository.
