#!/bin/bash
W=/tmp/claude-0/s/599889995537/scratchpad; cd $W; SIZE=${SIZE:-1000x1000} ./turn.sh sf/go.sh ${1:-l2.txt} 2>&1 | grep -vE "SAY t|at:|Pages"; ls sf/out | wc -l
