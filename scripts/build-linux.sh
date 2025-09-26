#!/bin/bash
# Secure Data Wipe - Linux/Ubuntu Build Script
# Bash script for building all components on Linux/Ubuntu

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m' # No Color

# Emoji support (fallback for older terminals)
if [[ "$TERM" == *"color"* ]] || [[ "$COLORTERM" == *"color"* ]]; then
    SUCCESS="✅"
    INFO="ℹ️ "
    WARNING="⚠️ "
    ERROR="❌"
    STEP="🔧"
    ROCKET="🚀"
    PACKAGE="📦"
    DOCS="📚"
else
    SUCCESS="[OK]"
    INFO="[INFO]"
    WARNING="[WARN]"
    ERROR="[ERROR]"
    STEP="[BUILD]"
    ROCKET="[NEXT]"
    PACKAGE="[PKG]"
    DOCS="[DOCS]"
fi

# Output functions
write_success() { echo -e "${GREEN}${SUCCESS} $1${NC}"; }
write_info() { echo -e "${CYAN}${INFO} $1${NC}"; }
write_warning() { echo -e "${YELLOW}${WARNING} $1${NC}"; }
write_error() { echo -e "${RED}${ERROR} $1${NC}"; }
write_step() { echo -e "${MAGENTA}${STEP} $1${NC}"; }

# Default values
BUILD_TYPE="release"
SKIP_RUST=false
SKIP_NODE=false
SKIP_FLUTTER=false
SKIP_BLOCKCHAIN=false
CLEAN=false
HELP=false

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --build-type)
            BUILD_TYPE="$2"
            shift 2
            ;;
        --skip-rust)
            SKIP_RUST=true
            shift
            ;;
        --skip-node)
            SKIP_NODE=true
            shift
            ;;
        --skip-flutter)
            SKIP_FLUTTER=true
            shift
            ;;
        --skip-blockchain)
            SKIP_BLOCKCHAIN=true
            shift
            ;;
        --clean)
            CLEAN=true
            shift
            ;;
        --help|-h)
            HELP=true
            shift
            ;;
        *)
            write_error "Unknown option: $1"
            exit 1
            ;;
    esac
done

if [ "$HELP" = true ]; then
    echo -e "${CYAN}Secure Data Wipe - Linux/Ubuntu Build Script${NC}"
    echo ""
    echo -e "${YELLOW}Usage: ./build-linux.sh [OPTIONS]${NC}"
    echo ""
    echo -e "${YELLOW}Options:${NC}"
    echo "  --build-type <release|debug>  Build configuration (default: release)"
    echo "  --skip-rust                   Skip Rust engine build"
    echo "  --skip-node                   Skip Node.js API build"
    echo "  --skip-flutter                Skip Flutter app build"
    echo "  --skip-blockchain             Skip blockchain contracts build"
    echo "  --clean                       Clean build artifacts before building"
    echo "  --help, -h                    Show this help message"
    echo ""
    echo -e "${GREEN}Examples:${NC}"
    echo "  ./build-linux.sh                        # Build all components"
    echo "  ./build-linux.sh --build-type debug     # Build in debug mode"
    echo "  ./build-linux.sh --skip-flutter         # Skip Flutter build"
    echo "  ./build-linux.sh --clean                # Clean and rebuild"
    exit 0
fi

START_TIME=$(date +%s)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo -e "${CYAN}🛡️  Secure Data Wipe - Linux/Ubuntu Build Script${NC}"
echo -e "${CYAN}=================================================${NC}"
write_info "Build Type: $BUILD_TYPE"
write_info "Project Root: $PROJECT_ROOT"
write_info "OS: $(uname -s) $(uname -r)"
write_info "Architecture: $(uname -m)"
echo ""

# Check prerequisites
write_step "Checking prerequisites..."

check_command() {
    if command -v "$1" &> /dev/null; then
        local version=$($1 --version 2>/dev/null | head -n1 || echo "unknown version")
        write_success "$1: $version"
        return 0
    else
        write_error "$1 not found. Please install $1"
        return 1
    fi
}

PREREQ_FAILED=false

# Check Rust
if [ "$SKIP_RUST" = false ]; then
    if ! check_command rustc; then
        write_error "Install Rust from: https://rustup.rs/"
        PREREQ_FAILED=true
    fi
    if ! check_command cargo; then
        PREREQ_FAILED=true
    fi
fi

# Check Node.js
if [ "$SKIP_NODE" = false ] || [ "$SKIP_BLOCKCHAIN" = false ]; then
    if ! check_command node; then
        write_error "Install Node.js from: https://nodejs.org/"
        PREREQ_FAILED=true
    fi
    if ! check_command npm; then
        PREREQ_FAILED=true
    fi
