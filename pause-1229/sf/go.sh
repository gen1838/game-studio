#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/sf; rm -f out/*.png; SIZE=${SIZE:-1400x1400} timeout 1500 node run.mjs p $PWD/out --list=$PWD/$1 "${@:2}" 2>&1 | grep -v vsync | cut -c1-300 | head -30
