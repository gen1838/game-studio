# The potter's house of Shrug after project/kitewake/new-designs/house-shrug-gemini.jpg.
# Z up, near front corner at (0,0,0), door gable on y=0 (house runs to x=-W), long wall on x=0 (runs to y=L).
import sys,os,math,numpy as np
sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','harbour-house'))
import parts; from parts import *
from row import KIND,small,nm,split,clean,Clay as House
from worn import WORN,FRONT,EDGE,field
parts.PICTURES=os.path.dirname(os.path.abspath(__file__))
W,L=6.17,9.04; XR=-W/2; ORIGIN=(XR,L/2,0.); Y0,Y1=-.34,9.72; AP,S=5.33,.633; EAVE=3.42; C_,S_=1/math.hypot(1,S),S/math.hypot(1,S)
zt=lambda d:AP-S*d
OAK='paint:#8a6d51'; OAKL='paint:#a5825f'; OAKD='paint:#6f5540'; PALE='paint:#dcb894'; LIP='roof:#d6ab9c'; BED='paint:#8d7560'; COPPER='paint:#a8644a'; GREY='paint:#7f8078'; IRONS='paint:#565650'; SILL='paint:#cdb698'; DARK='paint:#5b4336'; PANE='paint:#4d5155'; STEPS='paint:#a59a8e'; ARCH='paint:#d99a72'
TILES=['roof:#ffffff','roof:#f7ece6','roof:#fff6ea','roof:#eedcd4']
def sag(y): return .12*math.sin(math.pi*min(1,max(0,(y-Y0)/(Y1-Y0))))
def drop(o): 
    for p in o['v']: p[2]-=sag(p[1])*max(0,1-abs(p[0]-XR)/3.5)
    return o
def on(g,d,y,h): return V(XR+g*(d+h*S_),y,zt(d)+h*C_) # on the roof: side, distance from the ridge, along, height over the boards
def soft_tile(g,yc,w):
    up=V(g*S_,0,C_); down=V(g*C_,0,-S_)
    def n(p,fn):
        if abs(fn@down)>.55 or fn@up<-.5: return fn
        t=(p[1]-yc)/w; return V(0,1,0)*t*1.15+up*max(.25,1.05-abs(t)*.75)
    return n
PROF=((-1.,None),(-.70,.72),(0.,1.),(.70,.72),(1.,None))
def cover(h,g,yc,d0,e,n,tones,w=.235,hh=.132,every=1):
    """one column of overlapping half-round tiles from the ridge down, closed below. The lower end of each lies on the next"""
    v=[];f=[];c=[];ink=[]
    def add(p,k=1.): v.append(p); ink.append(k); return len(v)-1
    j=lambda a:h.u(-a,a); base=lambda d:(add(on(g,d,yc-w,-.03),0.),add(on(g,d,yc+w,-.03),0.)); lo=base(d0); first=lo; prev=None; chain=[]
    for r in range(n):
        a=d0+r*e; b=a+e+.035; k,q,t=j(.012),j(.012),j(.008)
        A=[add(on(g,a,yc+s*w*.86+k,z*hh*.70),0.) for s,z in PROF[1:4]]; B=[add(on(g,b,yc+s*w+q,z*hh+.02+t)) for s,z in PROF[1:4]]
        if prev: f+=[(prev[0],prev[1],A[1],A[0]),(prev[1],prev[2],A[2],A[1])]; c+=[LIP]*2
        else: f+=[(first[0],A[0],A[1],A[2],first[1])]; c+=[tones[r]]
        f+=[(A[0],A[1],B[1],B[0]),(A[1],A[2],B[2],B[1])]; c+=[tones[r]]*2
        chain+=[(A,LIP),(B,tones[r])]
        if r==n-1 or r%every==every-1: # the sides: fans from the two nearest points of the lower edge
            new=base(b-.012); m=len(chain)//2; f+=[(lo[0],new[0],new[1],lo[1])]; c+=[DARK]
            for i in range(len(chain)-1): q=lo if i<m else new; f+=[(q[0],chain[i][0][0],chain[i+1][0][0]),(q[1],chain[i+1][0][2],chain[i][0][2])]; c+=[chain[i+1][1]]*2
            f+=[(lo[0],chain[m][0][0],new[0]),(lo[1],new[1],chain[m][0][2])]; c+=[tones[r]]*2; lo=new; chain=[(B,LIP)]
        prev=B
    f+=[(lo[0],prev[0],prev[1],prev[2],lo[1])]; c+=[LIP]
    o=h.solid(v,f,c,soft_tile(g,yc,w)); o['ink']=ink; h._volume(o); return o