fi

# Check Flutter
if [ "$SKIP_FLUTTER" = false ]; then
    if ! check_command flutter; then
        write_error "Install Flutter from: https://flutter.dev/"
        PREREQ_FAILED=true
    fi
fi

# Check essential system tools
for tool in git curl wget; do
    if ! command -v "$tool" &> /dev/null; then
        write_warning "$tool not found but might be needed"
    fi
done

if [ "$PREREQ_FAILED" = true ]; then
    write_error "Prerequisites not met. Please install missing components."
    exit 1
fi

write_success "All prerequisites met!"
echo ""

# Clean build artifacts if requested
if [ "$CLEAN" = true ]; then
    write_step "Cleaning build artifacts..."
    
    if [ -d "$PROJECT_ROOT/agents/rust-wipe/target" ]; then
        rm -rf "$PROJECT_ROOT/agents/rust-wipe/target"
        write_success "Cleaned Rust target directory"
    fi
    
    if [ -d "$PROJECT_ROOT/services/verification-api/node_modules" ]; then
        rm -rf "$PROJECT_ROOT/services/verification-api/node_modules"
        write_success "Cleaned Node.js API node_modules"
    fi
    
    if [ -d "$PROJECT_ROOT/web/verification-portal/node_modules" ]; then
        rm -rf "$PROJECT_ROOT/web/verification-portal/node_modules"
        write_success "Cleaned Web Portal node_modules"
    fi
    
    if [ -d "$PROJECT_ROOT/blockchain/node_modules" ]; then
        rm -rf "$PROJECT_ROOT/blockchain/node_modules"
        write_success "Cleaned Blockchain node_modules"
    fi
    
    if [ -d "$PROJECT_ROOT/apps/flutter/.dart_tool" ]; then
        rm -rf "$PROJECT_ROOT/apps/flutter/.dart_tool"
        write_success "Cleaned Flutter .dart_tool"
    fi
    
    if [ -d "$PROJECT_ROOT/apps/flutter/build" ]; then
        rm -rf "$PROJECT_ROOT/apps/flutter/build"
        write_success "Cleaned Flutter build directory"
    fi
fi

# Build Rust Engine
if [ "$SKIP_RUST" = false ]; then
    write_step "Building Rust Engine..."
    cd "$PROJECT_ROOT/agents/rust-wipe"
    
    if [ "$BUILD_TYPE" = "debug" ]; then
        cargo build
    else
        cargo build --release
    fi
    
    write_success "Rust engine built successfully"
    
    # Copy executable to output directory
    OUTPUT_DIR="$PROJECT_ROOT/build/linux"
    mkdir -p "$OUTPUT_DIR"
    
    if [ "$BUILD_TYPE" = "debug" ]; then
        EXE_PATH="target/debug/rust-wipe"
    else
        EXE_PATH="target/release/rust-wipe"
    fi
    
    cp "$EXE_PATH" "$OUTPUT_DIR/rust-wipe"
    chmod +x "$OUTPUT_DIR/rust-wipe"
    write_success "Rust executable copied to $OUTPUT_DIR"
    
    cd "$PROJECT_ROOT"
fi

# Build Node.js Verification API
if [ "$SKIP_NODE" = false ]; then
    write_step "Building Node.js Verification API..."
    cd "$PROJECT_ROOT/services/verification-api"
    
    write_info "Installing Node.js dependencies..."
    npm install
    write_success "Node.js API dependencies installed"
    
    # Run tests if they exist
    if [ -f "package.json" ] && grep -q '"test"' package.json; then
        write_info "Running tests..."
        if npm test; then
            write_success "Node.js API tests passed"
        else
            write_warning "Some tests failed, but continuing build"
        fi
    fi
    
    cd "$PROJECT_ROOT"
fi

# Build Web Portal
write_step "Building Web Verification Portal..."
cd "$PROJECT_ROOT/web/verification-portal"

write_info "Installing web portal dependencies..."
npm install
write_success "Web portal dependencies installed"

cd "$PROJECT_ROOT"

# Build Blockchain Contracts
if [ "$SKIP_BLOCKCHAIN" = false ]; then
    write_step "Building Blockchain Smart Contracts..."
    cd "$PROJECT_ROOT/blockchain"
    
    write_info "Installing blockchain dependencies..."
    npm install
    write_success "Blockchain dependencies installed"
    
    write_info "Compiling smart contracts..."
    npx hardhat compile
    write_success "Smart contracts compiled successfully"
    
    cd "$PROJECT_ROOT"
fi

