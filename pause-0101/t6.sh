cd /home/user/game-studio/kitewake; S=/tmp/claude-0/s/599889995537/scratchpad
W=kitewake/sky,kitewake/flights,kitewake/story,kitewake/look,kitewake/look/effects,kitewake/pilots,kitewake/tests/test_sky_world.gd
timeout 900 node sky/make/bake.mjs; date
timeout 400 node tools/shot.mjs $S/homes.json --own $W --size 1920x1080 2>&1 | grep -E "^kite-|ERROR|^picture|^NO" | grep -v Words:; date
timeout 600 node tools/test.mjs --own $W --only sky,flight 2>&1 | grep -v Words: | cut -c1-260 | tail -16; date; echo END
