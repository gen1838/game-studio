cd /home/user/game-studio/kitewake
node tools/test.mjs --own kitewake/flights,kitewake/pilots,kitewake/flight,kitewake/rules,kitewake/story,kitewake/look,kitewake/sky --only flights > /tmp/claude-0/s/599889995537/scratchpad/full.txt 2>&1; echo END >> /tmp/claude-0/s/599889995537/scratchpad/full.txt
KITEWAKE_LONG=1 node tools/test.mjs --own kitewake/flights,kitewake/pilots,kitewake/flight,kitewake/rules,kitewake/story,kitewake/look,kitewake/sky --only flights_first_steps > /tmp/claude-0/s/599889995537/scratchpad/late.txt 2>&1; echo END >> /tmp/claude-0/s/599889995537/scratchpad/late.txt
