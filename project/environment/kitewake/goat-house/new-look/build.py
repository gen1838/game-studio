# python-with-bpy build.py [-x] [house ...]   builds the houses of Mind the Goat in the new look from the old ones (../goat.py, ../goat_row.py). -x writes the glb files here.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); UP=os.path.dirname(HERE); sys.path[:0]=[HERE,UP]+[os.path.join(UP,'..',x) for x in ('harbour-house','harbour-house/new-look')]
import bpy; from turn import *; import goat
RED=('#bf7a61',CLAY); LYING=('#8b7a66',CLAY); GAP=('#5e5144',CLAY); GRAIN=('#756655',CLAY); OTHER=(('#a08a6c',CLAY),('#7d766c',CLAY)); STANDING=('#8d7050',4); OAK=('#7f6449',4)
NAMES_=('stones','gable','post','tie','brace','frame','pane','bars','iron','shingle','stilt','strut','beam','plank','rail','rail post','ladder','rung','pole','landing','floor')
LOOK=Look('#8d7050','#8f7659','wood','wood',own={'paint:#54402f':('#7f644b',4),'paint:#5b5c59':('#6f706c',9),'paint:#565350':GLASS},part={n:'wood' for n in NAMES_},frame='wall:#ffffff@t',lint=None,
 tags=dict(ws=('#8e5b49',CLAY),wb=GAP,wv=('#7d6247',4),wt=OAK,wd=('#937453',4)))
import copy; LOOK.less=('frame','post','tie','beam'); ROWS=copy.copy(LOOK); ROWS.round={'step':0,'stilt':0,'verge':0,'pane':0}
goat.shade=lambda h,m:None # light is not painted into the colours any more
def planks(h): # the boards of the deck lie side by side
    L=[]
    for o in h.solids:
        if o['name']!='plank': L.append(o); continue
        a,b=o['v'].min(0),o['v'].max(0); n=round((b[1]-a[1])/.31); w=(b[1]-a[1])/n; k=len(h.solids)
        for i in range(n): q=h.box((a[0],a[1]+w*i+.007,a[2]),(b[0],a[1]+w*(i+1)-.007,b[2]),'wall:#%s@d'%('ffffff','ece6e0','f6f2ee')[i%3]); h.solids.pop(); q['name']='plank'; L.append(q)
    h.solids=L; return h
# The shader draws the grain of kind 4 upright on every wall, so the lying boards are kind 12 and their grain is laid on them as a few thin lines.
def sides(t,o,least,without=('door','pane')):
    v=o['v']; o={**o,'v':v+t.shift[id(o)]} if id(o) in t.shift else o; v=o['v']; tr=tree_of([o])
    for (O,U,N),u0,u1,top in planes_of(o,least):
        on=[p for p in v if abs((p-O)@N)<.03]; lo=min(p[2] for p in on); at=lambda u,z,n,O=O,U=U,N=N:O+U*u+N*n+V(0,0,z)
        def backed(u,z): q=tr.ray_cast(Vector(at(u,z,1.)),Vector(-N),2.); return q[0] is not None and abs((V(*q[0])-O)@N)<.03
        yield N,u0,u1,lo,top,t.rects(O,U,N,without),at,backed
def skin(t,N,Q,c):
    bm=bmesh.new(); m=np.mean([p for q in Q for p in q],0)-N*.05; [bm.faces.new([bm.verts.new(p) for p in q]) for q in Q]; bmesh.ops.remove_doubles(bm,verts=bm.verts[:],dist=1e-4); bm.normal_update()
    bmesh.ops.reverse_faces(bm,faces=[f for f in bm.faces if (V(*f.calc_center_median())-m)@V(*f.normal)<0]); t.h.add(bm,c,True)
