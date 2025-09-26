# Secure Data Wipe - Windows Build Script
# PowerShell script for building all components on Windows

param(
    [string]$BuildType = "Release",
    [switch]$SkipRust = $false,
    [switch]$SkipNode = $false,
    [switch]$SkipFlutter = $false,
    [switch]$SkipBlockchain = $false,
    [switch]$Clean = $false,
    [switch]$Help = $false
)

if ($Help) {
    Write-Host "Secure Data Wipe - Windows Build Script" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Usage: .\build-windows.ps1 [OPTIONS]" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Options:" -ForegroundColor Yellow
    Write-Host "  -BuildType <Release|Debug>  Build configuration (default: Release)"
    Write-Host "  -SkipRust                   Skip Rust engine build"
    Write-Host "  -SkipNode                   Skip Node.js API build"
    Write-Host "  -SkipFlutter                Skip Flutter app build"
    Write-Host "  -SkipBlockchain             Skip blockchain contracts build"
    Write-Host "  -Clean                      Clean build artifacts before building"
    Write-Host "  -Help                       Show this help message"
    Write-Host ""
    Write-Host "Examples:" -ForegroundColor Green
    Write-Host "  .\build-windows.ps1                    # Build all components"
    Write-Host "  .\build-windows.ps1 -BuildType Debug  # Build in debug mode"
    Write-Host "  .\build-windows.ps1 -SkipFlutter      # Skip Flutter build"
    Write-Host "  .\build-windows.ps1 -Clean            # Clean and rebuild"
    exit 0
}

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# Colors for output
function Write-Success { param($Message) Write-Host "✅ $Message" -ForegroundColor Green }
function Write-Info { param($Message) Write-Host "ℹ️  $Message" -ForegroundColor Cyan }
function Write-Warning { param($Message) Write-Host "⚠️  $Message" -ForegroundColor Yellow }
function Write-Error { param($Message) Write-Host "❌ $Message" -ForegroundColor Red }
function Write-Step { param($Message) Write-Host "🔧 $Message" -ForegroundColor Magenta }

$StartTime = Get-Date
$ProjectRoot = Split-Path -Parent $PSScriptRoot

Write-Host "🛡️  Secure Data Wipe - Windows Build Script" -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan
Write-Info "Build Type: $BuildType"
Write-Info "Project Root: $ProjectRoot"
Write-Info "PowerShell Version: $($PSVersionTable.PSVersion)"
Write-Host ""

# Check prerequisites
Write-Step "Checking prerequisites..."

try {
    # Check Rust
    if (-not $SkipRust) {
        $rustVersion = & rustc --version 2>$null
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Rust: $rustVersion"
        } else {
            Write-Error "Rust not found. Install from https://rustup.rs/"
            exit 1
        }
    }

    # Check Node.js
    if (-not $SkipNode -or -not $SkipBlockchain) {
        $nodeVersion = & node --version 2>$null
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Node.js: $nodeVersion"
        } else {
            Write-Error "Node.js not found. Install from https://nodejs.org/"
            exit 1
        }
    }

    # Check Flutter
    if (-not $SkipFlutter) {
        $flutterVersion = & flutter --version 2>$null | Select-String "Flutter"
        if ($flutterVersion) {
            Write-Success "Flutter: $($flutterVersion.Line.Trim())"
        } else {
            Write-Error "Flutter not found. Install from https://flutter.dev/"
            exit 1
        }
    }

    Write-Success "All prerequisites met!"
} catch {
    Write-Error "Prerequisite check failed: $($_.Exception.Message)"
    exit 1
}

Write-Host ""

# Clean build artifacts if requested
if ($Clean) {
    Write-Step "Cleaning build artifacts..."
    
    if (Test-Path "$ProjectRoot\agents\rust-wipe\target") {
        Remove-Item "$ProjectRoot\agents\rust-wipe\target" -Recurse -Force
        Write-Success "Cleaned Rust target directory"
    }
    
    if (Test-Path "$ProjectRoot\services\verification-api\node_modules") {
        Remove-Item "$ProjectRoot\services\verification-api\node_modules" -Recurse -Force
        Write-Success "Cleaned Node.js API node_modules"
    }
    
    if (Test-Path "$ProjectRoot\web\verification-portal\node_modules") {
        Remove-Item "$ProjectRoot\web\verification-portal\node_modules" -Recurse -Force
        Write-Success "Cleaned Web Portal node_modules"
    }
    
    if (Test-Path "$ProjectRoot\blockchain\node_modules") {
        Remove-Item "$ProjectRoot\blockchain\node_modules" -Recurse -Force
        Write-Success "Cleaned Blockchain node_modules"
    }
    
    if (Test-Path "$ProjectRoot\apps\flutter\.dart_tool") {
        Remove-Item "$ProjectRoot\apps\flutter\.dart_tool" -Recurse -Force
        Write-Success "Cleaned Flutter .dart_tool"
    }
    
    if (Test-Path "$ProjectRoot\apps\flutter\build") {
        Remove-Item "$ProjectRoot\apps\flutter\build" -Recurse -Force
        Write-Success "Cleaned Flutter build directory"
    }
}

