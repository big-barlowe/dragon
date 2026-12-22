#!/usr/bin/env bash
# Repack the published v0.0.6 release with this tree's nocx.exe and launcher.
# A clone lacks the release's shader, XeSS and FSR payloads, so package.sh
# cannot build a full archive from it; this takes them from the release.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
EXE="${1:-$ROOT/target/x86_64-pc-windows-msvc/release/nocx.exe}"
BASE="nocx-v0.0.6"
NAME="$BASE-playstation"
URL="https://github.com/wtalal7025/dragon/releases/download/v0.0.6"
OUT="$ROOT/dist"

[[ -f "$EXE" ]] || { printf 'error: %s is missing\n' "$EXE" >&2; exit 1; }
mkdir -p "$OUT"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cd "$WORK"
curl -fsSLO "$URL/$BASE-linux-x86_64.tar.gz"
curl -fsSLO "$URL/SHA256SUMS"
sha256sum -c --ignore-missing SHA256SUMS
tar -xzf "$BASE-linux-x86_64.tar.gz"
mv "$BASE" "$NAME"
cp "$EXE" "$NAME/bin/nocx.exe"
cp "$ROOT/launcher/nocx_launcher/profiles.py" "$NAME/launcher/nocx_launcher/profiles.py"
tar -czf "$OUT/$NAME-linux-x86_64.tar.gz" "$NAME"
sha256sum "$OUT/$NAME-linux-x86_64.tar.gz"
