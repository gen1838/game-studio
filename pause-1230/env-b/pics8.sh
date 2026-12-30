#!/bin/bash
B=/tmp/claude-0/s/599889995537/scratchpad/env-b; cd $B; H=/tmp/claude-0/s/599889995537/scratchpad/effects-artist/handover_high
cp $H/kitewake/look/effects/high_mist.* work/kitewake/look/effects/; cp next/high_cloud.gd work/kitewake/sky/high_cloud.gd
( cp cams_hf.json cams.json; node pics.mjs zz_b 2>&1 | grep -vE 'vsync|generate_lod|^$|   at:' | cut -c1-300; python3 sheet.py; mv pics/sheet.jpg pics/sheet_hf.jpg; node quick.mjs high_cloud 2>&1 | grep -E "NOTE|CHECKS|FAIL|ERR" ) > pics7_run.log 2>&1; echo "CLOUD JOB ENDED" >> pics7_run.log
