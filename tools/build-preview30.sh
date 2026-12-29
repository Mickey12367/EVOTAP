#!/usr/bin/env bash
# Run in a clean checkout with Godot Android export settings already configured.
set -euo pipefail
cd "$(dirname "$0")/.."
godot="${GODOT:-godot}"
version=$("$godot" --version)
[[ "$version" == 4.7.2.* ]] || { echo "Expected Godot 4.7.2, got $version" >&2; exit 1; }
out=build/v0.3.0
mkdir -p "$out/web"
"$godot" --headless --import
"$godot" --headless --export-release Web "$out/web/index.html"
"$godot" --headless --export-debug "Android Test" "$out/EVOTAP.apk"
(
  cd "$out"
  grep -q 'GODOT_THREADS_ENABLED = false' web/index.html
  for ext in html js pck wasm; do test -s "web/index.$ext"; done
  zip -q -1 -j -FS EVOTAP-Web.zip web/index.{html,js,pck,wasm,png,icon.png,apple-touch-icon.png,audio.position.worklet.js,audio.worklet.js}
  unzip -tq EVOTAP-Web.zip
  apksigner verify --verbose --print-certs EVOTAP.apk
  aapt dump badging EVOTAP.apk | grep "^package: name='com.evotap.game.preview' versionCode='6' versionName='0.3.0'"
  sha256sum EVOTAP.apk EVOTAP-Web.zip
)
