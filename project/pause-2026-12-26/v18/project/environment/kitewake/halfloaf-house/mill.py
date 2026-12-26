# The windmill of Halfloaf, beside the granary in house-halfloaf-gemini.jpg. Two models: halfloaf_mill (tower and cap, stands still) and
# halfloaf_sails (turns). Origin of the mill: middle of its base, front towards -Y (Godot +Z), where the sails are and the wind comes from.
# Origin of the sails: the middle of the hub; the axle is their Y axis (Godot Z). HUB says where it belongs on the mill; the axle is level.
from plaster import *
B0,T0,H0=2.36,1.60,6.72 # radius below and above, height of the wall
HUB=(0.,-2.40,7.62); REACH=4.2; DOOR=math.radians(-7); SEG=16
rad=lambda z:B0+(T0-B0)*z/H0
MT='fbf0e0'; SPAR='wall:#f2eeea@t'; CLOTH=['paint:#e2d5c0','paint:#dacdb8']; CAP=['worn:#ffffff@c']
def lathe(h,P,n,cols,name,normal=True,turn_=0.,jag=None):
    """rings P: (radius, height), closed below and above. Normals run round, not up"""
    A=[turn_+2*math.pi*(i+.5)/n for i in range(n)]; v=[(r*math.cos(a),r*math.sin(a),z+(jag(i,j) if jag else 0)) for j,(r,z) in enumerate(P) for i,a in enumerate(A)]; m=len(P)
    f=[tuple(range(n))[::-1],tuple(range((m-1)*n,m*n))]+[(j*n+i,j*n+(i+1)%n,j*n+n+(i+1)%n,j*n+n+i) for j in range(m-1) for i in range(n)]; c=[cols[0],cols[-1]]+[cols[j] for j in range(m-1) for i in range(n)]
    def nn(p,fn): # round, with the slope of its face
        q=math.hypot(fn[0],fn[1]); l=math.hypot(p[0],p[1]); return fn if q<.3 or l<.01 else V(p[0]/l*q,p[1]/l*q,fn[2])
    o=h.solid(v,f,c,nn if normal else None); h._volume(o); return nm(o,name)
def wall_uv(p,fn): # the picture and its mirror image by turns, a quarter of the way round each
    a=(math.atan2(p[1],p[0])/(math.pi/2)+.62)%2; a=a if a<=1 else 2-a; return ((621+4+a*395)/1024,min(6.37,max(.01,p[2]*6.4/H0))*110/1024)
class Mill(Plaster):
    def uv(s,c,p,fn,o):
        t=c.split('@')[1] if '@' in c else ''
        if s.flat and c[:4]=='worn': return (.93,.20) if t=='m' else (3.5/12,1-75/1024)
        if t=='m': return wall_uv(p,fn)
        return Plaster.uv(s,c,p,fn,o)
def plane(a,z,out=0.): r=(rad(z)+out)*1.; d=V(math.sin(a),-math.cos(a),0); return (d*r,V(math.cos(a),math.sin(a),0),d) # wall plane at angle a from the front, at height z
def cap(h,far=False):
    P=[(1.96,6.78),(1.72,7.42),(1.40,8.02),(1.00,8.60),(.55,9.10),(.07,9.44)]; n=SEG if not far else 8
    if far: return lathe(h,[(1.9,6.72)]+P[::2]+[P[-1]],n,['paint:#59442f']+['worn:#ebe7e2@c']*4,'cap')
    R=[(1.55,6.80),(1.90,6.72)]; C=['paint:#5a4636','paint:#5a4636']
    for (r0,z0),(r1,z1) in zip(P,P[1:]): R+=[(r0,z0),(r1-.0,z1+.0)]; C+=['worn:#ffffff@c','paint:#4a382b']
    R2=[R[0],R[1]]; cols=['paint:#5a4636','paint:#6b523e']; k=.075 # each course lies on the one below, its lower edge stands out
    for i,((r0,z0),(r1,z1)) in enumerate(zip(P,P[1:])): R2+=[(r0+.03,z0-.03),(r1-.02 if i<4 else r1,z1+.02)]; cols+=['worn:#ffffff@c','paint:#4a382b']
    cols[-1]='worn:#ffffff@c'; r=np.random.default_rng(3); J=r.uniform(-.028,.028,(len(R2),n)); o=lathe(h,R2,n,cols,'cap',jag=lambda i,j:J[j,i] if j>=2 and j%2==0 and j<len(R2)-1 else 0)
    def uv(p,fn):
        a=(math.atan2(p[1],p[0])/(2*math.pi)*SEG+.5)%SEG; j=int(((o['v']-p)**2).sum(1).argmin())//SEG; i=max(0,min(4,(j-2)//2)); m=(1.5,1.25,1.,.75,.5)[i]; u=a*m; fm=(math.atan2(fn[1],fn[0])/(2*math.pi)*SEG+.5)%SEG*m
        u+=SEG*m*round((fm-u)/(SEG*m)); return ((u+i*2.37)/12,1-(147-(j%2)*144)/1024)
    o['field']=uv; o['c']=[c.replace('@c','@f') for c in o['c']]; return o
