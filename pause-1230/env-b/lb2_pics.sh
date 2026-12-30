#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b; grep -q "CHECKS ENDED" lb2_run.log || exit 1
node work/kitewake/sky/make/bake.mjs long_breath_quilts 2>&1 | grep -vE 'generate_lod|vsync|^$' | cut -c1-300 > lb2_pics.log
grep -q "BAKED soft long_breath_quilts" lb2_pics.log || exit 1
cp /home/user/game-studio/project/environment/kitewake/longbreath-house/new-look/*.glb work/kitewake/sky/pieces/new/
for c in q q0 rf; do cp cams_$c.json cams.json; { node pics.mjs zz_b; python3 sheet.py; cp pics/sheet.jpg pics/sheet_$c.jpg; } 2>&1 | grep -vE 'vsync|generate_lod|^$' | cut -c1-400 >> lb2_pics.log; done
