# ISO Builder (Debian live-build via Docker)

This builds a bootable ISO that bundles the rust-wipe CLI and auto-launches a safe, gated wipe menu on tty1. Designed for use in a lab or service environment — use extreme care.

Prereqs
- Docker Desktop (Windows/macOS) or Docker Engine (Linux)

Build on Windows (PowerShell)
- Run: infra/iso-builder/build.ps1
- Output: out/secure-wipe.iso (at repo root)

Build on Linux/macOS (bash)
- Run: infra/iso-builder/build.sh
- Output: out/secure-wipe.iso (at repo root)

What the ISO includes
- rust-wipe CLI (compiled in container)
- Utilities: util-linux, parted, hdparm, nvme-cli, smartmontools, etc.
- Auto-start script: on login to tty1, rust-wipe menu is launched

Notes
- The menu is interactive and enforces explicit confirmations.
- All destructive operations remain gated; verify the target path carefully.
- For NVMe/SATA secure erase, prefer SecureErase subcommand (Linux/macOS) when supported. Otherwise, use nist-clear/dod-5220 patterns.
