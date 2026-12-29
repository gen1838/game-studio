W=/tmp/claude-0/s/599889995537/scratchpad/flight/load; T=/tmp/claude-0/s/599889995537/scratchpad/turn.sh
cd $W/main; rm -f $W/j*.log
$T node kitewake/tools/test.mjs --only test_flight_ > $W/j1.log 2>&1; echo EXIT >> $W/j1.log
cd $W/base; $T node kitewake/tools/test.mjs --only test_flight_model.gd:test_dive > $W/j2.log 2>&1
$T bash $W/flown.sh base test_flights_goose.gd:test_the_goose,test_flights_goose.gd:test_flying_past_the_letter,test_flights_regards.gd:test_kind_regards,test_flights_regards.gd:test_only_flying_on,test_flights_regards.gd:test_a_fall_in_every_step >> $W/j2.log 2>&1; echo EXIT >> $W/j2.log
