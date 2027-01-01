cd /home/user/game-studio/kitewake; S=/tmp/claude-0/s/599889995537/scratchpad
W=kitewake/sky,kitewake/flights,kitewake/story,kitewake/look,kitewake/tests/test_sky_world.gd
timeout 900 node sky/make/bake.mjs; date
timeout 600 node tools/test.mjs --own $W --only sky 2>&1 | grep -v Words: | cut -c1-260 | tail -12; date
for n in lower ladle_deck belt; do timeout 400 node tools/shot.mjs $S/$n.json --own $W --size 960x540 2>&1 | grep -E "^kite-|ERROR|^picture|^NO" | grep -v Words:; date; done
echo END
