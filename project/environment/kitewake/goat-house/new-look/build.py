# python-with-bpy build.py [-x] [house ...]   builds the houses of Mind the Goat in the new look from the old ones (../goat.py, ../goat_row.py). -x writes the glb files here.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); UP=os.path.dirname(HERE); sys.path[:0]=[HERE,UP]+[os.path.join(UP,'..',x) for x in ('harbour-house','harbour-house/new-look')]
import bpy; from turn import *; import goat
RED=('#cf8465',CLAY); LYING=('#9c8463',4); STANDING=('#8d7050',4); OAK=('#7f6449',4)
NAMES_=('stones','gable','post','tie','brace','frame','pane','bars','iron','shingle','stilt','strut','beam','plank','rail','rail post','ladder','rung','pole','landing','floor')
LOOK=Look('#8d7050','#8f7659','wood','wood',own={'paint:#54402f':('#7f644b',4),'paint:#5b5c59':('#6f706c',9),'paint:#565350':GLASS},part={n:'wood' for n in NAMES_},frame='wall:#ffffff@t',lint=None,
 tags=dict(ws=('#b9735a',CLAY),wb=('#8f7654',4),wv=('#7d6247',4),wt=OAK,wd=('#937453',4)))
import copy; LOOK.less=('frame','post','tie','beam'); ROWS=copy.copy(LOOK); ROWS.round={'step':0,'stilt':0,'verge':0,'pane':0}
goat.shade=lambda h,m:None # light is not painted into the colours any more
def planks(h): # the boards of the deck lie side by side
    L=[]
    for o in h.solids:
        if o['name']!='plank': L.append(o); continue
        a,b=o['v'].min(0),o['v'].max(0); n=round((b[1]-a[1])/.31); w=(b[1]-a[1])/n; k=len(h.solids)
        for i in range(n): q=h.box((a[0],a[1]+w*i+.007,a[2]),(b[0],a[1]+w*(i+1)-.007,b[2]),'wall:#%s@d'%('ffffff','ece6e0','f6f2ee')[i%3]); h.solids.pop(); q['name']='plank'; L.append(q)
    h.solids=L; return h
def make(name,i):
    near,farm,o=goat.BUILD[name]; big=name=='goat_house'
    def f():
        old=planks(near()); [o.update(v=o['v']-V(0,0,.07)) for o in old.solids if o['name']=='pole']; t=Turned(old,LOOK if big else ROWS,False,80+i,cut=False,amp=.012)
        for q in old.solids:
            if q['name']=='stones': t.clad(q,'blocks',(.52,.25) if big else (.72,.32),RED,.06,odd=('#a9a29a',CLAY))
            elif q['name']=='wall': t.clad(q,'lying',.185 if big else .24,LYING,.04)
            elif q['name']=='gable': t.clad(q,'standing',.20 if big else .30,STANDING,.022,least=.5)
            elif q['name']=='door': t.clad(q,'standing',.19,('#8d6c4d',4),.014,least=.8,own=True)
        print(name,'near parts',sorted(t.count.items(),key=lambda q:-q[1])[:9]); q=farm()
        if big: P,D=goat.P,goat.D; [q.B(D-.24,D-.04,*y,-.02,1.0,'post') for y in ((P+.04,P+.27),(1.08,1.28),(4.42,4.63))]; q.B(.40,.56,P+.06,P+.20,-.02,.86,'post') # the rails stand on posts from afar too
        r=Turned(q,LOOK,True,80+i,marks=False); return t.h,r.h,o
    return f
export(HERE,{n:make(n,i) for i,n in enumerate(goat.BUILD)},sys.argv[1:])
