#!/bin/bash
# part.sh: group 0 of full.sh and the flights whose files changed since the last full run
S=/tmp/claude-0/s/599889995537/scratchpad; cd $S/ownerset
nice -n 3 node kitewake/tools/test.mjs --own flights,sky,props,look,ui,pilots,rules,story,sound --only test_ui,test_core,test_flight_,test_every_file_loads,release,tools,test_sky,test_look,test_effects,test_sound,test_props,test_flights_data,test_flights_two,test_flights_thief,test_flights_bank,test_flights_furnace,test_flights_behind,test_flights_cloud > $S/part.log 2>&1
tail -1 $S/part.log; grep -A6 "^FAIL" $S/part.log | cut -c1-300 | head -30; tail -1 $S/part.log | grep -q "^all "