def eave_row(h,g,ys,d0,d1,tones,w=.235,hh=.132,th=.05):
    """the lowest row in one piece, so that its end is one wave"""
    P=[]; pitch=ys[1]-ys[0]
    for i,y in enumerate(ys):
        P+=[(y+s*w,0. if z is None else z,i) for s,z in PROF]
        if i<len(ys)-1: P+=[(y+pitch/2,-.30,i)]
    k=len(P); q=[h.u(-.010,.010) for _ in P]; near=lambda y,i:ys[i]+(y-ys[i])*(.86 if abs(y-ys[i])<=w+.01 else 1.)
    v=[on(g,d0,near(y,i),max(-.02,a*hh*.70)) for y,a,i in P]+[on(g,d1+q[j]*(a>0),y,a*(hh+.02)+.05) for j,(y,a,i) in enumerate(P)]+[on(g,d1-.012,ys[i]+(y-ys[i])*(.80 if a>0 else 1.),a*(hh+.02)+.05-th) for y,a,i in P]
    n=len(v); v+=[on(g,d0+.03,P[0][0],-.045),on(g,d0+.03,P[-1][0],-.045)]; f=[];c=[]; m=k//2
    for j in range(k-1):
        t=tones[P[j][2]] if P[j][1]>0 or P[j+1][1]>0 else LIP
        f+=[(j,j+1,k+j+1,k+j),(k+j,k+j+1,2*k+j+1,2*k+j),(2*k+j,2*k+j+1,n if j<m else n+1)]; c+=[t,LIP,OAK]
    f+=[(2*k+m,n+1,n),tuple(range(k))[::-1]+(n,n+1),(0,k,2*k,n),(k-1,n+1,3*k-1,2*k-1)]; c+=[DARK,DARK,LIP,LIP]
    up=V(g*S_,0,C_); down=V(g*C_,0,-S_)
    def nn(p,fn):
        if abs(fn@down)>.55 or fn@up<0: return fn
        i=int(np.argmin([abs(p[1]-y) for y in ys])); t=(p[1]-ys[i])/w; return up if abs(t)>1.1 else V(0,1,0)*t*1.15+up*max(.25,1.05-abs(t)*.75)
    o=h.solid(v,f,c,nn); o['ink']=[0.]*k+[1.]*(2*k)+[0.,0.]; h._volume(o); return o
def tone(h,g,i,r):
    if g>0 and (i,r) in ((4,3),(12,4)): return OAK
    if g>0 and (i,r) in ((3,5),(4,2),(9,5)): return 'paint:#dcae8c'
    if g<0 and (i,r) in ((5,4),(11,2)): return 'paint:#dcae8c'
    return TILES[int(h.r.choice(4,p=[.5,.2,.18,.12]))]
def half_tube(h,P0,P1,r0,r1,c,ends,n=5,up=V(0,0,1)):
    """half-round tile lying on a line, from its thick end P0 to its thin end P1"""
    P0,P1=V(*P0),V(*P1); d=P1-P0; x=np.cross(d,up); x/=np.linalg.norm(x); a=[math.pi*i/n for i in range(n+1)]; v=[P+r*(math.cos(t)*x+math.sin(t)*up) for P,r in ((P0,r0),(P1,r1)) for t in a]; k=n+1
    f=[tuple(range(k)),tuple(range(k,2*k))]+[(i,i+1,k+i+1,k+i) for i in range(n)]+[(0,k,2*k-1,k-1)]; dd=d/np.linalg.norm(d)
    def nn(p,fn):
        if abs(fn@dd)>.6 or fn@up<-.6: return fn
        q=p-P0; return q-dd*(q@dd)
    o=h.solid(v,f,[ends,ends]+[c]*n+[DARK],nn); h._volume(o); return o
