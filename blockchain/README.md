# Secure Data Wipe - Blockchain Smart Contracts

This directory contains Ethereum smart contracts for tamper-proof certificate storage and verification of secure data wiping operations.

## 🏗️ Architecture

The blockchain component provides:

- **Immutable Certificate Storage**: Store SHA-256 hashes of wipe certificates on-chain
- **Compliance Standards Tracking**: Support for NIST SP 800-88, DoD 5220.22-M, and other standards
- **Role-Based Access Control**: Separate roles for certificate issuers, verifiers, and administrators
- **Gas Optimization**: Efficient storage and batch operations to minimize transaction costs
- **Multi-Network Support**: Deploy on Ethereum, Polygon, Arbitrum, Optimism, and testnets

## 📋 Smart Contracts

### CertificateRegistry.sol

The main contract for certificate storage and verification:

#### Key Features
- ✅ Store certificate hashes with metadata (algorithm, device ID, compliance standard)
- ✅ Verify certificate existence and authenticity
- ✅ Role-based permissions (Issuer, Verifier, Admin)
- ✅ Batch operations for gas efficiency
- ✅ Pausable functionality for emergency stops
- ✅ Event emission for off-chain monitoring
- ✅ Support for digital signatures
- ✅ IPFS metadata URI support

#### Compliance Standards
```solidity
enum WipeStandard {
    NIST_SP_800_88,     // NIST SP 800-88 Rev. 1
    DOD_5220_22_M,      // DoD 5220.22-M
    BSI_GS,             // BSI-GS (German Federal Office)
    CESG_CPA,           // CESG CPA (UK)
    CUSTOM              // Custom standard
}
```

#### Main Functions
- `storeCertificate()`: Store a new certificate hash with metadata
- `batchStoreCertificates()`: Store multiple certificates in one transaction
- `verifyCertificate()`: Check if a certificate exists and get its details
- `hasHash()`: Simple existence check for a certificate hash
- `getCertificatesByIssuer()`: Get certificates issued by a specific address
- `getCertificatesByStandard()`: Get certificates by compliance standard

## 🚀 Quick Start

### Prerequisites
- Node.js 16+ 
- npm or yarn
- Git

### Installation

1. **Clone and setup**:
```bash
cd blockchain/
npm install
```

2. **Configure environment**:
```bash
cp .env.example .env
# Edit .env with your configuration
```

3. **Compile contracts**:
```bash
npm run compile
```

4. **Run tests**:
```bash
npm test
npm run test:coverage
```

5. **Deploy locally**:
```bash
# Terminal 1: Start local blockchain
npm run node

# Terminal 2: Deploy contracts
npm run deploy:local
```

## 📦 Deployment

### Local Development
```bash
# Start Hardhat node
npm run node

# Deploy to local network
npm run deploy:local
```

### Testnets
```bash
# Deploy to Goerli testnet
npm run deploy:goerli

# Deploy to Sepolia testnet
npm run deploy:sepolia

# Deploy to Polygon Mumbai testnet
npm run deploy:mumbai
```

### Mainnet (Production)
```bash
# Deploy to Ethereum mainnet
npm run deploy:mainnet

# Deploy to Polygon mainnet
npm run deploy:polygon
```

### Contract Verification
```bash
# Verify on Etherscan
npm run verify:goerli <CONTRACT_ADDRESS> <CONSTRUCTOR_ARGS>

# Verify on Polygonscan
npm run verify:mumbai <CONTRACT_ADDRESS> <CONSTRUCTOR_ARGS>
```

## 🔧 Configuration

### Environment Variables

Create a `.env` file with the following variables:

```env
# Essential Configuration
PRIVATE_KEY=0x...                           # Deployer private key
INFURA_API_KEY=...                          # Infura project ID
ETHERSCAN_API_KEY=...                       # For contract verification
POLYGONSCAN_API_KEY=...                     # For Polygon verification

# API Integration  
CHAIN_PROVIDER_URL=http://127.0.0.1:8545   # Blockchain RPC URL
CHAIN_CONTRACT_ADDRESS=0x...               # Deployed contract address
CHAIN_PRIVATE_KEY=0x...                    # Certificate issuer private key

# Optional
COINMARKETCAP_API_KEY=...                  # For gas cost reporting
REPORT_GAS=true                            # Enable gas reporting
```

### Network Configuration

The contracts support deployment on:

- **Local**: Hardhat network (chainId: 31337)
- **Testnets**: Goerli, Sepolia, Mumbai
- **Mainnets**: Ethereum, Polygon, Arbitrum, Optimism

## 📊 Usage Examples

### Storing a Certificate

```javascript
const certificateRegistry = await ethers.getContract("CertificateRegistry");

// Store a certificate
const tx = await certificateRegistry.storeCertificate(
    "0x1234567890abcdef...",  // Certificate hash
    "0xabcdef1234567890...",  // Device ID
    "NIST-clear",             // Algorithm
    0,                        // NIST_SP_800_88 standard
    1073741824,              // Bytes wiped (1GB)
    "0x",                    // Digital signature
    "ipfs://QmXXXXXX"        // Metadata URI
);

await tx.wait();
console.log("Certificate stored successfully!");
```

### Verifying a Certificate

```javascript
const certificateHash = "0x1234567890abcdef...";
const [exists, certificate] = await certificateRegistry.verifyCertificate(certificateHash);

if (exists) {
    console.log("Certificate found!");
    console.log("Issuer:", certificate.issuer);
    console.log("Algorithm:", certificate.algorithm);
    console.log("Bytes Wiped:", certificate.bytesWiped.toString());
    console.log("Standard:", certificate.standard);
} else {
    console.log("Certificate not found or invalid");
}
```

