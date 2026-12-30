import json,re,sys,ast
sys.path.insert(0,'/tmp/claude-0/s/599889995537/scratchpad/levels')
from saw import build,M,F
S='/tmp/claude-0/s/599889995537/scratchpad/levels/'
V=lambda n:88+3*n
T=lambda n:340+20*n
Q=lambda n:330+7*n
CP={'cloud_2':{'vesna':455,'patrol_3':455,'patrol_2':455,'maud':455},'cloud_3':{k:130 for k in('vesna','patrol_3','patrol_2','maud')},'cloud_4':{k:80 for k in('vesna','patrol_3','patrol_2','maud')}}
def st(v,t,q): return {'vesna':v,'patrol_3':t,'patrol_2':q,'maud':100}
if sys.argv[1]=='try':
    for n in range(12):
        d=build(st(V(n),T(n),Q(n)),CP); d.pop('failed',None)
        json.dump(d,open(M+'flights/unfinished/saw_try_%d.json'%n,'w'))
else:
    txt=open(S+'t13a.txt').read(); best={'cloud_2 vesna':(0,0),'cloud_3 patrol_3':(0,0),'cloud_4 patrol_2':(0,0)}
    for m in re.finditer(r"NOTE from '' start (\d+): steps .*?, (\{.*?\})\n",txt):
        n=(int(m[1])-5)//50
        for k,v in ast.literal_eval(m[2]).items():
            if k in best and v>best[k][0]: best[k]=(v,n)
    a=(V(best['cloud_2 vesna'][1]),T(best['cloud_3 patrol_3'][1]),Q(best['cloud_4 patrol_2'][1]))
    print('CHOSEN',best,a)
    json.dump(build(st(*a),CP),open(F,'w'),indent=1)