# Build Rust Engine
if (-not $SkipRust) {
    Write-Step "Building Rust Engine..."
    Push-Location "$ProjectRoot\agents\rust-wipe"
    
    try {
        if ($BuildType -eq "Debug") {
            & cargo build
        } else {
            & cargo build --release
        }
        
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Rust engine built successfully"
            
            # Copy executable to output directory
            $OutputDir = "$ProjectRoot\build\windows"
            New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
            
            $ExePath = if ($BuildType -eq "Debug") { 
                "target\debug\rust-wipe.exe" 
            } else { 
                "target\release\rust-wipe.exe" 
            }
            
            Copy-Item $ExePath "$OutputDir\rust-wipe.exe" -Force
            Write-Success "Rust executable copied to $OutputDir"
        } else {
            Write-Error "Rust build failed"
            exit 1
        }
    } catch {
        Write-Error "Rust build error: $($_.Exception.Message)"
        exit 1
    } finally {
        Pop-Location
    }
}

# Build Node.js Verification API
if (-not $SkipNode) {
    Write-Step "Building Node.js Verification API..."
    Push-Location "$ProjectRoot\services\verification-api"
    
    try {
        Write-Info "Installing Node.js dependencies..."
        & npm install
        
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Node.js API dependencies installed"
        } else {
            Write-Error "npm install failed for verification API"
            exit 1
        }
        
        # Run tests if they exist
        if (Test-Path "package.json") {
            $packageJson = Get-Content "package.json" | ConvertFrom-Json
            if ($packageJson.scripts.test) {
                Write-Info "Running tests..."
                & npm test
                
                if ($LASTEXITCODE -eq 0) {
                    Write-Success "Node.js API tests passed"
                } else {
                    Write-Warning "Some tests failed, but continuing build"
                }
            }
        }
    } catch {
        Write-Error "Node.js API build error: $($_.Exception.Message)"
        exit 1
    } finally {
        Pop-Location
    }
}

# Build Web Portal
Write-Step "Building Web Verification Portal..."
Push-Location "$ProjectRoot\web\verification-portal"

try {
    Write-Info "Installing web portal dependencies..."
    & npm install
    
    if ($LASTEXITCODE -eq 0) {
        Write-Success "Web portal dependencies installed"
    } else {
        Write-Error "npm install failed for web portal"
        exit 1
    }
} catch {
    Write-Error "Web portal build error: $($_.Exception.Message)"
    exit 1
} finally {
    Pop-Location
}

# Build Blockchain Contracts
if (-not $SkipBlockchain) {
    Write-Step "Building Blockchain Smart Contracts..."
    Push-Location "$ProjectRoot\blockchain"
    
    try {
        Write-Info "Installing blockchain dependencies..."
        & npm install
        
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Blockchain dependencies installed"
            
            Write-Info "Compiling smart contracts..."
            & npx hardhat compile
            
            if ($LASTEXITCODE -eq 0) {
                Write-Success "Smart contracts compiled successfully"
            } else {
                Write-Error "Smart contract compilation failed"
                exit 1
            }
        } else {
            Write-Error "npm install failed for blockchain"
            exit 1
        }
    } catch {
        Write-Error "Blockchain build error: $($_.Exception.Message)"
        exit 1
    } finally {
        Pop-Location
    }
}

