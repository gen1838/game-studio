# The foundry of Ladle after project/kitewake/new-designs/house-ladle-gemini.jpg.
# Z up, near front corner at (0,0,0), arched door on y=0 (house runs to x=-W), long wall on x=0 (runs to y=L).
# Tiles as on Shrug (../shrug-house/shrug.py), stone walls as on Sunday (../sunday-house/stonework.py).
import os,math,numpy as np
from collections import Counter
import parts; from parts import *
import stonework; from stonework import Stone,fields,damp_base,WALL_FAR
import shrug; from shrug import nm,bx,plate,cover,eave_row,half_tube,clean
W,L=7.106,10.85; XR=-W/2; ORIGIN=(XR,L/2,0.); Y0,Y1=-.35,11.80; AP,S=6.28,.65; EAVE=3.92; C_,S_=1/math.hypot(1,S),S/math.hypot(1,S)
zt=lambda d:AP-S*d
def on(g,d,y,h): return V(XR+g*(d+h*S_),y,zt(d)+h*C_)
shrug.on,shrug.S_,shrug.C_=on,S_,C_ # Shrug's tile functions, on this roof
parts.PICTURES=os.path.dirname(os.path.abspath(__file__)); WORN_PNG=os.path.join(parts.PICTURES,'..','harbour-house','worn.png'); parts.FILES={'wall':'stone.png','roof':'roof.png','worn':WORN_PNG}
OAK='paint:#806349'; OAKL='paint:#97775a'; OAKD='paint:#5e4a3a'; BED='paint:#7d6f5e'; LIP='roof:#c79a8c'; IRONS='paint:#4f4e49'; BARS='paint:#807d77'; PANE='paint:#74523f'; FARPANE='paint:#6d5b50'; DARK='paint:#4a4038'; MORTAR='paint:#a9a485'
# GRAN: large stones; GRAG: the same on the shaded gable
GRAN=['paint:#9a8f82','paint:#92887d','paint:#a09485','paint:#8c857d']; ARCHC='worn:#878279'; GRAG=['paint:#7d7a74','paint:#78756f','paint:#807d77','paint:#74716b']; ROOM='paint:#8a5a42'; FLOOR=['paint:#b07650','paint:#a56c48','paint:#bb8058','paint:#9c6644']; BRICK='paint:#d98d58'; BRICKL='paint:#eaa468'; HWALL='worn:#fffffe'
TILES=['roof:#ffffff','roof:#f7ece6','roof:#fff6ea','roof:#eedcd4']; GABLE='cacfd4' # the gable and the chimney's near side lie in deeper shade in the picture than in the game
def sag(y): t=min(1,max(0,(y-Y0)/(Y1-Y0))); return .13*math.sin(math.pi*t)+.08*t
def drop(o):
    for p in o['v']: p[2]-=sag(p[1])*max(0,1-abs(p[0]-XR)/3.9)
    return o
G_=(V(0,0,0),V(1,0,0),V(0,-1,0)); R_=(V(0,0,0),V(0,1,0),V(1,0,0)); B_=(V(0,L,0),V(1,0,0),V(0,1,0)); L_=(V(-W,0,0),V(0,1,0),V(-1,0,0))
AC,AR,AZ=-3.14,1.17,1.79 # arch of the door: middle, half width, height of its springing
H_=(V(-4.6,0,0),V(0,1,0),V(1,0,0)) # wall of the hearth, inside, seen past the open door
YS=[-.15+.56*i+.0056*i*i for i in range(19)]
def tone(h,g,i,r):
    if g>0 and (i,r) in ((6,4),(14,4)): return 'paint:#8f7350'
    if g>0 and (i,r) in ((5,5),(6,6),(12,5),(16,3)): return 'roof:#ffe9c8'
    return TILES[int(h.r.choice(4,p=[.5,.2,.18,.12]))]
