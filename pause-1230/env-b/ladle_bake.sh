#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b
F='generate_lod|vsync|^$'
node work/kitewake/sky/make/bake.mjs ladle 2>&1 | grep -vE "$F" | cut -c1-300 > ladle_run.log
grep -q "BAKED soft ladle" ladle_run.log || exit 1
for x in sky_doors lz_ways; do node quick.mjs $x 2>&1 | grep -vE "$F" | cut -c1-900 >> ladle_run.log; done; echo CHECKS ENDED >> ladle_run.log
