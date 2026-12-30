#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/lev27/w/kitewake
for w in rushes beginner; do
KITEWAKE_TRACE=$w timeout 1500 node /tmp/claude-0/s/599889995537/scratchpad/lev27/check.mjs test_flights_crossing.gd:test_trace "" > /tmp/claude-0/s/599889995537/scratchpad/lev27/trace-$1-$w.txt 2>&1
done
grep -c "^FLOWN [0-9]" /tmp/claude-0/s/599889995537/scratchpad/lev27/trace-$1-*.txt > /tmp/claude-0/s/599889995537/scratchpad/lev27/RESULT-trace.txt; grep -h "Stopped\|SCRIPT" /tmp/claude-0/s/599889995537/scratchpad/lev27/trace-$1-*.txt >> /tmp/claude-0/s/599889995537/scratchpad/lev27/RESULT-trace.txt; true