def hood(h,far=False):
    """little roof over the axle, and the axle's block"""
    P=[(-.52,7.16),(.52,7.16),(.52,7.86),(.30,8.22),(0,8.34),(-.30,8.22),(-.52,7.86)]; o=nm(h.prism(P,'y',-1.86,-.6,OAK),'hood'); o['ax']=V(0,0,1)
    if far: return
    for a,b in zip(P[2:],P[3:]): # shingles over it
        d=V(b[0]-a[0],b[1]-a[1]); d/=math.hypot(*d); N=V(d[1],-d[0]) if d[1]*a[0]-d[0]*a[1]>0 else V(-d[1],d[0]); Q=[(a[0],a[1]),(b[0],b[1]),(b[0]+N[0]*.07+d[0]*.0,b[1]+N[1]*.07),(a[0]+N[0]*.07,a[1]+N[1]*.07)]; o=nm(h.prism(Q,'y',-1.98,-.55,OAK),'hood roof'); o['ax']=V(0,1,0)
    v0=V(0,-1.80,7.665); o=h.T(v0+V(0,.2,-.028),V(*HUB)+V(0,.16,-.022),.40,.40,'axle',sides=8)
def tower(h):
    R=[(rad(-2.),-2.),(B0,0.)]+[(rad(z),z) for z in (2.2,4.4)]+[(T0,H0)]; o=lathe(h,R,SEG,['wall:#f0ead8@p']+['worn:#%s@m'%MT]*3,'wall'); cuts=[]; pl=plane(DOOR,0.); c,r,zs=0.,.62,1.42
    A=[(r*math.cos(t),zs+r*math.sin(t)) for t in np.linspace(0,math.pi,9)]; cuts.append(plate(h,pl,[(-r,.03),(r,.03)]+A,-.75,.4,'paint:#7a6654','cut'))
    w=plane(DOOR,4.95); cuts.append(plate(h,w,[(-.19,4.68),(.19,4.68),(.19,5.24),(-.19,5.24)],-.24,.4,'paint:#5b4535','cut')); cuts[-1]['c'][0]=PANE
    h.carve(o,cuts); nm(o,'wall'); o['q']=lambda p:True
    S_='paint:#d2c2a6'; bar(h,w,-.34,.34,-.16,.10,5.24,5.41,S_,'lintel'); bar(h,w,-.33,.33,-.16,.13,4.50,4.68,S_,'sill')
    for a,b in ((-.29,-.18),(.18,.29)): bar(h,w,a,b,-.16,.05,4.676,5.244,S_,'jamb')
    # stones round the door
    n=7; arc=[math.pi*i/n for i in range(n+1)]; q=lambda t,m:(m*math.cos(t),zs+m*math.sin(t)); L=[]
    for i,(a,b) in enumerate(zip(arc,arc[1:])): m=r+(.33,.30,.34,.36,.33,.31,.34)[i]; L.append([q(a+.012,r),q(a+.012,m),q((a+b)/2,m+.02),q(b-.012,m),q(b-.012,r)])
    for s in (-1,1):
        z=[-.35,.36,.90,zs-.012]
        for i in range(3): m=r+(.40,.31,.42)[(i+(s>0))%3]; L.append([(s*r,z[i]+.008),(s*m,z[i]+.008),(s*m,z[i+1]-.008),(s*r,z[i+1]-.008)])
    for i,P in enumerate(L): nm(plate(h,pl,P,-.42,.035,['paint:#bcab90','paint:#b0a087','paint:#c4b397'][(i*4)%3],'arch stone'),'arch stone')
    O,U_,N=pl; door_leaf(h,(O-N*.30,U_,N),0.,r-.02,zs,.03,'ffffff'); nm(h.hull([O+U_*a+N*b+V(0,0,z) for a in (-.95,.95) for b in (-.1,.62) for z in (-.4,.05)],'paint:#b3a592'),'step')
    for i in range(6): a=2*math.pi*(i+.5)/6; d=V(math.sin(a),-math.cos(a),0); h.T(d*1.35+V(0,0,6.60),d*1.80+V(0,0,6.60),.22,.24,'block')
def mill():
    h=Mill(5); tower(h); cap(h); hood(h); h.mark('sails',HUB,0.); h.mark('sack',(1.5,-2.5,0)); return h
