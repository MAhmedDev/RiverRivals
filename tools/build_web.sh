#!/bin/bash
# Makes the version that runs in a browser, in build/web/, and says how much a player has to download.
#   tools/build_web.sh             build it
#   tools/build_web.sh --serve     build it, then serve it on this computer only: http://localhost:8060
#   tools/build_web.sh --serve-only     serve what was built last
# There is one build folder. The old build stays until the new one is finished, so a failed build breaks nothing.
# Options go in the address, like after -- on the command line: http://localhost:8060/?bench=1 measures the frame rate.
# Needs Godot's export templates for exactly this version: Editor > Manage Export Templates. Only web_nothreads_release.zip is used.
cd "$(dirname "$0")/.." || exit 1
serve() {
  [ -s build/web/index.pck ] || { echo "Nothing is built yet: tools/build_web.sh --serve"; exit 1; }
  echo "Serving the build of $(date -r build/web/index.pck '+%-d %B, %H:%M'). Open in a browser:"
  echo "  http://localhost:8060               the game"
  echo "  http://localhost:8060/?bench=1      how fast each graphics preset runs"
  echo "  http://localhost:8060/loading       the loading screen alone"
  echo "  http://localhost:8060/diag.html     the game with a log in build/web_diag.log, for when it hangs"
  echo "Ctrl+C stops."; exec python3 -I tools/serve_web.py build/web 8060; }
case ${1:-} in ""|--serve) ;; --serve-only) serve ;; *) echo "usage: tools/build_web.sh [--serve | --serve-only]"; exit 1 ;; esac
V=$(godot --version | grep -oE '^[0-9.]+\.[a-z]+[0-9]*'); T=${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/$V
if [ ! -f "$T/web_nothreads_release.zip" ]; then
  echo "Godot's web template for $V is not installed: Editor > Manage Export Templates."; echo "Expected: $T/web_nothreads_release.zip"; exit 2
fi
[ -e art/heroes/gennaro.bin ] || { echo "The 3D models are not built yet. Run tools/build_models.sh first."; exit 1; }
for f in view/*.gdshader; do      # many browsers let a shader read 16 textures, and Godot needs up to 4 of them
  n=$(awk '/^#if CURRENT_RENDERER == RENDERER_COMPAT/{on=1} /^#else/{if(on)off=1} /^#endif/{on=off=0} !off&&/^(global )?uniform sampler/{n++} END{print n+0}' "$f")
  [ "$n" -le 12 ] || { echo "$f reads $n textures; a browser may refuse more than 12"; exit 1; }
done
rm -rf build/web_new; mkdir -p build/web_new build/web_project && touch build/.gdignore; W=$PWD/build/web_new
[ -d .godot/imported ] || godot --headless --path . --import > build/import.log 2>&1
python3 tools/web_project.py build/web_project || exit 1
godot --headless --path build/web_project --import > build/import.log 2>&1
godot --headless --path build/web_project --export-release Web "$W/index.html" > build/web.log 2>&1
godot --headless --path build/web_project --export-pack WebLater "$W/later.pck" >> build/web.log 2>&1
[ -s "$W/index.wasm" ] && [ -s "$W/index.pck" ] && [ -s "$W/later.pck" ] || { echo "Export failed:"; grep -E 'ERROR|error' build/web.log | head; exit 1; }
if grep -E 'SCRIPT ERROR|SHADER ERROR|Parse Error' build/web.log; then exit 1; fi
cp tools/web_head.js "$W/" && sed -i '0,/<head>/s//<head><script src="web_head.js"><\/script>/' "$W/index.html" && grep -q web_head.js "$W/index.html" || { echo "the page script could not be put into the page"; exit 1; }
grep -aq '#define MAX_GLOBAL_SHADER_UNIFORMS 256' "$W/index.wasm" || echo "This engine writes its shaders differently: look at part 4 of tools/web_head.js. Do the ovens burn and do the kitchen hands move their legs in the browser?"
rm -rf build/web && mv build/web_new build/web && W=$PWD/build/web || exit 1
for f in index.wasm index.pck index.js later.pck; do echo "$f $(stat -c %s "$W/$f") $(gzip -6 -c "$W/$f" | wc -c)"; done |
  awk '{printf "%-11s %6.1f MB, %5.1f MB compressed\n", $1, $2/1e6, $3/1e6; if ($1 != "later.pck") s += $3} END{printf "before the title appears: %.1f MB compressed\n", s/1e6}'
[ "${1:-}" = --serve ] && serve
exit 0
