#!/bin/bash
# view.sh a.glb[@x@y@z@degrees],b.glb out.png picture|back|x,y,z,tx,ty,tz,fov [near|far] [hour]     absolute paths
# Draws models in the game's own renderer. Copies what it needs from kitewake/ to WORK, so the game folder is not touched.
H=$(cd "$(dirname "$0")" && pwd); K=$H/../../../../kitewake; W=${WORK:-/tmp/house-view}; T=$(node -p "require('$K/.tools/godot.json').templates"); E=$(node -p "require('$K/.tools/godot.json').editor")
mkdir -p $W/look $W/sky/shaders $W/home; cp $K/look/anime*.gd $K/look/anime.gdshader $K/look/*.gdshaderinc $K/look/ink.gdshader $K/look/ink_line.gdshader $W/look/; cp $K/sky/light.gd $K/sky/air_signs.gd $W/sky/; cp $K/sky/shaders/* $W/sky/shaders/; cp $H/game_view.gd $W/
[ -f $W/options.gd ] || rm -rf $W/.godot   # a stand-in for the player's settings, which the look reads
printf 'class_name Options\nextends RefCounted\nstatic func on(_what: String) -> bool:\n\treturn false\n' > $W/options.gd
[ -f $W/view.x86_64 ] || { cp $T/linux_debug.x86_64 $W/view.x86_64; chmod +x $W/view.x86_64; }
printf 'config_version=5\n[application]\nconfig/name="HouseView"\nrun/main_scene="res://game_view.tscn"\nconfig/features=PackedStringArray("4.8", "GL Compatibility")\n[rendering]\nrenderer/rendering_method="gl_compatibility"\nanti_aliasing/quality/msaa_3d=2\n' > $W/project.godot
printf '[gd_scene format=3]\n[ext_resource type="Script" path="res://game_view.gd" id="1"]\n[node name="V" type="Node3D"]\nscript = ExtResource("1")\n' > $W/game_view.tscn
export HOME=$W/home; [ -d $W/.godot ] || timeout 100 $E --headless --path $W --import >/dev/null 2>&1
cd $W; timeout 110 xvfb-run -a -s "-screen 0 1440x1080x24" ./view.x86_64 --audio-driver Dummy --rendering-method gl_compatibility --resolution 1440x1080 -- "$@" 2>&1 | grep -iE "ERROR|triangles"
