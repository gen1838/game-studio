#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S
./tupr.sh
cd $S/f11try; node project/levels/flight-11/run.mjs 1 1 "clumsy" > $S/f11try.txt 2>&1
