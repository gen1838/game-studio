#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b
F='vsync|generate_lod|^$'
{ node quick.mjs test_sky_doors; node quick.mjs zz_ways; } 2>&1 | grep -vE "$F" | cut -c1-500 > check7_run.log; echo "CHECK JOB ENDED" >> check7_run.log
