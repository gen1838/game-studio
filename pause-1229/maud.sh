#!/bin/bash
# maud.sh name "lines" duels
cd /tmp/claude-0/s/599889995537/scratchpad; export V=v26 OWN=pilots KW_MS=1500000 CUT=400 KITEWAKE_WHO="$2" KITEWAKE_DUELS=$3
./v.sh test_pilots_maud.gd:test_duels ${L:-900} 1700 > keep/maud_$1.txt 2>&1; grep -a "MAUD\|FAIL\|ERROR\|TIME" keep/maud_$1.txt; sed -n 1,${H:-8}p keep/maud_$1.txt
