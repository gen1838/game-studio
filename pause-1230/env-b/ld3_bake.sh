#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b; F='generate_lod|vsync|^$|   at: push'
node work/kitewake/sky/make/bake.mjs ladle,reef 2>&1 | grep -vE "$F" | cut -c1-300 > ld3_run.log
grep -q "BAKED soft ladle" ld3_run.log && grep -q "BAKED soft reef" ld3_run.log || exit 1
for x in sky_doors lz_ways zr_reef; do node quick.mjs $x 2>&1 | grep -vE "$F" | cut -c1-900 >> ld3_run.log; done; echo CHECKS ENDED >> ld3_run.log
