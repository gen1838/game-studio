# The potter's house of Shrug after project/kitewake/new-designs/house-shrug-gemini.jpg.
# Z up, near front corner at (0,0,0), door gable on y=0 (house runs to x=-W), long wall on x=0 (runs to y=L).
import sys,os,math,numpy as np
sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','harbour-house'))
import parts; from parts import *
parts.PICTURES=os.path.dirname(os.path.abspath(__file__))
W,L=6.17,9.04; XR=-W/2; ORIGIN=(XR,L/2,0.); Y0,Y1=-.34,9.87; AP,S=5.33,.633; EAVE=3.42; C_,S_=1/math.hypot(1,S),S/math.hypot(1,S)
zt=lambda d:AP-S*d
OAK='paint:#8a6d51'; OAKL='paint:#a5825f'; OAKD='paint:#6f5540'; PALE='paint:#dcb894'; LIP='roof:#b98d80'; BED='paint:#8d7560'; COPPER='paint:#a8644a'; GREY='paint:#7f8078'; IRONS='paint:#565650'; SILL='paint:#cdb698'; DARK='paint:#5b4336'; PANE='paint:#4d5155'; STEPS='paint:#a59a8e'; ARCH='wall:#f3dfd2'
TILES=['roof:#ffffff','roof:#f7ece6','roof:#fff6ea','roof:#eedcd4']
def sag(y): return .12*math.sin(math.pi*min(1,max(0,(y-Y0)/(Y1-Y0))))
def drop(o): 
    for p in o['v']: p[2]-=sag(p[1])*max(0,1-abs(p[0]-XR)/3.5)
    return o
def nm(o,name): o['name']=name; return o
def on(g,d,y,h): return V(XR+g*(d+h*S_),y,zt(d)+h*C_) # on the roof: side, distance from the ridge, along, height over the boards
def soft_tile(g,yc,w):
    up=V(g*S_,0,C_); down=V(g*C_,0,-S_)
    def n(p,fn):
        if abs(fn@down)>.55 or fn@up<-.5: return fn
        t=(p[1]-yc)/w; return V(0,1,0)*t*1.15+up*max(.25,1.05-abs(t)*.75)
    return n
def cover(h,g,yc,d0,e,n,tones,w=.205,hh=.15,rise=.0):
    """one column of overlapping half-round tiles from the ridge down, closed below. The lower end of each lies on the next"""
    v=[];f=[];c=[]
    add=lambda p:(v.append(p),len(v)-1)[1]; j=lambda a:h.u(-a,a)
    base=[(add(on(g,d0,yc-w,-.03)),add(on(g,d0,yc+w,-.03)))]; prev=None
    for r in range(n):
        a=d0+r*e; b=a+e+.035; k=j(.012); q=j(.012)
        A=[add(on(g,a,yc+s*w*.42+k,hh*.62)) for s in (-1,1)]; B=[add(on(g,b,yc+s*w*.56+q,hh+.045+j(.008))) for s in (-1,1)]
        if prev: f+=[(prev[0],prev[1],A[1],A[0])]; c+=[LIP]
        else: f+=[(base[0][0],A[0],A[1],base[0][1])]; c+=[tones[r]]
        lo=base[-1]; new=(add(on(g,b-.01,yc-w,-.03)),add(on(g,b-.01,yc+w,-.03)))
        if prev: f+=[(lo[0],prev[0],A[0]),(lo[1],A[1],prev[1])]; c+=[LIP]*2
        f+=[(A[0],A[1],B[1],B[0]),(lo[0],A[0],B[0],new[0]),(lo[1],new[1],B[1],A[1]),(lo[0],new[0],new[1],lo[1])]; c+=[tones[r]]*3+[DARK]; base.append(new); prev=B
    f+=[(base[-1][0],prev[0],prev[1],base[-1][1])]; c+=[LIP]
    o=h.solid(v,f,c,soft_tile(g,yc,w)); h._volume(o); return o
