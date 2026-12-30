#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/m9/kitewake; export TURN_HELD=1
timeout 3000 node ../../checkm9.mjs test_flights_thief.gd:test_stop_thief,test_flights_thief.gd:test_never_braking,test_flights_thief.gd:test_a_dawdler_loses_nobody,test_flights_thief.gd:test_a_fall_in_every_step "" > $S/t9b.txt 2>&1; echo "finished $?" >> $S/t9b.txt