def along(p,xr=XR,ap=AP,c=C_,q=S_): return c*(abs(p[0]-xr)*c-(p[2]-ap)*q) # how far down the slope, level metres
FARSPOT=(3.5/8,1-.6/9) # the plain middle of a light tile, for the far roofs
def tiled(h,o,ys,d0,e,n=8,xr=XR,ap=AP,c=C_,q=S_,row=0):
    """roof.png, one painted tile on each tile: columns follow ys, rows follow the slope. Before drop()"""
    m=int(h.r.integers(8)); ys=np.asarray(ys,float); U=[]
    for p in o['v']:
        t=(along(p,xr,ap,c,q)-d0)/e; k=round(t); k=(k-.012 if t-k>.045 and k>0 or k>=n else k+.012); g=ys[1]-ys[0]; i=(p[1]-ys[0])/g if p[1]<ys[0] else len(ys)-1+(p[1]-ys[-1])/(ys[-1]-ys[-2]) if p[1]>ys[-1] else np.interp(p[1],ys,range(len(ys)))
        U.append(((m+i+.5)/8,1-(row+min(n-.012,max(.012,k)))/9))
    o['uv']=lambda p,fn:U[int(((o.get('v0',o['v'])-p)**2).sum(1).argmin())]; return o
def tiled_ridge(h,o,y0,y1,xr=XR,w=.27):
    m=int(h.r.integers(8)); a=int(h.r.integers(8)); o['uv']=lambda p,fn:((m+.5+.44*(p[0]-xr)/w)/8,1-(a+min(.985,max(.02,(p[1]-y0)/(y1-y0))))/9); return o
def roof(h):
    e=.425; d0=.06; n=len(YS)
    for g in (1,-1):
        st=np.linspace(Y0+.06,Y1-.06,5); v=[on(g,d,y,q) for y in st for d,q in ((0.,0.),(EAVE-.05,0.),(EAVE-.05,-.09),(0.,-.09))]
        for i in range(0,len(v),4): v[i][0]=v[i+3][0]=XR+g*.004
        f=[(0,1,2,3),tuple(range(16,20))[::-1]]+[(4*i+j,4*i+(j+1)%4,4*i+4+(j+1)%4,4*i+4+j) for i in range(4) for j in range(4)]; o=h.solid(v,f,[OAKD]*2+['paint:#5a3a2c',OAKD,OAKD,OAKD]*4); h._volume(o); nm(drop(o),'boards')
        for i,y in enumerate(YS):
            w=.41*(.56+.0112*i); t=[tone(h,g,i,r) for r in range(9)]
            for a,b in (((0,1),(4,8)) if g>0 and i in (12,13) else ((0,8),)): nm(drop(tiled(h,cover(h,g,y,d0+a*e,e,b-a,t[a:b],w,.135,1 if g>0 else 4),YS,d0,e)),'tile')
        nm(drop(tiled(h,eave_row(h,g,YS,d0+8*e,EAVE+.07,[tone(h,g,i,8) for i in range(n)],.255,.135),YS,d0+8*e,EAVE+.07-d0-8*e,1,row=8)),'eave tiles')
        for y in (Y0,Y1-.07): P=[(XR+g*x,z) for x,z in ((.004,AP-.20),(EAVE,zt(EAVE)-.19),(EAVE+.03,zt(EAVE)-.02),(.004,AP+.01))]; nm(h.prism(P,'y',y,y+.07,OAKL),'verge')
        nm(h.box((XR+g*(EAVE-.035),Y0+.075,zt(EAVE)-.175),(XR+g*(EAVE+.045),Y1-.075,zt(EAVE)-.03),OAKL),'eave board')
        bs=np.linspace(Y0+.09,Y1-.09,5); v=[(XR+g*a,y,z) for y in bs for a,z in ((.03,AP),(.25,zt(.25)+.02),(.20,zt(.20)+.13),(.03,AP+.10))]; o=h.solid(v,[(0,1,2,3),(19,18,17,16)]+[(4*i+k,4*i+(k+1)%4,4*i+4+(k+1)%4,4*i+4+k) for i in range(4) for k in range(4)],BED); h._volume(o); nm(drop(o),'ridge bed')
    n=14; q=(Y1-Y0+.04)/n
    for i in range(n): y=Y0-.02+q*i; nm(drop(tiled_ridge(h,half_tube(h,(XR+h.u(-.01,.01),y,AP-.0),(XR,min(y+q+.07,Y1),AP-.015),.255,.225,TILES[(0,2,1)[i%3]],BED if i==0 else LIP,4),y,y+q)),'ridge tile')
    for g in (1,-1):
        for y in ((.71,2.09,3.55,5.05,6.55,7.95,9.52,11.06) if g>0 else (.71,3.3,5.8,8.2,10.5)): nm(h.prism([(XR+g*d,z) for d,z in ((3.3,zt(3.3)-.34),(3.82,zt(3.82)-.34),(3.87,zt(3.87)-.14),(3.3,zt(3.3)-.14))],'y',y-.095,y+.095,OAK),'rafter')
    for ya,yb in ((-.27,.25),(L-.10,Y1-.078)):
        for g,d in ((1,1.21),(1,2.05),(1,2.97),(-1,1.01),(-1,1.81),(-1,2.59),(-1,3.45),(1,0.)):
            z=zt(d)-.10-.17-(.13 if d==0 else 0)-(sag(Y1-.1)*(1-d/3.9) if ya>0 else 0); o=h.beam((XR+g*d,ya,z),(XR+g*d,yb,z),.30,.30,OAK,sides=7 if ya<0 else 5); o['c'][:2]=[OAKL]*2; nm(o,'purlin')