def eave_row(h,g,ys,d0,d1,tones,w=.205,hh=.15,th=.05):
    """the lowest row in one piece, so that its end is one wave"""
    top=[];bot=[];back=[];tn=[]; P=[]
    pitch=ys[1]-ys[0]
    for i,y in enumerate(ys):
        P+=[(y-w,.0,i),(y-w*.56,1.,i),(y+w*.56,1.,i),(y+w,.0,i)]
        if i<len(ys)-1: P+=[(y+pitch/2,-.38,i)]
    k=len(P); q=[h.u(-.012,.012) for _ in P]
    v=[on(g,d0,y if a<1 else ys[i]+(y-ys[i])*.75,max(-.02,a*hh*.62)) for y,a,i in P]+[on(g,d1+q[j]*(a>0),y,a*(hh+.045)+.02) for j,(y,a,i) in enumerate(P)]+[on(g,d1-.012,y+(.02 if y<ys[i] else -.02)*(a>0),a*(hh+.045)+.02-th) for y,a,i in P]
    n=len(v); v+=[on(g,d0+.03,P[0][0],-.045),on(g,d0+.03,P[-1][0],-.045)]; f=[];c=[]
    m=k//2
    for j in range(k-1):
        t=tones[P[j][2]] if P[j][1]>0 or P[j+1][1]>0 else LIP
        f+=[(j,j+1,k+j+1,k+j),(k+j,k+j+1,2*k+j+1,2*k+j)]; c+=[t,LIP]; f+=[(2*k+j,2*k+j+1,n if j<m else n+1)]; c+=[DARK]
    f+=[(2*k+m,n+1,n)]; c+=[DARK]; f+=[tuple(range(k))[::-1]+(n,n+1)]; c+=[DARK]; f+=[(0,k,2*k,n),(k-1,n+1,3*k-1,2*k-1)]; c+=[LIP]*2
    up=V(g*S_,0,C_); down=V(g*C_,0,-S_)
    def nn(p,fn):
        if abs(fn@down)>.55 or fn@up<0: return fn
        i=int(np.argmin([abs(p[1]-y) for y in ys])); t=(p[1]-ys[i])/w; return up if abs(t)>1.1 else V(0,1,0)*t*1.15+up*max(.25,1.05-abs(t)*.75)
    o=h.solid(v,f,c,nn); h._volume(o); return o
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
    ys=[-.125+i*.5755 for i in range(18)]; d0=.13; e=.376
    for g in (1,-1):
        # boards under the tiles
        st=np.linspace(Y0+.06,Y1-.06,7); v=[on(g,d,y,q) for y in st for d,q in ((0.,0.),(3.44,0.),(3.44,-.09),(0.,-.09))]; 
        for i in range(0,len(v),4): v[i][0]=v[i+3][0]=XR+g*.004
        f=[(0,1,2,3),tuple(range(24,28))[::-1]]+[(4*i+j,4*i+(j+1)%4,4*i+4+(j+1)%4,4*i+4+j) for i in range(6) for j in range(4)]; o=h.solid(v,f,[OAKD]*2+[LIP,OAKD,OAKD,OAKD]*6); h._volume(o); nm(drop(o),'boards')
        for i,y in enumerate(ys): nm(drop(cover(h,g,y,d0,e,8,[tone(h,g,i,r) for r in range(8)])),'tile')
        nm(drop(eave_row(h,g,ys,d0+8*e,3.545,[tone(h,g,i,8) for i in range(18)])),'eave tiles')
        # verge boards and the board under the eave
        for y in (Y0,Y1-.07):
            a,b=0.,EAVE; P=[(XR+g*x,z) for x,z in ((a+.004,zt(a)-.19),(b,zt(b)-.17),(b+.03,zt(b)-.01),(a+.004,zt(a)+.02))]; nm(h.prism(P,'y',y,y+.07,OAKL),'verge')
        nm(h.box((XR+g*(EAVE-.035),Y0+.075,zt(EAVE)-.17),(XR+g*(EAVE+.03),Y1-.075,zt(EAVE)-.035),OAKL),'eave board')
        nm(drop(h.prism([(XR+g*a,z) for a,z in ((.03,AP-.0),(.30,zt(.30)+.02),(.24,zt(.24)+.17),(.03,AP+.17))],'y',Y0+.09,(Y0+Y1)/2,BED)),'ridge bed'); nm(drop(h.prism([(XR+g*a,z) for a,z in ((.03,AP-.0),(.30,zt(.30)+.02),(.24,zt(.24)+.17),(.03,AP+.17))],'y',(Y0+Y1)/2,Y1-.09,BED)),'ridge bed')
    n=14; q=(Y1-Y0+.04)/n
    for i in range(n):
        y=Y0-.02+q*i; t=[TILES[0],TILES[2],TILES[1]][i%3]; nm(drop(half_tube(h,(XR+h.u(-.01,.01),y,AP+.045),(XR,min(y+q+.07,Y1),AP+.03),.235,.205,t,BED if i==0 else LIP)),'ridge tile')
    # timbers below: rafters on the long sides, round purlins in the gables
    for g in (1,-1):
        for y in (.51,1.71,2.93,4.15,5.37,6.59,7.81,9.03-.12): x=lambda d,z:(XR+g*d,z); nm(h.prism([x(2.85,zt(2.85)-.29),x(3.36,zt(3.36)-.29),x(3.39,zt(3.39)-.12),x(2.85,zt(2.85)-.12)],'y',y-.085,y+.085,OAK),'rafter')
    for ya,yb in ((-.36+.05,.25),(L-.25,Y1-.03-.05)):
        for g,d in ((1,1.13),(1,1.87),(1,2.66),(-1,.78),(-1,1.48),(-1,2.16),(-1,2.84),(1,0.)):
            z=zt(d)-.10-.16-(.05 if d==0 else 0); o=h.beam((XR+g*d,ya,z),(XR+g*d,yb,z),.27,.27,OAK,sides=7); nm(o,'purlin')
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
    bx(h,pl,a-.03,b+.03,-DEEP-.05,-DEEP+.05,z0-.03,z1+.03,OAK,name); nx,nz=grid; du=(b-a-w*(nx+1))/nx; dz=(z1-z0-w*(nz+1))/nz
    for i in range(nx):
        for j in range(nz): u=a+w+i*(du+w); z=z0+w+j*(dz+w); bx(h,pl,u,u+du,-DEEP+.0,-DEEP+.058,z,z+dz,PANE,name)
    k=h.u(-.015,.015); plate(h,pl,[(a-lint[0],z1+.0+k),(b+lint[1],z1-.0-k),(b+lint[1]-.01,z1+.19-k),(a-lint[0]+.015,z1+.19+k)],-.08,.10,OAKL,'lintel')
    plate(h,pl,[(a-sill[0],z0-.17),(b+sill[1],z0-.17),(b+sill[1]+.01,z0-.0),(a-sill[0]-.01,z0+.005)],-.08,.15,SILL,'sill')
