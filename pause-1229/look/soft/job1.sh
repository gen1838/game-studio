cd /tmp/claude-0/s/599889995537/scratchpad/look/soft; T=/tmp/claude-0/s/599889995537/scratchpad/turn.sh; rm -f j1.done
$T node countset.mjs test_look_all.gd:test_drawn_all --part=flights1 > a1.log 2>&1
$T node countset.mjs test_look_all.gd:test_drawn_all --part=hours > a2.log 2>&1
$T node countset.mjs test_look_all.gd:test_drawn_all --part=flights2 > a3.log 2>&1
$T node countset.mjs test_look_all.gd:test_drawn_all --part=weather > a4.log 2>&1
touch j1.done