def roof(h):
    ys=[-.125+i*.567 for i in range(18)]; d0=.13; e=.376
    for g in (1,-1):
        # boards under the tiles
        st=np.linspace(Y0+.06,Y1-.06,5); v=[on(g,d,y,q) for y in st for d,q in ((0.,0.),(3.44,0.),(3.44,-.09),(0.,-.09))]; 
        for i in range(0,len(v),4): v[i][0]=v[i+3][0]=XR+g*.004
        f=[(0,1,2,3),tuple(range(16,20))[::-1]]+[(4*i+j,4*i+(j+1)%4,4*i+4+(j+1)%4,4*i+4+j) for i in range(4) for j in range(4)]; o=h.solid(v,f,[OAKD]*2+[LIP,OAKD,OAKD,OAKD]*4); h._volume(o); nm(drop(o),'boards')
        for i,y in enumerate(ys):
            t=[tone(h,g,i,r) for r in range(8)]
            for a,b in (((0,1),(4,8)) if g>0 and i in (11,12) else ((0,8),)): nm(drop(cover(h,g,y,d0+a*e,e,b-a,t[a:b])),'tile') # none inside the chimney
        nm(drop(eave_row(h,g,ys,d0+8*e,3.545,[tone(h,g,i,8) for i in range(18)])),'eave tiles')
        # verge boards and the board under the eave
        for y in (Y0,Y1-.07):
            a,b=0.,EAVE; P=[(XR+g*x,z) for x,z in ((a+.004,zt(a)-.19),(b,zt(b)-.17),(b+.03,zt(b)-.01),(a+.004,zt(a)+.02))]; nm(h.prism(P,'y',y,y+.07,OAKL),'verge')
        nm(h.box((XR+g*(EAVE-.035),Y0+.075,zt(EAVE)-.155),(XR+g*(EAVE+.05),Y1-.075,zt(EAVE)-.025),OAKL),'eave board')
        bs=np.linspace(Y0+.09,Y1-.09,5); v=[(XR+g*a,y,z) for y in bs for a,z in ((.03,AP),(.27,zt(.27)+.02),(.22,zt(.22)+.13),(.03,AP+.10))]; o=h.solid(v,[(0,1,2,3),(19,18,17,16)]+[(4*i+k,4*i+(k+1)%4,4*i+4+(k+1)%4,4*i+4+k) for i in range(4) for k in range(4)],BED); h._volume(o); nm(drop(o),'ridge bed')
    n=14; q=(Y1-Y0+.04)/n
    for i in range(n):
        y=Y0-.02+q*i; t=[TILES[0],TILES[2],TILES[1]][i%3]; nm(drop(half_tube(h,(XR+h.u(-.01,.01),y,AP-.02),(XR,min(y+q+.07,Y1),AP-.035),.235,.205,t,BED if i==0 else LIP,4)),'ridge tile')
    # timbers below: rafters on the long sides, round purlins in the gables
    for g in (1,-1):
        for y in ((.51,1.71,2.93,4.15,5.37,6.59,7.81,8.82) if g>0 else (.51,2.6,4.67,6.74,8.82)): x=lambda d,z:(XR+g*d,z); nm(h.prism([x(2.85,zt(2.85)-.33),x(3.33,zt(3.33)-.33),x(3.375,zt(3.375)-.12),x(2.85,zt(2.85)-.12)],'y',y-.085,y+.085,OAK),'rafter')
    for ya,yb in ((-.262,.25),(L-.10,Y1-.078)):
        for g,d in ((1,1.13),(1,1.87),(1,2.66),(-1,.78),(-1,1.48),(-1,2.16),(-1,2.84),(1,0.)):
            z=zt(d)-.10-.16-(.05 if d==0 else 0); o=h.beam((XR+g*d,ya,z),(XR+g*d,yb,z),.28,.28,OAK,sides=7 if ya<0 else 5); o['c'][:2]=[OAKL]*2; nm(o,'purlin')
def wall_plane(o,u,n): 
    return o
G_=(V(0,0,0),V(1,0,0),V(0,-1,0)); R_=(V(0,0,0),V(0,1,0),V(1,0,0)); B_=(V(0,L,0),V(1,0,0),V(0,1,0)); L_=(V(-W,0,0),V(0,1,0),V(-1,0,0))
def bx(h,pl,u0,u1,n0,n1,z0,z1,c,name=''): O,U_,N=pl; return nm(h.box(O+U_*u0+N*n0+V(0,0,z0),O+U_*u1+N*n1+V(0,0,z1),c),name)
def plate(h,pl,P,n0,n1,c,name=''): 
    O,U_,N=pl; v=[O+U_*a+N*n+V(0,0,b) for n in (n0,n1) for a,b in P]; k=len(P); o=h.solid(v,[tuple(range(k)),tuple(range(k,2*k))]+[(i,(i+1)%k,k+(i+1)%k,k+i) for i in range(k)],c)
    bm=bmesh.new(); w=[bm.verts.new(p) for p in o['v']]; [bm.faces.new([w[i] for i in q]) for q in o['f']]; bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]); bm.verts.index_update(); o['f']=[[x.index for x in q.verts] for q in bm.faces]; bm.free(); return nm(o,name)
