A blockchain-based solution for verifying and managing disaster victim identities to ensure humanitarian aid reaches legitimate recipients through portable, tamper-proof digital credentials.

## Overview

During natural disasters and humanitarian crises, traditional identification systems often fail or become inaccessible. This smart contract provides a decentralized identity verification system that enables:

- Secure registration of disaster victims with verifiable credentials
- Multi-authority validation to prevent fraud
- Portable digital identities that persist across relief operations
- Aid distribution tracking to prevent duplicate claims
- Emergency contact management and family reunification support

## Core Functionality

### Victim Registration
- Biometric data hash storage (fingerprints, photos)
- Personal information with privacy controls
- Location and disaster event tagging
- Status tracking (missing, verified, reunited)

### Authority Management
- Designated verifiers (NGOs, government agencies, UN organizations)
- Multi-signature verification requirements
- Authority reputation scoring
- Revocation capabilities for compromised authorities

### Aid Distribution
- Record aid disbursement to prevent double-claiming
- Support multiple aid types (food, shelter, medical, financial)
- Time-stamped distribution logs
- Geographic tracking of aid delivery

### Family Reunification
- Emergency contact registration
- Missing person search functionality
- Family linkage verification
- Secure message relay between verified individuals

## Technical Architecture

Built entirely in Clarity smart contract language with:
- Principal-based identity management
- Map-based data structures for scalability
- Event logging for transparency
- Access control mechanisms
- Data privacy through hash commitments

## Usage

### For Relief Organizations
1. Register as authorized verifier
2. Verify victim identities on-site
3. Record aid distributions
4. Update victim status

### For Victims
1. Get registered by authorized personnel
2. Receive verifiable digital ID
3. Claim aid at distribution points
4. Update emergency contacts
5. Search for family members

### For Auditors
- Query all aid distributions
- Verify authority credentials
- Track system usage metrics
- Monitor for fraudulent activity

## Data Privacy

- Sensitive biometric data stored as cryptographic hashes
- Personal information accessible only to authorized verifiers
- Optional data sharing controls by victims
- Immutable audit trail for accountability

## Security Model

- Multi-authority verification prevents single-point-of-failure
- Time-locked operations prevent rapid status changes
- Authority reputation system discourages malicious actors
- On-chain transparency enables community oversight

## Disaster Response Integration

Compatible with existing humanitarian frameworks:
- UNHCR registration standards
- Red Cross/Red Crescent protocols
- WHO medical aid tracking
- Government emergency response systems

## Smart Contract Functions

**Registration**: `register-victim`, `update-victim-info`  
**Verification**: `verify-identity`, `add-verifier-signature`  
**Aid**: `record-aid-distribution`, `check-aid-eligibility`  
**Search**: `find-victim-by-biometric`, `search-missing-persons`  
**Family**: `link-family-member`, `update-emergency-contact`  
**Authority**: `register-authority`, `revoke-authority`

## Benefits

- **Prevents Fraud**: Multiple verification layers stop identity theft
- **Portable**: Digital IDs work across jurisdictions and organizations  
- **Transparent**: All aid tracked on immutable ledger
- **Resilient**: Blockchain persists even if local infrastructure fails
- **Privacy-Preserving**: Hashed biometrics protect sensitive data
- **Interoperable**: Standards-based design works with existing systems

## Development

Built with Clarinet development environment for Clarity smart contracts on Stacks blockchain.

### Setup
```bash
clarinet check
clarinet test
clarinet console
```

### Testing
All functions include comprehensive test coverage for security and correctness.

## License

Open source for humanitarian use.
