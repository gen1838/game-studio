#!/bin/bash
# crack.sh <out> <test>: the Crack's own jobs, by the lead's leave with a turn already held, one at a time
export TURN_HELD=1; cd /tmp/claude-0/s/599889995537/scratchpad/levels/w9/kitewake
flock /tmp/claude-0/s/599889995537/scratchpad/levels/crack.lock timeout 900 node ../../check9.mjs "$2" kitewake/flights,kitewake/tests,kitewake/story/lines.json,kitewake/sky,kitewake/props > $1 2>&1; echo "finished $?" >> $1
