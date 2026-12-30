#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels
while pgrep -f "bash ./th.sh" >/dev/null; do sleep 5; done
cd $S/mh/kitewake; export TURN_HELD=1; : > $S/th2.txt
L=$(for t in thief wrong_note regards race naive laps fight; do grep -oP '^func \Ktest_\w+' tests/test_flights_$t.gd | grep -v pictures | sed "s/^/test_flights_$t.gd:/"; done | paste -sd,)
timeout 4000 node ../../checkmh.mjs $L "" >> $S/th2.txt 2>&1; echo "finished $?" >> $S/th2.txt
