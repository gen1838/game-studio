#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/wd/kitewake
TURN_HELD=1 timeout 1200 node ../../checkd.mjs test_flights_ways_in.gd:test_ways_in,test_flights_answers.gd:test_answers_home kitewake/flights,kitewake/flight,kitewake/tests,kitewake/sky,kitewake/story/lines.json > $S/d1.txt 2>&1; echo "finished $?" >> $S/d1.txt
