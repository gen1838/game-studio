#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b; F='generate_lod|vsync|^$|   at: push'; L=decks_run.log; : > $L
node work/kitewake/sky/make/bake.mjs long_breath,ladle 2>&1 | grep -vE "$F" | cut -c1-400 >> $L
grep -q "BAKED soft long_breath" $L && grep -q "BAKED soft ladle" $L || { echo NOT BAKED >> $L; exit 1; }
for x in sky_doors zc_ways lz_ways; do node quick.mjs $x 2>&1 | grep -vE "$F" | cut -c1-600 >> $L; done
for c in d1 d2; do cp cams_$c.json cams.json; { node pics.mjs zz_b; python3 sheet.py; cp pics/sheet.jpg pics/sheet_$c.jpg; } 2>&1 | grep -vE "$F" | cut -c1-400 >> $L; done
echo ENDED >> $L
