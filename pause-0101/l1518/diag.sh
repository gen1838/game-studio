#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad; L=$S/l1518; rm -f $L/log/diag.txt; cd $S/lev15to18/kitewake
node $L/run.mjs own diag test_zz_knock.gd:test_knock
timeout 900 node tools/test.mjs --only test_flights_data > $L/log/data2.txt 2>&1; grep "FAIL\|passed\|^     " $L/log/data2.txt | cut -c1-250
