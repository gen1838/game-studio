#!/bin/bash
B=/tmp/claude-0/s/599889995537/scratchpad/env-b; cd $B
( cp cams_f.json cams.json; node pics.mjs zz_ 2>&1 | grep -vE 'vsync|generate_lod|^$|   at:' | cut -c1-400; python3 sheet.py; mv pics/sheet.jpg pics/sheet_f.jpg ) > pics6_run.log 2>&1; echo "PICTURE JOB ENDED" >> pics6_run.log