def mill_far():
    h=Mill(5); h.flat=True; lathe(h,[(rad(-2.),-2.),(T0,H0)],10,['worn:#%s@m'%MT],'wall'); cap(h,True); hood(h,True); pl=plane(DOOR,0.); O,U_,N=pl; A=lambda r,n:[(r*math.cos(t),1.42+r*math.sin(t)) for t in np.linspace(0,math.pi,n)]
    plate(h,pl,[(-.95,-.1),(.95,-.1)]+A(.95,5),-.4,.04,'paint:#c4b49b','arch stone'); plate(h,pl,[(-.62,-.05),(.62,-.05)]+A(.62,5),-.4,.06,'paint:#7a6048','door'); bar(h,plane(DOOR,4.95),-.32,.32,-.2,.06,4.5,5.4,'paint:#d2c2a6','frame'); bar(h,plane(DOOR,4.95),-.19,.19,-.2,.08,4.68,5.24,'paint:#6b655f','pane'); return h
def sails(far=False):
    """seen from the front they turn anticlockwise: each arm goes first and its cloth follows, leaning back 12 degrees, so the wind pushes it round"""
    h=Mill(9); h.flat=far; X,Z,N=V(1,0,0),V(0,0,1),V(0,-1,0); lean=math.radians(12); r=np.random.default_rng(2)
    if not far:
        for y0,y1,q,c,n in ((-.20,.18,.34,OAK,10),(-.31,-.20,.25,SPAR,10),(-.37,-.31,.12,OAK,8)): nm(h.beam((0,y0,0),(0,y1,0),2*q,2*q,c,sides=n),'hub')['ax']=V(0,1,0)
    else: nm(h.beam((0,-.3,0),(0,.18,0),.66,.66,OAK,sides=6),'hub')
    for k in range(4):
        a=math.radians(51+90*k); D=X*math.cos(a)+Z*math.sin(a); T=X*math.sin(a)-Z*math.cos(a); T_=T*math.cos(lean)-N*math.sin(lean); at=lambda s,w,n=0.:D*s+T_*w+N*n # T: clockwise, the cloth's side
        o=h.beam(D*.25,D*REACH,.17,.17,SPAR,up=tuple(N),taper=.82); o['ax']=D; nm(o,'arm')
        W=.98; s0,s1=1.18,3.98
        for s in (s0,s1): o=h.beam(at(s,-.16,.105),at(s,W+.08,.105),.075,.075,SPAR,up=tuple(N),sides=4 if far else 6); o['ax']=T_; nm(o,'yard')
        # cloth: laced to the ends of the yards, its edges drawn in between them, bellied by the wind; two seams
        m=7 if not far else 3; cols=4 if not far else 2; pts=[]; ss=np.linspace(0,1,m)
        for i,t in enumerate(ss):
            e=4*t*(1-t); sc=.0 if far or i in (0,m-1) else (.0 if i%2==0 else .045); lo=.10+.06*e+sc; hi=W-.02-.10*e-sc
            for j in range(cols): f=j/(cols-1); pull=.16*(1-e**.5)*0+(.20*math.sin(math.pi*f)*((1-t)**6+t**6)); s=s0+.03+(s1-s0-.06)*t; s+=pull*(1 if t<.5 else -1); belly=-.13*e*math.sin(math.pi*f); pts.append((s,lo+(hi-lo)*f,.105+belly))
        th=.012; n=len(pts); v=[at(s,w,q+th) for s,w,q in pts]+[at(s,w,q-th) for s,w,q in pts]; I=lambda i,j:i*cols+j; F=[]; C=[]
        for i in range(m-1):
            for j in range(cols-1): q=(I(i,j),I(i+1,j),I(i+1,j+1),I(i,j+1)); F+=[q,tuple(x+n for x in q[::-1])]; C+=[CLOTH[(i//2)%2]]*2
        ed=[I(i,0) for i in range(m)]+[I(m-1,j) for j in range(1,cols)]+[I(i,cols-1) for i in range(m-2,-1,-1)]+[I(0,j) for j in range(cols-2,0,-1)]
        for a_,b_ in zip(ed,ed[1:]+ed[:1]): F.append((a_,b_,b_+n,a_+n)); C.append(CLOTH[1])
        o=h.solid(v,F,C); h._volume(o); nm(o,'cloth'); o['ink']=[1. if i in (0,m-1) or j in (0,cols-1) else 0. for _ in (0,1) for i in range(m) for j in range(cols)]
    return h
JOINED|=(J('wall','block','cap','hood','axle')|J('cap','block','hood','hood roof','axle')|J('hood','axle','hood roof')|J('hood roof','hood roof')|J('hub','hub','arm')|J('arm','arm','yard')|J('yard','cloth')|J('step','wall','arch stone','door')|J('arch stone','arch stone','wall','door'))
JOINED|=J('pane','wall','lintel','sill','jamb','bars')|J('step','door','jamb')|J('sill','timber')|J('timber','pane','jamb')
BUILD=dict(halfloaf_mill=(mill,mill_far,(0,0,0)),halfloaf_sails=(sails,lambda:sails(True),(0,0,0)))
