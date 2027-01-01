cd /tmp/claude-0/s/599889995537/scratchpad/ownerset
nice -n 3 node kitewake/tools/test.mjs --own flight,rules/numbers.json,tests,ui/mirror.gd --only test_ui,test_core,test_flight_,test_every_file_loads,release > /tmp/claude-0/s/599889995537/scratchpad/own50.log 2>&1
nice -n 3 node kitewake/tools/test.mjs --own flight,rules/numbers.json,tests,ui/mirror.gd --only test_flights_play,test_flights_fight,test_flights_data,test_flights_regards,test_flights_goose,test_sky > /tmp/claude-0/s/599889995537/scratchpad/own51.log 2>&1
nice -n 3 node kitewake/tools/test.mjs --own flight,rules/numbers.json,tests,ui/mirror.gd --only test_flights_first,test_flights_naive,test_flights_laps,test_flights_pictures,test_effects,test_look > /tmp/claude-0/s/599889995537/scratchpad/own52.log 2>&1
for i in 50 51 52; do tail -1 /tmp/claude-0/s/599889995537/scratchpad/own$i.log | cut -c1-150; grep -A3 FAIL /tmp/claude-0/s/599889995537/scratchpad/own$i.log | cut -c1-220 | head -20; done
