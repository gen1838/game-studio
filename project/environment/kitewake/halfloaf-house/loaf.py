# The granary house of Halfloaf after project/kitewake/new-designs/house-halfloaf-gemini.jpg. The windmill beside it is a model of its own: mill.py.
# Z up, near front corner at (0,0,0), arched door in the gable on y=0 (house runs to x=-W), long wall on x=0 (runs to y=L).
from plaster import *
W,L=4.467,5.472; XR=-W/2; ORIGIN=(XR,L/2,0.); S=1.344; Y0,Y1=-.434,6.15
GT='fcfbf4'; GQ='e6e2d2'; WINGT='adb4c4' # tones of the shaded gable: plaster, corner stones; the small wing
R_=(V(0,0,0),V(0,1,0),V(1,0,0)); L_=(V(-W,0,0),V(0,1,0),V(-1,0,0)); B_=(V(0,L,0),V(1,0,0),V(0,1,0)); F_=G_()
WINL=[(-3.60,-2.92),(-1.47,-.80)]; WINR=[(.99,1.95),(3.45,4.40)]; FLOOR=((3.115,3.88),(5.065,5.78)) # openings
WL=(-6.85,.40,4.55,2.45); WR=(-.30,-3.40,8.24,2.42) # left wing: far side, front, back, wall top; right wing: front wall, back wall, end, wall top
AC,AR,AZ=-2.19,.64,1.53
def roof_main(h): return Tiled(h,XR,9.77,S,W/2+.482,Y0,Y1,11,10,sag=.09,fall=.07,d0=-.06)
def roof_left(h): return Tiled(h,-W-.0,4.27,.658,2.78,.15,4.85,8,6,hh=.12)
def roof_right(h): return Tiled(h,-1.85,3.94,.836,1.85,L+.045,8.47,5,5,hh=.12)
DY,DX=2.475,.12; TURN=((0,-1,0),(1,0,0),(0,0,1))
def dormer(h):
    n0=len(h.solids); D=Tiled(h,0.,8.83,1.,1.,0.,1.84,5,4,hh=.085); D.use()
    for g in (1,-1):
        for i,y in enumerate(D.ys): nm(tiled(h,cover(h,g,y,D.d0,D.e,(4,4,4,3,1)[i],D.tones(4),D.w,D.hh,1),D.ys,D.d0,D.e,4,0.,D.ap,D.C,D.S,2),'tile')
        D.boards(g,.07,parts=1,y1=1.75); D.verge(g,-.03,.06,.19,OAK); D.eave_board(g)
    D.ridge(5,.13,-.02,.11,5)
    P=[(-.765,6.98),(.765,6.98),(.765,8.0),(0,8.64),(-.765,8.0)]; o=nm(h.prism(P,'y',.17,1.75,PLAIN),'dormer'); o['c']=['wall:#d8dadf@p' if np.ptp(o['v'][q][:,0])<.01 else c for q,c in zip(o['f'],o['c'])]
    pl=(V(0,.17,0),V(1,0,0),V(0,-1,0)); C=[]; a,b,z0,z1=-.50,.50,7.27,7.96
    bar(h,pl,a,b,-.12,.012,z0,z1,PANE,'pane2'); h.solids[-1]['name']='bars'
    for u0,u1,q0,q1,c in ((-.80,-.55,6.95,7.97,CREAM),(.55,.80,6.95,7.97,CREAM)): bar(h,pl,u0,u1,-.10,.07,q0,q1,c,'timber')
    bar(h,pl,-.56,-.40,-.06,.035,z0-.02,z1+.02,'wall:#fff4e4@t','jamb'); bar(h,pl,.40,.56,-.06,.035,z0-.02,z1+.02,'wall:#fff4e4@t','jamb')
    bar(h,pl,-.56,.56,-.06,.075,6.95,z0,'paint:#d6c4a6','sill'); bar(h,pl,-.84,.84,-.08,.09,z1,8.17,CREAM,'timber'); bar(h,pl,-.10,.10,-.06,.05,8.165,8.70,CREAM,'timber')
    for u0,u1,q0,q1 in ((-.03,.03,z0,z1),(-.41,.41,7.59,7.64),(-.405,-.33,z0,z1),(.33,.405,z0,z1)): bar(h,pl,u0,u1,-.02,.03,q0,q1,OAK,'bars')
    for o in h.solids[n0:]: turn(o,TURN,(DX,DY,0))
