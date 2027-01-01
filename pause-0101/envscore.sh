#!/bin/bash
# envscore.sh <desk folder> <agent id>: score, pictures, one judges' folder
S=/tmp/claude-0/s/599889995537/scratchpad; E=/home/user/game-studio/evaluation/exams-3d/environment; D=$1
python3 -I $S/desk_check.py $2 $D
n=$(od -An -N2 -tx1 /dev/urandom | tr -d ' '); mkdir -p $S/j3/environment/$n; echo "$(basename $D) $n" >> $S/j3/environment/names.txt
(cd $E; timeout 118 node score.mjs $D --shots $S/j3/environment/$n > $D.json 2>$D.err)
cp $E/judge.md $S/j3/environment/$n/; echo "judges: $n"; ls $S/j3/environment/$n | tr '\n' ' '
python3 -c "
import json
d=json.load(open('$D.json'));print(d['score'],[(p['name'][:16],p['points'],p['max'],p['why'][:230]) for p in d['parts']]);print(d['rules'],d['factor'])"
