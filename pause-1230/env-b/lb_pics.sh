#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b; cp cams_lb.json cams.json
{ node pics.mjs zz_b; python3 sheet.py; mv pics/sheet.jpg pics/sheet_lb.jpg; } 2>&1 | grep -vE 'vsync|generate_lod|^$' | cut -c1-300 > lb_pics.log
