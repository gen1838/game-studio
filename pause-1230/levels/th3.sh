#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels
cd $S/mh/kitewake; export TURN_HELD=1; : > $S/th3.txt
A() { for t in "$@"; do grep -oP '^func \Ktest_\w+' tests/test_flights_$t.gd | grep -v pictures | sed "s/^/test_flights_$t.gd:/"; done | paste -sd,; }
timeout 4000 node ../../checkmh.mjs $(A answers two_bells toll thief) "" >> $S/th3.txt 2>&1; echo "finished $?" >> $S/th3.txt
timeout 4000 node ../../checkmh.mjs $(A goose) "" >> $S/th3.txt 2>&1; echo "finished $?" >> $S/th3.txt
