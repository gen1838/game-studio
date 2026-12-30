import subprocess,os,shutil,filecmp
S='/tmp/claude-0/s/599889995537/scratchpad/levels/'
base,mine,out=S+'base/kitewake/',S+'w7/kitewake/',S+'m10b/kitewake/'
H='/home/user/game-studio/project/levels/handover-flight-8/kitewake/'
for r,_,fs in os.walk(H):
    for f in fs:
        d=out+os.path.relpath(os.path.join(r,f),H); os.makedirs(os.path.dirname(d),exist_ok=True); shutil.copy(os.path.join(r,f),d)
u=out+'flights/unfinished/the_goose.json'
if os.path.exists(u): os.remove(u)
for top in('flights','tests'):
    for r,_,fs in os.walk(mine+top):
        for f in fs:
            if '_try' in f or not f.endswith(('.gd','.json')): continue
            p=os.path.relpath(os.path.join(r,f),mine); 
            if p in('flights/unfinished/the_goose.json','flights/map.json','tests/test_flights_goose.gd'): continue
            b,o,m=base+p,out+p,mine+p
            if os.path.exists(b) and filecmp.cmp(b,m,False): continue
            if not os.path.exists(o): os.makedirs(os.path.dirname(o),exist_ok=True); shutil.copy(m,o); print('new',p); continue
            if filecmp.cmp(o,m,False): continue
            eb=b if os.path.exists(b) else '/dev/null'
            q=subprocess.run(['git','merge-file','-L','main','-L','base','-L','w7',o,eb,m]); print('merged',p,'conflicts',q.returncode)
