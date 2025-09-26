import fs from 'fs';
import path from 'path';
import { ethers } from 'ethers';
import crypto from 'crypto';

const dataDir = process.env.DATA_DIR || path.resolve(process.cwd(), 'data');
const chainPath = path.join(dataDir, 'chain.json');

// Smart contract ABI for CertificateRegistry
const CERTIFICATE_REGISTRY_ABI = [
  "function storeCertificate(bytes32 _hash, bytes32 _deviceId, string memory _algorithm, uint8 _standard, uint256 _bytesWiped, bytes memory _signature, string memory _metadataURI) external",
  "function verifyCertificate(bytes32 _hash) external view returns (bool exists, tuple(bytes32 hash, address issuer, uint256 timestamp, bytes32 deviceId, string algorithm, uint8 standard, uint256 bytesWiped, bool isVerified, bytes signature, string metadataURI) certificate)",
  "function hasHash(bytes32 _hash) external view returns (bool exists)",
  "function getCertificate(bytes32 _hash) external view returns (tuple(bytes32 hash, address issuer, uint256 timestamp, bytes32 deviceId, string algorithm, uint8 standard, uint256 bytesWiped, bool isVerified, bytes signature, string metadataURI) certificate)",
  "event CertificateStored(bytes32 indexed hash, address indexed issuer, bytes32 indexed deviceId, uint256 timestamp, uint8 standard)"
];

// NIST standards mapping
const WipeStandard = {
  'NIST_SP_800_88': 0,
  'DOD_5220_22_M': 1,
  'BSI_GS': 2,
  'CESG_CPA': 3,
  'CUSTOM': 4
};

function ensureDataDir() {
  try { fs.mkdirSync(dataDir, { recursive: true }); } catch {}
}

function loadChain() {
  ensureDataDir();
  try { return JSON.parse(fs.readFileSync(chainPath, 'utf-8')); } catch { return []; }
}

function saveChain(arr) {
  ensureDataDir();
  try { fs.writeFileSync(chainPath, JSON.stringify(arr, null, 2)); } catch (e) { console.error('Failed to write chain:', e.message); }
}

function getWipeStandard(algorithm) {
  if (algorithm.toLowerCase().includes('nist')) return WipeStandard.NIST_SP_800_88;
  if (algorithm.toLowerCase().includes('dod')) return WipeStandard.DOD_5220_22_M;
  return WipeStandard.CUSTOM;
}

function generateDeviceId(target) {
  // Generate a deterministic device ID from target path
  return ethers.keccak256(ethers.toUtf8Bytes(target || 'unknown-device'));
}

export async function recordOnChain(hash, certificateData = {}) {
  const providerUrl = process.env.CHAIN_PROVIDER_URL;
  const privateKey = process.env.CHAIN_PRIVATE_KEY;
  const contractAddress = process.env.CHAIN_CONTRACT_ADDRESS;
  
  let onChainSuccess = false;
  
  if (providerUrl && privateKey && contractAddress) {
    try {
      console.log('🔗 Recording certificate on blockchain...');
      
      const provider = new ethers.JsonRpcProvider(providerUrl);
      const wallet = new ethers.Wallet(privateKey, provider);
      const contract = new ethers.Contract(contractAddress, CERTIFICATE_REGISTRY_ABI, wallet);
      
      // Prepare certificate data
      const hashBytes32 = typeof hash === 'string' && hash.startsWith('0x') ? hash : `0x${hash}`;
      const deviceId = generateDeviceId(certificateData.target);
      const algorithm = certificateData.algorithm || 'NIST-clear';
      const standard = getWipeStandard(algorithm);
      const bytesWiped = certificateData.bytes_written || 0;
      const signature = '0x'; // Empty signature for now
      const metadataURI = certificateData.metadata_uri || '';
      
      console.log(`📝 Storing certificate: ${hashBytes32.substring(0, 10)}...`);
      console.log(`🎯 Device ID: ${deviceId.substring(0, 10)}...`);
      console.log(`⚙️ Algorithm: ${algorithm}`);
      console.log(`📊 Bytes Wiped: ${bytesWiped}`);
      
      const tx = await contract.storeCertificate(
        hashBytes32,
        deviceId,
        algorithm,
        standard,
        bytesWiped,
        signature,
        metadataURI,
        {
          gasLimit: 500000,
          gasPrice: ethers.parseUnits('20', 'gwei')
        }
      );
      
      console.log(`⏳ Transaction submitted: ${tx.hash}`);
      const receipt = await tx.wait();
      console.log(`✅ Transaction confirmed in block ${receipt.blockNumber}`);
      
      onChainSuccess = true;
      
    } catch (e) {
      console.error('❌ recordOnChain failed:', e.message);
      if (e.reason) console.error('Reason:', e.reason);
      if (e.code) console.error('Code:', e.code);
    }
  } else {
    console.warn('⚠️ Blockchain configuration incomplete, using local storage only');
  }
  
  // Always save to local chain as backup
  const arr = loadChain();
  arr.push({ 
    hash, 
    ts: new Date().toISOString(),
    onChain: onChainSuccess,
    ...certificateData
  });
  saveChain(arr);
  
  return onChainSuccess;
}