def shutter(h,pl,a,b,z0,z1,flip):
    n=3; w=(b-a)/n
    for i in range(n): t=h.u(-.025,.025); bx(h,pl,a+w*i+.004,a+w*(i+1)-.004,.03,.075,z0+t,z1+t,OAKL if i%2 else OAK,'shutter')
    for z in (z0+.16,z1-.28): bx(h,pl,a+.03,b-.03,.06,.115,z,z+.12,OAKL,'shutter')
    p,q=(a+.08,b-.08) if flip else (b-.08,a+.08); O,U_,N=pl; o=h.beam(O+U_*p+N*.085+V(0,0,z0+.285),O+U_*q+N*.085+V(0,0,z1-.285),.09,.045,OAKL,up=tuple(N)); nm(o,'shutter')
def house():
    h=House(11); roof(h)
    P=lambda dz:[(-W,-2.),(0,-2.),(0,zt(W/2)-.05),(XR,AP-.05-dz),(-W,zt(W/2)-.05)]; ys=(0.,L/2,L); v=[(x,y,z) for y in ys for x,z in P(0 if y in (0.,L) else .10)]
    body=h.solid(v,[tuple(range(5)),tuple(range(10,15))[::-1]]+[(5*i+j,5*i+(j+1)%5,5*i+5+(j+1)%5,5*i+5+j) for i in range(2) for j in range(5)],WALL); h._volume(body); nm(body,'wall'); body['q']=lambda p:p[2]>zt(abs(p[0]-XR))-.3; cuts=[]
    # door: an arched niche, planks behind it, arch stones flush with the plaster
    c,r,zs=-3.115,.685,1.74; arc=lambda R,n:[(c+R*math.cos(t),zs+R*math.sin(t)) for t in np.linspace(0,math.pi,n)]
    q=plate(h,G_,[(c-r,.02)]+[(c+r,.02)]+arc(r,9),-.30,.3,WALL); cuts.append(q)
    n=5; x0,x1=c-r-.03,c+r+.03; w=(x1-x0)/n; top=lambda x:zs+math.sqrt(max(.0,(r+.04)**2-(x-c)**2))
    for i in range(n):
        a,b=x0+w*i+.004,x0+w*(i+1)-.004; m=[a,(a+b)/2,b]; o=plate(h,G_,[(a,-.05),(b,-.05)]+[(x,top(x)) for x in m[::-1]],-.36,-.255+.012*(i%2),OAK if i%2 else OAKD,'door')
    for z in (.38,1.70): bx(h,G_,c-r+.03,c+.30,-.27,-.205,z,z+.10,IRONS,'iron')
    ring=[(c+.42+.0,-.0)]; o=h.tube([V(c+.43+.055*math.cos(t),.215,1.02+.10*math.sin(t)) for t in np.linspace(math.pi/2,2.5*math.pi,8)],.018,IRONS,4); nm(o,'iron'); bx(h,G_,c+.39,c+.47,-.27,-.20,1.09,1.19,IRONS,'iron')
    for i in range(5):
        a0,a1=math.radians(24+i*26.6),math.radians(24+(i+1)*26.6-1.6); R=[(c+k*math.cos(t),zs+k*math.sin(t)) for k,t in ((.70,a0),(.985,a0),(1.0,(a0+a1)/2),(.985,a1),(.70,a1),(.70,(a0+a1)/2))]; plate(h,G_,R,-.08,.018,ARCH,'arch stone')
    nm(h.hull([(x+h.u(-.02,.02),y,z) for x,y in ((-3.82,.25),(-3.86,-.55),(-3.70,-.62),(-2.36,-.66),(-2.20,-.55),(-2.24,.25)) for z in (-.3,.06)],STEPS),'step')
    window(h,G_,-5.40,-4.60,1.46,2.30,cuts,(2,2),(.13,.18)); window(h,G_,-3.45,-2.75,3.38,4.03,cuts,(1,1),(.13,.15))
    window(h,R_,2.02,3.31,1.09,2.27,cuts,(2,3),(.25,.17),(.08,.13)); shutter(h,R_,1.31,2.0,1.02,2.22,True); shutter(h,R_,3.34,4.05,1.04,2.24,False)
    # sides that the picture does not show: plain, from the same pieces
    window(h,L_,2.0,2.9,1.2,2.2,cuts,(2,2)); window(h,L_,6.0,6.9,1.2,2.2,cuts,(2,2)); window(h,B_,-3.45,-2.75,3.38,4.03,cuts,(1,1)); window(h,B_,-2.2,-1.2,1.2,2.25,cuts,(2,2))
    h.carve(body,cuts)
    # masonry bench for pumpkins, bare stones
    nm(h.hull([(x,y,z) for x,y in ((-.08,1.05),(.78,1.05),(.78,4.08),(-.08,4.08)) for z in (-2.,.40)]+[(x,y,.50) for x,y in ((-.08,1.08),(.70,1.12),(.70,4.0),(-.08,4.05))],WALL),'bench')
    for u0,u1,z0,z1 in ((1.10,1.52,.14,.42),(3.72,4.02,.16,.40)): nm(h.slab((.78,0,0),(0,1,0),(1,0,0),u0,u1,z0,z1,.02,PALE),'bare stone')
    nm(h.corner((0,0,0),(-1,0,0),(0,1,0),.34,.42,.30,.86,.02,PALE,.12),'bare stone'); nm(h.slab((0,0,0),(1,0,0),(0,-1,0),-4.18,-3.86,.74,1.36,.016,PALE,.12),'bare stone')
    chimney(h); pipes(h); marks(h); return h
