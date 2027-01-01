#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/npc11; R=../npc11-RESULT.txt
s=$(date +%s)
timeout 900 node kitewake/tools/test.mjs --only test_pilots_fergus,test_flights_wrong_note,test_flights_data > ../npc11-test.log 2>&1; echo "tests exit $?, $(( $(date +%s)-s )) s" > $R
grep -E '^FAIL|SCRIPT ERROR|passed|failed' -A1 ../npc11-test.log | cut -c1-300 | tail -25 >> $R
s=$(date +%s)
timeout 900 node project/levels/flight-11/run.mjs 2 3 "clumsy refuses" > ../npc11-fights.log 2>&1; echo "fights exit $?, $(( $(date +%s)-s )) s" >> $R
cut -c1-330 project/levels/flight-11/results/series.txt >> $R; tail -3 ../npc11-fights.log | cut -c1-300 >> $R
rm -rf kitewake/.tools/{run,stage}
