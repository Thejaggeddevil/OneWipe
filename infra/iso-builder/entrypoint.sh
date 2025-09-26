#!/bin/bash
set -euo pipefail
cd /build
lb clean
lb config --architectures amd64 --binary-images iso-hybrid --debian-installer live --distribution bookworm
lb build
ISO_FILE="$(ls -1t live-image-amd64.hybrid.iso live-image-amd64.iso 2>/dev/null | head -n1 || true)"
if [ -z "$ISO_FILE" ]; then
  ISO_FILE="$(ls -1t *.iso 2>/dev/null | head -n1 || true)"
fi
if [ -n "$ISO_FILE" ]; then
  mkdir -p /out
  cp -v "$ISO_FILE" /out/secure-wipe.iso
  echo "ISO written to /out/secure-wipe.iso"
else
  echo "ISO not found after build"
  exit 1
fi
