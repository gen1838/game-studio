#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b
node work/kitewake/sky/make/bake.mjs halfloaf,halfloaf_tower 2>&1 | grep -vE "generate_lod|vsync|^$" | cut -c1-300 > bake7_run.log; echo "BAKE JOB ENDED" >> bake7_run.log
