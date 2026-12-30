#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/m10b/kitewake; export TURN_HELD=1
timeout 2400 node ../../checkm10.mjs test_flights_lamp_try.gd:test_birds "" > $S/t14b.txt 2>&1; echo "finished $?" >> $S/t14b.txt
