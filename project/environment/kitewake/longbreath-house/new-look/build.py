# python-with-bpy build.py [-x] [house ...]   builds the houses of Long Breath in the new look from the old ones (../breath.py, ../breath_row.py). -x writes the glb files here.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); UP=os.path.dirname(HERE); sys.path[:0]=[HERE,UP]+[os.path.join(UP,'..',x) for x in ('harbour-house','harbour-house/new-look','shrug-house','sunday-house','ladle-house','goat-house','halfloaf-house')]
import bpy; from turn import *; import breath,breath_row
breath.light=breath_row.light=lambda h,*a:None # light is not painted into the colours any more
BOARDS=('#7f6b5b',4); OAK=('#705c4c',4); DOOR=('#87684c',4); BASALT=('#6b6d73',CLAY); PANE=('#4b5a68',GLASS[1]); SNOW=('#e9eef1',8)
NAMES_='post tie collar brace frame pane bars belt lintel bracket shed shingle verge rafter purlin pole boards iron'.split()+['shed beam']
OWN={'paint:#3a4752':PANE,'paint:#565350':PANE,'paint:#4b4039':('#75614f',4),'paint:#565a60':('#6f7276',9),'paint:#63666b':BASALT,'paint:#5c5f64':('#75797f',5),'paint:#6d747b':('#8d9298',5),'paint:#3a3836':('#5d5148',5),'paint:#dfe6ec':SNOW,'lamp:#c08d58':('#eeb068',13),'paint:#8a6f58':DOOR,'paint:#75614f':DOOR}
LOOK=Look('#7f6b5b','#786859','wood','wood',own=OWN,panes=(PANE,),part={**{n:'wood' for n in NAMES_},'columns':'stone','foundation':'stone','chimney':'stone','step':'stone','snow':'plaster'},foot='#735c4a',frame='wall:#ffffff@t',lint=None,
 round_={'step':.05,'purlin':0,'rafter':0,'brace':0,'verge':0,'bread':0,'shed':.02,'chimney':.04},tags=dict(wk=BOARDS,wt=OAK,wc=('#868580',14),wf=BASALT,wd=DOOR))
LOOK.less=('frame','belt','post')
def snow(t,old): # the small houses: thin lines on beams, lintels and sills, a few flecks low on the roof, as on the large one
    h=t.h; u=h.r.uniform
    for o in old.solids:
        a,b=o['v'].min(0),o['v'].max(0); q=b-a; m=(a+b)/2
        if not (o['name']=='belt' or o['name']=='frame' and q[2]<.2 and max(q[0],q[1])>.6): continue
        e=int(q[1]>q[0]); n=1-e; g=1 if m[n]>0 else -1; edge=b[n] if g>0 else a[n]; long_=q[e]>2
        for k in range(2 if long_ else 1):
            if not long_ and u()<.35: continue
            l=u(.35,.75) if long_ else q[e]*u(.25,.38); c=a[e]+q[e]*((k+.5)/2+u(-.12,.12)) if long_ else m[e]+u(-.1,.1); P=[]
            for x in (c-l,c+l):
                for y,z in ((edge-g*.005,0),(edge-g*.085,0),(edge-g*.02,.03),(edge-g*.085,.035)): w=V(0,0,b[2]+z); w[e]=min(b[e]-.03,max(a[e]+.03,x)); w[n]=y; P.append(w)
            h.hull(P,SNOW,0,open=lambda p,z=b[2]:p[2]<z+.004)
    T=t.all; lo,hi=np.array(h.v).min(0),np.array(h.v).max(0); got=0
    for _ in range(60):
        if got>=3: break
        x,y=u(lo[0]+.3,hi[0]-.3),u(lo[1]+.5,hi[1]-.5); p=T.ray_cast(Vector((x,y,20)),Vector((0,0,-1)))
        if p[0] is None or not .3<p[1].z<.95 or p[0].z>hi[2]-1.6: continue
        A,B=u(.05,.10),u(.13,.24); R=[T.ray_cast(Vector((x+A*math.cos(k),y+B*math.sin(k),20)),Vector((0,0,-1)))[0] for k in np.arange(7)*2*math.pi/7+u()]
        if any(q is None or abs(q.z-p[0].z)>.4 for q in R): continue
        bm=bmesh.new(); c=bm.verts.new(p[0]+Vector((0,0,.05))); L=[bm.verts.new(q+Vector((0,0,.012))) for q in R]; [bm.faces.new((c,L[k],L[(k+1)%7])) for k in range(7)]; h.add(bm,SNOW,False); got+=1
def make(name,i):
    near,farm,o={**breath.BUILD,**breath_row.BUILD}[name]; big=name=='longbreath_house'
    def f():
        old=near(); t=Turned(old,LOOK,False,120+i,cut=False,amp=.01)
        for q in old.solids:
            if q['name']=='wall': t.clad(q,'standing',.26 if big else .34,BOARDS,.024)
            elif q['name']=='door': t.clad(q,'standing',.19,DOOR,.014,least=.8,own=True,only=(0,-1,0))
        if not big: t.everything(); snow(t,old)
        print(name,'near parts',sorted(t.count.items(),key=lambda q:-q[1])[:9]); q=farm()
        for s in q.solids:
            if not big and s['name']=='door': s['v']=s['v']-V(0,.08,0) # the beam runs behind the door here, as in the near model
        r=Turned(q,LOOK,True,120+i,marks=False); return t.h,r.h,o
    return f
export(HERE,{n:make(n,i) for i,n in enumerate({**breath.BUILD,**breath_row.BUILD})},sys.argv[1:])
