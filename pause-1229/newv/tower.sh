#!/bin/bash
# one turn, up to ten minutes: several islands, none started after seven minutes
cd /tmp/claude-0/s/599889995537/scratchpad/newv; export T=; SECONDS=0
for j in tower1 shrug sunday ladle; do [ $SECONDS -lt 420 ] || { echo "-- $j left for the next turn"; continue; }; echo "-- $j at $SECONDS s"; ./$j.sh; done; echo "-- end at $SECONDS s"