def boards(t,o,w,grain):
    r=t.h.r; new=0; k_=lambda c,k:(hx(rgb(c[0])*k),c[1])
    for N,u0,u1,lo,top,R,at,_ in sides(t,o,1.):
        lo=max(lo,o.get('from',lo)); n=max(1,round((top-lo)/w)); b=(top-lo)/n; swap=set(r.choice(n,min(n,2),False)) if u1-u0>3 else set()
        for i in range(n):
            z=lo+b*i; L=t.spans(u0,u1,z+.02,z+b-.02,R); long_=max(range(len(L)),key=lambda k:L[k][1]-L[k][0]) if L else 0
            for q,(a,e) in enumerate(L):
                P=[(a,e,LYING)]
                if i in swap and q==long_ and e-a>1.3: x=a+(e-a)*r.uniform(.35,.65); P=[(a,x-.006,LYING),(x+.006,e,OTHER[new%2])][::1 if r.uniform()<.5 else 1]; new+=1
                for x0,x1,c in P:
                    d=[r.uniform(.010,.032) for _ in 'ab']; m=r.uniform(.4,.6)*(x1-x0)+x0; dm=r.uniform(.006,.030); up=z+b-.004; E=[(x0,d[0]),(m,dm),(x1,d[1])] if x1-x0>(1. if grain else 2.2) else [(x0,d[0]),(x1,d[1])]; c=k_(c,r.uniform(.92,1.07)); f=.046
                    low=[at(u,z+y,f) for u,y in E]; skin(t,N,[tuple(low)+(at(x1,up,.020),at(x0,up,.020))]+[(at(p[0],z+p[1],0),at(g[0],z+g[1],0),B,A) for p,g,A,B in zip(E,E[1:],low,low[1:])],c)
                    for _ in range(grain if x1-x0>.8 else 0):
                        l=r.uniform(.25,.6)*min(1.6,x1-x0); u=r.uniform(x0+.04,x1-l-.04); y=r.uniform(.35,.8)*b; g=.046-.026*y/b+.004; h=.012; bm=bmesh.new(); F=bm.faces.new([bm.verts.new(p) for p in (at(u,z+y,g),at(u+l*.5,z+y-h/2,g+.001),at(u+l,z+y+.006,g),at(u+l*.45,z+y+h/2,g))]); bm.normal_update()
                        if V(*F.normal)@N<0: F.normal_flip()
                        t.h.add(bm,k_(GRAIN,r.uniform(.95,1.08)),True)
def fieldstones(t,o,w,hh,six): # stones as they were found: rows and widths uneven, no two outlines alike
    r=t.h.r; odd=0
    for N,u0,u1,lo,top,R,at,backed in sides(t,o,1.):
        n=max(1,round((top-lo)/hh)); H=np.cumsum([0]+[r.uniform(.8,1.25) for _ in range(n)]); H=lo+(top-lo)*H/H[-1]
        W=[(0,0,0)]+[(r.uniform(.030,.045) if six else .02,r.uniform(2.6,4.2),r.uniform(0,6)) for _ in H[1:-1]]+[(0,0,0)]; wave=lambda k,u:H[k]+W[k][0]*(math.sin(W[k][1]*u+W[k][2])+.5*math.sin(2.3*W[k][1]*u)) # the courses rise and fall
        for row,(z0,z1) in enumerate(zip(H,H[1:])):
            for a,e in t.spans(u0,u1,z0,z1,R):
                on=[u for u in np.arange(a+.01,e,.02) if backed(u,(z0+z1)/2)] # only where there is wall behind: the door stands in a recess
                if not on or on[-1]-on[0]<.12: continue
                a,e=(a if on[0]<a+.03 else on[0]),(e if on[-1]>e-.04 else on[-1]); m=max(1,round((e-a)/w)); C=np.cumsum([0]+[r.uniform(.55,1.5) for _ in range(m)]); C=a+(e-a)*C/C[-1]
                lean=[0]+[r.uniform(-.045,.045) for _ in C[1:-1]]+[0]
                for x0,x1,l0,l1 in zip(C,C[1:],lean,lean[1:]):
                    if x1-x0<.08: continue
                    j=lambda s:r.uniform(0,s); g=.004; X0,X1=x0+g-(.05 if x0==u0 else 0),x1-g+(.05 if x1==u1 else 0); c=min(.35*(X1-X0),.10); Z0,Z1=z0+g,z1-g
                    lo_,hi_=(lambda u:wave(row,u)+g),(lambda u:wave(row+1,u)-g); d=lambda:min(.32*(X1-X0),r.uniform(.05,.12))
                    if six: # two opposite corners broken off, now these, now those
                        p,q=d(),d(); P=[(X0-l0,lo_(X0)+p*.8),(X0-l0+p,lo_(X0+p)),(X1-l1,lo_(X1)),(X1+l1,hi_(X1)-q*.8),(X1+l1-q,hi_(X1-q)),(X0+l0,hi_(X0))] if r.uniform()<.5 else [(X0-l0,lo_(X0)),(X1-l1-p,lo_(X1-p)),(X1-l1,lo_(X1)+p*.8),(X1+l1,hi_(X1)),(X0+l0+q,hi_(X0+q)),(X0+l0,hi_(X0)-q*.8)]
                    else: P=[(X0-l0,lo_(X0)+j(.03)),(X1-l1,lo_(X1)+j(.03)),(X1+l1,hi_(X1)-j(.03)),(X0+l0,hi_(X0)-j(.03))]
                    M=np.mean(P,0); f=.055; q=.05*r.uniform(.9,1.25); I=[tuple(np.array(p)+(M-p)*min(.45,f/max(.05,np.hypot(*(M-p))))) for p in P]; k=len(P); G=[at(*p,.002) for p in P]; T=[at(*p,q) for p in I]; grey=odd<2 and six and X1-X0>.42 and r.uniform()<.10; odd+=grey; tone=RED if not grey else ('#a59a90',CLAY); w_=r.uniform(-.03,.03)
                    skin(t,N,[tuple(T)]+[(G[i],G[(i+1)%k],T[(i+1)%k],T[i]) for i in range(k)],(hx(rgb(tone[0])*r.uniform(.86,1.10)*V(1+w_,1,1-w_)),CLAY))
