cd /home/user/game-studio/kitewake; S=/tmp/claude-0/s/599889995537/scratchpad
W=kitewake/sky,kitewake/flights,kitewake/story,kitewake/look,kitewake/look/effects,kitewake/tests/test_sky_world.gd
timeout 400 node tools/shot.mjs $S/homes.json --own $W --size 1920x1080 2>&1 | grep -E "^kite-|ERROR|^picture|^NO" | grep -v Words:; date
timeout 600 node $S/count.mjs; date; echo END
