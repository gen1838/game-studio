#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b; F='generate_lod|vsync|^$|   at: push'; L=hl8_run.log
node work/kitewake/sky/make/bake.mjs halfloaf 2>&1 | grep -vE "$F" | cut -c1-300 > $L
grep -q "BAKED soft halfloaf:" $L || exit 1
for x in test_sky_doors zz_ways; do node quick.mjs $x 2>&1 | grep -vE "$F" | cut -c1-500 >> $L; done; echo CHECKS ENDED >> $L
