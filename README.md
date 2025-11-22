# TherapyMint

A decentralized digital therapeutics protocol built on the Stacks blockchain that tokenizes software medicine adoption, AI-driven treatment protocols, and digital health innovation as NFTs.

## Overview

TherapyMint enables healthcare providers to create, manage, and track digital therapeutic protocols as non-fungible tokens (NFTs). Each protocol represents an AI-driven treatment methodology with real-time adoption metrics, effectiveness tracking, and innovation scoring. The platform bridges the gap between digital health innovation and measurable patient outcomes while maintaining transparency and data integrity through blockchain technology.

## Features

### Protocol Management
- **NFT-Based Protocols**: Each therapeutic protocol is minted as a unique NFT following the SIP-009 standard
- **AI Model Integration**: Store AI model hashes for verifiable, reproducible treatment algorithms
- **Protocol Categorization**: Organize protocols by therapeutic category for easy discovery
- **Version Control**: Track protocol versions with automated innovation scoring
- **Active/Inactive Status**: Toggle protocol availability for new treatments

### Adoption Tracking
- **Patient Metrics**: Monitor total patients, active treatments, and successful outcomes
- **Real-Time Analytics**: Track concurrent treatment sessions and completion rates
- **Effectiveness Scoring**: Calculate weighted effectiveness scores based on patient outcomes (0-100 scale)
- **Historical Data**: Maintain complete treatment history for each protocol

### Innovation Metrics
- **Peer Review Status**: Flag protocols that have undergone peer review
- **Citation Tracking**: Record academic and clinical citations
- **Innovation Scoring**: Multi-factor scoring system weighing effectiveness, innovation, adoption, and citations
- **Impact Assessment**: Calculate composite protocol impact scores for comparative analysis

### Provider Authorization
- **Role-Based Access**: Restrict protocol creation and treatment management to authorized healthcare providers
- **Granular Permissions**: Owner-controlled authorization and revocation system
- **Patient Privacy**: Maintain HIPAA-aligned data structures for treatment records

### Treatment Lifecycle
- **Treatment Initiation**: Start new patient treatments with timestamp tracking
- **Outcome Recording**: Document treatment completion with success metrics and scores
- **Status Management**: Track treatment status (active, completed, discontinued)
- **Automated Calculations**: Update effectiveness scores automatically based on outcomes

## Technical Specifications

### Blockchain
- **Platform**: Stacks Blockchain
- **Language**: Clarity (Version 3)
- **Token Standard**: SIP-009 (NFT)
- **Epoch**: Latest

### Smart Contract Architecture

#### NFT Definition
```clarity
(define-non-fungible-token therapy-protocol uint)
```

#### Data Structures

**Protocol Metadata**
- Name (64 characters)
- Creator principal
- AI model hash (64 characters)
- Category (32 characters)
- Creation block height
- Active status flag

**Adoption Metrics**
- Total patients treated
- Successful treatment count
- Active treatment count
- Effectiveness score (0-100)

**Innovation Metrics**
- Protocol version number
- Peer review status
- Citation count
- Innovation score (0-100)

**Patient Treatment Records**
- Treatment start block height
- Status (active/completed/discontinued)
- Optional outcome score

#### Error Codes
- `u100`: Owner-only operation
- `u101`: Resource not found
- `u102`: Resource already exists
- `u103`: Unauthorized access
- `u104`: Invalid protocol parameters
- `u105`: Protocol inactive

#### Platform Fee
- Default: 2.5% (250 basis points)
- Range: 0-10% maximum
- Owner-configurable

## Installation

