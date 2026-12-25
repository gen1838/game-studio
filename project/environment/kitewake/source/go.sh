#!/bin/bash
# go.sh <shot> [more args]  build pack and take a picture
cd "$(dirname "$0")"; mkdir -p run out
G=${GODOT:-$(cat ../godot/engine.txt)/bin/godot}   # Godot 4.8; run/game.x86_64 is a copy of its Linux export runtime
[ -n "$NOPACK" ] || { timeout 60 $G --headless --path . --import >out/imp.log 2>&1; timeout 60 $G --headless --path . --export-pack Linux run/game.pck >out/pack.log 2>&1; grep -E "ERROR|error|Parse" out/imp.log | sort -u | head -20; grep -q "Parse Error\|Compile Error" out/imp.log && exit 1; }
sh=$1; shift
rm -f ~/.local/share/kitewake_world/$sh.png; cd run; timeout 230 xvfb-run -a -s "-screen 0 1920x1080x24" ./game.x86_64 --fixed-fps 60 --audio-driver Dummy --rendering-method ${RM:-gl_compatibility} -- shot=$sh "$@" 2>&1 | grep -vE "^\s*$|Vulkan|Godot Engine|V-Sync|vsync|OpenGL API" | head -${LN:-30}
cp ~/.local/share/kitewake_world/$sh.png ../out/ 2>/dev/null
