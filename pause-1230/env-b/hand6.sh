#!/bin/bash
# hand-over of the bell and the decks, on top of my three earlier hand-overs
B=/tmp/claude-0/s/599889995537/scratchpad/env-b; H=$B/handover-bell-decks; W=$B/work/kitewake; rm -rf $H; mkdir -p $H/files/kitewake
for f in sky/island_maker.gd sky/islands/ladle.json sky/islands/long_breath.json sky/islands/halfloaf_bell.json sky/baked/{,soft_}ladle.res sky/baked/{,soft_}long_breath.res sky/baked/{,soft_}halfloaf_bell.res props/soft/great_bell.glb; do mkdir -p $H/files/kitewake/$(dirname $f); cp $W/$f $H/files/kitewake/$f || echo MISSING $f; done
