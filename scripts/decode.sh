#!/bin/sh
# Decode bios/*.bin.xz.b64 -> *.bin and verify hashes
set -e
cd "$(dirname "$0")/../bios"
for f in *.bin.xz.b64; do
  out="${f%.xz.b64}"
  base64 -d "$f" | xz -d > "$out"
  echo "decoded $out"
done
sha256sum *.bin