DEEP=.19
def window(h,pl,a,b,z0,z1,cuts,grid=(2,2),lint=(.16,.16),sill=(.10,.08),name='window'):
    O,U_,N=pl; cuts.append(h.box(O+U_*a-N*DEEP+V(0,0,z0),O+U_*b+N*.3+V(0,0,z1),WALL)); w=.07
    bx(h,pl,a-.03,b+.03,-DEEP-.05,-DEEP+.05,z0-.03,z1+.03,OAK,name); nx,nz=grid;
    bx(h,pl,a+w,b-w,-DEEP+.0,-DEEP+.058,z0+w,z1-w,PANE,name)
    for i in range(1,nx): u=a+w/2+i*(b-a-w)/nx; bx(h,pl,u-.035,u+.035,-DEEP+.02,-DEEP+.074,z0+.04,z1-.04,OAK,name)
    for i in range(1,nz): u=z0+w/2+i*(z1-z0-w)/nz; bx(h,pl,a+.04,b-.04,-DEEP+.02,-DEEP+.070,u-.035,u+.035,OAK,name)
    k=h.u(-.015,.015); plate(h,pl,[(a-lint[0],z1+.0+k),(b+lint[1],z1-.0-k),(b+lint[1]-.01,z1+.19-k),(a-lint[0]+.015,z1+.19+k)],-.08,.10,OAKL,'lintel')
    plate(h,pl,[(a-sill[0],z0-.17),(b+sill[1],z0-.17),(b+sill[1]+.01,z0-.0),(a-sill[0]-.01,z0+.005)],-.08,.15,SILL,'sill')
def shutter(h,pl,a,b,z0,z1,flip):
    n=3; w=(b-a)/n
    for i in range(n): t=h.u(-.025,.025); bx(h,pl,a+w*i+.004,a+w*(i+1)-.004,.03,.075,z0+t,z1+t,OAKL if i%2 else OAK,'shutter')
    for z in (z0+.16,z1-.28): bx(h,pl,a+.03,b-.03,.06,.115,z,z+.12,OAKL,'shutter')
    p,q=(a+.08,b-.08) if flip else (b-.08,a+.08); O,U_,N=pl; o=h.beam(O+U_*p+N*.085+V(0,0,z0+.285),O+U_*q+N*.085+V(0,0,z1-.285),.09,.045,OAKL,up=tuple(N)); nm(o,'shutter')
