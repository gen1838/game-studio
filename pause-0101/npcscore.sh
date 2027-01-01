#!/bin/bash
# npcscore.sh <desk folder> <agent id>
S=/tmp/claude-0/s/599889995537/scratchpad; D=$1
cd /home/user/game-studio/evaluation/exams-3d/npc; echo "exam $(find . -type f | sort | xargs sha256sum | sha256sum | cut -c1-16)"
python3 -I $S/desk_check.py $2 $D
timeout 280 node score.mjs $D > $D.json 2> $D.err
python3 -c "
import json
d=json.load(open('$D.json'));print('$(basename $D)',d.get('score'),[(p['name'][:16],p['points'],p['max']) for p in d['parts']]);print({k:v for k,v in d.items() if k not in('parts','score') and len(str(v))<400})"
