#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/m10b/kitewake; export TURN_HELD=1
timeout 3000 node ../../checkm10.mjs test_flights_faults.gd:test_nobody_is_left_alone,test_flights_two_bells.gd:test_two_bells,test_flights_toll.gd:test_the_toll,test_flights_answers.gd:test_sten_first,test_flights_naive.gd:test_flight_1_without_the_lesson "" > $S/t16.txt 2>&1; echo "finished $?" >> $S/t16.txt
