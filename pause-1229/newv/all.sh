#!/bin/bash
# all.sh island ...   one turn of the queue for each island
cd /tmp/claude-0/s/599889995537/scratchpad/newv
for j in "$@"; do echo "== $j $(date +%T)"; ../turn.sh env T= ./$j.sh; echo "   done $(date +%T)"; done
