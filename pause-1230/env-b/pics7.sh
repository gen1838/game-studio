#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b
{ cp cams_hl2.json cams.json; node pics.mjs zz_b; python3 sheet.py; } 2>&1 | grep -vE 'vsync|generate_lod|^$' | cut -c1-400 > pics7_run.log; echo "PICTURE JOB ENDED" >> pics7_run.log
