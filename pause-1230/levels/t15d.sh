#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/m10b/kitewake; export TURN_HELD=1
timeout 3000 node ../../checkm10.mjs test_flights_answers.gd:test_answers_home,test_flights_answers.gd:test_sten_first "" > $S/t15d.txt 2>&1; echo "finished $?" >> $S/t15d.txt
