# python-with-bpy wax.py [-x] [-p folder]   the wax house on Doorstep's lower street, in place of the plain tower (approved by the owner, D51).
# Drawn in metres of the game; the file is 1/.72 larger, because the island places it at .72. The mouth stands at 38.1 m of the file, in the middle, 2.6 m wide; the clay cap over it ends at 40.2 m.
# -p: writes wax_preview.glb in game size to that folder. Z up, front towards -Y.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); UP=os.path.join(HERE,'..','..','harbour-house'); sys.path[:0]=[HERE,UP,os.path.join(UP,'new-look')]
import bpy; from turn import *
S=1/.72; W,D=4.3,5.2; EAV,RID=3.3,7.6; TOP=40.2/S; LOW=-4.3; OAK=('#94744f',4); PALE=('#b08c67',4); WAX=('#e8c56a',12); LOG=[('#a5835c',4),('#94744f',4),('#b39169',4)]; END=('#d0ab7c',4); SOOT=('#6f665d',5); GLOWS=('#f0a050',13); COPPER=('#c08058',9)
F=(V(0,-D,0),V(1,0,0),V(0,-1,0)); R=(V(W,0,0),V(0,1,0),V(1,0,0)); L=(V(-W,0,0),V(0,-1,0),V(-1,0,0)); B=(V(0,D,0),V(-1,0,0),V(0,1,0))
zr=lambda x:RID-(RID-EAV)*abs(x)/W
HEARTH=(-2.9,-.3); DOOR_=(1.1,2.3); LOAD=(-.75,.75)
def unseen(h): # the far shape leaves out what no one can see from outside: faces inside others, against walls or under the ground. The outline stays
    from mathutils.bvhtree import BVHTree
    tr=BVHTree.FromPolygons([tuple(p) for p in h.v],[tuple(q) for q in h.f]); k=np.arange(160)+.5; z=np.linspace(-.35,.98,160); a=k*2.399963; D_=np.stack([np.sqrt(1-z*z)*np.cos(a),np.sqrt(1-z*z)*np.sin(a),z],1); keep=[]
    for i,q in enumerate(h.f):
        p=np.array([h.v[j] for j in q]); n=np.cross(p[1]-p[0],p[2]-p[0]); l=np.linalg.norm(n)
        if l<1e-8: continue
        n=n/l; G=[d for d in D_ if d@n>.03]; W_=[(1/3,1/3,1/3)]+[w for t in (.96,.6) for w in ((t,(1-t)/2,(1-t)/2),((1-t)/2,t,(1-t)/2),((1-t)/2,(1-t)/2,t))]+[(.49,.49,.02),(.02,.49,.49),(.49,.02,.49)]
        if any(tr.ray_cast(Vector(tuple(o)),Vector(tuple(d)),90.)[0] is None for o in (V(*(np.array(w)@p))+V(*n)*.004 for w in W_) if o[2]>-1.2 for d in G): keep.append(i)
    h.f,h.c,h.part=([L[i] for i in keep] for L in (h.f,h.c,h.part))
