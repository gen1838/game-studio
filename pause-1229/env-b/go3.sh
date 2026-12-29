#!/bin/bash
B=/tmp/claude-0/s/599889995537/scratchpad/env-b; cd $B; rm -f go.log go_h.log; I=work/kitewake/sky/islands/halfloaf.json; F='vsync|generate_lod|^$|   at:'
( cp halfloaf.green $I; node work/kitewake/sky/make/bake.mjs halfloaf 2>&1 | grep -E "BAKED|ERR|warn"
cp cams_v.json cams.json; node pics.mjs zz_b 2>&1 | grep -vE "$F"
cp halfloaf.pale $I; node work/kitewake/sky/make/bake.mjs halfloaf 2>&1 | grep -E "BAKED|ERR|warn"
cp cams_h.json cams.json; node pics.mjs zz_ 2>&1 | grep -vE "$F"; python3 sheet.py; mv pics/sheet.jpg pics/sheet_h.jpg
cp cams_c.json cams.json; for c in high_cloud zz_b; do node pics.mjs $c 2>&1 | grep -vE "$F"; done; python3 sheet.py; mv pics/sheet.jpg pics/sheet_c.jpg ) > go_h.log 2>&1
mv go_h.log go.log; cat go.log
