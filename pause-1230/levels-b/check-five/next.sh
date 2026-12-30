S=/tmp/claude-0/s/599889995537/scratchpad; L=$S/levels-b
run() { echo "=== $2 $(date -u +%T)"; ( cd $1 && KITEWAKE_FLOWN=$3 node $1/kitewake/tools/test.mjs --only "$2" 2>&1 | tail -25; echo "exit ${PIPESTATUS[0]}" ); }
run $L/work2 test_flights_data.gd:test_every_flight $L/check-five/rows-19.txt
for n in test_furnace_expert test_furnace_beginner test_furnace_clumsy test_beat_and_fall test_home_from test_beat_timed test_beat_circling; do run $L/work2 test_flights_furnace.gd:$n $L/check-five/rows-19.txt; done
