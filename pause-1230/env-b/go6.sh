#!/bin/bash
B=/tmp/claude-0/s/599889995537/scratchpad/env-b; cd $B; rm -f go6.log; F='vsync|generate_lod|^$|   at:'; W=work/kitewake/sky
cp /home/user/game-studio/project/environment/kitewake/halfloaf-house/new-look/*.glb $W/pieces/new/; cp next/halfloaf.json $W/islands/halfloaf.json
( node work/kitewake/sky/make/bake.mjs halfloaf,halfloaf_tower 2>&1 | grep -E "BAKED|ERR|rror|warn|WARN"
cp cams_f.json cams.json; node pics.mjs zz_ 2>&1 | grep -vE "$F"; python3 sheet.py; mv pics/sheet.jpg pics/sheet_f.jpg ) > go6_run.log 2>&1
mv go6_run.log go6.log; cut -c1-300 go6.log