DEEP=.33
gran=lambda pl,i:(GRAG if pl is G_ else GRAN)[i%4]
def one_line(o): return o
def window(h,pl,a,b,z0,z1,cuts,lint,sill,jl,jr,rails=3):
    """an opening with a frame of large stones and an iron grille. lint, sill: (from, to, z, z); jl, jr: how far the three side stones reach"""
    O,U_,N=pl; cuts.append(h.box(O+U_*a-N*DEEP+V(0,0,z0),O+U_*b+N*.3+V(0,0,z1),WALL)); k=h.r
    bx(h,pl,a-.03,b+.03,-DEEP-.05,-DEEP+.015,z0-.03,z1+.03,PANE,'window')
    for i in (1,2): u=a+(b-a)*i/3-.02; nm(h.beam(O+U_*u-N*.17+V(0,0,z0-.04),O+U_*u-N*.17+V(0,0,z1+.04),.045,.045,BARS,up=tuple(N)),'grille')
    for i in range(rails): z=z0+(z1-z0)*(i+.62)/rails; nm(h.beam(O+U_*(a-.04)-N*.17+V(0,0,z),O+U_*(b+.04)-N*.17+V(0,0,z),.045,.045,BARS),'grille')
    j=lambda q=.012:h.u(-q,q); e_=.07 if pl is G_ else -.15 if pl is R_ else 0.; lint=(lint[0]+e_,lint[1]+e_,*lint[2:]); sill=(sill[0]+e_*1.15,sill[1]+e_*1.15,*sill[2:]); jl,jr=[u+e_*.6 for u in jl],[u+e_*.6 for u in jr] # measured in the plane of the wall, but they stand out
    plate(h,pl,[(lint[0],lint[2]+j()),(lint[1],lint[2]+j()),(lint[1]-.01,lint[3]+j()),(lint[0]+.01,lint[3]+j())],-.12,.095,gran(pl,2),'lintel')
    plate(h,pl,[(sill[0],sill[2]+j()),(sill[1],sill[2]+j()),(sill[1]-.01,sill[3]),(sill[0]+.01,sill[3])],-.12,.12,gran(pl,0),'sill')
    zs=[sill[3]+.006,z0+(z1-z0)*.35,z0+(z1-z0)*.70,lint[2]-.018]
    for e,R in ((a,jl),(b,jr)):
        for i,u in enumerate(R): lo,hi=sorted((e,u)); one_line(plate(h,pl,[(lo+j(.008)*(e!=lo),zs[i]+.006),(hi,zs[i]+.006+j(.008)),(hi+j(.008)*(e!=hi),zs[i+1]-.006),(lo,zs[i+1]-.006+j(.008))],-.12,.055,gran(pl,i*2+(e==a)),'jamb'))
