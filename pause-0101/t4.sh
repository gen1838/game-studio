cd /home/user/game-studio/kitewake
W=kitewake/sky,kitewake/flights,kitewake/story,kitewake/look,kitewake/look/effects,kitewake/tests/test_sky_world.gd
timeout 900 node sky/make/bake.mjs; date
for n in homes lower; do timeout 400 node tools/shot.mjs /tmp/claude-0/s/599889995537/scratchpad/$n.json --own $W --size 1280x720 2>&1 | grep -E "^kite-|ERROR|^picture|^NO" | grep -v Words:; date; done
timeout 600 node tools/test.mjs --own $W --only sky 2>&1 | grep -v Words: | cut -c1-260 | tail -14; date
echo END