### Batch Operations

```javascript
const certificates = [
    {
        hash: "0x1234...",
        deviceId: "0xabcd...",
        algorithm: "NIST-clear",
        standard: 0,
        bytesWiped: 1073741824,
        signature: "0x",
        metadataURI: ""
    },
    // ... more certificates
];

const tx = await certificateRegistry.batchStoreCertificates(certificates);
await tx.wait();
console.log(`${certificates.length} certificates stored!`);
```

## 🧪 Testing

### Run All Tests
```bash
npm test
```

### Coverage Report
```bash
npm run test:coverage
```

### Gas Usage Report
```bash
npm run test:gas
```

### Test Specific Files
```bash
npx hardhat test test/CertificateRegistry.test.js
```

## 🔒 Security Features

### Access Control
- **Certificate Issuers**: Can store new certificates
- **Verifiers**: Can verify certificates (read-only)
- **Administrators**: Can manage roles and pause contract
- **Owner**: Has ultimate control over contract

### Security Measures
- ✅ ReentrancyGuard protection
- ✅ Pausable functionality
- ✅ Role-based access control
- ✅ Input validation
- ✅ Gas limit protections
- ✅ Signature verification support
- ✅ Emergency withdrawal function

### Audit Considerations
- Smart contract size optimization
- Gas usage optimization
- Event logging for transparency
- Comprehensive test coverage
- Static analysis with Slither
- Formal verification ready

## 📈 Gas Optimization

### Batch Operations
Store multiple certificates in a single transaction:
```bash
# Single certificate: ~100,000 gas
# Batch of 10: ~600,000 gas (60,000 per certificate)
# Batch of 50: ~2,500,000 gas (50,000 per certificate)
```

### Storage Optimization
- Packed structs to minimize storage slots
- Efficient mappings and arrays
- Gas-optimized loops and conditionals

## 🌐 Integration with Verification API

The smart contracts integrate seamlessly with the Node.js verification API:

```javascript
// API automatically records certificates on blockchain
import { recordOnChain, isOnChain } from './chain.js';

// When generating a certificate
const success = await recordOnChain(certificateHash, {
    target: '/dev/sda',
    algorithm: 'NIST-clear',
    bytes_written: 1073741824,
    started_at: '2025-01-01T00:00:00Z',
    finished_at: '2025-01-01T01:00:00Z'
});

// When verifying
const exists = await isOnChain(certificateHash);
```

## 🔍 Monitoring and Analytics

### Events to Monitor
- `CertificateStored`: New certificate added
- `DeviceRegistered`: New device registered
- `IssuerAdded/Removed`: Role changes
- `Paused/Unpaused`: Contract state changes

### Query Functions
```javascript
// Get contract statistics
const stats = await certificateRegistry.getStats();
console.log(`Total certificates: ${stats._totalCertificates}`);
console.log(`Total issuers: ${stats._totalIssuers}`);
console.log(`Total devices: ${stats._totalDevices}`);

// Get certificates by issuer
const [hashes, hasMore] = await certificateRegistry.getCertificatesByIssuer(
    issuerAddress, 
    0,    // offset
    10    // limit
);
```

## 📚 API Reference

### Read Functions
- `verifyCertificate(bytes32 hash)` → `(bool exists, Certificate certificate)`
- `hasHash(bytes32 hash)` → `bool exists`
- `getCertificate(bytes32 hash)` → `Certificate certificate`
- `getCertificatesByIssuer(address issuer, uint256 offset, uint256 limit)` → `(bytes32[] hashes, bool hasMore)`
- `getCertificatesByStandard(WipeStandard standard, uint256 offset, uint256 limit)` → `(bytes32[] hashes, bool hasMore)`
- `getStats()` → `(uint256 totalCertificates, uint256 totalIssuers, uint256 totalDevices)`

### Write Functions (Require Appropriate Role)
- `storeCertificate(...)` - Store single certificate
- `batchStoreCertificates(...)` - Store multiple certificates
- `addIssuer(address issuer)` - Add certificate issuer (Admin only)
- `removeIssuer(address issuer)` - Remove certificate issuer (Admin only)
- `pause()` / `unpause()` - Emergency controls (Admin only)

## 🚨 Emergency Procedures

### Pause Contract
```bash
npx hardhat run scripts/emergency-pause.js --network <NETWORK>
```

### Upgrade Contract (Future)
The contract is designed to be upgradeable using OpenZeppelin's proxy patterns in future versions.

### Emergency Withdrawal
```bash
npx hardhat run scripts/emergency-withdraw.js --network <NETWORK>
```

## 🐛 Troubleshooting

### Common Issues

1. **Deployment Fails**
   ```bash
   # Check gas price and network status
   npm run compile
   npx hardhat verify --list-networks
   ```

2. **Transaction Reverts**
   ```bash
   # Check role permissions and contract state
   npx hardhat console --network localhost
   ```

3. **Gas Estimation Errors**
   ```bash
   # Increase gas limit in hardhat.config.js
   gas: 6000000
   ```

### Debug Commands
```bash
# Check contract size
npm run size

# Analyze with Slither (requires Python)
npm run analyze

# Flatten for verification
npm run flatten
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Add comprehensive tests
4. Run security analysis
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](../LICENSE) file for details.

## 🔗 Links

- [Ethereum Development Documentation](https://ethereum.org/developers/)
- [Hardhat Documentation](https://hardhat.org/docs)
- [OpenZeppelin Contracts](https://openzeppelin.com/contracts/)
- [Solidity Documentation](https://docs.soliditylang.org/)

---

**⚠️ Security Notice**: This code is for educational and demonstration purposes as part of the SIH (Smart India Hackathon). For production use, conduct thorough security audits and testing.