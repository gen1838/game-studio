#!/bin/bash
# uxscore.sh <attempt id> <agent id>: score, pictures, three judges' folders
S=/tmp/claude-0/s/599889995537/scratchpad; id=$1; E=/home/user/game-studio/evaluation/exams-3d/ux; D=$S/x3/ux/real/$id
python3 -I $S/desk_check.py $2 $D
n=$(od -An -N2 -tx1 /dev/urandom | tr -d ' '); mkdir -p $S/j3/ux/$n; echo "$id $n" >> $S/j3/ux/names.txt
(cd $E; timeout 118 node score.mjs $D --shots $S/j3/ux/$n > $D.json 2>$D.err)
for j in 1 2 3; do mkdir -p $S/j3/ux/$n-$j/after; cp $S/j3/ux/$n/*.png $S/j3/ux/$n-$j/; cp $S/j3/ux/$n/key.json $S/j3/ux/$n-$j/after/; cp $E/judge.md $S/j3/ux/$n-$j/; done
echo "judges: $n"; python3 -c "
import json
d=json.load(open('$D.json'));print(d['score'],[(p['name'][:14],p['points'],p['max']) for p in d['parts']]);print({k:str(v)[:300] for k,v in d.items() if k not in('parts','score')})"
