#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b; : > chain.log
for n in 1 2 3; do
  ./bake7.sh; cat bake7_run.log >> chain.log; grep -q "BAKED soft halfloaf:" bake7_run.log || exit 1
  ./check7.sh; grep -v "over 5\|touched {  }" check7_run.log | cut -c1-160 >> chain.log
  grep -q "FAIL test_sky_doors" check7_run.log || break
  [ $n = 3 ] || python3 leave.py >> chain.log
done
./pics7.sh; cat pics7_run.log >> chain.log
grep -q "passed=0" check7_run.log || ./hand2.sh >> chain.log 2>&1
