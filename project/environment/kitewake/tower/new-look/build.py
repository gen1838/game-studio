# python-with-bpy build.py [-x] [name ...]   the round tower in the new look: tower (Doorstep), shrug_tower (Shrug). -x writes the glb files here.
# Outline as the plain shape in kitewake/sky/pieces.gd: body r 9 at -6 m to r 6.4 at 30 m, bands at 8, 19, 29 m, cone r 8 to 1.6 (30 to 38 m), chimney r 1.7 to 40 m.
# The islands place it at .5 to .72 of this size, so doors and windows are drawn larger here (K). Z up, door towards -Y.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); UP=os.path.join(HERE,'..','..','harbour-house'); sys.path[:0]=[HERE,UP,os.path.join(UP,'new-look')]
import bpy; from turn import *
R=lambda z:9-2.6*(z+6)/36
SET=dict(tower=dict(K=1.35,wall=WALL,foot=FOOT[0],band=('#86a9c0',4),roof=STRAW,lip=ENDS,rows=4,door=BLUE,frame=FRAME,sill=STONE),
 shrug_tower=dict(K=1.9,wall=('#e7a680',CLAY),foot='#c98d6c',band=('#d28b66',CLAY),roof=('#d28b66',CLAY),lip=('#b9744f',CLAY),rows=5,door=WOOD,frame=('#b08c67',4),sill=('#cdbda6',5)))