def house():
    h=House(11); roof(h)
    P=lambda dz:[(-W,-2.),(0,-2.),(0,zt(W/2)-.085),(XR,AP-.085-dz),(-W,zt(W/2)-.085)]; ys=(0.,L/2,L); v=[(x,y,z) for y in ys for x,z in P(0 if y in (0.,L) else .235)]
    body=h.solid(v,[tuple(range(5)),tuple(range(10,15))[::-1]]+[(5*i+j,5*i+(j+1)%5,5*i+5+(j+1)%5,5*i+5+j) for i in range(2) for j in (0,1,4)]+[(2,3,8),(2,8,7),(4,8,3),(4,9,8),(12,8,13),(12,7,8),(14,13,8),(14,8,9)],WALL); h._volume(body); nm(body,'wall'); body['q']=lambda p:p[2]>zt(abs(p[0]-XR))-.3; cuts=[]
    # door: an arched niche, planks behind it, arch stones flush with the plaster
    c,r,zs=-3.115,.685,1.74; arc=lambda R,n:[(c+R*math.cos(t),zs+R*math.sin(t)) for t in np.linspace(0,math.pi,n)]
    q=plate(h,G_,[(c-r,.02)]+[(c+r,.02)]+arc(r,9),-.30,.3,WALL); cuts.append(q)
    n=5; x0,x1=c-r-.03,c+r+.03; w=(x1-x0)/n; top=lambda x:zs+math.sqrt(max(.0,(r+.04)**2-(x-c)**2))
    for i in range(n):
        a,b=x0+w*i+.004,x0+w*(i+1)-.004; m=[a,(a+b)/2,b]; o=plate(h,G_,[(a,-.05),(b,-.05)]+[(x,top(x)) for x in m[::-1]],-.36,-.255+.012*(i%2),OAKL if i%2 else OAK,'door')
    for z in (.38,1.70): bx(h,G_,c-r+.03,c+.30,-.27,-.205,z,z+.10,IRONS,'iron')
    ring=[(c+.42+.0,-.0)]; o=h.tube([V(c+.43+.055*math.cos(t),.215,1.02+.10*math.sin(t)) for t in np.linspace(math.pi/2,2.5*math.pi,7)],.02,IRONS,3); nm(o,'iron'); bx(h,G_,c+.39,c+.47,-.27,-.20,1.09,1.19,IRONS,'iron')
    for i in range(5):
        a0,a1=math.radians(24+i*26.6),math.radians(24+(i+1)*26.6-1.6); R=[(c+k*math.cos(t),zs+k*math.sin(t)) for k,t in ((.70,a0),(.985,a0),(1.0,(a0+a1)/2),(.985,a1),(.70,a1))]; plate(h,G_,R,-.08,.018,ARCH,'arch stone')
    nm(h.hull([(x+h.u(-.02,.02),y,z) for x,y in ((-3.82,.25),(-3.86,-.55),(-3.70,-.62),(-2.36,-.66),(-2.20,-.55),(-2.24,.25)) for z in (-.3,.06)],STEPS),'step')
    window(h,G_,-5.40,-4.60,1.46,2.30,cuts,(2,2),(.13,.18)); window(h,G_,-3.45,-2.75,3.38,4.03,cuts,(1,1),(.13,.15))
    window(h,R_,2.02,3.31,1.09,2.27,cuts,(2,3),(.25,.17),(-.0,.015)); shutter(h,R_,1.31,2.0,1.02,2.22,False); shutter(h,R_,3.34,4.05,1.04,2.24,True)
    # sides that the picture does not show: plain, from the same pieces
    window(h,L_,2.0,2.9,1.2,2.2,cuts,(2,2)); window(h,L_,6.0,6.9,1.2,2.2,cuts,(2,2)); window(h,B_,-3.45,-2.75,3.38,4.03,cuts,(2,2)); window(h,B_,-2.2,-1.2,1.2,2.25,cuts,(2,2))
    h.carve(body,cuts); worn(h,body,('corner_gable','corner_long','door_gable','door_side')); nm(body,'wall')
    clean(split(body,0.))
    # masonry bench for pumpkins, bare stones
    bench=h.hull([(x,y,z) for x,y in ((-.08,1.05),(.78,1.05),(.78,4.08),(-.08,4.08)) for z in (-2.,.40)]+[(x,y,.50) for x,y in ((-.08,1.08),(.70,1.12),(.70,4.0),(-.08,4.05))],WALL); top=lambda p,fn:field('bench_front',p[1],(FRONT-p[0])+max(0,p[2]-EDGE)*.6)
    bench['c']=['worn:#ffffff' if np.mean(bench['v'][q],0)[2]>.42 else WALL for q in bench['f']]; bench['q']=lambda p:p[0]>.6 and p[2]>.39 and p[1]<3.9
    worn(h,bench,('bench_front','bench_side','bench_end')); nm(bench,'bench'); clean(split(bench,0.)); side=bench['field']; bench['field']=lambda p,fn:top(p,fn) if fn[2]>.3 else side(p,fn)
    chimney(h); pipes(h); marks(h); return h
def worn(h,o,names,depth=.05):
    """lay the outlines of worn.py flat into the wall: cut them in, then push their floor back up to the plaster. No line there but the painted one"""
    pl={n:[V(*q) for q in WORN[n][0]] for n in names}; h.carve(o,[plate(h,(pl[n][0],pl[n][1],pl[n][3]),[(a+0*b,b) if pl[n][2][2]==1 and pl[n][0][2]==0 else (a,b) for a,b in WORN[n][2]],-depth,.3 if not n.startswith('bench') else .2,'worn:#ffffff') for n in names])
    ids={i for q,c in zip(o['f'],o['c']) if c.startswith('worn') for i in q}
    for i in ids:
        p=o['v'][i]
        for O,U_,Z_,N in pl.values():
            if abs((p-O)@N+depth)<2e-4: p+=N*depth
    pts=np.array([o['v'][i] for i in ids]); bm=bmesh.new(); mats=sorted(set(o['c'])); w=[bm.verts.new(p) for p in o['v']]
    for q,c in zip(o['f'],o['c']): bm.faces.new([w[i] for i in q]).material_index=mats.index(c)
    bmesh.ops.remove_doubles(bm,verts=bm.verts[:],dist=3e-4); bmesh.ops.dissolve_degenerate(bm,edges=bm.edges[:],dist=2e-4); bm.verts.index_update(); o['v']=np.array([q.co[:] for q in bm.verts]); o['f']=[[q.index for q in f.verts] for f in bm.faces]; o['c']=[mats[f.material_index] for f in bm.faces]; bm.free()
    old=o['q']; o['q']=lambda p:bool(old and old(p)) or np.linalg.norm(pts-p,axis=1).min()<2e-3
    def at(p,fn):
        n=max(names,key=lambda n:(fn@pl[n][3]>.7)*10-min(np.linalg.norm(V((p-pl[n][0])@pl[n][1]-a,(p-pl[n][0])@pl[n][2]-b)) for a,b in WORN[n][2])); O,U_,Z_,N=pl[n]; return field(n,(p-O)@U_,(p-O)@Z_)
    o['field']=at; return o
