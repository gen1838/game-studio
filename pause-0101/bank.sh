#!/bin/bash
# bank.sh name "who,who" only
cd /tmp/claude-0/s/599889995537/scratchpad; export OWN=pilots,flights KW_MS=6000000 CUT=600 KITEWAKE_WHO="$2" KITEWAKE_ONLY=$3
./v.sh test_flights_bank.gd:test_trying 900 6500 > keep/bank_$1.txt 2>&1
