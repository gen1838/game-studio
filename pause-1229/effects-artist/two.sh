#!/bin/bash
W=/tmp/claude-0/s/599889995537/scratchpad/effects-artist; cd $W/game/kitewake
node tools/test.mjs --only effects,pilots_patrol > $W/checks.log 2>&1
cd $W; T=300 ./job.sh 0 $W/f17.log test_zz_17.gd:test_17 small.sh
for f in straight expert rock; do F=$W/soup_$f.json T=200 ./jobf.sh 0 $W/soup_$f.log test_zz_film.gd:test_film small.sh; done
