#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/wd/kitewake
TURN_HELD=1 timeout 1200 node ../../checkd.mjs test_flights_answers.gd:test_answers_home,test_flights_answers.gd:test_no_letters_sent kitewake/flights,kitewake/flight,kitewake/tests,kitewake/sky,kitewake/story/lines.json > $S/d4.txt 2>&1; echo "finished $?" >> $S/d4.txt