def chimney(h):
    x0,x1,y0,y1=-2.53,-1.64,5.70,6.92; v=[]; xm=(x0+x1)/2; ym=(y0+y1)/2
    edge=[5.36,5.20,4.82,4.90,5.22,5.36,5.24,4.92,4.60,4.62,4.86,4.8,4.9,5.2,5.3,5.42,5.4,5.52,5.42,5.45] # the ragged end of the bare foot, round from the front left corner
    def ring(z,a): 
        q=[(x0-a*.8,y0-a),(x1+a,y0-a),(x1+a,y1+a),(x0-a*.8,y1+a)]; return [(q[i][0]*(1-t)+q[(i+1)%4][0]*t,q[i][1]*(1-t)+q[(i+1)%4][1]*t,z) for i in range(4) for t in (0,.17,.42,.72,.86)]
    wide=lambda z:float(np.interp(z,[4.,4.45,5.35,5.95,6.78],[.17,.13,.045,0.,-.015]))
    v+=ring(4.0,wide(4.)); v+=[ring(e,wide(e))[i] for i,e in enumerate(edge)]
    for z in (5.95,6.71): v+=ring(z,wide(z))
    n=4; m=20; t=60; v+=[(xm,y0+.015,6.93),(xm,y1-.015,6.93)]; A,B=80,81
    f=[tuple(range(m))]+[(m*i+j,m*i+(j+1)%m,m*i+m+(j+1)%m,m*i+m+j) for i in range(n-1) for j in range(m)]+[(*range(t,t+6),A),(*range(t+10,t+16),B),(*range(t+5,t+11),B,A),(*range(t+15,t+20),t,A,B)]
    o=h.solid(v,f,[PALE]*(1+m)+[WALL]*(len(f)-1-m)); h._volume(o); nm(o,'chimney'); o['up']=-3.2; T=.12
    hole=lambda pl,u,w,z0,z1,a,b:plate(h,pl,[(u-w,z0),(u+w,z0),(u+w,z1-.07),(u+w-.07,z1),(u-w+.07,z1),(u-w,z1-.07)],a,b,DARK)
    h.carve(o,[h.box((x0+T,y0+T,6.05),(x1-T,y1-T,6.68),DARK)]); h.carve(o,[hole((V(0,y0,0),V(1,0,0),V(0,-1,0)),xm,.20,6.20,6.64,-1.6,.3)]); h.carve(o,[hole((V(x1,0,0),V(0,1,0),V(1,0,0)),ym,.23,6.20,6.64,-1.4,.3)]); nm(o,'chimney')
    nm(h.slab((0,y0-.02,0),(1,0,0),(0,-1,0),-2.56,-2.30,5.78,6.0,.02,ARCH),'bare stone')
    # its little tiled roof
    sl=.74; cz=6.96; nx,nz=sl/math.hypot(1,sl),1/math.hypot(1,sl)
    for g in (1,-1):
        P=[(xm+g*a,cz-sl*a+q) for a,q in ((.004,-.02),(.50-.05*(g<0),-.02),(.50-.05*(g<0),.05),(.004,.05))]; nm(h.prism(P,'y',y0-.10,y1+.10,LIP),'chimney boards')
        for i in range(3):
            y=y0+.09+i*(y1-y0-.18)/2; nm(half_tube(h,(xm+g*(.57-.07*(g<0)),y,cz-sl*(.57-.07*(g<0))+.05),(xm+g*.11,y,cz-sl*.11+.03),.205,.165,TILES[(i+(g>0))%3],LIP,4,V(g*nx,0,nz)),'chimney tile')
    for i in range(3): q=(y1-y0+.26)/3; y=y0-.13+q*i; nm(half_tube(h,(xm,y,cz+.04),(xm,y+q+(.05 if i<2 else 0),cz+.03),.165,.145,TILES[i%3],BED if i==0 else LIP,4),'chimney tile')
