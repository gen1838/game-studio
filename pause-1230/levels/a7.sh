#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/w7/kitewake
TURN_HELD=1 timeout 1200 node ../../check7.mjs test_flights_answered.gd:test_an_answer_changes_an_island,test_flights_answered.gd:test_a_step_changes_the_beat,test_flights_data.gd:test_every_flight,test_flight_puff.gd:test_puffs_come_and_go kitewake/flights,kitewake/tests,kitewake/story/lines.json,kitewake/sky,kitewake/props,kitewake/flight > $S/a7.txt 2>&1; echo "finished $?" >> $S/a7.txt
