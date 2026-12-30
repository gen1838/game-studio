#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/m10b/kitewake; export TURN_HELD=1
timeout 2400 node ../../checkm10.mjs test_flights_toll.gd:test_other_hands,test_flights_answers.gd:test_answers_home "" > $S/t15c.txt 2>&1; echo "finished $?" >> $S/t15c.txt
