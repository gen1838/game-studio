#!/bin/bash
B=/tmp/claude-0/s/599889995537/scratchpad/env-b; cd $B; rm -f go5.log; F='vsync|generate_lod|^$|   at:'
( cp cams_r.json cams.json; node pics.mjs zz_b 2>&1 | grep -vE "$F"; if ! grep -q "MIRROR roof_300" go5_run.log; then echo "FELL BACK: new parts do not run"; cp next/place_things.safe.gd work/kitewake/sky/place_things.gd; cp next/long_breath.safe.json work/kitewake/sky/islands/long_breath.json; node pics.mjs zz_b 2>&1 | grep -vE "$F"; fi
echo ROOFS DONE
cp next/halfloaf.lines.json work/kitewake/sky/islands/halfloaf.json; cp cams_k.json cams.json; node pics.mjs zz_b 2>&1 | grep -vE "$F"; echo MARKS DONE
node quick.mjs lz_ladle 2>&1 | grep -vE "$F"; echo LADLE DONE
cp next/halfloaf.baked.json work/kitewake/sky/islands/halfloaf.json; node quick.mjs high_cloud 2>&1 | grep -vE "$F"
node work/kitewake/sky/make/bake.mjs long_breath 2>&1 | grep -E "BAKED|ERR|rror|warn|WARN"
cp cams_l.json cams.json; node pics.mjs zz_ 2>&1 | grep -vE "$F"; python3 sheet.py; mv pics/sheet.jpg pics/sheet_l.jpg ) > go5_run.log 2>&1
mv go5_run.log go5.log; cut -c1-300 go5.log
# Halfloaf's last bake, only once the roof picture has been looked at and found right
[ -f roofs.ok ] && ./go6.sh || echo "NO BAKE: roofs.ok is missing"
