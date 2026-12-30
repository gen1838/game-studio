import json,math,copy,sys
M='/tmp/claude-0/s/599889995537/scratchpad/levels/m10b/kitewake/'
F=M+'flights/unfinished/nobody_saw.json'
def along(path,s):
    n=len(path); L=[math.dist(path[i],path[(i+1)%n]) for i in range(n)]; s%=sum(L)
    for i in range(n):
        if s<=L[i]:
            a,b=path[i],path[(i+1)%n]; f=s/L[i]
            return [round(a[k]+(b[k]-a[k])*f,1) for k in range(3)], round(math.degrees(math.atan2(b[0]-a[0],-(b[2]-a[2])))%360,1)
        s-=L[i]
SH={'vesna':-40,'patrol_3':40,'patrol_2':120,'maud':140}
BASE={'vesna':[[210,262,550],[210,262,690],[50,262,690],[50,262,550]],'patrol_3':[[-50,262,830],[-50,262,970],[-210,262,970],[-210,262,830]],'patrol_2':[[210,262,1110],[210,262,1250],[50,262,1250],[50,262,1110]],'maud':[[80,262,1430],[80,262,1570],[-80,262,1570],[-80,262,1430]]}
P={k:[[x,y,z+SH[k]] for x,y,z in v] for k,v in BASE.items()}
BANK=[(0,400),(-60,760),(60,1120),(-20,1480)]
OUT=[[110,262,1560],[60,262,1760],[-60,262,1880],[-60,262,2600]]
def build(start,cp,nearer={}):
    P={k:[[x-nearer.get(k,0),y,z+SH[k]] for x,y,z in v] for k,v in BASE.items()}
    d=json.load(open(F))
    for a,(x,z) in zip(d['air'],BANK): a['at']=[x,250,z]; a['size']=[220,170,220]
    d['places']={"turn":[-60,262,1980],"shore":[-150,235,2000],"after_bank":[110,262,1580]}
    def put(e,k,s): p,y=along(P[k],s); e['position']=p; e['yaw']=y
    for k in d['kites']: k['path']=P[k['id']]; put(k['start'],k['id'],start[k['id']])
    prev=None
    for i,s in enumerate(d['steps']):
        n=s['id']
        if n.startswith('cloud'):
            s['within']=45
            for k,o in s['others'].items(): o['path']=P[k]
        elif n=='wait':
            for k,o in s['others'].items(): o['path']=OUT
        elif n=='behind':
            # the ones ahead fly on: a new path from its first point would turn them round
            for k,o in s['others'].items(): o['path']=OUT if k=='vesna' else OUT[-1:]
        if 'checkpoint' in s:
            c=s['checkpoint']
            if n.startswith('cloud') or n=='wait':
                x,z=BANK[3 if n=='wait' else int(n[-1])-2]; c['position']=[x,250,z-20]
                for k in c['kites']: put(c['kites'][k],k,cp.get(n,{}).get(k,0))
            elif n=='behind':
                c['position']=[20,250,1490]
                for k,(p,y) in {'vesna':([85,262,1610],190),'patrol_3':([-20,262,1840],210),'patrol_2':([-60,262,2100],180),'maud':([-60,262,2380],180)}.items(): c['kites'][k].update(position=p,yaw=y)
    return d
if __name__=='__main__':
    for n in range(12):
        s=n*50+5; a={k:s for k in P}
        d=build(a,{'cloud_2':a,'cloud_3':a,'cloud_4':a}); d.pop('failed',None)
        json.dump(d,open(M+'flights/unfinished/saw_try_%d.json'%n,'w'))
