#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b; F='generate_lod|vsync|^$|   at: push'; L=lb2_run.log
python3 lb2_make.py > $L 2>&1 || exit 1
cp next/test_zr_reef.gd next/test_zq_places.gd work/kitewake/tests/; rm -f quilts.json
node work/kitewake/sky/make/bake.mjs reef,long_breath 2>&1 | grep -vE "$F" | cut -c1-300 >> $L
grep -q "BAKED soft long_breath" $L || exit 1
node quick.mjs zq_places 2>&1 | grep -vE "$F" | cut -c1-400 >> $L
python3 lb2_quilts.py >> $L 2>&1 || exit 1
node work/kitewake/sky/make/bake.mjs long_breath_quilts 2>&1 | grep -vE "$F" | cut -c1-300 >> $L
for x in sky_doors zc_ways zr_reef; do node quick.mjs $x 2>&1 | grep -vE "$F" | cut -c1-500 >> $L; done; echo CHECKS ENDED >> $L
