#!/bin/bash
# Builds the GMVoxel demo for HTML5 (Igor), serves it and runs the autotest in headless Edge:
# plan_autotest.json. Laptop (Windows, Git Bash):  bash tools/web/run_web.sh [work folder]
# QUERY= PLAN=tools/web/plan_play.json bash tools/web/run_web.sh   plays the demo with real key presses and clicks
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="${1:-$LOCALAPPDATA/Temp/gmx_gmvoxel_web}"
WIN_WORK="$(cygpath -w "$WORK")"
mkdir -p "$WORK"
echo "== build"
powershell -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$ROOT/../GameNetworkingSockets/tools/html5_check/build_html5.ps1")" \
    -Project "$(cygpath -w "$ROOT/source/GMVoxel_gml/GMVoxel.yyp")" -Out "$WIN_WORK"
[ -f "$WORK/out/game.zip" ] || { echo "BUILD FAILED"; grep -iE "error" "$WORK/build.log" | head -20; exit 1; }
rm -rf "$WORK/site"; mkdir -p "$WORK/site"; (cd "$WORK/site" && unzip -q ../out/game.zip)
PORT=$((20000 + RANDOM % 20000))
python "$ROOT/../GameNetworkingSockets/tools/html5_check/serve.py" "$WORK/site" $PORT > "$WORK/serve.log" 2>&1 &
SERVER=$!
sleep 1
RUN="$WORK/run_$(date +%H%M%S)"
echo "== run (port $PORT, output $RUN)"
node "$ROOT/tools/web/vx_cdp.mjs" "http://127.0.0.1:$PORT/index.html${QUERY-?autotest=1}" "$RUN" "${PLAN:-$ROOT/tools/web/plan_autotest.json}"
kill $SERVER 2>/dev/null
grep -E "VX: |[exception]|\[exception\]|\[timeout\]|\[eval\]|Unhandled|\[cdp-error\]" "$RUN/console.txt"
