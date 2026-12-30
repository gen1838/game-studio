#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b; grep -q "CHECKS ENDED" lb3_run.log || exit 1; : > lb3_pics.log
for c in q; do cp cams_$c.json cams.json; { node pics.mjs zz_b; python3 sheet.py; cp pics/sheet.jpg pics/sheet_$c.jpg; } 2>&1 | grep -vE 'vsync|generate_lod|^$' | cut -c1-400 >> lb3_pics.log; done
node pics.mjs zq_cost 2>&1 | grep -E "MIRROR|CHECKS|ERROR|FAIL" >> lb3_pics.log
