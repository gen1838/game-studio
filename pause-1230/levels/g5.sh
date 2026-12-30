#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/w8/kitewake; T=test_flights_goose.gd
TURN_HELD=1 timeout 2400 node ../../check8.mjs $T:test_from_below_with_the_nose_up,$T:test_ignoring_the_hint kitewake/flights,kitewake/tests,kitewake/story/lines.json,kitewake/sky,kitewake/props > $S/w8_g5.txt 2>&1; echo "finished $?" >> $S/w8_g5.txt
