# Halfloaf's bell tower after project/kitewake/new-designs/halfloaf-bell-tower.jpeg. Heights as drawn; tower and arches grown so that the bell, 5.4 m wide, passes.
# Origin on the ground under the middle of the bell, front (door) -Y, hammer's ledge +X, the bell leaves through the back arch +Y on the rail.
# Bell, runner, hammer and boiler are props'. Measurements agreed with them: ledge and bell floor 4.8, arches 7.0 wide in the clear, rail from 12.9 to 13.8.
from plaster import *
from tower_picture import CELLS,D as DOTS
A_,R0,LEDGE,SPRING,TOP=5.2,3.5,4.8,13.4,18.9 # half width outside, half opening, ledge, springing, top of the wall
EAVE,SL,EZ=6.55,.87,18.95; AP=EZ+SL*EAVE; DC,DR,DZ=-.1,1.4,2.2 # roof: half width, slope, height of the boards at the eave; door: middle, half width, springing
SIDES=[math.pi/2*i for i in range(4)] # -Y, +X, +Y, -X
def side(i): a=SIDES[i]; return V(round(math.sin(a)),-round(math.cos(a)),0),V(round(math.cos(a)),round(math.sin(a)),0) # outwards, along
W='worn:#ffffff@f'; WARM='worn:#fff8ee@f'; BEAMC='wall:#ffffff@t'; IRON='paint:#6a6866'; ROOM='paint:#6e6257'; DARKF='paint:#5c5046'
def cell(n,u,z): x,y,w,h=CELLS[n]; return ((x+min(w-.03,max(.03,u))*DOTS)/1024,(y+min(h-.03,max(.03,z))*DOTS)/1024)
def picture(o,n,z0,at): # at(point): how far along the cell. Faces that look up or down take a plain place
    def f(p,fn): u=at(p,fn); return cell(n,u,p[2]-z0)
    o['field']=f; return o
def along(p,fn,c=(0,0),w=1.): return (p[1]-c[1] if abs(fn[0])>abs(fn[1]) else p[0]-c[0])+w/2
def quiet(o): o['q']=lambda p:True; return o
def upper(h,far=False):
    """pillars and arches in one body: every side a plate with an arch, mitred at the corners"""
    n=6 if far else 16; v=[]; ids={}; f=[]; c=[]; F=[]
    def add(p):
        k=tuple(np.round(p,4))
        if k not in ids: ids[k]=len(v); v.append(p)
        return ids[k]
    def face(P,col,kind): f.append([add(p) for p in P]); c.append(col); F.append(kind)
    arc=[(R0*math.cos(t),SPRING+R0*math.sin(t)) for t in np.linspace(0,math.pi,n+1)]
    for i in range(4):
        N,U=side(i); o=lambda u,z,q=A_:tuple(N*q+U*u+V(0,0,z))
        for q in (A_,R0):
            for s in (-1,1):
                if q==A_: face([o(s*R0,LEDGE),o(s*A_,LEDGE),o(s*A_,SPRING),o(s*R0,SPRING)],W,'p'); face([o(s*R0,SPRING),o(s*A_,SPRING),o(s*A_,TOP),o(s*R0,TOP)],'worn:#ffffff@u','u')
            for (a,za),(b,zb) in zip(arc,arc[1:]): face([o(a,za,q),o(b,zb,q),o(b,TOP,q),o(a,TOP,q)],'worn:#ffffff@u' if q==A_ else 'paint:#a08c74','u')
        for (a,za),(b,zb) in zip(arc,arc[1:]): face([o(a,za),o(b,zb),o(b,zb,R0),o(a,za,R0)],'paint:#b3a187','r'); face([o(a,TOP),o(b,TOP),o(b,TOP,R0),o(a,TOP,R0)],'paint:#6b523e','t')
        for s in (-1,1): face([o(s*R0,LEDGE),o(s*R0,SPRING),o(s*R0,SPRING,R0),o(s*R0,LEDGE,R0)],W,'i')
        N2,U2=side((i+1)%4); C=N*A_+U*A_; q=lambda a,b,z:tuple(N*a+U*b+V(0,0,z)); face([q(A_,A_,LEDGE),q(A_,R0,LEDGE),q(R0,R0,LEDGE),q(R0,A_,LEDGE)],DARKF,'t'); face([q(A_,A_,TOP),q(A_,R0,TOP),q(R0,R0,TOP),q(R0,A_,TOP)],DARKF,'t')
    b=h.solid(v,f,c); h._volume(b)
    def uv(p,fn):
        a=p[1] if abs(fn[0])>abs(fn[1]) else p[0]; d=p[0] if abs(fn[0])>abs(fn[1]) else p[1]
        if abs(d)>A_-.01: return cell('pil' if a>0 else 'pil2',abs(a)-R0,p[2]-LEDGE)
        return cell('pil2' if a>0 else 'pil',abs(a)-R0,p[2]-LEDGE)
    b['field']=uv; b['tall']=True; b['q']=lambda p:p[2]>TOP-.01 or abs(p[2]-SPRING)<.01 and max(abs(p[0]),abs(p[1]))>A_-.01 and min(abs(p[0]),abs(p[1]))>A_-.01; return nm(b,'wall')
