#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b; F='generate_lod|vsync|^$|   at: push'; L=goat_run.log; : > $L
node work/kitewake/sky/make/bake.mjs ${1:-goat_island,five_rocks_1,five_rocks_2,five_rocks_3,five_rocks_4,five_rocks_5,closed_rock,toll_1,toll_2} 2>&1 | grep -vE "$F" | cut -c1-400 >> $L
for x in sky_doors zg_goat; do node quick.mjs $x 2>&1 | grep -vE "$F" | cut -c1-900 >> $L; done
for c in g1 g2; do cp cams_$c.json cams.json; { node pics.mjs zz_b; python3 sheet.py; cp pics/sheet.jpg pics/sheet_$c.jpg; } 2>&1 | grep -vE "$F" | cut -c1-400 >> $L; done
echo ENDED >> $L