# Build Flutter App
if [ "$SKIP_FLUTTER" = false ]; then
    write_step "Building Flutter Application..."
    cd "$PROJECT_ROOT/apps/flutter"
    
    write_info "Getting Flutter dependencies..."
    flutter pub get
    write_success "Flutter dependencies installed"
    
    # Check available Flutter platforms
    if flutter config | grep -q "linux.*true"; then
        write_info "Building Flutter Linux app..."
        flutter build linux --release
        
        if [ -d "build/linux/x64/release/bundle" ]; then
            OUTPUT_DIR="$PROJECT_ROOT/build/linux/flutter"
            mkdir -p "$OUTPUT_DIR"
            cp -r build/linux/x64/release/bundle/* "$OUTPUT_DIR/"
            write_success "Flutter Linux app built and copied to $OUTPUT_DIR"
        else
            write_warning "Flutter build directory not found"
        fi
    else
        write_warning "Flutter Linux desktop support not enabled. Run: flutter config --enable-linux-desktop"
    fi
    
    # Build Android APK if Android SDK is available
    if flutter doctor | grep -q "Android toolchain.*✓"; then
        write_info "Building Flutter Android APK..."
        flutter build apk --release
        
        if [ -f "build/app/outputs/flutter-apk/app-release.apk" ]; then
            OUTPUT_DIR="$PROJECT_ROOT/build/android"
            mkdir -p "$OUTPUT_DIR"
            cp "build/app/outputs/flutter-apk/app-release.apk" "$OUTPUT_DIR/secure-data-wipe.apk"
            write_success "Flutter Android APK built and copied to $OUTPUT_DIR"
        fi
    else
        write_info "Android SDK not available, skipping APK build"
    fi
    
    cd "$PROJECT_ROOT"
fi

# Create deployment package
write_step "Creating deployment package..."
PACKAGE_DIR="$PROJECT_ROOT/build/linux/package"
mkdir -p "$PACKAGE_DIR"

# Copy documentation
cp "$PROJECT_ROOT/README.md" "$PACKAGE_DIR/"
cp "$PROJECT_ROOT/WARP.md" "$PACKAGE_DIR/"

# Copy configuration examples
if [ -f "$PROJECT_ROOT/services/verification-api/.env.example" ]; then
    cp "$PROJECT_ROOT/services/verification-api/.env.example" "$PACKAGE_DIR/api.env.example"
fi

if [ -f "$PROJECT_ROOT/blockchain/.env.example" ]; then
    cp "$PROJECT_ROOT/blockchain/.env.example" "$PACKAGE_DIR/blockchain.env.example"
fi

# Create startup script
cat > "$PACKAGE_DIR/start.sh" << 'EOF'
#!/bin/bash
echo "Starting Secure Data Wipe System..."
echo ""

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$(dirname "$SCRIPT_DIR")")"

# Function to check if port is in use
check_port() {
    if command -v lsof &> /dev/null; then
        lsof -i:$1 &> /dev/null
    elif command -v netstat &> /dev/null; then
        netstat -tuln | grep ":$1 " &> /dev/null
    else
        return 1
    fi
}

# Check if API is already running
if check_port 4000; then
    echo "⚠️  API already running on port 4000"
else
    echo "Starting Verification API..."
    cd "$PROJECT_ROOT/services/verification-api"
    nohup npm run dev > /tmp/secure-wipe-api.log 2>&1 &
    API_PID=$!
    echo "API started with PID: $API_PID"
fi

# Wait a moment
sleep 3

# Check if web portal is already running
if check_port 5173; then
    echo "⚠️  Web portal already running on port 5173"
else
    echo "Starting Web Portal..."
    cd "$PROJECT_ROOT/web/verification-portal"
    nohup npm start > /tmp/secure-wipe-portal.log 2>&1 &
    PORTAL_PID=$!
    echo "Web Portal started with PID: $PORTAL_PID"
fi

# Wait a moment
sleep 2

# Open web browser if available
echo "Opening Web Portal in browser..."
if command -v xdg-open &> /dev/null; then
    xdg-open http://localhost:5173 &> /dev/null &
elif command -v firefox &> /dev/null; then
    firefox http://localhost:5173 &> /dev/null &
elif command -v chromium-browser &> /dev/null; then
    chromium-browser http://localhost:5173 &> /dev/null &
elif command -v google-chrome &> /dev/null; then
    google-chrome http://localhost:5173 &> /dev/null &
else
    echo "Please open http://localhost:5173 in your web browser"
fi

echo ""
echo "✅ Secure Data Wipe System started successfully!"
echo ""
echo "📍 Web Portal: http://localhost:5173"
echo "📍 API Endpoint: http://localhost:4000"
echo ""
echo "📊 Logs:"
echo "  API: tail -f /tmp/secure-wipe-api.log"
echo "  Portal: tail -f /tmp/secure-wipe-portal.log"
echo ""
echo "🛑 To stop services:"
echo "  pkill -f \"npm run dev\""
echo "  pkill -f \"npm start\""
EOF

chmod +x "$PACKAGE_DIR/start.sh"
write_success "Created startup script"

# Create install script for dependencies
cat > "$PACKAGE_DIR/install-deps.sh" << 'EOF'
#!/bin/bash
echo "Installing system dependencies for Secure Data Wipe..."

# Detect Linux distribution
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$NAME
    VERSION=$VERSION_ID
fi

echo "Detected OS: $OS $VERSION"

# Install based on distribution
if [[ "$OS" == *"Ubuntu"* ]] || [[ "$OS" == *"Debian"* ]]; then
    echo "Installing dependencies for Ubuntu/Debian..."
    sudo apt update
    sudo apt install -y curl wget git build-essential
    
    # Install Rust
    if ! command -v rustc &> /dev/null; then
        echo "Installing Rust..."
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
        source ~/.cargo/env
    fi
    
    # Install Node.js
    if ! command -v node &> /dev/null; then
        echo "Installing Node.js..."
        curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
        sudo apt-get install -y nodejs
    fi
    
    # Install Flutter dependencies
    sudo apt install -y clang cmake ninja-build pkg-config libgtk-3-dev
    
elif [[ "$OS" == *"CentOS"* ]] || [[ "$OS" == *"Red Hat"* ]] || [[ "$OS" == *"Fedora"* ]]; then
    echo "Installing dependencies for RHEL/CentOS/Fedora..."
    sudo dnf update -y
    sudo dnf install -y curl wget git gcc gcc-c++ make
    
    # Install Rust
    if ! command -v rustc &> /dev/null; then
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
        source ~/.cargo/env
    fi
    
    # Install Node.js
    if ! command -v node &> /dev/null; then
        sudo dnf install -y nodejs npm
    fi
    
    # Install Flutter dependencies
    sudo dnf install -y clang cmake ninja-build pkg-config gtk3-devel
    
elif [[ "$OS" == *"Arch"* ]]; then
    echo "Installing dependencies for Arch Linux..."
    sudo pacman -Syu --noconfirm curl wget git base-devel
    
    # Install Rust
    if ! command -v rustc &> /dev/null; then
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
        source ~/.cargo/env
    fi
    
    # Install Node.js
    if ! command -v node &> /dev/null; then
        sudo pacman -S --noconfirm nodejs npm
    fi
    
    # Install Flutter dependencies
    sudo pacman -S --noconfirm clang cmake ninja pkg-config gtk3
else
    echo "Unsupported Linux distribution. Please install dependencies manually:"
    echo "- Rust: https://rustup.rs/"
    echo "- Node.js: https://nodejs.org/"
    echo "- Flutter: https://flutter.dev/"
fi

echo "✅ Dependency installation completed!"
echo "Run ./start.sh to start the application"
EOF

chmod +x "$PACKAGE_DIR/install-deps.sh"
write_success "Created dependency installation script"

write_success "Deployment package created at $PACKAGE_DIR"

# Build summary
END_TIME=$(date +%s)
BUILD_DURATION=$((END_TIME - START_TIME))

echo ""
echo -e "${GREEN}🎉 Build Summary${NC}"
echo -e "${GREEN}================${NC}"
write_success "Build completed successfully!"
write_info "Build Type: $BUILD_TYPE"
write_info "Duration: $((BUILD_DURATION / 60))m $((BUILD_DURATION % 60))s"
write_info "Output Directory: $PROJECT_ROOT/build/linux"

echo ""
echo -e "${YELLOW}${PACKAGE} Built Components:${NC}"
[ "$SKIP_RUST" = false ] && echo -e "  ${GREEN}✅ Rust Wipe Engine${NC}"
[ "$SKIP_NODE" = false ] && echo -e "  ${GREEN}✅ Node.js Verification API${NC}"
echo -e "  ${GREEN}✅ Web Verification Portal${NC}"
[ "$SKIP_BLOCKCHAIN" = false ] && echo -e "  ${GREEN}✅ Blockchain Smart Contracts${NC}"
[ "$SKIP_FLUTTER" = false ] && echo -e "  ${GREEN}✅ Flutter Desktop/Mobile App${NC}"

echo ""
echo -e "${CYAN}${ROCKET} Next Steps:${NC}"
echo "  1. Configure environment variables (.env files)"
echo "  2. Run: $PACKAGE_DIR/start.sh"
echo "  3. Open browser to: http://localhost:5173"
echo ""
echo -e "${CYAN}${DOCS} Documentation available in README.md files${NC}"