def wax(far):
    h=Soft(9,lambda p:p); poly=[(-W,LOW),(W,LOW),(W,EAV),(0,RID),(-W,EAV)]
    wins=[] if far else [(L,-3.7,-2.8,1.2,2.2,.25),(L,2.,2.9,1.2,2.2,.25),(B,-.5,.5,4.4,5.4,.25)]
    holes=[(F,*HEARTH,0.,2.1,1.5),(F,*DOOR_,0.,2.15,.22),(F,*LOAD,3.75,5.35,.22)]+wins
    h.walls(poly,-D,D,holes,(0,.75)); b=h.box; w=0 if far else .04
    if not far: # worn plaster with a few bare stones, as on the harbour house
        tr=h.tree(0); h.bare(F,tr,2.75,3.0,[(-.45,-.18,.42,.22),(.02,-.20,.40,.24),(-.20,.07,.44,.22)]); h.bare(F,tr,-2.35,3.35,[(-.40,-.12,.40,.22),(.04,-.10,.36,.22)]); h.bare(R,tr,-4.2,2.2,[(-.40,-.12,.42,.22),(.05,-.14,.38,.24)]); h.bare(B,tr,2.0,2.6,[(-.45,-.18,.42,.22),(.02,-.20,.40,.24),(-.20,.07,.44,.22)]); h.bare(L,tr,3.6,2.4,[(-.4,-.1,.42,.22),(.05,-.12,.36,.22)])
        h.worn(F,tr,[(1.75,4.6,.5,.3,.5),(-3.4,1.0,.4,.5,.5)]); h.worn(B,tr,[(-1.9,3.9,.8,.45,.55)]); h.worn(R,tr,[(3.9,2.3,.8,.4,.55)])
        for x in (0,1.25,-1.25,2.5,-2.5,3.75,-3.75): # ends of the roof beams under the thatch
            for y0,y1 in ((-D-.42,-D+.3),(D-.3,D+.42)): h.beam((x,y0,zr(x)-.20),(x,y1,zr(x)-.20),.20,.20,OAK,0,up=(0,0,1))
    # hearth: fire at the back, copper kettle over it, stone surround and a heavy lintel, soot above
    a,e=HEARTH; b(F,a,e,-1.5,-1.46,0,2.1,SOOT,0); b(F,a+.45,e-.45,-1.40,-.70,0,.16 if not far else .42,GLOWS,0)
    if not far: # split logs, and flames under the kettle
        for x,q in ((a+.62,.10),(a+1.30,-.12),(e-.62,.08)): h.beam((x-q,-D+.55,.20),(x+q,-D+1.45,.24),.17,.17,OAK,0,up=(0,0,1))
        for x,y,z in ((a+.80,.95,.62),(a+1.12,.80,.70),(a+1.42,1.0,.72),(a+1.75,.85,.60),(a+1.25,1.25,.85)): h.hull([V(x+c*.15,-D+y+d*.12,.12) for c,d in ((-1,0),(0,-1),(1,0),(0,1))]+[V(x+.05,-D+y,z),V(x+.17,-D+y,.34),V(x-.17,-D+y,.34)],GLOWS if z<.7 else ('#f4c268',13),0)
    if far: pass
    else:
        c=V((a+e)/2,-D+.72,0); n=10; h.grid([[c+V(r*math.cos(t),r*math.sin(t),z) for t in np.arange(n)*2*math.pi/n] for r,z in ((.42,.62),(.66,.80),(.70,1.18),(.62,1.34))],COPPER); h.grid([[c+V(r*math.cos(t),r*math.sin(t),1.30) for t in np.arange(n)*2*math.pi/n] for r in (.60,.05)],WAX,caps=False)
        for x in (a+.18,e-.18): h.beam((x,-D+.72,0),(x,-D+.72,1.75),.09,.09,('#6f706c',9),0)
        h.beam((a+.1,-D+.72,1.70),(e-.1,-D+.72,1.70),.09,.09,('#6f706c',9),0)
    for s,x in ((-1,a),(1,e)):
        for i in range(1 if far else 4): z0,z1=(0,2.1) if far else (i*.525,(i+1)*.525-.02); q=.42 if far else (.50,.34)[i%2]; b(F,*sorted((x,x+s*q)),-.2,.10,z0,z1,(hx(rgb('#cbbda6')*h.u(.94,1.05)),5),w)
    b(F,a-.55,e+.55,-.2,.16,2.1,2.52,STONE,.06 if not far else 0); b(F,a-.4,e+.4,-.3,.55,-.35,.06,STONE,w)
    # door, with its step
    a,e=DOOR_; b(F,a,e,-.22,-.16,0,2.15,BLUE,0); far or [b(F,a+.02+i*.3,a+.28+i*.3,-.2,-.12,.03,2.12,BLUE,0) for i in range(4)]; b(F,a-.18,e+.18,-.1,.10,2.15,2.42,FRAME,w); b(F,a-.2,e+.2,-.3,.60,-.35,.06,STONE,w)
    # loading door in the gable: two leaves, a beam with a pulley, a rope and a sack of comb
    a,e=LOAD; b(F,a,e,-.22,-.16,3.75,5.35,BLUE,0)
    if not far: [b(F,a+.02+i*.37,a+.35+i*.37,-.2,-.12,3.78,5.32,BLUE,0) for i in range(4)]; [b(F,x0,x1,-.05,.07,3.62,5.35,FRAME,w) for x0,x1 in ((a-.16,a),(e,e+.16))]
    b(F,a-.3,e+.3,-.1,.30,3.55,3.73,FRAME,w); b(F,a-.28,e+.28,-.1,.12,5.35,5.6,FRAME,w)
    h.beam((0,-D+.8,6.0),(0,-D-1.75,6.0),.24,.28,OAK,0 if far else .03,up=(0,0,1))
    if not far:
        h.beam((0,-D-.05,5.35),(0,-D-1.0,5.95),.14,.14,OAK,0,up=(1,0,0)); y=-D-1.45; h.grid([[V(x,y+.17*math.cos(t),5.70+.17*math.sin(t)) for t in np.arange(8)*math.pi/4] for x in (-.06,.06)],OAK); h.tube([(0,y-.16,5.7),(0,y-.16,5.0),(0,y-.16,4.35)],.025,ROPE,3)
        h.grid([[V(r*math.cos(t),y-.16+r*math.sin(t),z) for t in np.arange(8)*math.pi/4] for r,z in ((.05,4.4),(.12,4.27),(.36,3.95),(.38,3.6),(.24,3.37))],('#cdb58a',0))
    for pl,x0,x1,z0,z1,d in wins: b(pl,x0,x1,-.25,-.19,z0,z1,GLASS,0); b(pl,(x0+x1)/2-.04,(x0+x1)/2+.04,-.2,-.12,z0,z1,FRAME,0); b(pl,x0-.16,x1+.16,-.08,.09,z1,z1+.22,FRAME,w); b(pl,x0-.12,x1+.12,-.1,.13,z0-.14,z0,STONE,w)
    # thatch: thick courses, the ridge laid over them
    k=1 if far else 4; T=np.linspace(0,1,k+1); X=W+.62
    for s in (-1,1):
        for i,(p,q) in enumerate(zip(T,T[1:])):
            x0,x1=X*(1-q)-(.0 if i==k-1 else .12),X*(1-p); t0,t1=.34,(.62 if far else .50)
            h.hull([V(s*x,y,zr(x)+t) for y in (-D-.55,D+.55) for x,t in ((x1,-.02),(x1,t1),(x0,-.02),(x0,t0))],STRAW,0 if far else .09)
    if not far: # ropes hold the thatch, as on the other roofs
        for s in (-1,1):
            for y in (-4.4,-3.0,3.0,4.4): h.tube([(s*x,y,zr(x)+t) for p,q in list(zip(T,T[1:]))[::-1] for x,t in ((max(.72,X*(1-q)),.42),(X*(1-p)-.03,.57))],.045,ROPE,4)
            for x,t in ((2.05,.53),(3.65,.55)):
                for y0,y1 in ((-D-.55,-2.75),(2.75,D+.55)): h.tube([(s*x,y,zr(x)+t) for y in np.linspace(y0,y1,3)],.045,ROPE,4)
    if not far: h.hull([V(x,y,z) for y in (-D-.62,D+.62) for x,z in ((-.75,RID+.0),(.75,RID+.0),(-.28,RID+.62),(.28,RID+.62))],ENDS,.10)
    # corner stones
    if not far:
        for sx in (-1,1):
            for sy in (-1,1):
                z=-.06; j=(sx+sy)//2%2
                while z<EAV-.35: t=z+.42*h.u(.9,1.1); lx,ly=((.54,.34),(.34,.54))[j%2]; x0,y0=sx*(W-lx),sy*(D-ly); h.hull([V(x,y,q) for x in (x0,sx*(W+.03)) for y in (y0,sy*(D+.03)) for q in (z+.01,t-.01)],(hx(rgb('#cbbda6')*h.u(.95,1.06)),5),.035,open=lambda p,x0=x0,y0=y0:abs(p[0]-x0)<1e-6 or abs(p[1]-y0)<1e-6); z=t; j+=1
    # chimney: laid stone, a wide stepped foot, a shaft that grows thinner and leans a little on its way up, iron bands, a cap of fired clay on four stone feet (no straw near the smoke).
    # The mouth stands in the middle again, where the steam comes out; the foot stands to the left of it, on the broad stone back of the hearth in the left wall.
    MOUTH=TOP-1.55; Z0=RID-2.6; t_=lambda z:min(1,max(0,(z-Z0)/(MOUTH-Z0))); cx=lambda z:-.95*(1-t_(z))**1.6+.22*math.sin(3.1416*t_(z)); BRICK=('#c4b39a',15); IRON=('#6f706c',9); n=8 if far else 12
    def ring_(r,z,sq=False): 
        return [V(cx(z)+x*r,y*r,z) for x,y in ((-1,-1),(1,-1),(1,1),(-1,1))] if sq else [V(cx(z)+r*math.cos(t),r*math.sin(t),z) for t in (np.arange(n)+.5)*2*math.pi/n]
    C=lambda P,c:h.grid([ring_(r,z) for r,z in P],c,caps=False); r_=lambda z:.98+.84*(1-t_(z))**1.25
    h.grid([ring_(2.15,Z0,True),ring_(2.05,RID+.9,True)],BRICK,caps=False); q=lambda z,r,e:h.hull([p for d in (0,e) for p in ring_(r,z+d,True)],STONE,0 if far else .06); q(RID+.9,2.17,.24)
    h.grid([ring_(1.98,RID+1.1,True),ring_(1.88,RID+2.5,True)],BRICK,caps=False); q(RID+2.5,2.0,.22)
    Z=list(np.linspace(RID+2.7,MOUTH-.7,4 if far else 9)); C([(r_(z),z) for z in Z[:-1]],BRICK)
    z=Z[-2]; Y=[z+(Z[-1]-z)*k for k in (0,.45,1)]; [C([(r_(p),p),(r_(q_),q_)],(c,15)) for p,q_,c in zip(Y,Y[1:],('#a99c8a','#8f8578'))] # soot at the mouth
    for z in (() if far else Z[1:-1:2]): C([(r_(z)-.01,z-.09),(r_(z)+.055,z-.08),(r_(z)+.055,z+.08),(r_(z)-.01,z+.09)],IRON)
    C([(r_(MOUTH-.7),MOUTH-.72),(1.24,MOUTH-.5),(1.24,MOUTH-.06),(1.18,MOUTH),(.93,MOUTH)]+([] if far else [(.90,MOUTH-.9)]),('#94897b',5)); C([(.94,MOUTH-(.02 if far else .8)),(.03,MOUTH-(.02 if far else .8))],SOOT)
    for t in np.arange(4)*math.pi/2+math.pi/4: # the feet stand on the rim
        c,d=math.cos(t),math.sin(t); h.hull([V(c*p-d*e,d*p+c*e,z) for p in (.86,1.20) for e in (-.17,.17) for z in (MOUTH-.05,MOUTH+.80)],STONE,0 if far else .04)
    TILE=('#c9805c',12); C([(.2,MOUTH+.76),(1.40,MOUTH+.72),(1.46,MOUTH+.80),(1.40,MOUTH+.90),(.80,MOUTH+1.24),(.06,TOP)],TILE)
    # where it goes through the thatch: a kerb of stones, and a gap between them and the chimney; the straw ends at the kerb
    m,i_,o_=cx(RID-1),2.24,2.60; top_=lambda x:max(zr(x)+.52,RID+.64-max(0,abs(x)-.28)*1.23 if abs(x)<.82 else 0); G=1.5; XO=-5.05
    def kerb(xs,y0,y1,c,lo,hi,w):
        for x0,x1 in zip(xs,xs[1:]): h.hull([V(x,y,top_(x)+z) for x in (x0+w/9,x1-w/9) for y in (y0,y1) for z in (lo,hi)],c() if callable(c) else c,w)
    K=lambda:(hx(rgb('#cbbda6')*h.u(.94,1.06)),5); w=0 if far else .045; xs=[m-o_,-.80,0,.80,m+o_] if far else [m-o_,-2.35,-1.55,-.80,-.28,.28,.80,m+o_]; xl=[XO,m-i_] if far else list(np.linspace(XO+.02,m-i_,5))
    for e in (-1,1): kerb(xs,*sorted((e*i_,e*o_)),K,-.30,.26,w); kerb(xl,*sorted((e*(G+.10),e*(G+.42))),K,-.30,.20,w); kerb((m-o_,m-i_),*sorted((e*(G+.42),e*i_)),K,-.30,.26,w)
    Y=np.linspace(-i_,i_,2 if far else 7); [kerb((m+i_,m+o_),p,q_,K,-.30,.26,w) for p,q_ in zip(Y,Y[1:])]
    if not far: kerb([m-i_-.02]+xs[1:-1]+[m+i_+.02],-i_-.02,i_+.02,SOOT,-.35,.03,0); [kerb((XO+.05,m-i_),*sorted((e*(G-.05),e*(G+.12))),SOOT,-.35,.03,0) for e in (-1,1)]
    # the hearth's back: a broad stone block on the left wall, through the thatch up to the chimney's foot
    J=-2.75; up=.36; h.hull([V(x,y,z) for y in (-G,G) for x,z in ((XO,LOW),(XO,top_(XO)+up),(J,top_(J)+up),(J,LOW))],BRICK,0,open=None if far else (lambda p:p[0]>J-1e-4))
    xs=np.linspace(XO-.08,m-2.10,2 if far else 5)
    for x0,x1 in zip(xs,xs[1:]): h.hull([V(x,y,top_(x)+up+z) for x in (x0+.01,x1-.01) for y in (-G-.09,G+.09) for z in (-.02,.16)],K(),w) # flat stones on its slope
    # wood store along the right side: a lean-to on posts, split logs stacked under it
    y0,y1=-3.9,2.6; h.hull([V(x,y,z+t) for y in (y0-.3,y1+.3) for x,z in ((W-.05,2.95),(W+2.0,2.05)) for t in (0,.16)],STRAW if False else PALE,0 if far else .03)
    for y in ((y0,y1) if far else (y0,(y0+y1)/2,y1)): h.beam((W+1.75,y,LOW*.3),(W+1.75,y,2.15),.17,.17,OAK,0 if far else .025)
    if far: h.block((W+.05,y0+.3,0),(W+1.3,y1-.3,1.55),LOG[0],0)
    else:
        h.block((W+.02,y0+.34,-.3),(W+1.28,y1-.34,1.45),LOG[1],0); r=.17
        for i in range(5):
            for j in range(18):
                y=y0+.45+j*.335+(i%2)*.167
                if y>y1-.4 or i==4 and h.u(0,1)<.35: continue
                q=r*h.u(.86,1.04); z=.17+i*.30; P=[V(W+1.30,y+q*math.cos(t),z+q*math.sin(t)) for t in np.arange(6)*math.pi/3+h.u(0,1)]; h.grid([P,[p+V(.16,0,0) for p in P]],LOG[int(h.r.integers(3))],caps=False); bm=bmesh.new(); f=bm.faces.new([bm.verts.new(p+V(.16,0,0)) for p in P]); bm.normal_update(); f.normal.x<0 and f.normal_flip(); h.add(bm,END,False)
    # drying rack at the left front: cast wax sheets hang in it
    x0,x1,y=-W-1.75,-W-1.75,0; Y=(-5.0,-3.65,-2.3)
    for y in (Y[::2] if far else Y): [h.beam((-W-1.9+q,y,LOW*.3),(-W-1.9+q,y,2.0),.11,.11,OAK,0) for q in (0,1.1)]
    for q in (0,1.1): h.beam((-W-1.9+q,Y[0]-.2,1.9),(-W-1.9+q,Y[-1]+.2,1.9),.10,.10,OAK,0,up=(0,0,1))
    for y in ((-4.3,-3.0) if far else np.linspace(Y[0]+.25,Y[-1]-.25,7)): h.block((-W-1.75,y-.035,.75),(-W-.95,y+.035,1.86),(hx(rgb(WAX[0])*h.u(.94,1.04)),12),0 if far else .02)
    if far: # the sides of the hearth are sooty, so that no pale strip shows beside the fire
        a,e=HEARTH
        for i,q in enumerate(h.f):
            p=np.array([h.v[j] for j in q])
            if p[:,0].min()>a-.02 and p[:,0].max()<e+.02 and p[:,1].min()>-D-.02 and p[:,1].max()<-D+1.6 and p[:,2].min()>-.05 and p[:,2].max()<2.15 and np.ptp(p[:,1])>.3 and h.c[i]!=GLOWS: h.c[i]=SOOT
        unseen(h)
    if not far: h.marks.append(('steam',V(0,0,TOP-1.55),0.))
    return h
argv=sys.argv[1:]; P=argv[argv.index('-p')+1] if '-p' in argv else None
def scaled(h,k): h.v=[p*k for p in h.v]; h.marks=[(n,p*k,y) for n,p,y in h.marks]; return h
if P: export(P,{'wax_preview':lambda:(wax(False),wax(True),(0,0,0))},['wax_preview','-x'])
else: export(HERE,{'wax_house':lambda:(scaled(wax(False),S),scaled(wax(True),S),(0,0,0))},['wax_house']+[a for a in argv if a=='-x'])
