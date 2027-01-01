cd /home/user/game-studio/kitewake; S=/tmp/claude-0/s/599889995537/scratchpad
W=kitewake/sky,kitewake/flights,kitewake/story,kitewake/look,kitewake/look/effects,kitewake/pilots,kitewake/props,kitewake/tests/test_sky_world.gd,kitewake/project.godot
[ -n "$BAKE" ] && node sky/make/bake.mjs $BAKE | grep -v generate_lod
for n in $*; do timeout 400 node tools/shot.mjs $S/$n.json --own $W --size 1920x1080 2>&1 | grep -E "^kite-|ERROR|^picture|^NO|  at" | grep -v Words: | cut -c1-220 | head -12; done; date; echo END
