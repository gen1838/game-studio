#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/w7/kitewake; T=test_flights_two_bells.gd
TURN_HELD=1 timeout 1800 node ../../check7l.mjs $T:test_two_bells,$T:test_weaker_ears,$T:test_a_fall_in_every_step,$T:test_going_at_once_costs_time kitewake/flights,kitewake/flight,kitewake/tests,kitewake/sky,kitewake/story/lines.json > $S/b10.txt 2>&1; echo "finished $?" >> $S/b10.txt