### Prerequisites
- [Node.js](https://nodejs.org/) v18 or higher
- [Clarinet](https://github.com/hirosystems/clarinet) v2.0 or higher
- [Stacks Wallet](https://www.hiro.so/wallet) for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd TherapyMint
```

2. Navigate to the contract directory:
```bash
cd TherapyMint_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

## Usage Examples

### Authorizing a Healthcare Provider

```clarity
;; Contract owner authorizes a provider
(contract-call? .TherapyMint authorize-provider 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Minting a New Protocol

```clarity
;; Authorized provider mints a therapeutic protocol
(contract-call? .TherapyMint mint-protocol
    "Cognitive Behavioral Therapy v2"
    "QmX7Y8Z9A1B2C3D4E5F6G7H8I9J0K1L2M3N4O5P6Q7R8S9"
    "Mental Health")
```

### Starting a Patient Treatment

```clarity
;; Provider initiates treatment for a patient
(contract-call? .TherapyMint start-treatment
    u1  ;; protocol-id
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7) ;; patient principal
```

### Completing a Treatment

```clarity
;; Provider completes treatment with outcome
(contract-call? .TherapyMint complete-treatment
    u1  ;; protocol-id
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; patient
    u85  ;; outcome score (0-100)
    true) ;; successful
```

### Updating Protocol Version

```clarity
;; Protocol owner updates version with peer review status
(contract-call? .TherapyMint update-protocol-version
    u1  ;; protocol-id
    true  ;; peer-reviewed
    u75)  ;; innovation-score
```

### Querying Protocol Data

```clarity
;; Get protocol metadata
(contract-call? .TherapyMint get-protocol-metadata u1)

;; Get adoption metrics
(contract-call? .TherapyMint get-protocol-adoption u1)

;; Get innovation metrics
(contract-call? .TherapyMint get-protocol-innovation u1)

;; Get patient treatment info
(contract-call? .TherapyMint get-patient-treatment
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    u1)

;; Get protocol impact score
(contract-call? .TherapyMint get-protocol-impact-score u1)
```

### Transferring Protocol Ownership

```clarity
;; Transfer protocol NFT to new owner
(contract-call? .TherapyMint transfer
    u1  ;; protocol-id
    tx-sender  ;; current owner
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)  ;; new owner
```

## Contract Functions Documentation

### Public Functions

#### `mint-protocol`
Creates a new therapeutic protocol NFT.

**Parameters:**
- `name` (string-ascii 64): Protocol name
- `ai-model-hash` (string-ascii 64): IPFS or content hash of AI model
- `category` (string-ascii 32): Therapeutic category

**Returns:** `(response uint uint)` - Protocol ID on success

**Requirements:**
- Caller must be an authorized provider

**Example:**
```clarity
(mint-protocol "Depression Treatment AI v1" "Qm..." "Mental Health")
```

---

#### `transfer`
Transfers protocol ownership to another principal.

**Parameters:**
- `protocol-id` (uint): ID of the protocol
- `sender` (principal): Current owner
- `recipient` (principal): New owner

**Returns:** `(response bool uint)`

**Requirements:**
- Caller must be the current owner

---

#### `authorize-provider`
Grants provider authorization to a principal.

**Parameters:**
- `provider` (principal): Address to authorize

**Returns:** `(response bool uint)`

**Requirements:**
- Caller must be contract owner

---

#### `revoke-provider`
Removes provider authorization from a principal.

**Parameters:**
- `provider` (principal): Address to revoke

**Returns:** `(response bool uint)`

**Requirements:**
- Caller must be contract owner

---

#### `start-treatment`
Initiates a new patient treatment session.

**Parameters:**
- `protocol-id` (uint): Protocol to use
- `patient` (principal): Patient address

**Returns:** `(response bool uint)`

**Requirements:**
- Caller must be authorized provider
- Protocol must be active

**Side Effects:**
- Increments total patients and active treatments
- Creates patient treatment record

---

#### `complete-treatment`
Marks a treatment as completed with outcome data.

**Parameters:**
- `protocol-id` (uint): Protocol ID
- `patient` (principal): Patient address
- `outcome-score` (uint): Treatment outcome (0-100)
- `successful` (bool): Whether treatment was successful

**Returns:** `(response bool uint)`

**Requirements:**
- Caller must be authorized provider
- Treatment must be active

**Side Effects:**
- Updates effectiveness score if successful
- Decrements active treatments
- Increments successful treatments (if applicable)

---

#### `update-protocol-version`
Updates protocol version and innovation metrics.

**Parameters:**
- `protocol-id` (uint): Protocol ID
- `peer-reviewed` (bool): Peer review status
- `innovation-score` (uint): New innovation score (0-100)

**Returns:** `(response bool uint)`

**Requirements:**
- Caller must be protocol owner
- Innovation score must be <= 100

**Side Effects:**
- Increments version number
- Updates peer review status
- Updates innovation score

---

#### `add-citation`
Records a citation for a protocol.

**Parameters:**
- `protocol-id` (uint): Protocol ID

**Returns:** `(response bool uint)`

**Requirements:**
- Caller must be authorized provider

**Side Effects:**
- Increments citation count

---

#### `toggle-protocol-status`
Activates or deactivates a protocol.

**Parameters:**
- `protocol-id` (uint): Protocol ID

**Returns:** `(response bool uint)`

**Requirements:**
- Caller must be protocol owner

**Side Effects:**
- Toggles active status

---

#### `set-platform-fee`
Updates the platform fee percentage.

**Parameters:**
- `new-fee` (uint): Fee in basis points (max 1000 = 10%)

**Returns:** `(response bool uint)`

**Requirements:**
- Caller must be contract owner
- Fee must be <= 1000 basis points

---

### Read-Only Functions

#### `get-protocol-metadata`
Retrieves protocol metadata.

**Parameters:**
- `protocol-id` (uint): Protocol ID

**Returns:** `(response (optional {...}) uint)`

---

#### `get-protocol-adoption`
Retrieves adoption metrics.

**Parameters:**
- `protocol-id` (uint): Protocol ID

**Returns:** `(response (optional {...}) uint)`

---

#### `get-protocol-innovation`
Retrieves innovation metrics.

**Parameters:**
- `protocol-id` (uint): Protocol ID

**Returns:** `(response (optional {...}) uint)`

---

#### `get-patient-treatment`
Retrieves patient treatment information.

**Parameters:**
- `patient` (principal): Patient address
- `protocol-id` (uint): Protocol ID

**Returns:** `(response (optional {...}) uint)`

---

#### `get-owner`
Returns the owner of a protocol.

**Parameters:**
- `protocol-id` (uint): Protocol ID

**Returns:** `(response (optional principal) uint)`

---

#### `get-last-token-id`
Returns the most recently minted protocol ID.

**Returns:** `(response uint uint)`

---

#### `get-token-uri`
Returns the metadata URI for a protocol.

**Parameters:**
- `protocol-id` (uint): Protocol ID

**Returns:** `(response (optional string-ascii) uint)`

---

#### `is-authorized-provider`
Checks if a principal is an authorized provider.

**Parameters:**
- `provider` (principal): Address to check

**Returns:** `bool`

---

#### `get-platform-fee`
Returns the current platform fee in basis points.

**Returns:** `(response uint uint)`

---

#### `get-protocol-impact-score`
Calculates composite impact score for a protocol.

**Parameters:**
- `protocol-id` (uint): Protocol ID

**Returns:** `(response uint uint)`

**Formula:**
```
Impact = (Effectiveness × 40% + Innovation × 30% + Adoption × 20% + Citations × 10%) / 100
```

Where:
- Effectiveness: 0-100 score from treatment outcomes
- Innovation: 0-100 protocol innovation score
- Adoption: Patient count (capped at 100)
- Citations: Citation count (capped at 100)

## Testing

### Running Tests

Execute the full test suite:
```bash
npm test
```

Run tests with coverage and cost analysis:
```bash
npm run test:report
```

Watch mode for development:
```bash
npm run test:watch
```

### Test Environment

Tests are written in TypeScript using:
- Vitest test framework
- Clarinet SDK for contract interaction
- vitest-environment-clarinet for Stacks simulation

## Deployment

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
(contract-call? .TherapyMint authorize-provider tx-sender)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Verify deployment on [Stacks Explorer](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Review and configure `settings/Mainnet.toml`

2. Ensure contract is thoroughly tested and audited

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Transfer contract ownership if needed:
```bash
clarinet contracts publish --mainnet
```

### Post-Deployment Steps

1. **Authorize Initial Providers:**
```clarity
(contract-call? .TherapyMint authorize-provider '<provider-address>)
```

2. **Set Platform Fee (if different from default):**
```clarity
(contract-call? .TherapyMint set-platform-fee u200) ;; 2% fee
```

3. **Verify Contract:**
- Test all public functions
- Verify read-only functions return correct data
- Confirm authorization system works
- Test NFT transfers on block explorer

## Security Considerations

### Access Control
- **Provider Authorization**: Only authorized healthcare providers can mint protocols and manage treatments
- **Owner Privileges**: Contract owner can authorize/revoke providers and adjust platform fees
- **Protocol Ownership**: Only protocol owners can update versions and toggle active status
- **Transfer Validation**: NFT transfers validate sender authorization

### Data Integrity
- **Immutable Records**: Treatment history is append-only and cannot be deleted
- **Block Height Timestamps**: Uses Stacks block height for verifiable timestamps
- **AI Model Hashing**: Content addressing ensures AI model integrity
- **Score Validation**: Effectiveness and innovation scores are bounded (0-100)

### Best Practices
- **Provider Vetting**: Thoroughly verify healthcare providers before authorization
- **Regular Audits**: Monitor protocol adoption and effectiveness metrics
- **Version Control**: Increment protocol versions for significant updates
- **Fee Limits**: Platform fee capped at 10% to prevent excessive charges
- **Active Status**: Deactivate protocols that are deprecated or unsafe

### Known Limitations
- **Data Privacy**: On-chain data is public; do not store PHI (Protected Health Information)
- **Patient Identifiers**: Use privacy-preserving identifiers, not real patient data
- **Score Gaming**: Effectiveness scores rely on honest provider reporting
- **Citation Validation**: Citation counts are self-reported and not verified on-chain

### Recommendations
1. **Off-Chain Data**: Store sensitive patient data off-chain with IPFS hashes on-chain
2. **Compliance**: Implement additional HIPAA compliance layers in application layer
3. **Audit Trail**: Maintain separate audit logs for regulatory compliance
4. **Insurance Integration**: Consider oracle integration for outcome verification
5. **Smart Contract Audit**: Conduct professional security audit before mainnet deployment

## Impact Score Calculation

The protocol impact score is a weighted composite metric:

```
Impact Score = (
    Effectiveness Score × 40% +
    Innovation Score × 30% +
    min(Patient Count, 100) × 20% +
    min(Citation Count, 100) × 10%
) / 100
```

**Weighting Rationale:**
- **40% Effectiveness**: Patient outcomes are the primary measure of therapeutic value
- **30% Innovation**: Novel approaches drive field advancement
- **20% Adoption**: Real-world usage validates practical utility
- **10% Citations**: Academic recognition indicates research value

## License

This project is open source and available under standard software licenses. Please review the license file for specific terms.

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with clear description

## Support

For questions, issues, or feature requests:
- Open an issue on the repository
- Review existing documentation
- Check the Stacks community forums
- Consult the Clarity language documentation

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Thanks to the Stacks and Clarity developer communities for their tools and support.

---

**Version**: 1.0.0
**Last Updated**: 2024
**Blockchain**: Stacks
**Language**: Clarity v3
