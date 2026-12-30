#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b; grep -q "CHECKS ENDED" hl8_run.log || exit 1
{ cp cams_hl2.json cams.json; node pics.mjs zz_b; python3 sheet.py; cp pics/sheet.jpg pics/sheet_hl.jpg; } 2>&1 | grep -vE 'vsync|generate_lod|^$' | cut -c1-400 > hl8_pics.log
