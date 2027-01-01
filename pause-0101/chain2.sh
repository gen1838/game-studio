cd /home/user/game-studio/kitewake
timeout 300 node tools/shot.mjs /tmp/claude-0/s/599889995537/scratchpad/landing.json --own kitewake/sky,kitewake/flights,kitewake/story,kitewake/tests/test_sky_world.gd --size 1920x1080 2>&1 | grep -E "^kite-|ERROR|^picture|^NO" | grep -v Words:; date
timeout 400 node tools/test.mjs --own kitewake/sky,kitewake/flights,kitewake/story,kitewake/tests/test_sky_world.gd --only sky,flight 2>&1 | grep -v Words: | cut -c1-300 | tail -14; date
