import json,re,sys,ast
sys.path.insert(0,'/tmp/claude-0/s/599889995537/scratchpad/levels')
from saw5 import build,M,F,P
S='/tmp/claude-0/s/599889995537/scratchpad/levels/'
K=('vesna','patrol_3','patrol_2','maud'); N=24
FOUND={'cloud_2':{k:450 for k in K},'cloud_3':{k:100 for k in K},'cloud_4':{k:75 for k in K}}
def same(s): return {k:s for k in K}
if sys.argv[1]=='try':
    for n in range(N):
        s=n*25; json.dump(build(same(s),FOUND),open(M+'flights/unfinished/saw_try_%d.json'%n,'w'))
else:
    who={'':'cloud_2 vesna','cloud_2':'cloud_2 vesna','cloud_3':'cloud_3 patrol_3','cloud_4':'cloud_4 patrol_2'}
    got={f:{} for f in who}; L=600 # 2*(140+160)
    for m in re.finditer(r"NOTE from '(\w*)' start (\d+): steps .*?, (\{.*?\})\n",open(S+'t13a.txt').read()):
        got[m[1]][int(m[2])]=ast.literal_eval(m[3]).get(who[m[1]],0)
    pick={}
    for f,g in [('',got[''])]:
        print('TABLE',f,[g.get(n,0) for n in range(N)])
        best=max(range(N),key=lambda n:(min(g.get(n,0),0.999)*2+g.get((n-1)%N,0)+g.get((n+1)%N,0),g.get((n-2)%N,0)+g.get((n+2)%N,0)))
        pick[f]=best*25
    print('CHOSEN',pick)
    json.dump(build(same(pick['']),FOUND),open(F,'w'),indent=1)
