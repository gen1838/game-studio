#!/bin/bash
# One job after the other, each with a turn of its own.
cd /tmp/claude-0/s/599889995537/scratchpad/architect_start
T=/tmp/claude-0/s/599889995537/scratchpad/turn.sh
C=test_core_lean.gd:test_drawn_lean_shaders
while pgrep -f "run.mjs lean test_core_probe" > /dev/null; do sleep 3; done
$T node run.mjs names $C --put core/shaders.json > names.log 2>&1
$T node run.mjs names $C > check.log 2>&1
for n in 101 102 103; do $T node run.mjs day $C --day $n --put tests/days/$n.json > day$n.log 2>&1; done
touch batch.done
