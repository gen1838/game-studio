#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels
cd $S/n27/kitewake; export TURN_HELD=1 KITEWAKE_TRACE=start; O=$S/tr.txt; : > $O
timeout 3000 node ../../check27.mjs "${1:-test_flights_data.gd:test_every_flight,test_flights_crossing.gd:test_crossing_expert,test_flights_crossing.gd:test_crossing_beginner,test_flights_crossing.gd:test_crossing_clumsy,test_flights_crossing.gd:test_crossing_rushing,test_flights_crossing.gd:test_crossing_falls}" "" >> $O 2>&1; echo "finished $?" >> $O
