# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

Project overview
- Monorepo for secure data wiping and third‑party verification. Active components in this repo today:
  - agents/rust-wipe: Rust CLI wipe engine (device detect, wipe, cert)
  - services/verification-api: Node.js/Express API stub for certificate verification
- Additional components mentioned in README (may be scaffolded later): Flutter app, verification portal, blockchain contracts, ISO builder.
- See docs/TECH_STACK.md and README.md for end‑to‑end flow and compliance targets (NIST SP 800‑88, DoD 5220.22‑M).

Common commands
Run commands from the component directory noted. Use PowerShell or your shell of choice.

Rust wipe engine (agents/rust-wipe)
- Build release: cargo build --release
- Build debug: cargo build
- Run (detect devices): cargo run -- detect
- Interactive menu (for bootable ISO): cargo run -- menu
- Run (wipe — dangerous, dry-run file): cargo run -- wipe --target "C:\\path\\to\\file.bin" --algorithm nist-clear --dry-run
- Run (real device wipe — highly destructive):
  - Windows example (run elevated):
    cargo run -- wipe --target "\\\\.\\PhysicalDrive1" --algorithm nist-clear --device-wipe --confirm-target "\\\\.\\PhysicalDrive1" --bytes 1073741824 --i-understand-destruction
  - Linux example (run as root):
    cargo run -- wipe --target "/dev/sdb" --algorithm dod-5220 --device-wipe --confirm-target "/dev/sdb" --i-understand-destruction
  - Linux purge (blkdiscard):
    cargo run -- wipe --target "/dev/nvme0n1" --algorithm nist-purge --device-wipe --confirm-target "/dev/nvme0n1" --i-understand-destruction
  - macOS example (run as root):
    cargo run -- wipe --target "/dev/rdisk2" --algorithm nist-clear --device-wipe --confirm-target "/dev/rdisk2" --bytes 1073741824 --i-understand-destruction
- Run (generate certificate from JSON log): cargo run -- cert --log path/to/log.json --output certificate.pdf
- Secure erase (dangerous):
  - Linux (root): cargo run -- secure-erase --target "/dev/sdX" --confirm-target "/dev/sdX" --i-understand-destruction
  - macOS (root): cargo run -- secure-erase --target "/dev/rdiskX" --confirm-target "/dev/rdiskX" --i-understand-destruction
- HPA/DCO (Linux only for removal):
  - Detect: cargo run -- hpa-dco detect --target "/dev/sdX"
  - Remove (dangerous): cargo run -- hpa-dco remove --target "/dev/sdX" --confirm-target "/dev/sdX" --i-understand-destruction
- Lint: cargo clippy --all-targets --all-features -- -D warnings
- Format: cargo fmt --all
- Test all: cargo test
- Run a single test (by name filter): cargo test <substring>
  - Example: cargo test device_detection

Bootable ISO (infra/iso-builder)
- Build on Windows (Docker Desktop): powershell -File infra/iso-builder/build.ps1
- Build on Linux/macOS: bash infra/iso-builder/build.sh
- Output: out/secure-wipe.iso
- Behavior: Auto-launch rust-wipe menu on tty1 after boot; destructive operations are gated by confirmations.

Verification API (services/verification-api)
- Optional blockchain integration: set CHAIN_PROVIDER_URL, CHAIN_PRIVATE_KEY, CHAIN_CONTRACT_ADDRESS, CHAIN_CONTRACT_ABI_PATH to record and verify hashes on a real network; otherwise a local chain replica file is used.
- Install deps: npm install
- Run dev server: npm run dev
  - Default port from src/index.js: PORT env var or 4000
- Docker build/run:
  - docker build -t verification-api:local services/verification-api
  - docker run --rm -p 4000:4000 -e PORT=4000 verification-api:local
- Docker Compose (API + Portal):
  - docker compose up --build
  - Portal on http://localhost:5173 and API on http://localhost:4000
- Health check: Invoke GET http://localhost:4000/health
- Generate PDF from log (curl example):
  - pwsh: Invoke-RestMethod -Uri http://localhost:4000/certificate/pdf -Method Post -Body (Get-Content path/to/log.json -Raw) -ContentType 'application/json' -OutFile certificate.pdf
  - The API returns headers: X-Certificate-Hash (SHA-256 of JSON), and if signing is configured: X-Certificate-Signature (base64 RSA-SHA256). Hashes are persisted on disk and recorded in a simple local chain file.
