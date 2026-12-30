#!/bin/bash
B=/tmp/claude-0/s/599889995537/scratchpad/env-b; cd $B; rm -f go4.log; F='vsync|generate_lod|^$|   at:'
( node work/kitewake/sky/make/bake.mjs halfloaf 2>&1 | grep -E "BAKED|ERR|rror|warn|WARN|farmst|   at"
cp cams_m.json cams.json; node pics.mjs zz_ 2>&1 | grep -vE "$F"; python3 sheet.py; mv pics/sheet.jpg pics/sheet_m.jpg
node quick.mjs high_cloud_short 2>&1 | grep -vE "$F"
cp cams_c.json cams.json; node pics.mjs zz_b 2>&1 | grep -vE "$F"; python3 sheet.py; mv pics/sheet.jpg pics/sheet_c.jpg
node quick.mjs high_cloud_comes 2>&1 | grep -vE "$F" ) > go4_run.log 2>&1
mv go4_run.log go4.log; cut -c1-300 go4.log
