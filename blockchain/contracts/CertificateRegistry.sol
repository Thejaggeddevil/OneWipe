// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";
import "@openzeppelin/contracts/security/Pausable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";

/**
 * @title CertificateRegistry
 * @dev Smart contract for storing and verifying secure data wipe certificate hashes
 * @notice This contract provides tamper-proof storage for certificate verification
 */
contract CertificateRegistry is Ownable, AccessControl, Pausable, ReentrancyGuard {
    using ECDSA for bytes32;
    using MessageHashUtils for bytes32;

    // Role definitions
    bytes32 public constant CERTIFICATE_ISSUER_ROLE = keccak256("CERTIFICATE_ISSUER_ROLE");
    bytes32 public constant VERIFIER_ROLE = keccak256("VERIFIER_ROLE");
    bytes32 public constant ADMIN_ROLE = keccak256("ADMIN_ROLE");

    // Certificate structure
    struct Certificate {
        bytes32 hash;                    // SHA-256 hash of the certificate
        address issuer;                  // Address that issued the certificate
        uint256 timestamp;               // Block timestamp when stored
        bytes32 deviceId;                // Unique device identifier
        string algorithm;                // Wiping algorithm used (e.g., "NIST-clear", "DoD-5220")
        WipeStandard standard;           // Compliance standard
        uint256 bytesWiped;             // Number of bytes wiped
        bool isVerified;                // Verification status
        bytes signature;                // Digital signature of the certificate
        string metadataURI;             // Optional IPFS URI for additional metadata
    }

    // Compliance standards enum
    enum WipeStandard {
        NIST_SP_800_88,     // NIST SP 800-88 Rev. 1
        DOD_5220_22_M,      // DoD 5220.22-M
        BSI_GS,             // BSI-GS (German Federal Office)
        CESG_CPA,           // CESG CPA (UK)
        CUSTOM              // Custom standard
    }

    // State variables
    mapping(bytes32 => Certificate) private certificates;
    mapping(address => uint256) public issuerCertificateCount;
    mapping(bytes32 => bool) public deviceRegistry;
    
    bytes32[] private certificateHashes;
    uint256 public totalCertificates;
    uint256 public constant MAX_CERTIFICATES_PER_ISSUER = 10000;
    
    // Events
    event CertificateStored(
        bytes32 indexed hash,
        address indexed issuer,
        bytes32 indexed deviceId,
        uint256 timestamp,
        WipeStandard standard
    );
    
    event CertificateVerified(
        bytes32 indexed hash,
        address indexed verifier,
        bool verified
    );
    
    event DeviceRegistered(bytes32 indexed deviceId, address indexed issuer);
    event IssuerAdded(address indexed issuer);
    event IssuerRemoved(address indexed issuer);
    
    // Modifiers
    modifier validHash(bytes32 _hash) {
        require(_hash != bytes32(0), "Invalid hash: cannot be zero");
        _;
    }
    
    modifier certificateExists(bytes32 _hash) {
        require(certificates[_hash].hash != bytes32(0), "Certificate does not exist");
        _;
    }
    
    modifier certificateNotExists(bytes32 _hash) {
        require(certificates[_hash].hash == bytes32(0), "Certificate already exists");
        _;
    }

    /**
     * @dev Constructor sets up the contract with initial roles
     * @param _initialOwner Address of the initial owner
     */
    constructor(address _initialOwner) {
        require(_initialOwner != address(0), "Invalid initial owner");
        
        _transferOwnership(_initialOwner);
        _grantRole(DEFAULT_ADMIN_ROLE, _initialOwner);
        _grantRole(ADMIN_ROLE, _initialOwner);
        _grantRole(CERTIFICATE_ISSUER_ROLE, _initialOwner);
        _grantRole(VERIFIER_ROLE, _initialOwner);
    }

    /**
     * @dev Store a certificate hash with metadata
     * @param _hash SHA-256 hash of the certificate
     * @param _deviceId Unique device identifier
     * @param _algorithm Wiping algorithm used
     * @param _standard Compliance standard
     * @param _bytesWiped Number of bytes wiped
     * @param _signature Digital signature of the certificate
     * @param _metadataURI Optional IPFS URI for metadata
     */
    function storeCertificate(
        bytes32 _hash,
        bytes32 _deviceId,
        string memory _algorithm,
        WipeStandard _standard,
        uint256 _bytesWiped,
        bytes memory _signature,
        string memory _metadataURI
    ) 
        external 
        onlyRole(CERTIFICATE_ISSUER_ROLE)
        whenNotPaused
        validHash(_hash)
        certificateNotExists(_hash)
        nonReentrant
    {
        require(_bytesWiped > 0, "Bytes wiped must be greater than 0");
        require(bytes(_algorithm).length > 0, "Algorithm cannot be empty");
        require(issuerCertificateCount[msg.sender] < MAX_CERTIFICATES_PER_ISSUER, "Max certificates per issuer exceeded");
        
        // Verify signature if provided
        if (_signature.length > 0) {
            bytes32 messageHash = keccak256(abi.encodePacked(_hash, _deviceId, _algorithm, _bytesWiped));
            bytes32 ethSignedMessageHash = messageHash.toEthSignedMessageHash();
            address signer = ethSignedMessageHash.recover(_signature);
            require(signer == msg.sender, "Invalid signature");
        }

        // Create certificate
        certificates[_hash] = Certificate({
            hash: _hash,
            issuer: msg.sender,
            timestamp: block.timestamp,
            deviceId: _deviceId,
            algorithm: _algorithm,
            standard: _standard,
            bytesWiped: _bytesWiped,
            isVerified: true, // Automatically verified when stored by authorized issuer
            signature: _signature,
            metadataURI: _metadataURI
        });

        // Update counters and arrays
        certificateHashes.push(_hash);
        totalCertificates++;
        issuerCertificateCount[msg.sender]++;
        
        // Register device if not already registered
        if (!deviceRegistry[_deviceId]) {
            deviceRegistry[_deviceId] = true;
            emit DeviceRegistered(_deviceId, msg.sender);
        }

        emit CertificateStored(_hash, msg.sender, _deviceId, block.timestamp, _standard);
    }

    /**
     * @dev Batch store multiple certificates (gas optimization)
     * @param _certificates Array of certificate data
     */
    struct CertificateData {
        bytes32 hash;
        bytes32 deviceId;
        string algorithm;
        WipeStandard standard;
        uint256 bytesWiped;
        bytes signature;
        string metadataURI;
    }

    function batchStoreCertificates(CertificateData[] memory _certificates) 
        external 
        onlyRole(CERTIFICATE_ISSUER_ROLE)
        whenNotPaused
        nonReentrant
    {
        require(_certificates.length > 0, "No certificates provided");
        require(_certificates.length <= 100, "Too many certificates (max 100)");
        require(
            issuerCertificateCount[msg.sender] + _certificates.length <= MAX_CERTIFICATES_PER_ISSUER,
            "Would exceed max certificates per issuer"
        );

        for (uint256 i = 0; i < _certificates.length; i++) {
            CertificateData memory cert = _certificates[i];
            
            require(cert.hash != bytes32(0), "Invalid hash");
            require(certificates[cert.hash].hash == bytes32(0), "Certificate already exists");
            require(cert.bytesWiped > 0, "Bytes wiped must be greater than 0");
            require(bytes(cert.algorithm).length > 0, "Algorithm cannot be empty");

            certificates[cert.hash] = Certificate({
                hash: cert.hash,
                issuer: msg.sender,
                timestamp: block.timestamp,
                deviceId: cert.deviceId,
                algorithm: cert.algorithm,
                standard: cert.standard,
                bytesWiped: cert.bytesWiped,
                isVerified: true,
                signature: cert.signature,
                metadataURI: cert.metadataURI
            });

            certificateHashes.push(cert.hash);
            
            if (!deviceRegistry[cert.deviceId]) {
                deviceRegistry[cert.deviceId] = true;
                emit DeviceRegistered(cert.deviceId, msg.sender);
            }

            emit CertificateStored(cert.hash, msg.sender, cert.deviceId, block.timestamp, cert.standard);
        }

        totalCertificates += _certificates.length;
        issuerCertificateCount[msg.sender] += _certificates.length;
    }

    /**
     * @dev Verify a certificate hash exists and return its details
     * @param _hash Certificate hash to verify
     * @return exists Whether the certificate exists
     * @return certificate Certificate details if it exists
     */
    function verifyCertificate(bytes32 _hash) 
        external 
        view 
        validHash(_hash)
        returns (bool exists, Certificate memory certificate) 
    {
        certificate = certificates[_hash];
        exists = certificate.hash != bytes32(0);
    }

    /**
     * @dev Get certificate details by hash
     * @param _hash Certificate hash
     * @return certificate Certificate details
     */
    function getCertificate(bytes32 _hash) 
        external 
        view 
        validHash(_hash)
        certificateExists(_hash)
        returns (Certificate memory certificate) 
    {
        return certificates[_hash];
    }

    /**
     * @dev Check if a certificate hash exists
     * @param _hash Certificate hash to check
     * @return exists Whether the certificate exists
     */
    function hasHash(bytes32 _hash) external view returns (bool exists) {
        return certificates[_hash].hash != bytes32(0);
    }

    /**
     * @dev Get certificates by issuer with pagination
     * @param _issuer Issuer address
     * @param _offset Starting index
     * @param _limit Maximum number of results
     * @return hashes Array of certificate hashes
     * @return hasMore Whether there are more results
     */
    function getCertificatesByIssuer(address _issuer, uint256 _offset, uint256 _limit)
        external
        view
        returns (bytes32[] memory hashes, bool hasMore)
    {
        require(_limit > 0 && _limit <= 100, "Invalid limit");
        
        uint256 count = 0;
        uint256 found = 0;
        bytes32[] memory result = new bytes32[](_limit);
        
        for (uint256 i = 0; i < certificateHashes.length && found < _limit; i++) {
            if (certificates[certificateHashes[i]].issuer == _issuer) {
                if (count >= _offset) {
                    result[found] = certificateHashes[i];
                    found++;
                }
                count++;
            }
        }
        
        // Resize array to actual found count
        bytes32[] memory finalResult = new bytes32[](found);
        for (uint256 i = 0; i < found; i++) {
            finalResult[i] = result[i];
        }
        
        hasMore = count > _offset + _limit;
        return (finalResult, hasMore);
    }

    /**
     * @dev Get certificates by standard with pagination
     */
    function getCertificatesByStandard(WipeStandard _standard, uint256 _offset, uint256 _limit)
        external
        view
        returns (bytes32[] memory hashes, bool hasMore)
    {
        require(_limit > 0 && _limit <= 100, "Invalid limit");
        
        uint256 count = 0;
        uint256 found = 0;
        bytes32[] memory result = new bytes32[](_limit);
        
        for (uint256 i = 0; i < certificateHashes.length && found < _limit; i++) {
            if (certificates[certificateHashes[i]].standard == _standard) {
                if (count >= _offset) {
                    result[found] = certificateHashes[i];
                    found++;
                }
                count++;
            }
        }
        
        bytes32[] memory finalResult = new bytes32[](found);
        for (uint256 i = 0; i < found; i++) {
            finalResult[i] = result[i];
        }
        
        hasMore = count > _offset + _limit;
        return (finalResult, hasMore);
    }

    /**
     * @dev Admin functions
     */
    
    function addIssuer(address _issuer) external onlyRole(ADMIN_ROLE) {
        require(_issuer != address(0), "Invalid issuer address");
        _grantRole(CERTIFICATE_ISSUER_ROLE, _issuer);
        emit IssuerAdded(_issuer);
    }

    function removeIssuer(address _issuer) external onlyRole(ADMIN_ROLE) {
        _revokeRole(CERTIFICATE_ISSUER_ROLE, _issuer);
        emit IssuerRemoved(_issuer);
    }

    function addVerifier(address _verifier) external onlyRole(ADMIN_ROLE) {
        require(_verifier != address(0), "Invalid verifier address");
        _grantRole(VERIFIER_ROLE, _verifier);
    }

    function removeVerifier(address _verifier) external onlyRole(ADMIN_ROLE) {
        _revokeRole(VERIFIER_ROLE, _verifier);
    }

    function pause() external onlyRole(ADMIN_ROLE) {
        _pause();
    }

    function unpause() external onlyRole(ADMIN_ROLE) {
        _unpause();
    }

    /**
     * @dev Get contract statistics
     */
    function getStats() external view returns (
        uint256 _totalCertificates,
        uint256 _totalIssuers,
        uint256 _totalDevices
    ) {
        _totalCertificates = totalCertificates;
        _totalIssuers = getRoleMemberCount(CERTIFICATE_ISSUER_ROLE);
        
        // Count unique devices
        uint256 deviceCount = 0;
        for (uint256 i = 0; i < certificateHashes.length; i++) {
            bytes32 deviceId = certificates[certificateHashes[i]].deviceId;
            if (deviceRegistry[deviceId]) {
                deviceCount++;
            }
        }
        _totalDevices = deviceCount;
    }

    /**
     * @dev Emergency functions
     */
    function emergencyWithdraw() external onlyOwner {
        payable(owner()).transfer(address(this).balance);
    }

    /**
     * @dev Support for receiving Ether (for gas optimization funding)
     */
    receive() external payable {}
    fallback() external payable {}
}