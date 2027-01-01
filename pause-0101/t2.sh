cd /home/user/game-studio/kitewake
W=kitewake/sky,kitewake/flights,kitewake/story,kitewake/tests/test_sky_world.gd
timeout 600 node sky/make/bake.mjs; date
timeout 600 node tools/test.mjs --own $W --only sky,flight 2>&1 | grep -v Words: | cut -c1-260 | tail -14; date
timeout 400 node tools/shot.mjs /tmp/claude-0/s/599889995537/scratchpad/rock.json --own $W --size 960x540 2>&1 | grep -E "^kite-|ERROR|^picture|^NO" | grep -v Words:; date
timeout 600 node /tmp/claude-0/s/599889995537/scratchpad/count.mjs; date; echo END
