#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/npc11
timeout 590 node kitewake/tools/test.mjs --only test_pilots_fergus,test_pilots_habits,test_flights_wrong_note,test_flights_data > ../npc11-test3.log 2>&1; echo "LANDING STATE, without hide_away: tests exit $?" >> ../npc11-RESULT2.txt
grep -E '^FAIL|SCRIPT ERROR|passed|failed' -A1 ../npc11-test3.log | cut -c1-250 | tail -12 >> ../npc11-RESULT2.txt
rm -rf kitewake/.tools/{run,stage,own}
