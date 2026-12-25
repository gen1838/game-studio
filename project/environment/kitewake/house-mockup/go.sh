#!/bin/bash
# go.sh LOOK VIEW PCT SAMPLES OUT TIMELIMIT SEED [border]; keeps passes as tmp-<seed>-OUT and averages them
cd "$(dirname "$0")"; export TL=$6 SEED=$7; rm -f tmp-$7-$5; "${BPY:-python}" render.py "$1" "$2" "$3" "$4" "$7-$5" $8 2>&1 | grep -E "render [0-9]|Error:|line [0-9]" ; python3 comp.py $5 tmp-?-$5
