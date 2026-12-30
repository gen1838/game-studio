#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/w8/kitewake; T=test_flights_goose.gd
TURN_HELD=1 timeout 1500 node ../../check8.mjs $T:test_weaker_hands,$T:test_coming_fast_does_not_do_for_the_goose,$T:test_from_below_with_the_nose_up,$T:test_the_goose kitewake/flights,kitewake/tests,kitewake/story/lines.json,kitewake/sky,kitewake/props > $S/w8_g3.txt 2>&1; echo "finished $?" >> $S/w8_g3.txt
