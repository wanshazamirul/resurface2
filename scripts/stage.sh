#!/bin/bash
set -e
S2_DIR="${S2_DIR:-$(cd "$(dirname "$0")/.." && pwd)}"
ROOT="${S2_ROOT:-/mnt/s2root}"
cd "$S2_DIR"
rm -rf mods
mkdir mods
python3 - "$S2_DIR" <<'PY'
import sys, zipfile
d = sys.argv[1]
zipfile.ZipFile(f"{d}/mods.zip").extractall(f"{d}/mods")
PY
K=$(ls -d "$S2_DIR"/mods/5.17*)
echo "kernel modules dir: $K"
sudo cp -r "$K" "$ROOT/lib/modules/"
sudo depmod -b "$ROOT" "$(basename "$K")" 2>&1 | head -3 || true
echo "--- modules now ---"
ls "$ROOT/lib/modules/"
echo "--- wifi module ---"
ls "$ROOT/lib/modules/$(basename "$K")/kernel/drivers/net/wireless/marvell/mwifiex/" 2>/dev/null || echo "missing"
