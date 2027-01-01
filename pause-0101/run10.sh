cd /home/user/game-studio/kitewake
node sky/make/bake.mjs 2>&1 | grep "BAKED\|ERROR" | grep -v sun_rock | cut -c1-150
W=$(grep '^W=' /tmp/claude-0/s/599889995537/scratchpad/t8.sh | cut -d= -f2)
node tools/test.mjs --own $W --only sky > /tmp/claude-0/s/599889995537/scratchpad/t10a.txt 2>&1
node /tmp/claude-0/s/599889995537/scratchpad/count.mjs > /tmp/claude-0/s/599889995537/scratchpad/count10.txt 2>&1
BAKE= bash /tmp/claude-0/s/599889995537/scratchpad/t8.sh deck_far
echo DONE10
