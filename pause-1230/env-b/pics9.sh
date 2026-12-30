#!/bin/bash
B=/tmp/claude-0/s/599889995537/scratchpad/env-b; cd $B
cp next/high_cloud.gd work/kitewake/sky/; cp next/high_cloud.gdshader work/kitewake/sky/shaders/
( cp cams_hf2.json cams.json; node pics.mjs zz_b 2>&1 | grep -vE 'vsync|generate_lod|^$|   at:' | cut -c1-300; python3 sheet.py; mv pics/sheet.jpg pics/sheet_hf2.jpg; node quick.mjs high_cloud 2>&1 | grep -E "NOTE|CHECKS|FAIL|ERR" ) > pics9_run.log 2>&1; echo "CLOUD JOB ENDED" >> pics9_run.log
