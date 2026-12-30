#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b; F='generate_lod|vsync|^$|   at: push'; L=bell_run.log; : > $L
shot() { cp cams_$1.json cams.json; { node pics.mjs zz_b; python3 sheet.py; cp pics/sheet.jpg pics/sheet_$1.jpg; } 2>&1 | grep -vE "$F" | cut -c1-400 >> $L; }
shot d1; shot d2; mkdir -p before; cp pics/dk_* before/
node work/kitewake/sky/make/bake.mjs halfloaf_bell 2>&1 | grep -vE "$F" | cut -c1-300 >> $L
grep -q "BAKED soft halfloaf_bell" $L && shot bell; echo ENDED >> $L
