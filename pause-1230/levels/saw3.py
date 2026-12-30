import json,re,sys,ast
sys.path.insert(0,'/tmp/claude-0/s/599889995537/scratchpad/levels')
from saw import build,M,F
S='/tmp/claude-0/s/599889995537/scratchpad/levels/'
K=('vesna','patrol_3','patrol_2','maud')
CP={'cloud_2':{k:455 for k in K},'cloud_3':{k:130 for k in K},'cloud_4':{k:80 for k in K}}
near=lambda n:[10,20,30,40][n//3]
vs=lambda n:[85,100,115][n%3]
def make(n,v,s): return build({'vesna':s,'patrol_3':520,'patrol_2':337,'maud':100},CP,{'vesna':v})
if sys.argv[1]=='try':
    for n in range(12):
        d=make(n,near(n),vs(n)); d.pop('failed',None); json.dump(d,open(M+'flights/unfinished/saw_try_%d.json'%n,'w'))
else:
    got={}
    for m in re.finditer(r"NOTE from '' start (\d+): steps .*?, (\{.*?\})\n",open(S+'t13a.txt').read()):
        got[(int(m[1])-5)//50]=ast.literal_eval(m[2]).get('cloud_2 vesna',0)
    pick=None
    for g in range(4):
        if all(got.get(g*3+i,0)>=1.0 for i in range(3)): pick=(near(g*3),100); break
    if not pick:
        b=max(got,key=got.get); pick=(near(b),vs(b))
    print('CHOSEN',got,pick); json.dump(make(0,*pick),open(F,'w'),indent=1)
