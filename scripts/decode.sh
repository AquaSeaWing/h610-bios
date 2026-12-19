#!/bin/sh
# Reassemble BIOS images from bios/parts/<name>/part-* chunks.
# Each image is xz-compressed then base64-encoded, split into 3MB parts
# (whole-file push 413s). Reassembly:
#   cat bios/parts/<name>/part-* | base64 -d | xz -d > <name>.bin
set -e
cd "$(dirname "$0")/../bios"
for d in parts/*/; do
  name="$(basename "$d")"
  cat "$d"part-* | base64 -d | xz -d > "$name.bin"
  echo "decoded $name.bin"
done
sha256sum *.bin
