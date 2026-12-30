#!/bin/bash
# line.sh <out> <test,...>: one of my jobs, through the shared turns
cd /tmp/claude-0/s/599889995537/scratchpad/levels/w8/kitewake
/tmp/claude-0/s/599889995537/scratchpad/turn.sh timeout 900 node /tmp/claude-0/s/599889995537/scratchpad/levels/check8.mjs "$2" kitewake/flights,kitewake/tests,kitewake/story/lines.json,kitewake/sky,kitewake/props > $1 2>&1
echo "finished $?" >> $1