def arch(h,cuts):
    c,r,z=AC+.04,AR-.01,AZ; arc=lambda R,n,a=0.:[(c+R*math.cos(t),z+R*math.sin(t)) for t in np.linspace(a,math.pi-a,n)]
    cuts.append(h.box((-4.6,.30,.04),(-1.30,4.2,3.1),ROOM)); cuts[-1]['c']=[HWALL if cuts[-1]['v'][q][:,0].max()<-4.59 else ROOM for q in cuts[-1]['f']]
    cuts.append(plate(h,G_,[(c-r-.02,.04),(c+r+.02,.04)]+arc(r+.02,11),-.36,.3,WALL))
    whole_arch(h,c,r,z)
    # half a double door, standing open; its other half is not in the picture
    t=math.radians(80); O=V(c-r+.03,.33,0); pl=(O,V(math.cos(t),math.sin(t),0),V(math.sin(t),-math.cos(t),0)); w=1.16; top=lambda u:z+math.sqrt(max(0,(r-.03)**2-(r-.03-u)**2))
    us=(0.,.03,.12,.30,.55,.85,w); o=plate(h,pl,[(0,.07),(w,.07)]+[(u,top(u)) for u in us[::-1]],-.075,0.,LEAF,'door'); o['field']=lambda p,fn:leaf_uv((V(*p)-O)@pl[1],p[2])
    for q in (.62,2.02): plate(h,pl,[(-.02,q),(.80,q+.015),(.87,q+.06),(.80,q+.115),(-.02,q+.12)],-.02,.03,IRONS,'iron'); bx_(h,pl,-.05,.07,-.03,.05,q-.12,q+.22,IRONS)
    u,q=.98,1.20; bx_(h,pl,u-.06,u+.02,-.02,.09,q+.0,q+.085,IRONS); nm(h.tube([O+pl[1]*(u-.02+.115*math.sin(a))+pl[2]*.07+V(0,0,q-.13-.155*math.cos(a)) for a in np.linspace(0,2*math.pi,9)],.017,IRONS,3),'iron')
    # hearth: two arched holes in the wall behind the door, everything that stands still. The moving flame at the mark `fire` belongs to effects
    A=lambda y,r_,zs,n:[(y+r_*math.cos(a),zs+r_*math.sin(a)) for a in np.linspace(0,math.pi,n)]; hole=lambda y,r_,z0,zs,n=9:[(y-r_,z0),(y+r_,z0)]+A(y,r_,zs,n)
    for P,q,col in ((hole(2.42,.36,1.20,1.44),-.60,'lamp:#a9572b'),(hole(2.65,.33,.04,.52),-.50,'paint:#6d4433')): cuts.append(plate(h,H_,P,q,.2,col))
    for k,col,x in ((.35,'lamp:#8f3f1e',-.59),(.25,'lamp:#aa5024',-.575),(.15,'lamp:#c4602a',-.56)): o=plate(h,H_,hole(2.42,k,1.22,1.44-(.35-k)*.6,8),x-.03,x,col,'glow'); o['q']=lambda p:True # hot back wall
    ys=np.linspace(1.55,3.35,9); v=[(x,y,z_) for y in ys for x,z_ in ((-4.75,1.0),(-4.36,1.0),(-4.36,1.225),(-4.75,1.225))]; f=[(0,1,2,3),tuple(range(32,36))[::-1]]+[(4*i+j,4*i+(j+1)%4,4*i+4+(j+1)%4,4*i+4+j) for i in range(8) for j in range(4)]; o=h.solid(v,f,[BRICK]*2+[(BRICK,BRICKL)[i%2] for i in range(8) for j in range(4)]); h._volume(o); nm(o,'hearth') # tiled edge
    for y0,y1,x0,x1,zb,n in ((2.10,2.74,-5.14,-4.72,1.22,9),(2.38,2.92,-5.02,-4.66,.035,8)): # embers: a bed and a few lumps
        nm(h.hull([(x,y,z_) for x in (x0,x1) for y in (y0,y1) for z_ in (zb-.01,zb+.02)]+[((x0+x1)/2,y,zb+.09) for y in (y0+.12,y1-.12)],'lamp:#d9581f'),'embers')
        for i in range(n): a,b_=h.u(x0+.07,x1-.06),y0+.06+(y1-y0-.12)*(i+.5)/n; m=h.u(.06,.09); nm(h.hull([(a+m*dx,b_+m*dy,zb+.06+m*dz) for dx,dy,dz in ((-1,-.3,0),(.2,-1,0),(1,.2,0),(-.1,1,0),(.1,0,.95))],('lamp:#ffb548','lamp:#f08a34','lamp:#8a4a30')[i%3]),'embers')
    # tiled floor, brighter towards the hearth
    X=np.linspace(-4.55,-1.4,7); Y=np.linspace(.34,4.1,7); I=lambda i,j:i*7+j; v=[(x,y,.062) for x in X for y in Y]+[(x,y,-.05) for x in X[[0,-1]] for y in Y[[0,-1]]]; f=[(I(i,j),I(i+1,j),I(i+1,j+1),I(i,j+1)) for i in range(6) for j in range(6)]+[(49,51,53-1,50)]
    f[-1]=(49,50,52,51); f+=[tuple(I(0,j) for j in range(7))+(50,49),tuple(I(6,j) for j in range(7))+(52,51),tuple(I(i,0) for i in range(7))+(51,49),tuple(I(i,6) for i in range(7))+(52,50)]
    o=h.solid(v,f,[FLOOR[(i*3+j*5+(i*j)%3)%4] for i in range(6) for j in range(6)]+[FLOOR[3]]*5); nm(o,'floor')
