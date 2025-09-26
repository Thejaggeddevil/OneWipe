#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
echo "Building ISO builder image..."
docker build -t sih-iso -f "$REPO_ROOT/infra/iso-builder/Dockerfile" "$REPO_ROOT"
mkdir -p "$REPO_ROOT/out"
echo "Running ISO builder..."
docker run --rm -v "$REPO_ROOT/out:/out" sih-iso
echo "ISO saved to $REPO_ROOT/out/secure-wipe.iso"
