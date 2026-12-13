#!/usr/bin/env bash
# Cache-busting + build stamp for the web playtest.
# Makes phones load the newest game files instead of a cached copy, and tells the game its build id.
# Usage: tools/stamp_web_build.sh build/web <build-id>
set -euo pipefail
dir="$1"; build="$2"
html="$dir/index.html"
grep -q '"executable":"index"' "$html" || { echo "stamp: GODOT_CONFIG executable not found in $html" >&2; exit 1; }
sed -i "s|\"executable\":\"index\"|\"executable\":\"index\",\"mainPack\":\"index.pck?v=$build\"|" "$html"
sed -i "s|src=\"index.js\"|src=\"index.js?v=$build\"|" "$html"
sed -i "s|<script src=\"ios_audio.js\"></script>|<script>window.TIGEY_BUILD=\"$build\";</script><script src=\"version_check.js?v=$build\"></script><script src=\"ios_audio.js?v=$build\"></script>|" "$html"
printf "%s" "$build" > "$dir/version.txt"
test -f "$dir/version_check.js" || { echo "stamp: $dir/version_check.js missing (copy web/*.js first)" >&2; exit 1; }
for want in "index.pck?v=$build" "index.js?v=$build" "TIGEY_BUILD=\"$build\"" "version_check.js?v=$build"; do
  grep -qF "$want" "$html" || { echo "stamp: failed to insert $want into $html" >&2; exit 1; }
done
echo "stamped web build $build"