def pipes(h):
    # copper: from under the eave down the long wall, round the corner, tap in the gable
    def bend(P,r,n=2):
        out=[V(*P[0])]
        for a,b,c in zip(P,P[1:],P[2:]):
            a,b,c=V(*a),V(*b),V(*c); u=(a-b)/np.linalg.norm(a-b); w=(c-b)/np.linalg.norm(c-b)
            for t in np.linspace(0,1,n+1): out.append(b+u*r*(1-t)**2+w*r*t**2)
        return out+[V(*P[-1])]
    x=.13; nm(h.tube(bend([(x,.665,3.02),(x,.665,1.74),(x,-.14,1.70),(-.30,-.14,1.68),(-.30,-.14,1.38)],.13),.058,COPPER,6),'copper pipe')
    for z in (2.38,1.90): bx(h,R_,.58,.75,-.03,.205,z,z+.05,COPPER,'pipe clip')
    bx(h,R_,.33,.38,-.03,.205,1.635,1.80,COPPER,'pipe clip'); bx(h,G_,-.37,-.23,.06,.22,1.33,1.40,COPPER,'tap')
    # grey gutter under the left eave, bent pipe into the barrel
    gx=-W-.50; nm(h.tube([(gx,-.42,2.86),(gx,L+.70,2.84)],.115,GREY,7),'gutter')
    nm(h.tube(bend([(gx,-.10,2.86),(gx,-.10,2.62),(gx+.36,-.02,2.40),(gx+.36,-.02,1.42),(gx+.02,-.12,1.20),(gx+.02,-.12,.93)],.12),.075,GREY,5),'down pipe')
    for z in (2.18,1.52): nm(h.box((gx+.27,-.115,z),(gx+.45+.2,.075,z+.06),GREY),'pipe clip')
MARKS=[ # name, place, turn (degrees), size (along, out from the wall, up), what is drawn there
 ('barrel',(-W-.50,-.12,0),0,(1.0,1.0,.93),'rain barrel under the grey pipe, open, water inside'),
 ('bench_left',(-5.07,-.36,0),0,(1.5,.5,.55),'bench; on it a two-handled jar .55 high and two bowls, below it two pots'),
 ('bench_right',(-1.12,-.36,0),0,(1.5,.5,.48),'bench; on it a wide bowl and two vases .55 high, below it two stacks of tiles'),
 ('shelf_gable_1',(-1.09,0,1.93),0,(1.5,.42,.07),'upper shelf with two brackets, four jars up to .42 high'),
 ('shelf_gable_2',(-1.09,0,1.23),0,(1.5,.42,.07),'lower shelf, four pots up to .38 high'),
 ('shelf_long_1',(0,6.42,1.98),90,(3.0,.42,.07),'top shelf, four jars up to .5 high'),('shelf_long_2',(0,6.42,1.31),90,(3.0,.42,.07),'middle shelf, four'),('shelf_long_3',(0,6.42,.58),90,(3.0,.42,.07),'low shelf, four'),
 ('pumpkin_1',(.38,1.56,.50),90,(.9,.7,.60),'pumpkin'),('pumpkin_2',(.38,2.42,.50),90,(.6,.5,.40),'pumpkin'),('pumpkin_3',(.38,3.08,.50),90,(.95,.7,.75),'the largest pumpkin'),('pumpkin_4',(.38,3.78,.50),90,(.5,.5,.42),'pumpkin'),
 ('jars_floor',(.45,5.55,0),90,(2.0,.7,.70),'three round jars on the ground below the shelves'),
 ('table',(2.55,5.75,0),90,(2.3,1.1,.85),'work table with a pot on a board and a lump of clay'),
 ('tiles_1',(.75,-.35,0),40,(1.7,1.0,.60),'low rack with two stacks of roof tiles, one tile leaning behind'),
 ('tiles_2',(3.0,2.4,0),90,(2.2,1.1,.55),'low rack with two stacks and one single tile'),
 ('clay_1',(3.6,6.7,0),0,(1.1,.9,.45),'heap of red clay'),('clay_2',(3.3,7.9,0),0,(.8,.7,.35),'smaller heap'),
 ('fence',(.80,9.65,0),0,(1.4,.2,.95),'two posts, one rail; two boards 1.15 long lean on the wall end beside it'),
 ('jar_big',(1.45,8.9,0),0,(.75,.75,.85),'large jar'),
 ('smoke',(-2.12,6.31,6.75),0,(.7,.9,0),'smoke leaves through the four openings')]
def marks(h):
    for n,p,t,_,_ in MARKS: h.mark(n,p,math.radians(t))