def bx_(h,pl,a,b,n0,n1,z0,z1,c): return plate(h,pl,[(a,z0),(b,z0),(b,z1),(a,z1)],n0,n1,c,'iron')
LEAF='worn:#ffffff'; LCELL=(2.45,2.72,.42,1.2,2.98); ACELL=(.05,3.395,.6,3.75,.97); HCELL=(2.99,2.72,.5,2.0,2.3); ARCH_S=(0.,.54,.90,1.26,1.56,1.91,2.27,2.72,3.07,3.50,3.75) # as in ../harbour-house/worn_picture.py
def cell(C,u,v): x,y,k,w,h=C; return ((x+min(w-.012,max(.012,u))*k)/4,(y+min(h-.012,max(.012,v))*k)/4)
def leaf_uv(u,z): return cell(LCELL,u+.02,z-.07)
def whole_arch(h,c,r,z0,wide=1.,col=None,cell_=None,back=-.32):
    """piers and arch in one piece: the stones and their joints are painted, the outline steps from stone to stone. Two mirrored halves
    that share the crown. z0: height of the springing. The shoulders are a little fuller than a circle, as drawn"""
    OUT={-1:(.50,.54,.49,.53,.50,.50,.45,.52,.46,.545),1:(.55,.49,.54,.50,.55,.46,.53,.45,.50,.545)}; foot=1.91; FR,BK=.05,back; k=(z0+.12)/foot; q=(math.pi/2*r)/(3.75-foot) # painted metres to real ones
    P=[]; ids={}; polys=[]; info=[]; b=.045; S=ARCH_S; n=10
    for side in (-1,1):
        out=OUT[side]
        def at(t,w): # t: along the arch from its foot, w: outwards
            if t<=foot: return (c+side*(r+w*wide),-.12+t*k)
            w=w*wide; a=(t-foot)*q/r; R=r+.045*math.sin(2*a)**2+w; return (c+side*R*math.cos(a),z0+R*math.sin(a))
        def add(t,w):
            key=(0 if t>3.7499 else side,round(t,4),round(w,4))
            if key not in ids: ids[key]=len(P); P.append(at(t,w)); info.append((t,w))
            return ids[key]
        for i in range(n):
            s0,s1,w=S[i],S[i+1],out[i]; Lw=[0.]+([out[i-1]-b] if i else [])+[w-b]; Rw=[0.]+([out[i+1]-b,w-b] if i<n-1 else [w])
            lo=sorted({x for x in Lw if x<=w-b+1e-6}); hi=sorted({x for x in Rw if x<=(w-b if i<n-1 else w)+1e-6}); m=max(1,round((s1-s0)*q/.12)) if s0>=foot else 1
            f=[add(s0+(s1-s0)*j/m,0.) for j in range(m)]+[add(s1,x) for x in hi]+([add(s1-b*1.3,w)] if i<n-1 else [])+[add(s0+b*1.3,w)]+[add(s0,x) for x in lo[::-1][:-1]]
            polys.append(f if side<0 else f[::-1])
    N=len(P); O,U_,NN=G_; v=[O+U_*x+NN*d+V(0,0,z) for d in (FR,BK) for x,z in P]; e={(a,b_) for f in polys for a,b_ in zip(f,f[1:]+f[:1])}
    f=[list(p) for p in polys]+[[x+N for x in p[::-1]] for p in polys]+[[b_,a,a+N,b_+N] for a,b_ in sorted(e) if (b_,a) not in e]
    o=nm(h.solid(v,f,col or ARCHC),'arch stone'); h._volume(o); inner=[w<.01 for t,w in info]*2; o['ink']=[1.]*len(v)
    def uv(p,fn):
        t,w=info[int(((o['v']-p)**2).sum(1).argmin())%N]; return (cell_ or (lambda u,v:cell(ACELL,u,v)))(t,.37+w if abs(fn@NN)>.7 else .37-(FR+p[1]) if w<.01 else .37+w-.03)
    o['field']=uv; return o
