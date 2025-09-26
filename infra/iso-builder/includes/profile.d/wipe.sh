#!/bin/sh
# Auto-run rust-wipe menu for tty1 in the live environment
if [ "$(tty)" = "/dev/tty1" ]; then
  echo "Launching rust-wipe menu..."
  rust-wipe menu || true
fi
