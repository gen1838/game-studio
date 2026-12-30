#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/w7/kitewake; T=test_flights_two_bells.gd
TURN_HELD=1 timeout 1800 node ../../check7l.mjs $T:test_arne_places "" > $S/b11.txt 2>&1; echo "finished $?" >> $S/b11.txt
