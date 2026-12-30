import json,re,sys,ast
sys.path.insert(0,'/tmp/claude-0/s/599889995537/scratchpad/levels')
from saw7 import build,M,F,P
S='/tmp/claude-0/s/599889995537/scratchpad/levels/'
K=('vesna','patrol_3','patrol_2','maud'); N=24
def same(s): return {k:s for k in K}
if sys.argv[1]=='try':
    for n in range(16,23):
        s=n*640/24; json.dump(build(same(s),{c:same(53) for c in('cloud_2','cloud_3','cloud_4')}),open(M+'flights/unfinished/saw_try_%d.json'%n,'w'))
else:
    who={'':'cloud_2 vesna','cloud_2':'cloud_2 vesna','cloud_3':'cloud_3 patrol_3','cloud_4':'cloud_4 patrol_2'}
    got={n:[] for n in range(16,23)}
    for m in re.finditer(r"NOTE from '' start (\d+) late (\d): steps .*?, (\{.*?\})\n",open(S+'t13a.txt').read()):
        got[int(m[1])].append(ast.literal_eval(m[3]).get('cloud_2 vesna',0))
    for n,g in got.items(): print('TABLE',n,g)
    best=max(got,key=lambda n:(sum(v>=1 for v in got[n]),sum(got[n])))
    pick={'':best*640/24}
    print('CHOSEN',pick)
    json.dump(build(same(pick['']),{c:same(53) for c in('cloud_2','cloud_3','cloud_4')}),open(F,'w'),indent=1)