- Verify by hash (curl example):
  - pwsh: Invoke-RestMethod -Uri http://localhost:4000/verify -Method Post -Body (@{certificateHash='REPLACE_WITH_HASH'} | ConvertTo-Json) -ContentType 'application/json'
- Tests: npm test
- Env template: copy .env.example to .env and adjust as needed (e.g., PORT, DATA_DIR, optional SIGNING_KEY_PEM and SIGNING_KEY_PASS)
- Download detached signature: GET http://localhost:4000/certificate/signature/{X-Certificate-Hash}

High-level architecture and flow
- Core engine: A Rust CLI (clap) providing subcommands Detect, Wipe, and Cert.
  - Entry: agents/rust-wipe/src/main.rs
  - Detect: per‑OS enumeration implemented for:
    - Windows: PowerShell Get‑PhysicalDisk → JSON
    - Linux: lsblk -J
    - macOS: diskutil list (raw output wrapped as JSON)
- Wipe: supports NIST Clear (single‑pass zeros), DoD 5220.22‑M (0xFF, 0x00, random), and NIST Purge (Linux blkdiscard) with strict safety gates for device wipes. Secure erase/sanitize helpers are available on Linux/macOS (shelling to hdparm/nvme or diskutil). Windows secure erase is not yet implemented; use overwrite wipes there.
-  - Cert: JSON→PDF via local API, returns/prints X‑Certificate‑Hash header.
- Verification service: Minimal Express API for third‑party verification.
  - Entry: services/verification-api/src/index.js
  - Routes: GET /health, POST /verify (stub; expects certificateHash, returns placeholder response)
  - Future scope (from TECH_STACK.md): PDF generation (PDFKit), blockchain lookup, and Postgres for verification logs.
- End‑to‑end (from README/docs):
  1) Detect device → 2) Secure wipe → 3) Produce JSON logs + signed PDF → 4) Store certificate hash on blockchain → 5) Third parties verify via portal/API.

Repo-specific notes
- No repo‑level workspace managers (e.g., Cargo workspace, root package.json) are configured; run commands per component.
- The verification API now persists known certificate hashes to data/known_hashes.json and exposes CORS with X-Certificate-Hash.
- The web/verification-portal is a static MVP that can be opened directly in a browser and communicates with the API on http://localhost:4000.
- Local static server (optional): node web/verification-portal/server.mjs (PORT defaults to 5173) or docker compose up (see above)
- Portal E2E tests (Playwright): in web/verification-portal → npm install → npx playwright install → npm run test
- Destructive device wipes require: --device-wipe, --confirm-target (exact match), and --i-understand-destruction. --bytes is optional and will be auto-detected for common devices; override with --bytes if needed. Run as admin/root. Passing incorrect paths can permanently destroy data.
- Security/compliance goals are documented. Optional PDF signing is supported when SIGNING_KEY_PEM is configured. Blockchain anchoring is represented by a local chain file for now; real blockchain integration remains.
- Windows pass-through secure erase scaffold: disabled by default. To enable the scaffold (still non-operational by default), rebuild with cargo run --features win_ioctl and set env vars:
  - RUST_WIPE_WINDOWS_PASSTHROUGH=1, RUST_WIPE_WINDOWS_ALLOW_DANGER=YES, RUST_WIPE_WINDOWS_TARGET_WHITELIST=\\.\\PhysicalDriveN (semicolon-separated list)
  - Optional simulation (no device IOCTLs): RUST_WIPE_WINDOWS_SIMULATE=1 with a regular file target to exercise the code path safely.

References
- README.md: Monorepo structure, high‑level flow, quickstart commands.
- docs/TECH_STACK.md: Detailed technology choices and target workflow.
- agents/rust-wipe/Cargo.toml: Rust dependencies (anyhow, clap, log/env_logger, serde/serde_json).
- services/verification-api/package.json: ESM module, express/pdfkit/jsonwebtoken/pg/dotenv dependencies; dev script.