def beams(h,R):
    """what carries the big roof: purlin ends in both gables, rafter ends under the eaves"""
    for ya,yb,front in ((-.35,.12,True),(L-.12,Y1-.09,False)):
        for g,d in [(1,0.)]+[(-1,q) for q in (.40,.80,1.24,1.70,2.17)]+[(1,q) for q in (.52,.97,1.44,1.90)]:
            z=R.z(d)-.10/R.C-(.24 if d==0 else .14+.12*S); t=0 if front else R.a*0+R.f*(1-d/R.E); o=h.T((XR+g*d,ya,z-t),(XR+g*d,yb,z-t),.24,.26,'purlin',c=OAKG if front else OAK)
    for g in (1,-1):
        for y in ((.27,1.23,2.26,3.45,4.50,5.40) if g>0 else (.9,2.7,4.6)): P=[(XR+g*d,z) for d,z in ((2.05,R.z(2.05)-.40),(2.62,R.z(2.62)-.36),(2.66,R.z(2.66)-.17),(2.05,R.z(2.05)-.165))]; o=h.prism(P,'y',y-.10,y+.10,OAK); o['ax']=V(g*R.C,0,-R.S); nm(o,'rafter')
def timber_gable(h,R):
    b=lambda a,c,n0,n1,z0,z1,n='timber':bar(h,F_,a,c,n0,n1,z0,z1,OAKG,n)
    b(-W-.02,.02,-.06,.13,6.355,6.585); b(-3.05,-2.77,-.05,.22,6.20,6.352); b(-1.45,-1.17,-.05,.22,6.20,6.352)
    for a,c in ((-3.19,-2.94),(-1.53,-1.28)): t=min(abs(a-XR),abs(c-XR)); u=max(abs(a-XR),abs(c-XR)); s_=lambda x:R.z(abs(x-XR))-.12/R.C; o=plate(h,F_,[(a,6.587),(c,6.587),(c,s_(c)),(a,s_(a))],-.05,.07,OAKG,'timber'); o['ax']=V(0,0,1)
    for g,x0 in ((-1,-3.195),(1,-1.275)): # bent braces
        P=[(x0,6.62),(x0+g*.09,6.98),(x0+g*.26,7.28),(x0+g*.44,7.46)]; Q=[(x0+g*.62,7.30),(x0+g*.44,7.10),(x0+g*.29,6.86),(x0+g*.21,6.59),(x0,6.59)]; o=plate(h,F_,P+Q,-.05,.055,OAKG,'timber'); o['ax']=V(g*.5,0,.86)
def wings(h):
    x0,y0,y1,zt=WL; R=roof_left(h); R.tiles(-1,every=3); R.boards(-1,.09); R.verge(-1,R.y0-.03,.07,.34,d0=.045); R.verge(-1,R.y1-.05,.07,.34,d0=.045); R.eave_board(-1)
    top=lambda x:R.z(-W-x)-.135; body=nm(h.prism([(x0,-2.),(-W+.02,-2.),(-W+.02,top(-W+.02)),(x0,top(x0))],'y',y0,y1,PLAIN),'wall'); cuts=[]; pl=G_(y0)
    window(h,pl,-5.86,-5.46,1.40,1.95,cuts,.17,.18,.09,'paint:#a8957c',over=.14); h.carve(body,cuts); clean(nm(body,'wall')); level(body); body['field']=lambda p,fn:((632+(p[0]-x0)*150)/1024,(4+max(0,p[2])*140)/1024); body['c']=['worn:#f4eee0@f' if c==PLAIN and body['v'][q][:,1].max()<y0+.01 else c for q,c in zip(body['f'],body['c'])]
    s_=lambda x:R.z(-W-x)-.125; b=lambda P,n1,ax,n='timber':plate(h,pl,P,-.05,n1,OAKG,n).__setitem__('ax',V(*ax))
    b([(-W-.05,2.44),(-W-.05,2.66),(x0+.12,2.66),(x0+.02,2.585),(x0+.02,2.44)],.10,(1,0,0)); b([(-5.76,2.662),(-5.52,2.662),(-5.52,s_(-5.52)),(-5.76,s_(-5.76))],.07,(0,0,1)); b([(-5.42,3.36),(-5.24,3.36),(-4.56,2.74),(-4.56,2.662),(-4.78,2.662)],.055,(.75,0,-.66))
    for x in (-6.35,): z=R.z(-W-x)-.09/R.C-.10; h.T((x,R.y0+.045,z),(x,y0+.1,z),.20,.18,'purlin',c=OAKG)
    zs=[-.6,-.2,.16,.50,.86,1.20,1.56,1.90,2.17,2.437]; quoins(h,(x0,y0,0),(1,0,0),(0,1,0),zs,(.40,.27,.44,.30),(.3,.42,.28,.4),tone_=('e6e2d2','f0f0f0'))
    x0,x1,y1,zt=WR; R=roof_right(h)
    for g in (1,-1): R.tiles(g,eave=g>0,every=1 if g>0 else 4); R.boards(g,.09,parts=2); R.verge(g,R.y1-.05,.07,.28,OAK); R.eave_board(g)
    R.ridge(4,.19,-.02,.17,5); body=nm(h.prism([(x1,-2.),(x0,-2.),(x0,R.z(x0-R.xr)-.125),(R.xr,R.ap-.13),(x1,R.z(R.xr-x1)-.125)],'y',L-.05,y1,PLAIN),'wall'); cuts=[]; window(h,(V(x0,0,0),V(0,1,0),V(1,0,0)),6.76,7.22,1.50,1.99,cuts,.18,.14,.10,'paint:#cbb596',over=.18); h.carve(body,cuts); level(clean(nm(body,'wall')))
    for y in (5.95,6.8,7.65,8.2): P=[(R.xr+d,z) for d,z in ((1.45,R.z(1.45)-.30),(1.76,R.z(1.76)-.28),(1.80,R.z(1.80)-.13),(1.45,R.z(1.45)-.125))]; o=h.prism(P,'y',y-.09,y+.09,OAK); o['ax']=V(1,0,0); nm(o,'rafter')
