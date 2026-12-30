#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b; F='generate_lod|vsync|^$|   at: push'; L=ladle2_run.log; : > $L
node work/kitewake/sky/make/bake.mjs ladle 2>&1 | grep -vE "$F" | cut -c1-400 >> $L
grep -q "BAKED soft ladle" $L || exit 1
for x in sky_doors lz_ways; do node quick.mjs $x 2>&1 | grep -vE "$F" | cut -c1-600 >> $L; done
cp cams_d2.json cams.json; { node pics.mjs zz_b; python3 sheet.py; cp pics/sheet.jpg pics/sheet_d2.jpg; } 2>&1 | grep -vE "$F" >> $L
echo ENDED >> $L
