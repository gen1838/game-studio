#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/wd/kitewake
TURN_HELD=1 timeout 1200 node ../../checkd.mjs test_flights_answers.gd:test_home_trace kitewake/flights,kitewake/flight,kitewake/tests,kitewake/sky,kitewake/story/lines.json > $S/d2.txt 2>&1; echo "finished $?" >> $S/d2.txt
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/w7/kitewake
TURN_HELD=1 timeout 1200 node ../../check7.mjs test_flights_answers.gd:test_home_trace kitewake/flights,kitewake/flight,kitewake/tests,kitewake/sky,kitewake/story/lines.json > $S/d3.txt 2>&1; echo "finished $?" >> $S/d3.txt