def house_far():
    h=House(3); lo=.10; Z=lambda d:zt(d)+lo; ys=(Y0,(Y0+Y1)/2,Y1)
    h.prism([(-W,-2.),(0,-2.),(0,zt(W/2)),(XR,AP-.2),(-W,zt(W/2))],'y',0,L,WALL)
    v=[(XR+x,y,zt(abs(x))+q-sag(y)*(1-abs(x)/3.5)) for y in ys for x,q in ((3.5,.10),(0,.22),(-3.5,.10),(-3.5,-.12),(0,-.1),(3.5,-.12))]; F=[(0,1,2,3,4,5),tuple(range(12,18))[::-1]]+[(6*i+j,6*i+(j+1)%6,6*i+6+(j+1)%6,6*i+6+j) for i in range(2) for j in range(6)]; o=h.solid(v,F,[OAK]*2+['roof:#f0dfd8','roof:#f0dfd8',OAKL,OAKD,OAKD,OAKL]*2); h._volume(o)
    x0,x1,y0,y1=-2.60,-1.64,5.70,6.92; xm=(x0+x1)/2; h.hull([(x,y,z) for a,z in ((.17,4.),(0,5.9),(0,6.8)) for x in (x0-a,x1+a) for y in (y0-a,y1+a)],WALL); h.prism([(xm-.62,6.62),(xm+.62,6.62),(xm,7.26)],'y',y0-.13,y1+.13,'roof:#f0dfd8')
    bx(h,G_,xm-.18,xm+.18,-5.9,-5.68,6.22,6.62,DARK); bx(h,R_,6.1,6.52,-1.8,-1.63,6.22,6.62,DARK)
    A=[(-3.8,-.1),(-2.43,-.1)]+[(-3.115+.685*math.cos(t),1.74+.685*math.sin(t)) for t in np.linspace(0,math.pi,6)]; B=[(-3.115+k*math.cos(t),1.74+k*math.sin(t)) for k,T in ((.985,np.linspace(.4,math.pi-.4,5)),(.70,np.linspace(math.pi-.4,.4,5))) for t in T]; plate(h,G_,A,-.1,.03,OAK); plate(h,G_,B,-.1,.05,ARCH)
    for pl,a,b,z0,z1 in ((G_,-5.4,-4.6,1.46,2.3),(G_,-3.45,-2.75,3.38,4.03),(R_,2.02,3.31,1.09,2.27),(L_,2.0,2.9,1.2,2.2),(L_,6.0,6.9,1.2,2.2),(B_,-3.45,-2.75,3.38,4.03),(B_,-2.2,-1.2,1.2,2.25)): bx(h,pl,a,b,-.1,.03,z0,z1,PANE); bx(h,pl,a-.14,b+.16,-.1,.08,z1,z1+.19,OAKL); bx(h,pl,a-.06,b+.06,-.1,.10,z0-.17,z0,SILL)
    bx(h,R_,1.31,2.0,-.05,.07,1.02,2.22,OAKL); bx(h,R_,3.34,4.05,-.05,.07,1.04,2.24,OAKL); h.box((-.1,1.05,-2.),(.78,4.08,.5),WALL); h.box((-W-.6,-.42,2.75),(-W-.4,L+.7,2.95),GREY); h.box((-3.86,-.6,-.3),(-2.2,.1,.06),STEPS); return h
# pairs of parts that are let into each other on purpose; every other crossing is a fault and build.py names it
J=lambda a,*b:{tuple(sorted((a,q))) for q in b}
JOINED=(J('wall','iron','boards','rafter','purlin','door','arch stone','step','window','lintel','sill','bench','chimney','pipe clip')
 |J('boards','tile','eave tiles','verge','eave board','rafter','purlin','chimney','wall')|J('eave tiles','tile','verge','eave board')|J('tile','verge','ridge bed','chimney')|J('eave board','rafter')
 |J('ridge tile','ridge bed','ridge tile')|J('iron','door','iron')|J('door','step','door')|J('window','window')|J('shutter','shutter')
 |J('chimney','bare stone','chimney boards','chimney tile')|J('chimney tile','chimney boards','chimney tile')|J('pipe clip','copper pipe','down pipe')|J('copper pipe','tap')|J('gutter','down pipe')|J('plinth','wall','step','door','window')|J('shutter','window','sill','lintel')|J('window','sill','lintel')|J('boards','arch stone')|J('door','arch stone')|J('cap','chimney')|J('tile','ridge tile')|J('ridge tile','boards','verge')|J('step','arch stone')|J('step','step')|J('bare stone','bare stone')|J('shutter','wall')|J('chimney','chimney')|J('purlin','verge'))
BUILD=dict(shrug_house=(house,house_far,ORIGIN)); BUILD.update({k:(lambda k=k,i=i:small(k,False,20+i),lambda k=k:small(k,True),(0,0,0)) for i,k in enumerate(KIND)})
