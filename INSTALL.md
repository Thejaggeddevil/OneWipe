# 🚀 Installation Guide - Secure Data Wiping System

This guide covers installation on **Windows**, **Linux**, and **Ubuntu** systems.

## 📋 System Requirements

### Minimum Requirements
- **RAM**: 4GB (8GB recommended)
- **Storage**: 2GB free space
- **CPU**: x64 architecture
- **OS**: Windows 10+, Ubuntu 18.04+, or any modern Linux distribution

### Required Software
- **Node.js**: 16.x or higher
- **Rust**: Latest stable version
- **Flutter**: 3.10.0+ (optional, for mobile/desktop apps)
- **Git**: Latest version

---

## 🪟 Windows Installation

### Automatic Installation (Recommended)

1. **Download Prerequisites**:
   ```powershell
   # Install Chocolatey (package manager)
   Set-ExecutionPolicy Bypass -Scope Process -Force
   [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
   iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
   
   # Install dependencies
   choco install nodejs rust git flutter -y
   ```

2. **Clone and Build**:
   ```powershell
   git clone https://github.com/your-repo/sih-secure-data-wiping.git
   cd sih-secure-data-wiping
   .\scripts\build-windows.ps1
   ```

3. **Start the System**:
   ```powershell
   .\build\windows\package\start.bat
   ```

### Manual Installation

1. **Install Node.js**:
   - Download from: https://nodejs.org/
   - Choose LTS version (18.x or higher)
   - Run installer and follow prompts

2. **Install Rust**:
   ```powershell
   # Using Rustup (recommended)
   Invoke-WebRequest -Uri "https://win.rustup.rs/x86_64" -OutFile "rustup-init.exe"
   .\rustup-init.exe
   # Follow prompts and restart terminal
   ```

3. **Install Flutter** (Optional):
   - Download from: https://flutter.dev/docs/get-started/install/windows
   - Extract to `C:\flutter`
   - Add `C:\flutter\bin` to PATH
   - Run: `flutter doctor`

4. **Install Git**:
   - Download from: https://git-scm.com/download/win
   - Run installer with default settings

5. **Clone Repository**:
   ```powershell
   git clone https://github.com/your-repo/sih-secure-data-wiping.git
   cd sih-secure-data-wiping
   ```

6. **Build All Components**:
   ```powershell
   .\scripts\build-windows.ps1 -Help  # See all options
   .\scripts\build-windows.ps1        # Build everything
   ```

---

## 🐧 Linux/Ubuntu Installation

### Automatic Installation (Recommended)

1. **Download and Build**:
   ```bash
   # Clone repository
   git clone https://github.com/your-repo/sih-secure-data-wiping.git
   cd sih-secure-data-wiping
   
   # Install dependencies and build
   chmod +x scripts/build-linux.sh
   ./scripts/build-linux.sh
   ```

2. **Start the System**:
   ```bash
   ./build/linux/package/start.sh
   ```

### Manual Installation

#### Ubuntu/Debian:
```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install basic dependencies
sudo apt install -y curl wget git build-essential

# Install Node.js
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs

# Install Rust
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
source ~/.cargo/env

# Install Flutter dependencies (optional)
sudo apt install -y clang cmake ninja-build pkg-config libgtk-3-dev

# Install Flutter (optional)
git clone https://github.com/flutter/flutter.git -b stable ~/flutter
echo 'export PATH="$PATH:$HOME/flutter/bin"' >> ~/.bashrc
source ~/.bashrc
flutter doctor
```

#### CentOS/RHEL/Fedora:
```bash
# Update system
sudo dnf update -y

# Install basic dependencies
sudo dnf install -y curl wget git gcc gcc-c++ make

# Install Node.js
sudo dnf install -y nodejs npm

# Install Rust
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
source ~/.cargo/env

# Install Flutter dependencies (optional)
sudo dnf install -y clang cmake ninja-build pkg-config gtk3-devel
```

#### Arch Linux:
```bash
# Update system
sudo pacman -Syu

# Install dependencies
sudo pacman -S curl wget git base-devel nodejs npm

# Install Rust
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
source ~/.cargo/env

# Install Flutter dependencies (optional)
sudo pacman -S clang cmake ninja pkg-config gtk3
```

### Build the System:
```bash
# Clone repository
git clone https://github.com/your-repo/sih-secure-data-wiping.git
cd sih-secure-data-wiping

# Make scripts executable
chmod +x scripts/build-linux.sh

# Build (see all options)
./scripts/build-linux.sh --help

# Build everything
./scripts/build-linux.sh
```

---

## ⚡ Quick Start Guide

### 1. Verify Installation
```bash
# Check versions
node --version    # Should be v16+
rustc --version   # Should be 1.70+
flutter --version # Should be 3.10+ (optional)
```

### 2. Configure Environment
```bash
# Copy example configurations
cp services/verification-api/.env.example services/verification-api/.env
cp blockchain/.env.example blockchain/.env

# Edit configurations as needed
# Default settings work for local development
```

### 3. Start Services