def chimney(h):
    x0,x1,y0,y1=-2.62,-1.64,5.70,6.92; st=[]
    for z,a in ((4.0,.17),(4.45,.13),(5.35,.045),(5.95,.0),(6.78,-.015)): st.append([(x0-a*.8,y0-a,z),(x1+a,y0-a,z),(x1+a,y1+a,z),(x0-a*.8,y1+a,z)])
    xm=(x0+x1)/2; v=[p for s in st for p in s]+[(xm,y0+.015,7.02),(xm,y1-.015,7.02)]; n=len(st); t=4*(n-1); f=[(0,1,2,3)]+[(4*i+j,4*i+(j+1)%4,4*i+4+(j+1)%4,4*i+4+j) for i in range(n-1) for j in range(4)]+[(t,t+1,4*n),(t+2,t+3,4*n+1),(t+1,t+2,4*n+1,4*n),(t+3,t,4*n,4*n+1)]
    o=h.solid(v,f,WALL); h._volume(o); nm(o,'chimney'); ym=(y0+y1)/2; a=h.box((xm-.17,y0-.3,6.24),(xm+.17,y1+.3,6.62),DARK); b=h.box((x0-.3,ym-.20,6.24),(x1+.3,ym+.20,6.62),DARK); h.carve(o,[a]); h.carve(o,[b])
    # pale mortar round the foot
    z=lambda x:zt(abs(x-XR))
    for P,c in (([(x1+.10,y0-.13),(x1-.32,y0-.13),(x1-.36,y0-.02),(x1+.02,y0-.02)],PALE),): pass
    k=[(x0-.13,y0-.175),(x1+.17,y0-.175),(x1+.17,y1+.175),(x0-.13,y1+.175)]; top=(.55,.62,.30,.30); nm(h.hull([(x,y,3.95) for x,y in k]+[(x+(.04 if x<xm else -.05),y+(.05 if y<ym else -.05),z(x)+t) for (x,y),t in zip(k,(.26,.48,.36,.26))],PALE),'chimney foot')
    nm(h.slab((0,y0-.02,0),(1,0,0),(0,-1,0),-2.63,-2.36,5.78,6.0,.02,ARCH),'bare stone')
    # its little tiled roof
    sl=.86; cz=7.06; nx,nz=sl/math.hypot(1,sl),1/math.hypot(1,sl)
    for g in (1,-1):
        P=[(xm+g*a,cz-sl*a+q) for a,q in ((.004,-.02),(.62,-.02),(.62,.05),(.004,.05))]; nm(h.prism(P,'y',y0-.10,y1+.10,LIP),'chimney boards')
        for i in range(4):
            y=y0+.06+i*(y1-y0-.12)/3; nm(half_tube(h,(xm+g*.70,y,cz-sl*.70+.05),(xm+g*.03,y,cz-sl*.03+.04),.175,.14,TILES[(i+(g>0))%3],LIP,3,V(g*nx,0,nz)),'chimney tile')
    for i in range(3): q=(y1-y0+.26)/3; y=y0-.13+q*i; nm(half_tube(h,(xm,y,cz+.10),(xm,y+q+(.05 if i<2 else 0),cz+.085),.155,.13,TILES[i%3],BED if i==0 else LIP,4),'chimney tile')
