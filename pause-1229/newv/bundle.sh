#!/bin/bash
# bundle.sh name ...   inside one turn: several islands, none started after 7.5 minutes
cd /tmp/claude-0/s/599889995537/scratchpad/newv; export T=; SECONDS=0
for j in "$@"; do [ $SECONDS -lt 450 ] || { echo "-- $j left"; continue; }; echo "-- $j at $SECONDS s"; ./$j.sh 2>&1 | grep -v "cleanup (core"; done; echo "-- end at $SECONDS s"
