#!/bin/bash
set -e
S2_DIR="${S2_DIR:-$(cd "$(dirname "$0")/.." && pwd)}"
ROOT="${S2_ROOT:-/mnt/s2root}"
IMAGE="${S2_IMAGE:-$S2_DIR/p2.img}"
cd "$S2_DIR"

echo "=== firmware name expected by the module ==="
strings mods/5.17*/kernel/drivers/net/wireless/marvell/mwifiex/mwifiex_sdio.ko 2>/dev/null | grep -iE "mrvl/|\.bin" | head -10

echo "=== fetch sd8797 firmware ==="
if [ ! -f sd8797.zip ]; then
  curl -sL -o sd8797.zip "https://files.open-rt.party/Linux/Other/sd8797_firmware.zip"
fi
ls -l sd8797.zip
rm -rf fw && mkdir fw && cd fw
python3 - "$S2_DIR" <<'PY'
import sys, zipfile
d = sys.argv[1]
zipfile.ZipFile(f"{d}/sd8797.zip").extractall(f"{d}/fw")
PY
find . -type f | head -20
cd "$S2_DIR"

echo "=== mount image ==="
sudo mkdir -p "$ROOT"
mountpoint -q "$ROOT" || sudo mount -o loop "$IMAGE" "$ROOT"
sudo mkdir -p "$ROOT/usr/lib/firmware/mrvl"

echo "=== install firmware ==="
found=0
while IFS= read -r f; do
  case "$f" in
    *.bin)
      base=$(basename "$f")
      sudo cp "$f" "$ROOT/usr/lib/firmware/mrvl/$base"
      echo "  installed $base"
      found=1
      ;;
  esac
done < <(find "$S2_DIR/fw" -type f)
[ $found -eq 0 ] && echo "  WARNING: no .bin found in the zip"

echo "=== result ==="
ls -l "$ROOT/usr/lib/firmware/mrvl/"
sudo umount "$ROOT"
echo "=== unmounted ==="
sha256sum "$IMAGE"
