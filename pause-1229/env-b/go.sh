#!/bin/bash
# go.sh <islands or none> : bake, then pictures and zz_ checks, in one turn
B=/tmp/claude-0/s/599889995537/scratchpad/env-b; cd $B; rm -f go.log
[ "$1" != none ] && node work/kitewake/sky/make/bake.mjs $1 2>&1 | grep -E "BAKED|ERR|WARN|warn" > go.log
node pics.mjs zz_ 2>&1 | grep -vE "vsync|generate_lod|^$" >> go.log
python3 sheet.py; cat go.log
