#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/wm/kitewake
TURN_HELD=1 timeout 1200 node ../../checkm.mjs test_flights_answered.gd:test_an_answer_changes_an_island,test_flights_answered.gd:test_a_step_changes_the_beat,test_flights_data.gd:test_every_flight,test_flight_puff.gd:test_puffs_come_and_go,test_flights_naive.gd kitewake/flights,kitewake/tests,kitewake/flight > $S/m1.txt 2>&1; echo "finished $?" >> $S/m1.txt
