#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b; cp cams_ld2.json cams.json
{ node pics.mjs zz_b; python3 sheet.py; } 2>&1 | grep -vE 'vsync|generate_lod|^$' | cut -c1-400 > ladle_pics.log
