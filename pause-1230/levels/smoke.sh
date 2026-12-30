#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels
cd $S/w7 && mkdir -p project/levels && cp $S/for-pc/files/project/levels/numbers.mjs project/levels/ && timeout 1500 node project/levels/numbers.mjs test_flights_nobody_saw.gd:test_rushing_is_seen,test_flights_nobody_saw.gd:test_nobody_saw > $S/smoke.txt 2>&1; echo "finished $?" >> $S/smoke.txt
