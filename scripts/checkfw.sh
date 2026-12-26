#!/bin/bash
S2_DIR="${S2_DIR:-$(cd "$(dirname "$0")/.." && pwd)}"
IMAGE="${S2_IMAGE:-$S2_DIR/p2.img}"
cd "$S2_DIR"
echo "=== firmware top ==="
sudo debugfs -R "ls /usr/lib/firmware" "$IMAGE" 2>&1 | tail -25
echo "=== mrvl ==="
sudo debugfs -R "ls /usr/lib/firmware/mrvl" "$IMAGE" 2>&1 | tail -15
echo "=== lib symlink? ==="
sudo debugfs -R "stat /lib" "$IMAGE" 2>&1 | tail -8
