#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b; F='generate_lod|vsync|^$|   at: push'
python3 lb_make.py > lb_run.log 2>&1 || { cat lb_run.log; exit 1; }
cp next/test_zc_ways.gd work/kitewake/tests/
node work/kitewake/sky/make/bake.mjs long_breath,sun_rock_long_breath 2>&1 | grep -vE "$F" | cut -c1-300 >> lb_run.log
grep -q "BAKED soft long_breath" lb_run.log || exit 1
for x in sky_doors zc_ways; do node quick.mjs $x 2>&1 | grep -vE "$F" | cut -c1-500 >> lb_run.log; done
