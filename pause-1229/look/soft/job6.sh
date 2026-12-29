cd /tmp/claude-0/s/599889995537/scratchpad/look/soft; T=/tmp/claude-0/s/599889995537/scratchpad/turn.sh
while [ ! -f j5.done ]; do sleep 5; done
MUT=1 SIZE=640x360 $T node countset.mjs test_look_painted.gd:test_drawn_no_step_out_of_a_cloud > m1.log 2>&1
SIZE=640x360 $T node countset.mjs test_look_painted.gd > m2.log 2>&1; touch m.done