class Tower(Plaster):
    def mesh(s,*a,**k): parts.FILES['worn']='tower.png'; return Plaster.mesh(s,*a,**k)
    def uv(s,c,p,fn,o):
        if s.flat and c[:4]=='worn': return cell('up',.05,.05)
        if c[-2:]=='@r': return cell('dark',(along(p,fn)-.5+3.75)*.42,p[2]*.64)
        if c[-2:]=='@u': return cell('up',along(p,fn)-.5+A_,p[2]-SPRING)
        return Plaster.uv(s,c,p,fn,o)
def block(h,x0,x1,y0,y1,z0,z1,n,at='rim',taper=0.,c=W,off=0.):
    """a big block whose sides show stones of the picture; taper: how much wider below"""
    P=[(x,y,z) for z,e in ((z0,taper),(z1,0.)) for x,y in ((x0-e,y0-e),(x1+e,y0-e),(x1+e,y1+e),(x0-e,y1+e))]; o=h.solid(P,[(3,2,1,0),(4,5,6,7)]+[(j,(j+1)%4,4+(j+1)%4,4+j) for j in range(4)],c); h._volume(o)
    def f(p,fn):
        if abs(fn[2])>.7: return cell(at,off+(p[0]-x0),.60+min(.45,(p[1]-y0)*.3)) if at=='rim' else cell('rim',off+p[0]-x0,.62+.42*(p[1]-y0)/(y1-y0))
        u=(p[1]-y0) if abs(fn[0])>abs(fn[1]) else (p[0]-x0); w=(y1-y0) if abs(fn[0])>abs(fn[1]) else (x1-x0)
        if at=='rim': return cell(at,off+u,(p[2]-z0)/(z1-z0)*.52)
        return cell(at,(u+taper)/(w+2*taper)*CELLS[at][2],p[2]-max(z0,0.))
    o['field']=f; return nm(o,n)