def house():
    h=Plaster(17); R=roof_main(h); out=lambda i,r:i in (4,5) and 3<=r<8
    for g in (1,-1): R.tiles(g,out if g>0 else None,eave=g>0,every=1 if g>0 else 4); R.boards(g); R.verge(g,Y0-.03); R.verge(g,Y1-.05); R.eave_board(g)
    R.ridge(10); beams(h,R); timber_gable(h,R); dormer(h)
    # skylight between two columns of tiles
    a,b=.66,.93; o=h.hull([R.on(1,d,y,q) for d in (a,b) for y in (1.14,1.46) for q in (.07,.165)],'paint:#8e8a80'); nm(o,'skylight'); nm(h.hull([R.on(1,d,y,q) for d in (a+.03,b-.03) for y in (1.18,1.42) for q in (.10,.172)],'paint:#a9aaa2'),'skylight')
    k=.10/R.C+.02; v=[(x,y,z) for y in (0.,L/2,L) for x,z in ((-W,-2.),(0,-2.),(0,R.z(W/2)-k),(XR,R.ap-k-(.0 if y==0 else .13)),(-W,R.z(W/2)-k))]
    body=h.solid(v,[tuple(range(5)),tuple(range(10,15))[::-1]]+[(5*i+j,5*i+(j+1)%5,5*i+5+(j+1)%5,5*i+5+j) for i in range(2) for j in (0,1,4)]+[(2,3,8),(2,8,7),(4,8,3),(4,9,8),(12,8,13),(12,7,8),(14,13,8),(14,8,9)],PLAIN); h._volume(body); split(body); cuts=[]
    for z0,z1 in FLOOR:
        for a,b in WINL: window(h,F_,a,b,z0,z1,cuts,frame=OAKG)
        for a,b in WINR: window(h,R_,a,b,z0,z1,cuts)
        window(h,L_,2.2,3.1,z0,z1,cuts,cross=False) if z0>4.9 else None; window(h,B_,-2.7,-1.8,z0+.2,z1+.2,cuts,cross=False) if z0>4.9 else None
    window(h,R_,*WINR[1],1.16,1.915,cuts); window(h,F_,-2.52,-1.99,7.28,8.0,cuts,.25,.17,.09,OAKG,'paint:#a0917c','paint:#6b6a66',cross=False,over=.13)
    N=11; cuts.append(plate(h,F_,[(AC-AR-.02,.03),(AC+AR+.02,.03)]+[(AC+(AR+.02)*math.cos(t),AZ+(AR+.02)*math.sin(t)) for t in np.linspace(0,math.pi,N)],-.33,.3,'paint:#7a6654','cut'))
    h.carve(body,cuts); clean(nm(body,'wall')); body['q']=lambda p:p[2]>6.1
    o=whole_arch(h,AC,AR,AZ,.64,'worn:#cdb594@f',arch_cell,-.30); door_leaf(h,(V(0,.17,0),V(1,0,0),V(0,-1,0)),AC,AR,AZ,.03,'ffffff')
    for P in ([(-2.96,-.03),(-2.80,-.86),(-2.06,-.94),(-2.12,-.03)],[(-2.115,-.03),(-2.055,-.94),(-1.32,-1.0),(-1.50,-.03)]): nm(h.hull([(x,y,z) for x,y in P for z in (-.3,.075)],'paint:#a89a8a'),'step')
    top=[6.30]; r=np.random.default_rng(4)
    while top[-1]>-.9: top.append(top[-1]-r.uniform(.31,.41))
    zs=top[::-1]; zg=[z for z in zs if z<6.1]+[6.352]
    quoins(h,(0,0,0),(-1,0,0),(0,1,0),zg,(.42,.28,.46,.30,.45),(.59,.37,.62,.46,.55,.40),tone_=(GQ,'fbf6f0'))
    quoins(h,(-W,0,0),(1,0,0),(0,1,0),zg,(.30,.45,.27,.47),(.45,.3),tone_=(GQ,'d0d0d0'),k0=2); quoins(h,(0,L,0),(0,-1,0),(-1,0,0),zs,(.42,.64,.45,.58),(.35,.5),tone_=('fbf6f0','d0d0d0'),k0=4); quoins(h,(-W,L,0),(1,0,0),(0,-1,0),[-.9+.9*i for i in range(9)],(.6,.4),(.4,.6),k0=1)
    wings(h); marks(h); return h
