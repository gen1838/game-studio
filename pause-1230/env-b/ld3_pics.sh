#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b; grep -q "CHECKS ENDED" ld3_run.log || exit 1; : > ld3_pics.log
cp /home/user/game-studio/project/environment/kitewake/ladle-house/new-look/ladle_house.glb work/kitewake/sky/pieces/new/
for c in ld2 rf rc; do cp cams_$c.json cams.json; { node pics.mjs zz_b; python3 sheet.py; cp pics/sheet.jpg pics/sheet_$c.jpg; } 2>&1 | grep -vE 'vsync|generate_lod|^$' | cut -c1-400 >> ld3_pics.log; done
