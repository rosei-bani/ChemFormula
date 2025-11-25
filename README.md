# ChemFormula

A decentralized intellectual property registry for tokenizing chemical compound formulas on the Stacks blockchain using Clarity smart contracts.

## Overview

ChemFormula enables researchers, chemists, and innovators to register and tokenize chemical compound formulas as non-fungible intellectual property rights. Each registered formula is minted as a unique NFT, providing immutable proof of registration and enabling ownership transfer of chemical IP on-chain.

## Features

- **Formula Registration**: Register chemical compound formulas as unique NFT-based IP rights
- **Ownership Management**: Transfer IP ownership to other principals on the blockchain
- **Duplicate Prevention**: SHA-256 hash-based verification prevents duplicate formula registration
- **Metadata Storage**: Store formula details, compound names, registration timestamps, and registrant information
- **Verification System**: Admin-controlled verification status for validated formulas
- **Transparent Registry**: Public read-only functions for querying formula ownership and metadata
- **Immutable Records**: Blockchain-based permanence ensures IP claims cannot be altered or deleted

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Contract Version**: 1.0.0
- **Token Standard**: Non-Fungible Token (NFT)
- **Formula Length**: Maximum 256 ASCII characters
- **Compound Name Length**: Maximum 128 ASCII characters
- **Hash Algorithm**: SHA-256 for formula uniqueness verification

## Project Structure

```
ChemFormula/
├── ChemFormula_contract/
│   ├── contracts/
│   │   └── ChemFormula.clar       # Main smart contract
│   ├── package.json                # Project dependencies
│   └── tsconfig.json               # TypeScript configuration
└── README.md                       # Project documentation
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) v18 or higher
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ChemFormula
```

2. Install dependencies:
```bash
cd ChemFormula_contract
npm install
```

3. Verify Clarinet installation:
```bash
clarinet --version
```

## Usage Examples

### Registering a Chemical Formula

```clarity
;; Register caffeine formula
(contract-call? .ChemFormula register-formula "C8H10N4O2" "Caffeine")

;; Register water formula
(contract-call? .ChemFormula register-formula "H2O" "Water")

;; Register glucose formula
(contract-call? .ChemFormula register-formula "C6H12O6" "Glucose")
```

### Transferring IP Ownership

```clarity
;; Transfer token ID 1 to a new owner
(contract-call? .ChemFormula transfer-ip u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Querying Formula Information

```clarity
;; Check if formula is registered
(contract-call? .ChemFormula is-formula-registered "C8H10N4O2")

;; Get token ID for a formula
(contract-call? .ChemFormula get-token-by-formula "H2O")

;; Get formula metadata
(contract-call? .ChemFormula get-formula-metadata u1)

;; Get formula owner
(contract-call? .ChemFormula get-formula-owner u1)

;; Check verification status
(contract-call? .ChemFormula is-formula-verified u1)