def split(o):
    """the worn picture on the two walls that are seen, up to 6.4 m; plain plaster elsewhere. The gable in its own shade"""
    bm=bmesh.new(); w=[bm.verts.new(p) for p in o['v']]; names=sorted(set(o['c']))
    for q,c in zip(o['f'],o['c']): bm.faces.new([w[i] for i in q]).material_index=names.index(c)
    for z in (0.,6.38): bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(0,0,z),plane_no=(0,0,1),dist=1e-5)
    bm.normal_update()
    for z in (1.98,3.96,5.94,7.92): # plain walls: cut where the picture turns back
        F=[f for f in bm.faces if not (f.normal.y<-.9 or f.normal.x>.9) or f.calc_center_median().z>6.38]; bmesh.ops.bisect_plane(bm,geom=list(set(F)|{e for f in F for e in f.edges}|{q for f in F for q in f.verts}),plane_co=(0,0,z),plane_no=(0,0,1),dist=1e-5)
    bm.normal_update(); bm.verts.index_update(); C=[]
    for f in bm.faces:
        c=names[f.material_index]; n,m=f.normal,f.calc_center_median(); front=n.y<-.9 and abs(m.y)<.002; side=n.x>.9 and abs(m.x)<.002
        if c==PLAIN: c=('worn:#%s@h' if 0<m.z<6.38 and (front or side) else 'wall:#%s@p')%(GT if front else 'ffffff')
        C.append(c)
    o['v']=np.array([q.co[:] for q in bm.verts]); o['f']=[[q.index for q in f.verts] for f in bm.faces]; o['c']=C; bm.free(); return o
MARKS=[ # name, place, turn (degrees), size (along, out from the wall, up), what is drawn there
 ('sign',(-3.50,-.45,2.10),0,(1.05,.06,.80),'blank wooden board .95 x .70 on two hooks under an iron rod; the mark is the middle of the rod, which leaves the wall on the left'),
 ('lamp',(-.62,-.42,2.02),0,(.35,.35,.85),'iron lantern on a bracket; the mark is its hook, the plate of the bracket is on the wall .4 to the right of it, z 1.75 to 2.25'),
 ('sacks_1',(-4.05,-1.0,0),0,(1.5,1.0,.95),'three layers of flour sacks, tied'),('sack_1',(-5.0,-.35,0),0,(.75,.7,1.0),'full sack, tied at the top'),('sack_2',(-4.75,.02,0),0,(.6,.45,1.2),'full sack behind it'),
 ('basket_1',(-6.1,-.4,0),0,(.75,.75,.65),'grain basket'),('barrel_1',(-6.85,.0,0),0,(.75,.75,.95),'barrel'),
 ('basket_2',(-.75,-1.0,0),0,(.95,.95,.85),'grain basket with two handles, right of the door'),('basket_3',(1.0,-.05,0),90,(1.0,.95,.75),'grain basket at the corner'),('shovel',(.12,1.25,0),90,(.3,.35,1.0),'handle that leans on the long wall'),
 ('sacks_2',(1.0,2.0,0),90,(1.7,1.0,1.05),'three layers of open flour sacks'),('barrel_2',(.75,4.05,0),90,(.8,.8,1.05),'barrel'),('barrel_3',(.55,5.2,0),90,(.8,.8,1.05),'barrel'),('basket_4',(.55,6.2,0),90,(.7,.7,.65),'grain basket'),
 ('crane',(2.9,8.4,0),35,(5.0,1.6,3.9),'the crane with the hanging sacks belongs to props; its post stands about here')]
