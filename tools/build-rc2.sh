#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
out=build/v0.3.0-rc2/web
mkdir -p "$out"
godot --headless --import
godot --headless --export-release Web "$out/index.html"
grep -q 'GODOT_THREADS_ENABLED = false' "$out/index.html"
for f in html js pck wasm; do test -s "$out/index.$f"; done
sha256sum "$out"/index.{html,js,pck,wasm}