def ring(r,z,n,t0=0.,wob=None): return [V((r+(wob(t) if wob else 0))*math.cos(t),(r+(wob(t) if wob else 0))*math.sin(t),z) for t in t0+np.arange(n)*2*math.pi/n]
def tower(name,far):
    q=SET[name]; h=Soft(5,lambda p:p); h.footc=q['foot']; n=12 if far else 24; T0=math.pi/n; K=q['K']; cone=lambda z:8-6.4*(z-30)/8
    foot=lambda p:max(0.,min(1.,1-p[2]/2.2))*.8
    def lathe(P,c,shade=None,caps=False,m=n):
        bm=bmesh.new(); L=[[bm.verts.new(p) for p in ring(r/math.cos(math.pi/m) if False else r,z,m,T0)] for r,z in P]
        for a,b in zip(L,L[1:]):
            for i in range(m): bm.faces.new((a[i],a[(i+1)%m],b[(i+1)%m],b[i]))
        if caps: bm.faces.new(L[-1])
        h.add(bm,c,False,shade)
    lathe([(R(z),z) for z in ((-6,0,2.2,29.3) if far else (-6,0,1.1,2.2,8,19,29.3))],q['wall'],foot)
    for z in (8,19,29): # rounded bands
        r=R(z)+.27; e=.16
        lathe([(r,z+.0),(r,z+.88),(R(z)-.05,z+.92)] if far else [(R(z)-.02,z-.04),(r,z+.14),(r,z+.74),(R(z)-.02,z+.94)],q['band'])
    # roof: courses that overlap, each with a thick rounded lower edge
    lathe([(R(29.6)-.1,29.95),(7.75,29.9),(8.0,30.05)],q['lip'],m=n); k=q['rows']; Z=np.linspace(30,37.6,k+1)
    if far: lathe([(8.,30.05),(8.02,30.32),(cone(37.6)+.1,37.75)],q['roof'])
    else:
        for i,(a,b) in enumerate(zip(Z,Z[1:])):
            t=.30 if k==4 else .24; m=n if i<k-2 else 16; r=cone(a)
            lathe([(r-.12,a-.02),(r+.04,a+.08),(r+.03,a+t),(cone(b)-.05,b+.10)],q['roof'],m=m); 
        if k==5: # ribs of the round tiles, down the slope, lying half in the courses
            for i in range(2*n):
                t=2*math.pi*i/(2*n)+math.pi/n/2; U=V(math.cos(t),math.sin(t),0); W=V(-math.sin(t),math.cos(t),0); up=V(.78*U[0],.78*U[1],.625); bm=bmesh.new(); L=[]
                for z in (30.10,33.4,36.9): w=.30*cone(z)/8+.05; c=U*(cone(z)+.16)+V(0,0,z+.12); L.append([bm.verts.new(c+W*x*w+up*y) for x,y in ((-1,-.10),(-.55,.15),(.55,.15),(1,-.10))])
                for a,b in zip(L,L[1:]): [bm.faces.new((a[j],a[j+1],b[j+1],b[j])) for j in range(3)]
                bm.faces.new(L[0]); bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]); bm.normal_update()
                if sum(f.normal.z for f in bm.faces)<0: bmesh.ops.reverse_faces(bm,faces=bm.faces[:])
                h.add(bm,q['roof'],False)
    m=8 if far else 12
    lathe([(1.7,36.9),(1.7,39.5),(1.7,40)] if far else [(1.62,36.9),(1.62,39.35),(1.82,39.45),(1.82,39.85),(1.72,40.),(1.2,40.),(1.15,39.2)],q['wall'],m=m); lathe([(1.7,39.98),(.05,39.98)] if far else [(1.16,39.25),(.05,39.25)],('#5d4a3b',5),m=m)
    # door and windows stand on flat plates of the wall: pl=(origin, along, outwards)
    def plane(t,z): N=V(math.cos(t),math.sin(t),0); corner=far and abs(math.cos(6*(t-T0)))>.5 and math.cos(12*(t-T0))>.5; return (N*R(z)*(1 if corner else math.cos(math.pi/n)),V(-N[1],N[0],0),N)
    def opening(t,z,w,hh,door=False,step=True):
        pl=plane(t,z+hh*.5); lean=R(z)-R(z+hh/2); f=.11*K; b=h.box; e=.0 if far else .05*K
        b(pl,-w-f,w+f,-.3,lean+.10*K,z-(0 if door else f),z+hh+f,q['frame'],0); 
        quad=lambda u0,u1,m,z0,z1,c:(lambda bm:(bm.faces.new([bm.verts.new(pl[0]+pl[1]*u+pl[2]*m+V(0,0,k)) for u,k in ((u0,z0),(u1,z0),(u1,z1),(u0,z1))]),h.add(bm,c,False)))(bmesh.new())
        if far: quad(-w,w,lean+.13*K,z,z+hh,q['door'] if door else GLASS); door or quad(-w-.2*K,w+.2*K,lean+.14*K,z-f-.18*K,z-f,q['sill'])
        else: b(pl,-w,w,-.2,lean+.13*K,z,z+hh,q['door'] if door else GLASS,.0)
        if not far:
            if door: [b(pl,-w+2*w*i/4+.02*K,-w+2*w*(i+1)/4-.02*K,0,lean+.16*K,z+.04,z+hh-.04,q['door'],.0) for i in range(4)]
            else: b(pl,-.05*K,.05*K,0,lean+.165*K,z+.02,z+hh-.02,q['frame'],0); b(pl,-w+.02,w-.02,0,lean+.16*K,z+hh*.5-.05*K,z+hh*.5+.05*K,q['frame'],0)
        b(pl,-w-.3*K,w+.3*K,-.2,lean+.20*K,z+hh+f,z+hh+f+.26*K,q['frame'] if name=='tower' else ('#a07d5a',4),e)
        if door: b(pl,-w-.3*K,w+.3*K,-.5,.75*K,-.9,.16*K,q['sill'],e)
        elif not far: b(pl,-w-.2*K,w+.2*K,-.2,lean+.24*K,z-f-.18*K,z-f,q['sill'],e)
    P=2*math.pi/24; at=lambda i:-math.pi/2+P*i
    opening(at(0),.16*K,.55*K,2.1*K,True)
    for i,z in ((4,3.4),(-5,3.4),(12,3.6),(1,11.6),(-7,12.2),(8,12.),(-2,22.4),(5,23),(11,22.6)): 
        pass
        opening(at(i),z,.45*K,1.1*K)
    return h
for name in [a for a in sys.argv[1:] if a[0]!='-'] or list(SET): export(HERE,{name:lambda name=name:(tower(name,False),tower(name,True),(0,0,0))},[name]+[a for a in sys.argv[1:] if a[0]=='-'])