def house():
    h=Stone(12); roof(h); cuts=[]
    P=lambda dz:[(-W,-2.),(0,-2.),(0,zt(W/2)-.085),(XR,AP-.085-dz),(-W,zt(W/2)-.085)]; ys=(0.,L/2,L); v=[(x,y,z) for y in ys for x,z in P(.0 if y==0 else .26 if y<L else .10)]
    body=h.solid(v,[tuple(range(5)),tuple(range(10,15))[::-1]]+[(5*i+j,5*i+(j+1)%5,5*i+5+(j+1)%5,5*i+5+j) for i in range(2) for j in (0,1,4)]+[(2,3,8),(2,8,7),(4,8,3),(4,9,8),(12,8,13),(12,7,8),(14,13,8),(14,8,9)],WALL); h._volume(body); nm(body,'wall')
    window(h,G_,-6.10,-5.33,1.80,2.75,cuts,(-6.25,-5.16,2.755,3.02),(-6.30,-5.22,1.52,1.79),(-6.40,-6.28,-6.40),(-5.00,-5.12,-5.00)); window(h,G_,-3.93,-3.24,4.0,4.77,cuts,(-4.08,-3.05,4.775,5.0),(-4.10,-3.06,3.78,3.99),(-4.20,-4.08,-4.20),(-2.90,-3.0,-2.90),2)
    window(h,R_,2.27,3.62,1.44,2.585,cuts,(1.94,3.90,2.59,2.89),(2.03,3.93,1.18,1.43),(1.72,1.91,1.72),(4.17,3.98,4.15)); window(h,R_,6.91,8.24,1.41,2.575,cuts,(6.57,8.54,2.58,2.87),(6.61,8.56,1.14,1.40),(6.32,6.57,6.32),(8.77,8.58,8.77))
    # sides that the picture does not show
    for pl,a in ((L_,2.4),(L_,7.0),(B_,-5.9),(B_,-2.2)): window(h,pl,a,a+1.05,1.44,2.55,cuts,(a-.2,a+1.25,2.555,2.83),(a-.2,a+1.25,1.18,1.43),(),(),2)
    arch(h,cuts); body['field']=lambda p,fn:cell(HCELL,p[1]-1.5,p[2]); h.carve(body,cuts); nm(body,'wall'); clean(body)
    R=[]
    for x,N,s in ((0.,(1,0,0),-1),(-W,(-1,0,0),1)):
        for y,M,t in ((0.,(0,-1,0),1),(L,(0,1,0),-1)): R+=[(M,0,x,s,-2.,3.88,0,None),(N,1,y,t,-2.,3.88,1,None)]
    fields(body,R,lambda n,z:GABLE if n[1]<-.9 else 'ffffff'); body['q']=lambda p:p[2]>zt(abs(p[0]-XR))-.3 or -4.61>p[0]>-5.3 and p[1]>.2 or min(abs(p[0]),abs(p[0]+W))<.002 and min(abs(p[1]),abs(p[1]-L))<.002
    for P in ([(-4.36,.32),(-4.40,-.24),(-3.33,-.27),(-3.30,.32)],[(-3.285,.32),(-3.31,-.20),(-1.88,-.24),(-1.90,.32)]): nm(h.hull([(x,y,z) for x,y in P for z in (-.3,.055)],'paint:#857c70'),'step')
    chimney(h); marks(h); return h
