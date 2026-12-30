#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels
cd $S/mh/kitewake; export TURN_HELD=1
A() { for t in "$@"; do grep -oP '^func \Ktest_\w+' tests/test_flights_$t.gd | grep -v pictures | sed "s/^/test_flights_$t.gd:/"; done | paste -sd,; }
timeout 4000 node ../../checkmh.mjs $(A wrong_note) "" > $S/t11s.txt 2>&1; echo "finished $?" >> $S/t11s.txt