def make(name,i):
    near,farm,o=goat.BUILD[name]; big=name=='goat_house'
    def f():
        old=planks(near()); [o.update(v=o['v']-V(0,0,.07)) for o in old.solids if o['name']=='pole']; t=Turned(old,LOOK if big else ROWS,False,80+i,cut=False,amp=.012)
        for q in old.solids:
            if q['name']=='stones': fieldstones(t,q,.50,.25,True) if big else fieldstones(t,q,.74,.31,False)
            elif q['name']=='wall': boards(t,q,.205 if big else .23,2 if big else 0)
            elif q['name']=='gable': t.clad(q,'standing',.20 if big else .30,STANDING,.022,least=.5)
            elif q['name']=='door': t.clad(q,'standing',.19,('#8d6c4d',4),.014,least=.8,own=True)
        print(name,'near parts',sorted(t.count.items(),key=lambda q:-q[1])[:9]); q=farm()
        if big: P,D=goat.P,goat.D; [q.B(D-.24,D-.04,*y,-.02,1.0,'post') for y in ((P+.04,P+.27),(1.08,1.28),(4.42,4.63))]; q.B(.40,.56,P+.06,P+.20,-.02,.86,'post') # the rails stand on posts from afar too
        FAR=copy.copy(LOOK); FAR.tags={**LOOK.tags,'wb':('#87765f',CLAY),'ws':('#b47460',CLAY)}; r=Turned(q,FAR,True,80+i,marks=False)
        for s in q.solids: # three board lines for each storey
            if s['name']!='wall': continue
            a,b=s['v'].min(0),s['v'].max(0); z0=max(a[2],1.0) if big else a[2]
            for O,U,N,l in ((V((a[0]+b[0])/2,a[1],0),V(1,0,0),V(0,-1,0),(b[0]-a[0])/2),(V((a[0]+b[0])/2,b[1],0),V(1,0,0),V(0,1,0),(b[0]-a[0])/2),(V(a[0],(a[1]+b[1])/2,0),V(0,1,0),V(-1,0,0),(b[1]-a[1])/2),(V(b[0],(a[1]+b[1])/2,0),V(0,1,0),V(1,0,0),(b[1]-a[1])/2)):
                for y in ((.33,.67) if name=='goat_tall' else (.25,.5,.75)):
                    z=z0+(b[2]-z0)*y; bm=bmesh.new(); F=bm.faces.new([bm.verts.new(O+U*u+N*.05+V(0,0,z+e)) for u,e in ((-l,-.02),(l,-.02),(l,.02),(-l,.02))]); bm.normal_update()
                    if V(*F.normal)@N<0: F.normal_flip()
                    r.h.add(bm,('#6d5f4e',CLAY),False)
        return t.h,r.h,o
    return f
export(HERE,{n:make(n,i) for i,n in enumerate(goat.BUILD)},sys.argv[1:])
