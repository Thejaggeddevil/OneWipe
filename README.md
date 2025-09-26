# SIH: Secure Data Wiping for Trustworthy IT Asset Recycling

This repository contains a cross-platform system to securely wipe storage devices (per NIST SP 800-88 / DoD 5220.22-M), generate tamper-proof certificates, and enable third-party verification via a web portal and blockchain.

## Monorepo Structure

- apps/
  - flutter/ — Cross-platform Flutter UI (mobile + desktop)
- agents/
  - rust-wipe/ — Rust core wipe engine and device detection
- services/
  - verification-api/ — Node.js Express API for certificate verification and PDF generation
- web/
  - verification-portal/ — Frontend for third-party certificate verification
- blockchain/
  - contracts/ — Smart contracts and chain connector
- infra/
  - iso-builder/ — Offline bootable ISO/USB build scripts and configs
- scripts/ — Helper scripts
- docs/ — Documentation (tech stack, compliance, design)

## High-Level Flow

1. Detect connected device(s) and storage details (including HPA/DCO).
2. Securely wipe using NIST SP 800-88 and/or DoD 5220.22-M methods (incl. SSD/TRIM, ATA Secure Erase).
3. Generate JSON logs and a signed PDF certificate.
4. Record hash of the certificate on blockchain for transparency.
5. Third parties verify certificates via the portal.

## Quickstart (per component)

- Rust Wipe Engine (agents/rust-wipe)
  - Build: cargo build --release
  - Run (example): rust-wipe.exe detect

- Verification API (services/verification-api)
  - Install: npm install
  - Run dev: npm run dev

- Verification Portal (web/verification-portal)
  - Open index.html in a browser (basic placeholder)

- Flutter App (apps/flutter)
  - Requires Flutter SDK; follow Flutter docs to set up and run.

- Offline ISO (infra/iso-builder)
  - Contains notes and scripts to build a minimal ISO integrating the Rust engine.

## Security & Compliance
- NIST SP 800-88 compliance focus.
- AES-256 encryption for logs/certificates at rest and in transit.
- Certificates digitally signed (X.509).
- JWT/OAuth 2.0 for authenticated flows where applicable.

## Status
Initial scaffolding. Iterate component-by-component.
