cd /tmp/claude-0/s/599889995537/scratchpad; export V=v31 OWN=pilots,flights KW_MS=290000 CUT=420
KITEWAKE_TRACE=1 ./v.sh test_pilots_fergus.gd:test_luring_is_the_quick_way 9000 320 > keep/fergus_1.txt; grep -v NOTE keep/fergus_1.txt | head -60
timeout 280 node v31/kitewake/tools/test.mjs --own pilots,flights --only fergus.gd:test_c,fergus.gd:test_f,fergus.gd:test_n,fergus.gd:test_s,fergus.gd:test_lure 2>&1 | tail -20
