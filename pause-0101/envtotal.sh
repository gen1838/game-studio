#!/bin/bash
# envtotal.sh <attempt id> <judges' name>
S=/tmp/claude-0/s/599889995537/scratchpad; J=$S/j3/environment; D=$S/x3/environment/real/$1
cd /home/user/game-studio/evaluation/exams-3d/environment
node score.mjs $D --judged $J/$2-j1.json,$J/$2-j2.json,$J/$2-j3.json > $D-total.json
python3 -c "
import json
d=json.load(open('$D-total.json'));print('$1',d['score'],[(p['name'][:14],p['points'],p['max']) for p in d['parts']])"