CH=(-2.89,-1.93,6.77,8.24)
def chimney(h):
    lo=(-3.10,-1.88,6.73,8.72); q=lambda z:[float(np.interp(z,[5.,7.4],[a,b])) for a,b in zip(lo,CH)]; v=[]; m=20; slope=lambda x:zt(x-XR)-.10
    def ring(z):
        x0,x1,y0,y1=q(z); C=[(x0,y0),(x1,y0),(x1,y1),(x0,y1)]; return [(C[i][0]*(1-t)+C[(i+1)%4][0]*t,C[i][1]*(1-t)+C[(i+1)%4][1]*t,z) for i in range(4) for t in (0,.17,.42,.72,.86)]
    v+=ring(4.4); base=ring(5.4); up=[.40,.30,.42,.30,.36,.42,.34,.40,.33,.40,.40,.33,.40,.32,.38,.34,.40,.34,.38,.36]; v+=[ring(slope(b[0])+k)[i] for i,(b,k) in enumerate(zip(base,up))]; v+=ring(7.66)
    f=[tuple(range(m)),tuple(range(2*m,3*m))]+[(m*i+j,m*i+(j+1)%m,m*i+m+(j+1)%m,m*i+m+j) for i in range(2) for j in range(m)]; A='wall:#ffffff@4.40'
    o=h.solid(v,f,[MORTAR,A]+[MORTAR]*m+[A]*m); h._volume(o); nm(o,'chimney'); x0,x1,y0,y1=CH; D='paint:#6b6762'
    for pl,a,b in (((V(0,y0,0),V(1,0,0),V(0,-1,0)),-2.63,-2.19),((V(x1,0,0),V(0,1,0),V(1,0,0)),7.17,7.84)): h.carve(o,[plate(h,pl,[(a,7.31),(b,7.31),(b,7.60),(a,7.60)],-2.2,.4,D)])
    nm(o,'chimney'); o['c']=['wall:#%s@4.40'%GABLE if c.startswith('wall') and o['v'][g].mean(0)[1]<6.80 and np.ptp(o['v'][g][:,0])>.02 else c for g,c in zip(o['f'],o['c'])]
    X=(-2.95,-2.38,-1.82); Y=(6.66,7.46,8.28)
    for i in range(2):
        for j in range(2): e=h.u(-.012,.012); nm(h.box((X[i]+.004,Y[j]+.004,7.615),(X[i+1]-.004,Y[j+1]-.004,7.96+e),GRAN[(i+j*2)%4]),'cap')
MARKS=[ # name, place, turn (degrees), size (along, out from the wall, up), what is drawn there
 ('bell',(-.12,-1.85,0),-20,(1.35,1.35,2.35),'gold-coloured bell 1.35 high on one rough block of stone 1.0 high'),
 ('crate_1',(-7.95,-.05,0),0,(1.35,1.1,.85),'open crate, dark metal bars stand in it, 1.3 high with them; just past the corner, partly behind it'),
 ('crate_2',(-5.95,-.55,0),0,(1.1,.75,.55),'small open crate with copper bars'),
 ('ingots_copper',(1.25,.15,0),90,(1.9,1.0,.85),'copper ingots in three layers'),
 ('ingots_bronze',(1.05,2.95,0),90,(1.7,1.0,.85),'brown ingots in four layers'),
 ('ingots_iron',(4.05,-.5,0),90,(1.6,1.0,.55),'four dark ingots'),('ingots_brass',(4.2,.95,0),90,(1.4,.9,.50),'three yellow ingots'),
 ('anvil',(1.8,5.1,0),90,(1.6,.55,.95),'anvil, its horn towards the door side'),
 ('crate_3',(1.35,8.4,0),90,(1.3,.9,.70),'open crate with grey stones'),
 ('trough',(4.2,4.5,0),90,(1.9,1.1,.65),'stone water trough'),
 ('fire',(-4.93,2.42,1.31),0,(.4,.5,.40),'middle of the ember bed on the hearth: effects sets its moving flame here, the house has none'),
 ('smoke',((CH[0]+CH[1])/2,(CH[2]+CH[3])/2,7.45),0,(.9,1.4,0),'smoke leaves through the four openings under the cap')]
def marks(h):
    for n,p,t,_,_ in MARKS: h.mark(n,p,math.radians(t))
