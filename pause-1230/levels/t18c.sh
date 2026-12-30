#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels
cd $S/up/kitewake; export TURN_HELD=1 KITEWAKE_FIGHTS=5; : > $S/t18c.txt
A() { for t in "$@"; do grep -oP '^func \Ktest_\w+' tests/test_$t.gd | grep -v pictures | sed "s/^/test_$t.gd:/"; done | paste -sd,; }
timeout 4000 node ../../checkup.mjs $(A flights_bank) "" >> $S/t18c.txt 2>&1; echo "finished $?" >> $S/t18c.txt
$S/c27.sh
$S/p27.sh
