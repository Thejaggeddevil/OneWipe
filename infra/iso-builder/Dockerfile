# syntax=docker/dockerfile:1

# Stage 1: build rust-wipe
FROM rust:1.80-bullseye AS builder
WORKDIR /src
COPY agents/rust-wipe/Cargo.toml /src/agents/rust-wipe/Cargo.toml
COPY agents/rust-wipe/src /src/agents/rust-wipe/src
WORKDIR /src/agents/rust-wipe
RUN cargo build --release

# Stage 2: build a Debian live ISO that bundles rust-wipe
FROM debian:bookworm
RUN apt-get update && apt-get install -y --no-install-recommends \
    live-build cpio squashfs-tools xorriso syslinux isolinux mtools ca-certificates \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /build

# Prepare live-build config and includes
RUN lb config --architectures amd64 --binary-images iso-hybrid --debian-installer live --distribution bookworm
RUN mkdir -p config/includes.chroot/usr/local/bin \
    config/includes.chroot/etc/profile.d \
    config/package-lists

COPY --from=builder /src/agents/rust-wipe/target/release/rust-wipe config/includes.chroot/usr/local/bin/rust-wipe
COPY includes/profile.d/wipe.sh config/includes.chroot/etc/profile.d/wipe.sh
COPY package-lists/standard.list.chroot config/package-lists/standard.list.chroot
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh && chmod +x config/includes.chroot/usr/local/bin/rust-wipe

VOLUME ["/out"]
CMD ["/entrypoint.sh"]
