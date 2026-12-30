import json
S='/tmp/claude-0/s/599889995537/scratchpad/levels/crack/'
import os,shutil
for n,(yaw,at,size) in {'ga':(0,(-116,-139),(48,40)),'gb':(12,(-119,-139),(44,40)),'gc':(-12,(-114,-138),(50,36))}.items():
    L=json.load(open(S+'gorge.json'))
    L['void'][-1].update(at=[at[0],170,at[1]],size=[size[0],26,size[1]],yaw=yaw); L['last_cut'][0].update(at=[at[0],198,at[1]],size=[size[0],40,size[1]],yaw=yaw)
    json.dump(L,open(S+n+'.json','w'),indent=0); os.makedirs(S+n,exist_ok=True)
    for f in ('people.json','shots.json'): shutil.copy(S+'gorge_v3/'+f,S+n+'/'+f)
