const { network } = require("hardhat");
const { verify } = require("../utils/verify");
const { developmentChains } = require("../helper-hardhat-config");

module.exports = async ({ getNamedAccounts, deployments }) => {
    const { deploy, log } = deployments;
    const { deployer, admin } = await getNamedAccounts();
    
    log("----------------------------------------------------");
    log("Deploying CertificateRegistry...");
    
    const args = [deployer]; // Initial owner address
    
    const certificateRegistry = await deploy("CertificateRegistry", {
        from: deployer,
        args: args,
        log: true,
        waitConfirmations: network.config.blockConfirmations || 1,
        gasLimit: 6000000,
        gasPrice: network.config.gasPrice || "20000000000",
    });
    
    log(`CertificateRegistry deployed at ${certificateRegistry.address}`);
    
    // Verify the deployment on etherscan if not on development chain
    if (!developmentChains.includes(network.name) && process.env.ETHERSCAN_API_KEY) {
        log("Verifying contract on Etherscan...");
        await verify(certificateRegistry.address, args);
    }
    
    // Set up initial configuration
    if (network.name === "localhost" || network.name === "hardhat") {
        log("Setting up local development configuration...");
        
        const Contract = await ethers.getContractFactory("CertificateRegistry");
        const contract = Contract.attach(certificateRegistry.address);
        
        // Add admin as issuer and verifier
        if (admin && admin !== deployer) {
            log(`Adding ${admin} as certificate issuer and verifier...`);
            await contract.addIssuer(admin);
            await contract.addVerifier(admin);
        }
        
        // Add deployer as issuer and verifier (already has roles from constructor)
        log("Initial roles set up successfully");
        
        // Log contract stats
        const stats = await contract.getStats();
        log(`Contract Stats - Certificates: ${stats._totalCertificates}, Issuers: ${stats._totalIssuers}, Devices: ${stats._totalDevices}`);
    }
    
    log("----------------------------------------------------");
};

module.exports.tags = ["all", "certificate-registry", "main"];