def marks(h):
    for n,p,t,_,_ in MARKS: h.mark(n,p,math.radians(t))
def slab(h,R,g,c='roof:#ad9792'):
    v=[R.on(g,d,y,q) for y in (R.y0,R.y1) for d,q in ((0,.13),(R.E+.03,.13),(R.E+.03,-.10),(0,-.12))]
    for i in (0,3,4,7): v[i][0]=R.xr+g*.003
    o=h.solid(v,[(0,1,2,3),(7,6,5,4)]+[(j,(j+1)%4,4+(j+1)%4,4+j) for j in range(4)],[OAKG]*2+[c,OAK,OAKD,OAKD]); h._volume(o); return R.drop(o)
def house_far():
    h=Plaster(3); h.flat=True; R=roof_main(h); w=h.prism([(-W,-2.),(0,-2.),(0,R.z(W/2)-.1),(XR,R.ap-.15),(-W,R.z(W/2)-.1)],'y',0,L,PLAIN); w['c']=['wall:#'+GT+'@p' if w['v'][q][:,1].max()<.01 else c for q,c in zip(w['f'],w['c'])]; [slab(h,R,g) for g in (1,-1)]
    for z0,z1 in FLOOR: [far_window(h,F_,a,b,z0,z1,frame=OAKG) for a,b in WINL]; [far_window(h,R_,a,b,z0,z1) for a,b in WINR]
    far_window(h,R_,*WINR[1],1.16,1.915); far_window(h,F_,-2.52,-1.99,7.28,8.0,frame=OAKG); bar(h,F_,-W-.02,.02,-.05,.12,6.2,6.585,OAKG,'timber')
    for x,y,a,b in ((0,0,.44,.55),(-W,0,.42,.4),(0,L,.4,.55)): s=-1 if x==0 else 1; t=1 if y==0 else -1; o=h.box((x-s*.035,y-t*.035,-.6),(x+s*a,y+t*b,6.2),'paint:#b7a690'); o['c']=['paint:#8f7f6c' if y==0 and o['v'][q][:,1].max()<0 else c for q,c in zip(o['f'],o['c'])]
    A=lambda r,n:[(AC+r*math.cos(t),AZ+r*math.sin(t)) for t in np.linspace(0,math.pi,n)]; plate(h,F_,[(AC-.96,-.1),(AC+.96,-.1)]+A(.96,6),-.1,.05,'paint:#92816b','arch stone'); plate(h,F_,[(AC-AR,-.05),(AC+AR,-.05)]+A(AR,5),-.05,.07,'paint:#7a6048','door')
    x0,y0,y1,_=WL; R=roof_left(h); slab(h,R,-1); w=h.prism([(x0,-2.),(-W,-2.),(-W,R.ap-.14),(x0,R.z(-W-x0)-.14)],'y',y0,y1,PLAIN); w['c']=['paint:#bb9f7f' if w['v'][q][:,1].max()<y0+.01 else c for q,c in zip(w['f'],w['c'])]
    x0,x1,y1,_=WR; R=roof_right(h); [slab(h,R,g) for g in (1,-1)]; h.prism([(x1,-2.),(x0,-2.),(x0,R.z(x0-R.xr)-.13),(R.xr,R.ap-.14),(x1,R.z(R.xr-x1)-.13)],'y',L-.05,y1,PLAIN)
    n0=len(h.solids); D=Tiled(h,0.,8.83,1.,1.,0.,1.84,5,4,hh=.085); [slab(h,D,g) for g in (1,-1)]; h.prism([(-.765,6.75),(.765,6.75),(.765,8.),(0,8.71),(-.765,8.)],'y',.17,1.7,PLAIN); bar(h,(V(0,.17,0),V(1,0,0),V(0,-1,0)),-.45,.45,-.05,.05,7.2,8.0,'paint:#7d7468','pane')
    for o in h.solids[n0:]: turn(o,TURN,(DX,DY,0))
    return h
BUILD=dict(halfloaf_house=(house,house_far,ORIGIN))
try:
    import mill; BUILD.update(mill.BUILD)
    import tower; BUILD.update(tower.BUILD)
    import loaf_row; BUILD.update(loaf_row.BUILD)
except ModuleNotFoundError as e: print('not yet:',e)
