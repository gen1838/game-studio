cd /home/user/game-studio/kitewake
node sky/make/bake.mjs 2>&1 | grep "BAKED\|ERROR" | grep -v sun_rock | cut -c1-150
W=$(grep '^W=' /tmp/claude-0/s/599889995537/scratchpad/t8.sh | cut -d= -f2)
node tools/test.mjs --own $W --only sky > /tmp/claude-0/s/599889995537/scratchpad/t12a.txt 2>&1
node tools/test.mjs --own $W --only test_flights_play,test_flights_fight > /tmp/claude-0/s/599889995537/scratchpad/t12b.txt 2>&1
node /tmp/claude-0/s/599889995537/scratchpad/count.mjs > /tmp/claude-0/s/599889995537/scratchpad/count12.txt 2>&1
echo TESTS12
BAKE= bash /tmp/claude-0/s/599889995537/scratchpad/t8.sh deck_far m_side m_game air_a f_first_whistle f_the_letter
echo DONE12