#### Windows:
```powershell
# Automated startup
.\build\windows\package\start.bat

# Or manual startup
cd services\verification-api
npm run dev

# In another terminal
cd web\verification-portal  
npm start
```

#### Linux:
```bash
# Automated startup
./build/linux/package/start.sh

# Or manual startup
cd services/verification-api
npm run dev &

# Start web portal
cd ../web/verification-portal
npm start &
```

### 4. Access the System
- **Web Portal**: http://localhost:5173
- **API Endpoint**: http://localhost:4000
- **API Health**: http://localhost:4000/health

---

## 🔧 Advanced Configuration

### Environment Variables

#### Verification API (.env):
```env
PORT=4000
NODE_ENV=development

# Blockchain integration
CHAIN_PROVIDER_URL=http://127.0.0.1:8545
CHAIN_CONTRACT_ADDRESS=0x...
CHAIN_PRIVATE_KEY=0x...

# Certificate signing
SIGNING_KEY_PEM=path/to/signing-key.pem
SIGNING_KEY_PASS=your_passphrase

# Data directory
DATA_DIR=./data
```

#### Blockchain (.env):
```env
PRIVATE_KEY=0x...
INFURA_API_KEY=your_infura_key
ETHERSCAN_API_KEY=your_etherscan_key

# Network configuration
CHAIN_PROVIDER_URL=http://127.0.0.1:8545
NETWORK=localhost
```

### Service Ports
- **Verification API**: 4000
- **Web Portal**: 5173
- **Blockchain Node** (if local): 8545

### Build Options

#### Windows:
```powershell
# Clean build
.\scripts\build-windows.ps1 -Clean

# Debug build
.\scripts\build-windows.ps1 -BuildType Debug

# Skip components
.\scripts\build-windows.ps1 -SkipFlutter -SkipBlockchain

# Help
.\scripts\build-windows.ps1 -Help
```

#### Linux:
```bash
# Clean build
./scripts/build-linux.sh --clean

# Debug build
./scripts/build-linux.sh --build-type debug

# Skip components
./scripts/build-linux.sh --skip-flutter --skip-blockchain

# Help
./scripts/build-linux.sh --help
```

---

## 🛠️ Development Setup

### IDE Recommendations
- **Rust**: VS Code with rust-analyzer extension
- **Node.js**: VS Code with Node.js extensions
- **Flutter**: Android Studio or VS Code with Flutter/Dart extensions

### Development Commands
```bash
# Rust development
cd agents/rust-wipe
cargo run -- detect                    # Detect devices
cargo run -- wipe --target dummy.bin --dry-run  # Safe test

# API development
cd services/verification-api
npm run dev                            # Start with hot reload
npm test                              # Run tests

# Web portal development
cd web/verification-portal
npm start                             # Start development server

# Blockchain development
cd blockchain
npx hardhat node                      # Start local blockchain
npx hardhat compile                   # Compile contracts
npx hardhat test                      # Run contract tests
```

---

## 🚨 Troubleshooting

### Common Issues

#### Windows:
```powershell
# PowerShell execution policy error
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Rust not found after installation
# Restart terminal or run:
$env:PATH += ";$env:USERPROFILE\.cargo\bin"

# Node modules permission issues
npm install --global windows-build-tools
```

#### Linux:
```bash
# Permission denied errors
sudo chown -R $(whoami) ~/.npm
sudo chown -R $(whoami) ~/.cargo

# Flutter desktop not available
flutter config --enable-linux-desktop

# Missing system libraries
sudo apt install -y pkg-config libssl-dev
```

### Port Conflicts
```bash
# Check what's using a port
# Linux/macOS:
lsof -i :4000

# Windows:
netstat -ano | findstr :4000

# Kill process using port
# Linux/macOS:
kill -9 $(lsof -ti:4000)

# Windows:
taskkill /PID <PID_NUMBER> /F
```

### Build Failures
1. **Clear all caches**:
   ```bash
   # Remove node_modules
   find . -name "node_modules" -type d -exec rm -rf {} +
   
   # Clear Rust cache
   cargo clean
   
   # Clear Flutter cache
   flutter clean
   ```

2. **Reinstall dependencies**:
   ```bash
   npm install
   cargo build
   flutter pub get
   ```

### Service Issues
```bash
# Check service logs
# Linux:
tail -f /tmp/secure-wipe-api.log
tail -f /tmp/secure-wipe-portal.log

# Windows: Check console output in the command windows
```

---

## 📚 Next Steps

After installation:

1. **📖 Read Documentation**: Check README.md files in each component
2. **🧪 Run Tests**: Verify everything works with test commands
3. **⚙️ Configure**: Set up environment variables for your needs
4. **🔐 Security**: Generate proper certificates for production
5. **🚀 Deploy**: Follow deployment guides for production use

## 🤝 Getting Help

- **Issues**: Create GitHub issues for bugs
- **Documentation**: Check README.md files in each directory  
- **Community**: Join discussions in project repositories
- **Support**: Contact the development team

---

**✅ Installation Complete!** Your secure data wiping system should now be running at http://localhost:5173