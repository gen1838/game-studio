#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels
cd $S/m23/kitewake; export TURN_HELD=1
A() { for t in "$@"; do grep -oP '^func \Ktest_\w+' tests/test_flights_$t.gd | grep -v pictures | sed "s/^/test_flights_$t.gd:/"; done | paste -sd,; }
timeout 4000 node ../../check23.mjs $(A data the_crack) "" > $S/t23.txt 2>&1; echo "finished $?" >> $S/t23.txt
