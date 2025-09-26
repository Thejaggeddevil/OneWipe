$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = Resolve-Path "$here\..\.."
Push-Location $repo
Write-Host "Building ISO builder image..."
docker build -t sih-iso -f infra/iso-builder/Dockerfile .
New-Item -ItemType Directory -Force -Path "$repo\out" | Out-Null
Write-Host "Running ISO builder..."
docker run --rm -v "$repo\out:/out" sih-iso
Write-Host "ISO saved to $repo\out\secure-wipe.iso"
Pop-Location