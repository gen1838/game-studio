#!/bin/bash
# Lays environment B's Halfloaf over a copy; of pieces.json only his own entries
H=/tmp/claude-0/s/599889995537/scratchpad/env-b/handover-halfloaf
cd $1/kitewake; cp sky/pieces.json /tmp/claude-0/s/599889995537/scratchpad/levels/pieces.keep; cp -r $H/files/kitewake/. .
cp /tmp/claude-0/s/599889995537/scratchpad/levels/pieces.keep sky/pieces.json
python3 - $H <<'E'
import json,sys,re
src=open(sys.argv[1]+'/files/kitewake/sky/pieces.json').read().split('\n'); p='sky/pieces.json'; out=open(p).read().split('\n')
want={}
for l in src:
    m=re.match(r'\s*"((?:halfloaf|longbreath)_\w+)": \{',l)
    if m: want[m[1]]=l.rstrip().rstrip(',')
n=0
for i,l in enumerate(out):
    m=re.match(r'\s*"(\w+)": \{',l)
    if m and m[1] in want:
        new=want.pop(m[1])+(',' if l.rstrip().endswith(',') else ''); n+=new!=l; out[i]=new
s='\n'.join(out); json.loads(s); open(p,'w').write(s); print('changed',n,'missing',list(want))
E
