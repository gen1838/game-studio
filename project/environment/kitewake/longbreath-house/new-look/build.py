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
# Snow lies along the ridge, in one field on the lee side (-x here: left of the door; on the store behind the house), a little on the lean-to roofs and on the chimney. The hearth has melted the rest.
def lying_snow(h,old,seed,far=None,turn=1): # turn -1: the field lies on the other roof side (the _b houses) # laid over the finished roof; the same shapes near and far
    from mathutils.bvhtree import BVHTree
    tr=BVHTree.FromPolygons([tuple(p) for p in h.v],[tuple(q) for q in h.f]); ph=np.random.default_rng(seed).uniform(0,6.28,8); swap=False; M=lambda x,y,z:(y,x,z) if swap else (x,y,z); box=lambda n,q=old:[(V(*M(*o['v'].min(0))),V(*M(*o['v'].max(0)))) for o in q.solids if o['name']==n]
    P=box('pole'); a,b=np.min([p[0] for p in P],0),np.max([p[1] for p in P],0); swap=bool((b-a)[0]>(b-a)[1]); P=box('pole'); a,b=np.min([p[0] for p in P],0),np.max([p[1] for p in P],0); LEE=turn*(1 if swap else -1) # everything below is written for a ridge along y
    xr=(a[0]+b[0])/2; y0,y1=a[1]+.22,b[1]-.22; ch=box('chimney',far or old) or box('chimney'); c0,c1=(np.min([p[0] for p in ch],0),np.max([p[1] for p in ch],0)) if ch else (None,None)
    def z(x,y,top): q=tr.ray_cast(Vector(M(x,y,top)),Vector((0,0,-1)),6.)[0]; return None if q is None else q.z
    def over(x,y,top,ex,ey,k): # the highest shingle round about, so that none comes through the snow
        L=[(d,e,z(x+d,y+e,top)) for d in (-ex,0,ex) for e in (-ey,0,ey)]; c=L[4][2]
        return None if c is None else max([c]+[q-k*d for d,e,q in L if q is not None and abs(q-k*d-c)<.16])
    wave=lambda y,i:.6*math.sin(1.7*y+ph[i])+.4*math.sin(4.1*y+ph[i+1])
    def sheet(Y,X,top,edge): # X: y -> the places across. edge: which rows end on the shingles
        G=[]; ey=.3*(Y[1]-Y[0]) if len(Y)>1 else .1
        for i,y in enumerate(Y):
            R=X(y); row=[]
            for j,x in enumerate(R):
                low=not far and (i in (0,len(Y)-1) or j in edge); u,v=z(x-.2,y,top),z(x+.2,y,top); k=0 if None in (u,v) or abs(u-v)>1.1 else (v-u)/.4; q=over(x,y,top,.12,ey,k)
                if q is None: return print('Error: no roof under the snow at',round(x,2),round(y,2))
                row.append((x,y,q+(-.035 if low else .085 if far else .065 if turn>0 else .095)))
            G.append(row)
        bm=bmesh.new(); W=[[bm.verts.new(M(*p)) for p in row] for row in G]; F=[bm.faces.new(q) for A,B in zip(W,W[1:]) for q in zip(A,B,B[1:],A[1:])]; bm.normal_update()
        if sum(q.normal.z*q.calc_area() for q in F)<0: bmesh.ops.reverse_faces(bm,faces=F)
        h.add(bm,SNOW,False)
    def ends(Y): # columns with a short step at both ends, where the snow runs out
        Y=list(Y); return Y if far else [Y[0]-.08]+Y+[Y[-1]+.08]
    TOP_=b[2]+.5; near_=lambda g:ch and c0[0]-.3<xr+g*.3<c1[0]+.3 # does the chimney stand at the ridge
    def parts(cut): return [(y0,y1)] if not cut else [p for p in ((y0,c0[1]-.32),(c1[1]+.32,y1)) if p[1]-p[0]>.7]
    N=lambda p,q,m:max(3,round((q-p)/(y1-y0)*m))
    for p,q in parts(near_(1) or near_(-1)):
        X=lambda y:[xr+d for d in ((-.26,0,.26) if far else (-.32-.07*wave(y,0),-.13,0,.13,.30+.07*wave(y,2)))]
        sheet(ends(np.linspace(p+.08,q-.08,N(p,q,5 if far else 9))),X,TOP_,(0,4))
    H_=[z(xr+LEE*d,(y0+y1)/2+.9,TOP_) for d in np.arange(.3,6,.1)]; side=.3+.1*next((i for i,(p,q) in enumerate(zip(H_,H_[1:])) if p is None or q is None or p-q>.6),len(H_)-1); on_side=ch and (c0[0]<xr+LEE*.3 if LEE<0 else c1[0]>xr+LEE*.3)
    for p,q in parts(on_side):
        def X(y,p=p,q=q): t=(y-p)/(q-p); d=side*(.60+.17*wave(y,4))*min(1.,.45+2.2*min(t,1-t)+.05); return [xr+LEE*(.18+(d-.18)*k) for k in ((0,.5,1) if far else (0,.36,.72,1-.10/d,1))]
        sheet(ends(np.linspace(p+.08,q-.08,N(p,q,7 if far else 11))),X,TOP_,(4,))
    for n,(u,v) in enumerate(sorted(((u,v) for u,v in box('shed') if (v-u)[1]>1.5 and (v-u)[0]>.5),key=lambda p:tuple(p[0]))): # on a lean-to it lies along the wall, out of the wind
        g=1 if (u[0]+v[0])/2>xr else -1; w=u[0] if g>0 else v[0]; l=v[1]-u[1]; ya,yb=(u[1]+.12*l,u[1]+.62*l) if n%2 else (u[1]+.42*l,u[1]+.9*l); span=(v-u)[0]
        def X(y,ya=ya,yb=yb,g=g,w=w,span=span): t=(y-ya)/(yb-ya); d=span*(.48+.13*wave(y,1))*min(1.,.5+1.8*min(t,1-t)); return [w+g*(.10+d*k) for k in ((0,1) if far else (0,.55,.86,1))]
        sheet(ends(np.linspace(ya,yb,4 if far else 5)),X,v[2]+.02,(3,))
    if ch: # two sides of the rim
        zt=c1[2]; e=.11; A=((c0[0]+.015,c0[1]+.02,c0[0]+e,c1[1]-.10),(c0[0]+e+.01,c0[1]+.015,c1[0]-.14,c0[1]+e))
        for a0,b0,a1,b1 in A: h.hull([V(*M(x+(m*.02 if x==a0 else -m*.02),y+(m*.02 if y==b0 else -m*.02),zt+k)) for m,k in ((0,-.01),(1,.045)) for x in (a0,a1) for y in (b0,b1)],SNOW,0,open=lambda p:p[2]<zt)
def make(name,i,turn=1):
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
        r=Turned(q,LOOK,True,120+i,marks=False)
        if name=='longbreath_tall': # the common script takes the chimney's left side for hidden here
            c=[s for s in q.solids if s['name']=='chimney'][0]['v']; a,b=c.min(0),c.max(0); bm=bmesh.new(); F=bm.faces.new([bm.verts.new(p) for p in ((a[0],b[1],a[2]),(a[0],a[1],a[2]),(a[0],a[1],b[2]),(a[0],b[1],b[2]))]); bm.normal_update(); F.normal.x>0 and F.normal_flip(); r.h.add(bm,('#868580',14),False)
        lying_snow(t.h,old,120+i,None,turn); lying_snow(r.h,old,120+i,q,turn); return t.h,r.h,o
    return f
ALL={n:make(n,i) for i,n in enumerate({**breath.BUILD,**breath_row.BUILD})}
ALL.update({n+'_b':make(n,i,-1) for i,n in enumerate({**breath.BUILD,**breath_row.BUILD}) if n in breath_row.BUILD}) # the same houses for places where the wind comes from the other side
export(HERE,ALL,sys.argv[1:])