;; Get total registered formulas
(contract-call? .ChemFormula get-total-formulas)
```

## Contract Functions Documentation

### Public Functions

#### `register-formula`

Registers a new chemical formula as intellectual property and mints an NFT to the caller.

**Parameters:**
- `formula` (string-ascii 256): The chemical formula (e.g., "H2O", "C6H12O6")
- `compound-name` (string-ascii 128): The common name of the compound

**Returns:** `(response uint uint)`
- Success: Token ID of the newly minted NFT
- Error codes:
  - `u102`: Formula already exists
  - `u104`: Invalid formula (empty string)

**Example:**
```clarity
(register-formula "NaCl" "Sodium Chloride")
```

#### `transfer-ip`

Transfers IP ownership of a registered formula to another principal.

**Parameters:**
- `token-id` (uint): The ID of the formula token to transfer
- `recipient` (principal): The address of the new owner

**Returns:** `(response bool uint)`
- Success: `true`
- Error codes:
  - `u101`: Caller is not the token owner
  - `u103`: Formula not found

**Example:**
```clarity
(transfer-ip u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### `verify-formula`

Marks a formula as verified. Only callable by the contract owner.

**Parameters:**
- `token-id` (uint): The ID of the formula token to verify

**Returns:** `(response bool uint)`
- Success: `true`
- Error codes:
  - `u100`: Caller is not the contract owner
  - `u103`: Formula not found

**Example:**
```clarity
(verify-formula u1)
```

### Read-Only Functions

#### `get-formula-owner`

Returns the current owner of a formula token.

**Parameters:**
- `token-id` (uint): The ID of the formula token

**Returns:** `(response (optional principal) uint)`

#### `get-formula-metadata`

Returns complete metadata for a registered formula.

**Parameters:**
- `token-id` (uint): The ID of the formula token

**Returns:** `(response (optional {formula: string-ascii, compound-name: string-ascii, registered-at: uint, registrant: principal}) uint)`

#### `is-formula-registered`

Checks if a formula has already been registered.

**Parameters:**
- `formula` (string-ascii 256): The chemical formula to check

**Returns:** `(response bool uint)`

#### `get-token-by-formula`

Returns the token ID associated with a specific formula.

**Parameters:**
- `formula` (string-ascii 256): The chemical formula to look up

**Returns:** `(response (optional uint) uint)`

#### `is-formula-verified`

Checks the verification status of a formula.

**Parameters:**
- `token-id` (uint): The ID of the formula token

**Returns:** `(response bool uint)`

#### `get-total-formulas`

Returns the total number of registered formulas.

**Returns:** `(response uint uint)`

#### `get-contract-owner`

Returns the contract owner's principal address.

**Returns:** `(response principal uint)`

## Testing

Run the test suite using Vitest:

```bash
cd ChemFormula_contract

# Run tests once
npm test

# Run tests with coverage and cost reports
npm run test:report

# Watch mode for development
npm run test:watch
```

## Deployment Guide

### Local Development Deployment

1. Start Clarinet console:
```bash
cd ChemFormula_contract
clarinet console
```

2. Deploy and interact with the contract in the REPL:
```clarity
(contract-call? .ChemFormula register-formula "C8H10N4O2" "Caffeine")
```

### Testnet Deployment

1. Configure your testnet settings in `Clarinet.toml`

2. Check your deployment plan:
```bash
clarinet deployment generate --testnet
```

3. Deploy to testnet:
```bash
clarinet deployment apply --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Generate mainnet deployment plan:
```bash
clarinet deployment generate --mainnet
```

3. Review the deployment plan carefully

4. Deploy to mainnet:
```bash
clarinet deployment apply --mainnet
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action requires contract owner privileges |
| u101 | err-not-token-owner | Caller is not the token owner |
| u102 | err-formula-exists | Formula has already been registered |
| u103 | err-formula-not-found | Formula token does not exist |
| u104 | err-invalid-formula | Invalid formula (empty or malformed) |
| u105 | err-transfer-failed | NFT transfer operation failed |

## Security Considerations

### Implemented Security Measures

1. **Ownership Verification**: All transfer operations verify the caller is the current token owner
2. **Duplicate Prevention**: SHA-256 hashing prevents registration of duplicate formulas
3. **Access Control**: Administrative functions restricted to contract owner
4. **Immutable Registration**: Formula data cannot be modified after registration
5. **Non-Empty Validation**: Formulas must contain at least one character

### Best Practices for Users

1. **Verify Formula Accuracy**: Double-check chemical formulas before registration - they cannot be edited
2. **Secure Private Keys**: Token ownership is tied to your Stacks address; protect your private keys
3. **Verify Ownership**: Always check current ownership before attempting transfers
4. **Gas Considerations**: Account for transaction fees when registering or transferring formulas
5. **Formula Format**: Use standard chemical notation (e.g., "H2O", "C6H12O6") for consistency

### Known Limitations

- Maximum formula length: 256 ASCII characters
- No formula editing capability after registration
- Verification is centralized (contract owner only)
- No built-in dispute resolution mechanism

## Use Cases

1. **Research IP Protection**: Researchers can claim ownership of novel chemical compounds
2. **Patent Pre-Registration**: Establish timestamped proof of formula discovery
3. **Academic Attribution**: Universities can register student/faculty research outputs
4. **Pharmaceutical Development**: Track ownership of drug formulations
5. **Chemical Trading**: Enable marketplace for chemical formula IP rights
6. **Supply Chain Verification**: Prove authenticity of proprietary formulations

## Roadmap

Future enhancements under consideration:

- Decentralized verification through DAO governance
- Integration with external chemistry databases
- Formula licensing and royalty mechanisms
- Batch registration capabilities
- Formula family grouping and categorization
- Off-chain metadata storage integration (IPFS)
- Enhanced search and discovery features

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with a clear description

## License

ISC

## Support

For questions, issues, or feature requests, please open an issue in the repository.

## Acknowledgments

Built on the Stacks blockchain using the Clarity smart contract language. Developed with Clarinet and the Hirosystems SDK.
