#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels
cd $S/f11/kitewake; export TURN_HELD=1; O=$S/u11.txt; : > $O
T=$(grep -oP '^func \Ktest_\w+' tests/test_flights_wrong_note.gd | sed 's/^/test_flights_wrong_note.gd:/' | paste -sd,)
timeout 3000 node ../../check11.mjs "$T,test_flights_data.gd:test_every_flight,test_flights_data.gd:test_starts_and_checkpoints_are_safe" "" >> $O 2>&1; echo "finished $?" >> $O
