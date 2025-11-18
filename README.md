
VerseX is a blockchain-based platform for poets and writers to mint, publish, and manage their written works as verified NFTs on the Stacks blockchain. Each poem or written piece becomes a unique, ownable digital asset with immutable proof of authorship and publication timestamp.

## Overview

VerseX enables poets to:
- Mint their written works as unique NFTs with embedded metadata
- Establish verifiable proof of authorship and creation date
- Transfer ownership of their literary works
- Set and collect royalties on secondary sales
- Build a permanent, tamper-proof portfolio of published works
- Track publication history and ownership lineage

## Core Features

### 1. Poetry Minting
Writers can mint their poems with comprehensive metadata including:
- Title and complete text content
- Genre classification (haiku, sonnet, free verse, etc.)
- Word count and line count
- Publication timestamp
- Author's wallet address as verified creator

### 2. Ownership Management
- Standard NFT transfer capabilities
- View current owner and complete ownership history
- Query all works owned by a specific address
- Track total number of published works by each poet

### 3. Royalty System
- Creators set royalty percentages (0-10%) on their works
- Automatic royalty distribution on secondary sales
- Transparent royalty tracking for all stakeholders

### 4. Verification & Discovery
- Verify authenticity of any published work
- Browse complete catalog of published poetry
- Search works by author address
- Immutable publication records

## Smart Contract Architecture

The VerseX contract implements:
- SIP-009 compliant NFT standard functionality
- Comprehensive metadata storage for literary works
- Royalty enforcement mechanism
- Publication and transfer event tracking
- Author verification system

## Technical Details

### Data Structures
- **Poetry NFT**: Unique token ID with full text and metadata
- **Ownership Records**: Current owner and transfer history
- **Creator Registry**: Links between wallet addresses and published works
- **Royalty Configuration**: Per-token royalty settings

### Key Functions
- `mint-poetry`: Create new poetry NFT
- `transfer-poetry`: Transfer ownership
- `set-royalty`: Configure royalty percentage
- `get-poetry-details`: Retrieve full work metadata
- `get-author-works`: List all works by creator
- `verify-authenticity`: Confirm original authorship

## Use Cases

1. **Independent Poets**: Publish and monetize original works
2. **Poetry Collectors**: Build curated collections of literary NFTs
3. **Literary Archives**: Create permanent digital records
4. **Copyright Protection**: Establish timestamped proof of creation
5. **Royalty Generation**: Earn ongoing revenue from popular works

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for deployment

### Installation
```bash
npm install
```

### Testing
```bash
clarinet check
clarinet test
```

### Deployment
Deploy to Stacks testnet or mainnet using Clarinet deployment configurations.

## Project Structure
```
versex/
├── contracts/
│   └── versex-nft.clar
├── tests/
├── settings/
├── docs/
├── Clarinet.toml
├── package.json
└── README.md
```

## License
MIT License - See LICENSE file for details

## Contributing
Contributions welcome. Please submit pull requests with comprehensive tests and documentation.

## Security
This contract handles valuable digital assets. Use at your own risk. Audit recommended before mainnet deployment.
