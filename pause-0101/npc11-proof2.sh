#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/npc11; R=../npc11-RESULT2.txt
timeout 590 node kitewake/tools/test.mjs --only test_pilots_fergus,test_pilots_habits,test_flights_wrong_note > ../npc11-test2.log 2>&1; echo "tests exit $?" > $R
grep -E '^FAIL|SCRIPT ERROR|Parse Error|passed|failed' -A1 ../npc11-test2.log | cut -c1-250 | tail -25 >> $R
rm -rf project/levels/flight-11/results
for job in "10:clumsy refuses" "5:clumsy goes"; do
  for piece in 1 2 3 4 5 6; do
    timeout 590 node project/levels/flight-11/run.mjs 2 ${job%%:*} "${job#*:}" 4 > ../npc11-fights2.log 2>&1; r=$?
    echo "${job#*:}, piece $piece: exit $r" >> $R; [ $r = 2 ] || break
  done
  [ $r = 0 ] || tail -3 ../npc11-fights2.log | cut -c1-250 >> $R
done
grep -E '^(program|TABLE|EACH|HIDINGS|LIMIT|FAIL|SCRIPT|ERROR|NOTHING)|sprang yes' project/levels/flight-11/results/series.txt | cut -c1-300 | uniq >> $R
echo DONE >> $R
