#!/bin/bash
# go.sh tag args
cd /tmp/claude-0/s/599889995537/scratchpad/look/soft; rm -f done; SIZE=${SIZE:-1600x900} timeout 1500 node run.mjs shot $PWD/out --tag=$1 "${@:2}" > log_$1; touch done