def house_far():
    h=Stone(3); h.flat=True; ys=(Y0,L/2,Y1); w=h.prism([(-W,-2.),(0,-2.),(0,zt(W/2)),(XR,AP-.2),(-W,zt(W/2))],'y',0,L,WALL_FAR); w['c']=['wall:#'+GABLE if w['v'][q][:,1].max()<.01 else c for q,c in zip(w['f'],w['c'])]
    v=[(XR+x,y,zt(abs(x))+q-sag(y)*(1-abs(x)/3.9)) for y in ys for x,q in ((EAVE+.05,.12),(0,.22),(-EAVE-.05,.12),(-EAVE-.05,-.13),(0,-.1),(EAVE+.05,-.13))]; F=[(0,1,2,3,4,5),tuple(range(12,18))[::-1]]+[(6*i+j,6*i+(j+1)%6,6*i+6+(j+1)%6,6*i+6+j) for i in range(2) for j in range(6)]; o=h.solid(v,F,[OAKL]*2+['roof:#ad9792','roof:#ad9792',OAKL,OAKD,OAKD,OAKL]*2); h._volume(o); o['far_uv']=FARSPOT
    x0,x1,y0,y1=CH; o=h.hull([(x,y,z) for (a,b,c,d),z in (((-3.10,-1.88,6.73,8.72),4.6),(CH,7.64)) for x in (a,b) for y in (c,d)],WALL_FAR); h.box((-2.95,6.66,7.61),(-1.82,8.28,7.96),GRAN[0])
    bx(h,(V(0,y0,0),V(1,0,0),V(0,-1,0)),-2.63,-2.19,-.1,.02,7.31,7.60,DARK); bx(h,(V(x1,0,0),V(0,1,0),V(1,0,0)),7.17,7.84,-.1,.02,7.31,7.60,DARK)
    A=lambda R,n:[(AC+R*math.cos(t),AZ+R*math.sin(t)) for t in np.linspace(0,math.pi,n)]; plate(h,G_,[(AC-1.69,-.1),(AC+1.71,-.1)]+A(1.64,7),-.1,.05,'paint:#7f7b74'); plate(h,G_,[(AC-AR,-.05),(AC+AR,-.05)]+A(AR,7),-.05,.07,'paint:#886450'); bx(h,G_,-3.0,-2.1,.0,.09,.3,1.9,'paint:#9a6e58')
    for pl,a,b,z0,z1 in ((G_,-6.10,-5.33,1.8,2.75),(G_,-3.93,-3.24,4.0,4.77),(R_,2.27,3.62,1.44,2.585),(R_,6.91,8.24,1.41,2.575),(L_,2.4,3.45,1.44,2.55),(L_,7.0,8.05,1.44,2.55),(B_,-5.9,-4.85,1.44,2.55),(B_,-2.2,-1.15,1.44,2.55)): bx(h,pl,a-.25,b+.25,-.1,.05,z0-.25,z1+.27,GRAN[2]); bx(h,pl,a,b,-.05,.07,z0,z1,FARPANE)
    return h
J=lambda a,*b:{tuple(sorted((a,q))) for q in b}
JOINED=(J('wall','boards','rafter','purlin','window','grille','lintel','sill','jamb','arch stone','step','chimney','hearth','fire','embers','verge')|J('boards','tile','eave tiles','verge','eave board','rafter','purlin','chimney')|J('eave tiles','tile','verge','eave board')|J('tile','verge','ridge bed','chimney','ridge tile')
 |J('eave board','rafter')|J('ridge tile','ridge bed','ridge tile','verge','boards')|J('verge','purlin')|J('iron','door','iron','wall','arch stone')|J('window','window','jamb','lintel','sill')|J('grille','grille','lintel','sill','jamb')|J('hearth','hearth','embers','glow','iron')|J('embers','embers')|J('glow','glow','wall','embers')|J('floor','wall','step','arch stone','embers','hearth','door')|J('arch stone','step')|J('cap','chimney'))
J_=J('jamb','window','lintel','sill','wall')|J('grille','window','lintel','sill')|J('lintel','window')|J('sill','window')|J('tile','boards','tile','verge','ridge tile')|J('arch stone','door','wall','step')|J('chimney','wall','boards','tile','cap','chimney')|J('door','step','iron','wall','door')|J('purlin','wall','boards','verge')|J('window','wall')
JOINED|=J_
from ladle_row import KIND,small
BUILD=dict(ladle_house=(house,house_far,ORIGIN)); BUILD.update({k:(lambda k=k,i=i:small(k,False,40+i),lambda k=k:small(k,True),(0,0,0)) for i,k in enumerate(KIND)})
