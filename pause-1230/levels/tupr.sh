#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels
cd $S/upr/kitewake; export TURN_HELD=1; : > $S/tupr.txt
A() { for t in "$@"; do grep -oP '^func \Ktest_\w+' tests/test_$t.gd | grep -v pictures | sed "s/^/test_$t.gd:/"; done | paste -sd,; }
timeout 4000 node ../../checkupr.mjs $(A flights_data flights_pieces flights_two_bells flights_lamp flights_answers flights_thief flights_nobody_saw) "" >> $S/tupr.txt 2>&1; echo "finished $?" >> $S/tupr.txt
