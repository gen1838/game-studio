#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/m10b/kitewake; export TURN_HELD=1
timeout 2400 node ../../checkm10.mjs test_flights_toll.gd:test_the_same_side_again_costs_time,test_flights_toll.gd:test_the_toll "" > $S/t15.txt 2>&1; echo "finished $?" >> $S/t15.txt