def ground(h,far=False):
    q=4.95; b=h.box((-q,-q,-3.),(q,q,4.30),W); b['field']=lambda p,fn:cell('low',along(p,fn)+3.0,p[2]); b['c']=['paint:#75604c' if b['v'][f][:,2].min()>4 else W for f in b['f']]; nm(b,'wall'); pl=G_(-q)
    if not far:
        A=lambda r,n:[(DC+r*math.cos(t),DZ+r*math.sin(t)) for t in np.linspace(0,math.pi,n)]; room=h.box((-3.3,-3.75,.03),(3.3,3.3,3.95),'worn:#ffffff@r'); room['c']=['paint:#8a7a68' if room['v'][f][:,2].max()<.1 else 'worn:#ffffff@r' for f in room['f']]
        h.carve(b,[room,plate(h,pl,[(DC-DR,.03),(DC+DR,.03)]+A(DR,13),-1.4,.4,'paint:#94836e','cut')]); clean(nm(b,'wall')); b['q']=lambda p:abs(abs(p[0])-q)<.01 and abs(abs(p[1])-q)<.01 or p[2]>3.9
    k=0
    for sx in (-1,1):
        for sy in (-1,1): # corner piers, wider below, on a plinth
            x0,x1=sorted((sx*3.45,sx*5.32)); y0,y1=sorted((sy*3.45,sy*5.32)); t=.0
            e=.17; P=[(sx*a,sy*b_,z) for z,a1 in ((-3. if far else .80,5.32+e*(1.8 if far else 1)),(4.32,5.32)) for a,b_ in ((3.35,3.35),(a1,3.35),(a1,a1),(3.35,a1))]; o=h.solid(P,[(3,2,1,0),(4,5,6,7)]+[(j,(j+1)%4,4+(j+1)%4,4+j) for j in range(4)],W if not far else 'paint:#b9a78c'); h._volume(o); n=('pier','pier2')[k%2]; w=CELLS[n][2]
            o['field']=lambda p,fn,n=n,w=w:cell(n,((abs(p[1]) if abs(fn[0])>abs(fn[1]) else abs(p[0]))-3.35)/2.14*w,(p[2]-.80)*1.24); nm(o,'pier'); k+=1
            if far: continue
            P=[(sx*a,sy*b_,z) for z,a1 in ((-3.,5.80),(.80,5.72),(.98,5.56)) for a,b_ in ((3.35,3.35),(a1,3.35),(a1,a1),(3.35,a1))]; o=h.hull(P,W if not far else 'paint:#b9a78c'); o['field']=lambda p,fn,k=k:cell('rim',k*2.3+((abs(p[1]) if abs(fn[0])>abs(fn[1]) else abs(p[0]))-3.2),max(.02,min(.50,p[2]*.52)) if abs(fn[2])<.6 else .8); nm(o,'plinth')
    if far: return
    for k in range(4): # floor of the bell room
        y=-3.47+1.735*k; o=h.box((-3.47,y,4.25),(3.47,y+1.735,4.76),W); o['field']=lambda p,fn,y=y:cell('plank',p[0]+3.5,(p[1]-y)/1.735*1.3); nm(o,'floor')
    r=np.random.default_rng(5); cols=['paint:#c9b799','paint:#bcaa8e','paint:#d1c1a5']; m=9
    for i in range(m): a,c=math.pi*i/m+.012,math.pi*(i+1)/m-.012; t=DR+(.40,.46)[i%2]+(.13 if i==m//2 else 0); quiet(plate(h,pl,[(DC+x*math.cos(e),DZ+x*math.sin(e)) for x,e in ((DR-.03,a),(t,a),(t,c),(DR-.03,c))],-.25,.10+(.04 if i==m//2 else 0),cols[(i*2)%3],'arch stone'))
    for s in (-1,1):
        z=[-.4,.50,1.02,1.54,1.92]
        for i,(z0,z1) in enumerate(zip(z,z[1:])): lo,hi=sorted((DC+s*(DR-.03),DC+s*(DR+(.36,.47)[i%2]))); quiet(bar(h,pl,lo,hi,-.25,.10,z0+.006,z1-.006,cols[(i+(s>0))%3],'arch stone'))
        lo,hi=sorted((DC+s*(DR-.10),DC+s*(DR+.54))); bar(h,pl,lo,hi,-.25,.17,1.93,2.19,cols[2],'arch stone')
    for P in ([(-1.35,-4.75),(-1.45,-5.75),(-.15,-5.85),(-.12,-4.75)],[(-.09,-4.75),(-.12,-5.85),(1.2,-5.7),(1.12,-4.75)]): nm(h.hull([(x,y,z) for x,y in P for z in (-.3,.06)],'paint:#b3a48d'),'step')
def ledge(h,far=False):
    """rim round the bell floor and the hammer's platform with its pier, brackets and ladder"""
    a,b,z0,z1=5.62,3.48,4.30,LEDGE
    if far:
        for i in range(4): N,U=side(i); p,q=N*b-U*a,N*a+U*(b if 1 else a); h.box((*np.minimum(p,q)[:2],z0),(*np.maximum(p,q)[:2],z1),'paint:#bfae93')
        h.box((5.5,-2.2,4.3),(10.4,2.2,4.8),'paint:#bfae93'); h.box((8.5,-1.8,-3.),(10.1,1.8,4.35),'paint:#b9a78c'); return
    for i in range(4): # long stones between the corner blocks
        N,U=side(i); p,q=N*b-U*3.42,N*(a-.08)+U*3.42; lo,hi=np.minimum(p,q),np.maximum(p,q); block(h,lo[0],hi[0],lo[1],hi[1],z0,z1,'rim',off=1.7*i)
        C=N*0+U*0
    for k,(sx,sy) in enumerate(((-1,-1),(1,-1),(1,1),(-1,1))):
        x0,x1=sorted((sx*3.40,sx*a)); y0,y1=sorted((sy*3.40,sy*a)); block(h,x0,x1,y0,y1,z0-.06,z1+.02,'rim',off=2.2*k)
        x0,x1=sorted((sx*3.42,sx*(A_+.13))); y0,y1=sorted((sy*3.42,sy*(A_+.13))); block(h,x0,x1,y0,y1,z1+.02,z1+.72,'base',off=1.1+2.1*k,taper=.03)
    block(h,5.545,10.4,-2.2,2.2,z0-.02,z1,'rim',off=6.); block(h,8.5,10.1,-1.8,1.8,-3.,z0-.02,'pier','pier',c=W)
    T=lambda *q,**k:h.T(*q,c=BEAMC,**k)
    for y in (-1.95,0.,1.95): # brackets on the tower's wall, as drawn
        T((4.90,y,4.15),(7.9 if y else 8.55,y,4.15),.26,.26,'bracket'); o=T((5.08,y,2.55),(5.08,y,4.02),.26,.26,'bracket',up=(1,0,0)); T((5.15,y,2.85),(6.75,y,4.06),.22,.22,'bracket'); nm(h.beam((5.22,y,2.72),(5.225,y,2.72),.09,.09,IRON),'iron')
    # ladder on the front side of the platform
    for x in (8.66,9.34): T((x,-3.55,-.3),(x,-2.30,5.75),.09,.12,'ladder',up=(0,1,0))
    for i in range(14): z=.15+.36*i; y=-3.55+1.25*(z+.3)/6.05; T((8.64,y,z),(9.36,y,z),.06,.06,'ladder')
def stone_rings(h):
    """arch stones, capitals and corner stones"""
    cols=['paint:#c9b799','paint:#bcaa8e','paint:#d1c1a5']; n=11
    for i in range(4):
        N,U=side(i); pl=(N*A_,U,N)
        for k in range(n):
            a,b=math.pi*k/n+.004,math.pi*(k+1)/n-.004; m=R0+(.60,.70)[k%2]+(.18 if k==n//2 else 0); quiet(plate(h,pl,[(q*math.cos(t),SPRING+q*math.sin(t)) for q,t in ((R0-.03,a),(m,a),(m,b),(R0-.03,b))],-.10,.07+(.04 if k==n//2 else 0),cols[(k*2+i)%3],'arch stone'))
    for sx in (-1,1):
        for sy in (-1,1):
            for e,z0,z1 in ((.09,12.72,12.93),(.20,12.93,SPRING)):
                x0,x1=sorted((sx*(R0-e*.6),sx*(A_+e))); y0,y1=sorted((sy*(R0-e*.6),sy*(A_+e))); block(h,x0,x1,y0,y1,z0,z1-.002,'capital',off=abs(sx*3+sy)*1.3)
    r=np.random.default_rng(9)
    for z0,z1 in ((LEDGE+.72,12.72),(SPRING+.01,17.95)):
        m=round((z1-z0)/.80); zs=[z0+(z1-z0)*j/m+(r.uniform(-.05,.05) if 0<j<m else 0) for j in range(m+1)]
        for i in range(4): N,U=side(i); quoins(h,N*A_+U*A_,-U,-N,zs,(.86,.56,.78,.50),(.52,.80,.58,.90),out=.045,tone_=('fbf6f0','fbf6f0'),k0=i)
def carpentry(h,far=False):
    c='paint:#97785f' if far else BEAMC; T=lambda *q,**k:h.T(*q,c=c,**k); zb=13.25
    for i in (0,1,3): # beams with braces in the front arch and the two side arches; the back arch stays free
        N,U=side(i); P=lambda u,z,q=4.40:N*q+U*u+V(0,0,z); T(P(-3.75,zb),P(3.75,zb),.60,1.08,'beam')
        if far: continue
        for s in (-1,1):
            T(P(s*3.42,11.35),P(s*2.30,12.80),.24,.26,'brace'); o=bar(h,(N*4.40,U,N),*sorted((s*3.53,s*3.41)),-.17,.17,10.95,12.74,IRON,'iron')
            for u in (1.25,): bar(h,(N*4.40,U,N),*sorted((s*(u-.10),s*(u+.10))),-.33,.33,zb-.57,zb+.57,IRON,'iron')
    o=T((0,-4.11,13.35),(0,9.5,13.35),.60,.90,'rail')
    if far: return
    for s in (-1,1): h.box((s*.302,-4.0,12.90),(s*.42,9.5,12.96),IRON)['name']='strip'
    h.box((-.36,9.503,12.90),(.36,9.56,13.84),IRON)['name']='iron' # end plate: nothing rolls off
    # shoe that holds the rail's front end down and up; hanger from the crown of the back arch, on the rail's upper half only
    for s in (-1,1): h.box((s*.302,-4.115,12.98),(s*.36,-3.55,13.86),IRON)['name']='iron'
    h.box((-.36,-4.115,13.802),(.36,-3.55,13.87),IRON)['name']='iron'; h.box((-.30,-4.115,12.82),(.30,-3.55,12.898),IRON)['name']='iron'
    y=4.35; h.box((-.38,y-.22,13.802),(.38,y+.22,13.90),IRON)['name']='iron'
    for s in (-1,1): h.box((s*.302,y-.22,13.38),(s*.38,y+.22,13.90),IRON)['name']='iron'; nm(h.beam((s*.24,y,13.85),(s*.24,y,17.05),.12,.12,IRON),'iron')
    nm(h.beam((-.55,y,16.83),(.55,y,16.83),.34,.12,IRON),'iron')
def roof(h):
    """pyramid of the granary's tiles, a ridge of round tiles down each corner, boards and curved brackets below"""
    R=Tiled(h,0.,AP,SL,EAVE,-EAVE,EAVE,14,7,hh=.17,d0=.0)
    for i in range(4):
        k0=len(h.solids); R.use()
        for j,y in enumerate(R.ys):
            first=max(0,math.ceil((abs(y)-.42)/R.e)); n=R.n-first
            if n>0: nm(tiled(h,cover(h,1,y,first*R.e,R.e,n,R.tones(n),R.w,R.hh,n if n<5 else 4),R.ys,0.,R.e,R.n,0.,AP,R.C,R.S,0),'tile')
        a=SIDES[i]-math.pi/2; c,s=round(math.cos(a)),round(math.sin(a))
        for o in h.solids[k0:]: turn(o,((c,-s,0),(s,c,0),(0,0,1)),(0,0,0))
    q=EAVE-.05; zt=lambda d:AP-SL*d; o=h.hull([(s*q,t*q,z) for s in (-1,1) for t in (-1,1) for z in (zt(q)-.03,zt(q)-.26)]+[(0,0,zt(0)-.03)],'worn:#ffffff@f'); o['c']=['paint:#96543c' if o['v'][f][:,2].max()>zt(q)+.1 else 'worn:#e8e0d8@f' if np.ptp(o['v'][f][:,2])<.01 else 'worn:#ffffff@f' for f in o['f']]
    o['field']=lambda p,fn:cell('plank',(p[0]+q)*.6,(p[1]+q)/(2*q)*1.25) if abs(fn[2])>.7 else cell('plank',along(p,fn)*.5+3.5,.03+.2*(p[2]-zt(q)+.26)/.23); nm(o,'boards')
    m=7
    for i in range(4):
        N,U=side(i); E=N+U; X=(N-U)/math.sqrt(2)
        for k in range(m):
            d1,d0=EAVE*(1-k/m)+.04,max(.03,EAVE*(1-(k+1)/m)-.10); A,B=[E*d+V(0,0,zt(d)+.17) for d in (d1,d0)]; l=np.linalg.norm(B-A); T=(B-A)/l; Y=np.cross(X,T); Y=Y if Y[2]>0 else -Y; ring=[(-1,-.5),(-.8,.45),(0,.88),(.8,.45),(1,-.5)]
            v=[A+X*x*.27+Y*z*.27 for x,z in ring]+[B+X*x*.22+Y*z*.22 for x,z in ring]; o=h.solid(v,[(4,3,2,1,0),(5,6,7,8,9)]+[(j,(j+1)%5,5+(j+1)%5,5+j) for j in range(5)],[LIP,LIP]+[TILES[(k*2+i)%4]]*4+[OAKD],lambda p,fn,T=T,A=A,Y=Y:fn if abs(fn@T)>.6 or fn@Y<-.5 else (p-A)-T*((p-A)@T)+Y*.14); h._volume(o)
            m8,c8=int(h.r.integers(8)),int(h.r.integers(8)); o['uv']=lambda p,fn,A=A,T=T,l=l,m8=m8,c8=c8,X=X:((m8+.5+.27*max(-1,min(1,((p-A)@X)/.27)))/8,1-(c8+min(.985,max(.02,1-((p-A)@T)/l)))/9); nm(o,'ridge tile')
    z=zt(0); nm(h.hull([(.36*math.cos(t),.36*math.sin(t),z+.08) for t in np.linspace(0,2*math.pi,9)[:-1]]+[(.20*math.cos(t),.20*math.sin(t),z+.40) for t in np.linspace(0,2*math.pi,9)[:-1]],'roof:#e8b8a4'),'ridge tile')
    z1=zt(q)-.262
    for i in range(4): # curved brackets
        N,U=side(i)
        for u in (-4.45,-2.35,0.,2.35,4.45):
            b=1.28 if u else .97; pl=(U*u,N,U); o=plate(h,pl,[(A_-.04,z1-b),(A_+.20,z1-b),(A_+.27,z1-.84),(A_+.50,z1-.44),(A_+.95,z1-.21),(A_+.95,z1),(A_-.04,z1)],-.13,.13,OAKG,'eave bracket'); o['ax']=V(0,0,1)
def ivy(h):
    """on the front left corner: flat cushions of leaves on pier, rim and pillar, single leaves at their edges"""
    r=np.random.default_rng(12); X,Y_=V(1,0,0),V(0,1,0)
    def mat(O,U_,N,P,off,th=.07):
        o=plate(h,(O,U_,N),P,-.03,th,'worn:#ffffff@f','ivy'); u0=min(p[0] for p in P); z0=min(p[1] for p in P); k=min(1.,2.4/(max(p[0] for p in P)-u0),2.4/(max(p[1] for p in P)-z0))
        o['field']=lambda p,fn:cell('ivy',.1+((V(*p)-O)@U_-u0)*k,.1+(p[2]-O[2]-z0)*k); return quiet(o)
    front=lambda y,x=0.:(V(x,y,0),X,V(0,-1,0)); left=lambda x:(V(x,0,0),-Y_,V(-1,0,0))
    mats=[(*front(-A_-.05,-5.25),[(0,5.55),(.95,5.55),(1.1,6.2),(.7,6.7),(.85,7.4),(.4,7.9),(.45,8.8),(.2,9.5),(0,8.9)],.0),(*front(-5.63,-5.7),[(0,4.15),(1.0,3.9),(2.6,4.2),(3.3,4.5),(3.2,4.86),(0,4.88)],.1),(*front(-5.40,-5.4),[(.1,3.1),(.5,2.4),(.75,3.0),(1.2,2.7),(1.5,3.6),(1.45,4.28),(0,4.28)],.4),(*front(-4.99,-3.3),[(0,3.2),(.3,2.0),(.55,2.9),(.9,3.3),(1.1,4.26),(0,4.26)],.8),
      (*left(-A_-.05),[(4.2,5.55),(5.2,5.55),(5.2,8.3),(4.9,8.7),(4.7,7.6),(4.4,7.0)],-3.),(*left(-5.63),[(3.2,4.3),(4.0,3.9),(5.62,4.0),(5.62,4.88),(3.4,4.86)],-3.2)]
    for O,U_,N,P,off in mats:
        mat(O,U_,N,P,off)
        for a,b in P:
            for _ in range(2):
                u,z=a+r.uniform(-.14,.14),b+r.uniform(-.18,.10); s=r.uniform(.13,.20); t=r.uniform(-.5,.5)-math.pi/2; D_=lambda t,m:O+U_*(u+m*math.cos(t))+V(0,0,z+m*math.sin(t))+N*.02; col=('paint:#7d9754','paint:#6c854a','paint:#8fa762')[int(r.integers(3))]
                nm(h.hull([D_(t,s*1.2),D_(t+1.5,s*.8),D_(t+math.pi,s*.5),D_(t-1.5,s*.8),D_(t,0)+N*.05],col),'ivy')
MARKS=[ # name, place, turn (degrees), size, what is drawn there
 ('bell',(0,0,6.6),0,(5.4,5.4,5.8),'middle of the bell at the height of its lip'),('rail_end',(0,9.5,12.9),0,(.84,0,.9),'end of the rail; the runner stands on the strips, top 12.96'),
 ('hammer',(5.22,0,LEDGE),90,(.55,1.32,4.4),'bearing of the hammer'),('boiler',(8.55,0,LEDGE),90,(3.0,2.15,2.2),'lying boiler, feet at x 7.7 and 9.4'),
 ('barrel_1',(-6.6,-4.3,0),0,(.75,.75,1.05),'barrel at the left corner'),('bucket',(-2.6,-5.6,0),0,(.5,.5,.55),'small tub beside the door'),('barrel_2',(6.3,-3.1,0),0,(.8,.8,1.05),'barrel under the ledge'),('crate',(7.3,-2.7,0),10,(1.1,1.1,.95),'crate beside it'),('spade',(5.75,-3.35,0),0,(.3,.3,1.5),'spade leaning on the pier'),
 ('inside_1',(-1.6,-1.2,.03),12,(1.0,.7,.6),'open crate inside'),('inside_2',(.9,1.0,.03),-15,(1.0,.7,.6),'chest inside')]
def tower():
    h=Tower(23); ground(h); ledge(h); upper(h); stone_rings(h); carpentry(h); roof(h); ivy(h)
    for n,p,t,_,_ in MARKS: h.mark(n,p,math.radians(t))
    return h
def tower_far():
    h=Tower(23); h.flat=True; ground(h,True); ledge(h,True); upper(h,True); carpentry(h,True); q=EAVE+.03; z=AP-SL*q
    o=h.hull([(s*q,t*q,z+e) for s in (-1,1) for t in (-1,1) for e in (.12,-.25)]+[(0,0,AP+.2)],'roof:#ad9792'); o['far_uv']=FARSPOT; o['c']=['paint:#6b523e' if o['v'][f][:,2].max()<z+.2 else c for f,c in zip(o['f'],o['c'])]
    for i in range(4): N,U=side(i); pl=(N*A_,U,N); A=lambda r:[(r*math.cos(t),SPRING+r*math.sin(t)) for t in np.linspace(0,math.pi,7)]; plate(h,pl,A(R0+.68)+A(R0)[::-1],-.05,.07,'paint:#c4b397','arch stone')
    for sx in (-1,1):
        for sy in (-1,1): h.box((sx*3.4,sy*3.4,12.72),(sx*5.4,sy*5.4,SPRING),'paint:#c9b99e')
    h.box((-5.7,-5.72,2.9),(-3.0,-5.0,4.9),'paint:#6f7d4a'); h.box((-5.3,-5.3,4.9),(-4.4,-5.15,8.2),'paint:#6f7d4a')
    pl=G_(-4.95); plate(h,pl,[(DC-DR,.0),(DC+DR,.0)]+[(DC+DR*math.cos(t),DZ+DR*math.sin(t)) for t in np.linspace(0,math.pi,5)],-.05,.06,'paint:#5f5449','door')
    for o in h.solids: o['c']=[c.replace('worn:#ffffff','worn:#e0e3ea') for c in o['c']] # stones and lines darken the near walls
    return h
JOINED|=(J('wall','pier','plinth','rim','base','capital','bracket','beam','brace','iron','eave bracket','ivy','step','ladder')|J('pier','plinth','rim','bracket','ivy','arch stone')|J('rim','rim','base','bracket','ivy','quoin')|J('base','quoin','ivy')|J('capital','capital','quoin','arch stone','beam','iron')|J('beam','brace','iron')|J('brace','iron')|J('rail','iron','strip','beam')|J('strip','iron')|J('iron','iron','arch stone','bracket','quoin')
 |J('eave bracket','boards','quoin')|J('ridge tile','boards','tile','ridge tile')|J('ivy','ivy','quoin')|J('bracket','bracket')|J('floor','floor','wall','rim','base','pier')|J('ladder','ladder','rim','pier')|J('plinth','step','arch stone'))
BUILD=dict(halfloaf_belltower=(tower,tower_far,(0,0,0)))