# Build Flutter App
if (-not $SkipFlutter) {
    Write-Step "Building Flutter Application..."
    Push-Location "$ProjectRoot\apps\flutter"
    
    try {
        Write-Info "Getting Flutter dependencies..."
        & flutter pub get
        
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Flutter dependencies installed"
            
            # Build for Windows desktop
            Write-Info "Building Flutter Windows app..."
            & flutter build windows --release
            
            if ($LASTEXITCODE -eq 0) {
                Write-Success "Flutter Windows app built successfully"
                
                # Copy built app to output directory
                $OutputDir = "$ProjectRoot\build\windows\flutter"
                $FlutterBuildDir = "build\windows\runner\Release"
                
                if (Test-Path $FlutterBuildDir) {
                    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
                    Copy-Item "$FlutterBuildDir\*" $OutputDir -Recurse -Force
                    Write-Success "Flutter app copied to $OutputDir"
                } else {
                    Write-Warning "Flutter build directory not found"
                }
            } else {
                Write-Error "Flutter Windows build failed"
                exit 1
            }
        } else {
            Write-Error "Flutter pub get failed"
            exit 1
        }
    } catch {
        Write-Error "Flutter build error: $($_.Exception.Message)"
        exit 1
    } finally {
        Pop-Location
    }
}

# Create deployment package
Write-Step "Creating deployment package..."
$PackageDir = "$ProjectRoot\build\windows\package"
New-Item -ItemType Directory -Path $PackageDir -Force | Out-Null

try {
    # Copy documentation
    Copy-Item "$ProjectRoot\README.md" $PackageDir -Force
    Copy-Item "$ProjectRoot\WARP.md" $PackageDir -Force
    
    # Copy configuration examples
    if (Test-Path "$ProjectRoot\services\verification-api\.env.example") {
        Copy-Item "$ProjectRoot\services\verification-api\.env.example" "$PackageDir\api.env.example" -Force
    }
    
    if (Test-Path "$ProjectRoot\blockchain\.env.example") {
        Copy-Item "$ProjectRoot\blockchain\.env.example" "$PackageDir\blockchain.env.example" -Force
    }
    
    # Create startup scripts
    $StartScript = @"
@echo off
echo Starting Secure Data Wipe System...
echo.

REM Start verification API
echo Starting Verification API...
cd /d "$ProjectRoot\services\verification-api"
start "Verification API" cmd /k "npm run dev"

REM Wait a moment
timeout /t 3 /nobreak >nul

REM Start web portal
echo Starting Web Portal...
cd /d "$ProjectRoot\web\verification-portal"
start "Web Portal" cmd /k "npm start"

REM Wait a moment
timeout /t 2 /nobreak >nul

REM Open web browser
echo Opening Web Portal in browser...
start http://localhost:5173

echo.
echo ✅ Secure Data Wipe System started successfully!
echo.
echo 📍 Web Portal: http://localhost:5173
echo 📍 API Endpoint: http://localhost:4000
echo.
echo Press any key to close this window...
pause >nul
"@
    
    $StartScript | Out-File -FilePath "$PackageDir\start.bat" -Encoding ASCII
    Write-Success "Created startup script"
    
    Write-Success "Deployment package created at $PackageDir"
} catch {
    Write-Error "Package creation error: $($_.Exception.Message)"
    exit 1
}

# Build summary
$EndTime = Get-Date
$BuildDuration = $EndTime - $StartTime

Write-Host ""
Write-Host "🎉 Build Summary" -ForegroundColor Green
Write-Host "================" -ForegroundColor Green
Write-Success "Build completed successfully!"
Write-Info "Build Type: $BuildType"
Write-Info "Duration: $($BuildDuration.ToString('mm\:ss'))"
Write-Info "Output Directory: $ProjectRoot\build\windows"

Write-Host ""
Write-Host "📦 Built Components:" -ForegroundColor Yellow
if (-not $SkipRust) { Write-Host "  ✅ Rust Wipe Engine" -ForegroundColor Green }
if (-not $SkipNode) { Write-Host "  ✅ Node.js Verification API" -ForegroundColor Green }
Write-Host "  ✅ Web Verification Portal" -ForegroundColor Green
if (-not $SkipBlockchain) { Write-Host "  ✅ Blockchain Smart Contracts" -ForegroundColor Green }
if (-not $SkipFlutter) { Write-Host "  ✅ Flutter Desktop App" -ForegroundColor Green }

Write-Host ""
Write-Host "🚀 Next Steps:" -ForegroundColor Cyan
Write-Host "  1. Configure environment variables (.env files)" -ForegroundColor White
Write-Host "  2. Run: $PackageDir\start.bat" -ForegroundColor White
Write-Host "  3. Open browser to: http://localhost:5173" -ForegroundColor White
Write-Host ""
Write-Host "📚 Documentation available in README.md files" -ForegroundColor Cyan