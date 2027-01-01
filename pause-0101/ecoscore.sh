#!/bin/bash
# ecoscore.sh <attempt id> <agent id>
S=/tmp/claude-0/s/599889995537/scratchpad; D=$S/x3/economy/real/$1
cd /home/user/game-studio/evaluation/exams-3d/economy; echo "exam $(find . -type f | sort | xargs sha256sum | sha256sum | cut -c1-16)"
python3 -I $S/desk_check.py $2 $D
timeout 115 node score.mjs $D > $D.json 2> $D.err
python3 -c "
import json
d=json.load(open('$D.json'));print('$1',d['score'],[(p['name'][:18],p['points'],p['max']) for p in d['parts']])"