export async function isOnChain(hash) {
  const providerUrl = process.env.CHAIN_PROVIDER_URL;
  const contractAddress = process.env.CHAIN_CONTRACT_ADDRESS;
  
  if (providerUrl && contractAddress) {
    try {
      console.log(`🔍 Verifying certificate on blockchain: ${hash.substring(0, 10)}...`);
      
      const provider = new ethers.JsonRpcProvider(providerUrl);
      const contract = new ethers.Contract(contractAddress, CERTIFICATE_REGISTRY_ABI, provider);
      
      const hashBytes32 = typeof hash === 'string' && hash.startsWith('0x') ? hash : `0x${hash}`;
      const exists = await contract.hasHash(hashBytes32);
      
      if (exists) {
        console.log('✅ Certificate found on blockchain');
        return true;
      } else {
        console.log('❌ Certificate not found on blockchain');
        return false;
      }
    } catch (e) {
      console.error('❌ isOnChain blockchain check failed:', e.message);
    }
  }
  
  // Fallback to local chain
  console.log('📁 Falling back to local chain verification');
  const arr = loadChain();
  const found = arr.some((x) => x && x.hash === hash);
  console.log(`${found ? '✅' : '❌'} Local verification result: ${found}`);
  return found;
}

export async function getCertificateDetails(hash) {
  const providerUrl = process.env.CHAIN_PROVIDER_URL;
  const contractAddress = process.env.CHAIN_CONTRACT_ADDRESS;
  
  if (providerUrl && contractAddress) {
    try {
      const provider = new ethers.JsonRpcProvider(providerUrl);
      const contract = new ethers.Contract(contractAddress, CERTIFICATE_REGISTRY_ABI, provider);
      
      const hashBytes32 = typeof hash === 'string' && hash.startsWith('0x') ? hash : `0x${hash}`;
      const [exists, certificate] = await contract.verifyCertificate(hashBytes32);
      
      if (exists) {
        return {
          hash: certificate.hash,
          issuer: certificate.issuer,
          timestamp: new Date(Number(certificate.timestamp) * 1000).toISOString(),
          deviceId: certificate.deviceId,
          algorithm: certificate.algorithm,
          standard: Object.keys(WipeStandard)[certificate.standard],
          bytesWiped: Number(certificate.bytesWiped),
          isVerified: certificate.isVerified,
          metadataURI: certificate.metadataURI,
          source: 'blockchain'
        };
      }
    } catch (e) {
      console.error('getCertificateDetails blockchain error:', e.message);
    }
  }
  
  // Fallback to local chain
  const arr = loadChain();
  const localCert = arr.find((x) => x && x.hash === hash);
  return localCert ? { ...localCert, source: 'local' } : null;
}
