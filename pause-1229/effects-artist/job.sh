#!/bin/bash
# job.sh <pack 0|1> <log> <check> <script> : one turn of the queue: pack my private game, play one film
W=/tmp/claude-0/s/599889995537/scratchpad/effects-artist
cd $W/game/kitewake
[ "$1" = 1 ] && node tools/test.mjs --only zz_nothing > $W/pack.log 2>&1
cd $W; CHECK=$3 ./$4 none > $2 2>&1
date >> $2