def pipes(h):
    # copper: from under the eave down the long wall, round the corner, tap in the gable
    def bend(P,r,n=2):
        out=[V(*P[0])]
        for a,b,c in zip(P,P[1:],P[2:]):
            a,b,c=V(*a),V(*b),V(*c); u=(a-b)/np.linalg.norm(a-b); w=(c-b)/np.linalg.norm(c-b)
            for t in np.linspace(0,1,n+1): out.append(b+u*r*(1-t)**2+w*r*t**2)
        return out+[V(*P[-1])]
    x=.13; nm(h.tube(bend([(x,.83,3.02),(x,.83,1.74),(x,-.14,1.70),(-.30,-.14,1.68),(-.30,-.14,1.38)],.13),.058,COPPER,6),'copper pipe')
    for z in (2.38,1.90): bx(h,R_,.745,.915,-.03,.205,z,z+.05,COPPER,'pipe clip')
    bx(h,R_,.33,.38,-.03,.205,1.635,1.80,COPPER,'pipe clip'); bx(h,G_,-.37,-.23,.06,.22,1.33,1.40,COPPER,'tap')
    # grey gutter under the left eave, bent pipe into the barrel
    gx=-W-.50; nm(h.tube([(gx,-.42,2.86),(gx,L+.70,2.84)],.115,GREY,7),'gutter')
    nm(h.tube(bend([(gx,-.10,2.86),(gx,-.10,2.62),(gx+.36,-.02,2.40),(gx+.36,-.02,1.42),(gx+.02,-.12,1.20),(gx+.02,-.12,.93)],.12),.075,GREY,6),'down pipe')
    for z in (2.18,1.52): nm(h.box((gx+.27,-.115,z),(gx+.45+.2,.075,z+.06),GREY),'pipe clip')
def marks(h):
    M=h.mark; M('barrel',(-W-.50,-.12,0)); M('bench_left',(-5.35,-.42,0)); M('bench_right',(-1.45,-.45,0)); M('shelf_gable_1',(-1.09,0,1.90)); M('shelf_gable_2',(-1.09,0,1.20))
    for i,z in enumerate((1.95,1.27,.54)): M('shelf_long_%d'%(i+1),(0,6.42,z),math.pi/2)
    M('pumpkins',(.38,2.6,.50),math.pi/2); M('smoke',(-2.13,6.31,6.95))
if __name__=='__main__': pass
JOINED=set()
BUILD=dict(shrug_house=(house,None,ORIGIN))
