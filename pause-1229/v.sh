#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/${V:-v18}; OWN=${OWN:-pilots} timeout ${3:-400} nice node /tmp/claude-0/s/599889995537/scratchpad/trace_${V:-v18}.mjs $1 2>&1 | grep -v "^  *\[\|backtrace\|push_warn" | cut -c1-${CUT:-400} | head -${2:-60}
