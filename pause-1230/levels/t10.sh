#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/m10b/kitewake; export TURN_HELD=1
timeout 2400 node ../../checkm10.mjs test_flights_two_bells.gd:test_two_bells,test_flights_two_bells.gd:test_going_at_once_costs_time,test_flights_two_bells.gd:test_weaker_ears,test_flights_two_bells.gd:test_a_fall_in_every_step "" > $S/t10.txt 2>&1; echo "finished $?" >> $S/t10.txt
