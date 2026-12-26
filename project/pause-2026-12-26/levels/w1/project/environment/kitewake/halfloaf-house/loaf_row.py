# The simpler houses of Halfloaf for the rows: low, two floors, and a flour store with a wide door in its long side.
# Origin mid-base, door side towards -Y. Bases go 8 m down, for slopes. Same pictures as the granary, without its worn walls.
from plaster import *
KIND=dict(halfloaf_low=dict(w=5.6,d=6.4,h=2.9,s=1.0),halfloaf_tall=dict(w=4.7,d=5.6,h=5.5,s=1.15),halfloaf_store=dict(w=5.4,d=7.6,h=3.1,s=.95,side=True))
def column(h,R,g,y,rows):
    """a cheap column of tiles: flat-topped, three rows"""
    w=R.w*.98; on=R.on; e=(R.E+.05-R.d0)/rows; base=lambda d:[on(g,d,y-w,-.03),on(g,d,y+w,-.03)]; v=base(R.d0); f=[];c=[]; ink=[0,0]; prev=None; lo=0; up=V(g*R.S,0,R.C); down=V(g*R.C,0,-R.S)
    for r in range(rows):
        a=R.d0+r*e; t=TILES[int(h.r.choice(4,p=[.5,.2,.18,.12]))]; j=h.u(-.015,.015); m=len(v); v+=[on(g,a,y-w*.58+j,.10),on(g,a,y+w*.58+j,.10),on(g,a+e+.04,y-w*.66+j,.17),on(g,a+e+.04,y+w*.66+j,.17)]+base(a+e+.03); ink+=[0,0,1,1,0,0]
        if prev: f+=[(prev,prev+1,m+1,m),(lo,prev,m),(lo+1,m+1,prev+1)]; c+=[LIP]*3
        else: f+=[(0,m,m+1,1)]; c+=[t]
        f+=[(m,m+1,m+3,m+2),(lo,m,m+2,m+4),(lo+1,m+5,m+3,m+1),(lo,m+4,m+5,lo+1)]; c+=[t]*3+[OAKD]; prev=m+2; lo=m+4
    f+=[(prev,lo,lo+1,prev+1)]; c+=[LIP]
    def nn(p,fn): t=(p[1]-y)/w; return fn if abs(fn@down)>.55 or fn@up<-.5 else V(0,1,0)*t*1.15+up*max(.25,1.05-abs(t)*.75)
    o=h.solid(v,f,c,nn); o['ink']=ink; h._volume(o); tiled(h,o,R.ys,R.d0,e,rows,R.xr,R.ap,R.C,R.S,int(h.r.integers(10-rows))); return nm(R.drop(o),'tile')
def small(name,far=False,seed=1):
    import loaf
    k=KIND[name]; h=Plaster(seed); h.flat=far; W,D,H,S=k['w']/2,k['d']/2,k['h'],k['s']; long=k.get('side'); E=W+.36; ap=H+.14*math.hypot(1,S)+S*W; cols=round((2*D+.7)/.92); R=Tiled(h,0.,ap,S,E,-D-.35,D+.35,cols,3,sag=.07)
    F=(V(0,-D,0),V(1,0,0),V(0,-1,0)); X=(V(W,0,0),V(0,1,0),V(1,0,0)); Q=(V(-W,0,0),V(0,-1,0),V(-1,0,0))
    if long: # built with its long side to -Y: the frame is turned at the end
        pass
    top=.12*math.hypot(1,S); body=nm(h.prism([(-W,-8.),(W,-8.),(W,R.z(W)-top),(0,ap-top-.07),(-W,R.z(W)-top)],'y',-D,D,PLAIN),'wall'); body['q']=lambda p:p[2]>H-.2; far or level(body)
    if far:
        for g in (1,-1): loaf.slab(h,R,g)
    else:
        for g in (1,-1):
            [column(h,R,g,y,3 if g>0 else 2) for y in R.ys]; R.boards(g,.09,parts=1); R.verge(g,R.y0-.03,c=OAK); R.verge(g,R.y1-.04,c=OAK)
            for d in (.5*W,.94*W): z=R.z(d)-.09/R.C-.11-.10*S; h.T((g*d,-D-.27,z),(g*d,-D+.12,z),.22,.22,'purlin')
        R.ridge(3,side=4)
    def win(pl,u,z,w=.8,t=.82,back=False,cross=True):
        if far: return None if back else far_window(h,pl,u-w/2,u+w/2,z,z+t)
        O,U_,N=pl; a,b=u-w/2,u+w/2; bar(h,pl,a,b,-.05,.012,z,z+t,PANE,'pane'); bar(h,pl,a-.17,b+.17,-.05,.10,z+t,z+t+.21,OAK,'lintel'); bar(h,pl,a-.15,b+.15,-.05,.13,z-.18,z,OAK,'sill')
        if back: return
        bar(h,pl,a-.09,a,-.05,.05,z-.004,z+t+.004,OAK,'jamb'); bar(h,pl,b,b+.09,-.05,.05,z-.004,z+t+.004,OAK,'jamb')
        if cross: bar(h,pl,u-.022,u+.022,-.03,.036,z-.03,z+t+.03,OAK,'bars'); bar(h,pl,a-.03,b+.03,-.03,.032,z+t/2-.022,z+t/2+.022,OAK,'bars')
    def door(pl,c,r=.56,zs=1.45):
        A=lambda q,n:[(c+q*math.cos(t),zs+q*math.sin(t)) for t in np.linspace(0,math.pi,n)]
        if far: plate(h,pl,[(c-r-.32,-.1),(c+r+.32,-.1)]+A(r+.32,5),-.1,.03,'paint:#c4b092','arch stone'); plate(h,pl,[(c-r,-.05),(c+r,-.05)]+A(r,5),-.05,.05,'paint:#7a6048','door'); return
        O,U_,N=pl; door_leaf(h,(O+N*.02,U_,N),c,r-.02,zs,.03,'ffffff',5,.12); st=['paint:#cbb798','paint:#bdaa8c','paint:#d3c1a4']
        for i in range(5): a0,a1=math.pi*i/5+.012,math.pi*(i+1)/5-.012; q=r+.32+(.04 if i==2 else 0); plate(h,pl,[(c+m*math.cos(t),zs+m*math.sin(t)) for m,t in ((r+.003,a0),(q,a0),(q,a1),(r+.003,a1))],-.1,.07,st[(i*2)%3],'arch stone')
        for s in (-1,1):
            for i in range(2): lo,hi=sorted((c+s*(r+.003),c+s*(r+(.38,.29)[i]))); z=[-.1,.72,zs-.008]; bar(h,pl,lo,hi,-.1,.07,z[i]+.008,z[i+1],st[(i+(s>0))%3],'arch stone')
        bar(h,pl,c-r-.15,c+r+.15,-.1,.5,-.5,.05,'paint:#b3a592','step')
    if not far: # corner stones where the row is seen
        zs=[-.75]+[-.25+.5*i for i in range(int((H-.1)/.5)+1)]; zs=[z for z in zs if z<H-.25]+[H-.02]
        for x,s in ((W,-1),(-W,1)): quoins(h,(x,-D,0),(s,0,0),(0,1,0),zs,(.50,.32),(.34,.52),k0=2 if s>0 else 0)
    else:
        for x,s in ((W,-1),(-W,1)): h.box((x-s*.035,-D-.035,-.6),(x+s*.42,-D+.42,H-.05),'paint:#b7a690')
    def beam_(z): bar(h,F,-W-.03,W+.03,-.05,.10,z,z+.20,OAK,'timber')
    if name=='halfloaf_low':
        door(F,-1.1); win(F,1.15,1.2); beam_(H); win(F,0,H+.75,.5,.7,cross=False); win(X,.3,1.2); win(Q,0,1.2,back=True); h.mark('sacks',(W+.75,-1.9,0),math.pi/2)
    elif name=='halfloaf_tall':
        door(F,-.86,.54,1.40); win(F,1.05,1.2,.72); win(F,-.95,3.75,.72); win(F,1.05,3.75,.72); beam_(H); win(F,0,H+.75,.45,.65,cross=False); win(X,-.9,3.75,.72); win(X,1.0,3.75,.72)
    else: # wide double door in the long side, hoist beam over it
        O,U_,N=X; c,w,t=-1.1,1.9,2.15; bar(h,X,c-w/2-.2,c+w/2+.2,-.05,.13,t,t+.26,OAK,'lintel')
        for s in (-1,1): lo,hi=sorted((c+s*w/2,c+s*(w/2+.2))); bar(h,X,lo,hi,-.05,.08,-.1,t,OAK,'jamb')
        for s in (-1,1):
            lo,hi=sorted((c+s*.012,c+s*(w/2-.004))); 
            if far: bar(h,X,lo,hi,-.05,.05,0,t,'paint:#7a6048','door'); continue
            o=bar(h,X,lo,hi,-.05,.04,.03,t-.004,'wall:#ffffff@f','door'); o['field']=lambda p,fn,lo=lo:((2.5+min(2.28,max(.02,p[2]))*.59)/4,(2.0+min(1.19,max(.01,p[1]-lo+.1))*.59)/4)
            for z in (.45,1.62): bar(h,X,*sorted((c+s*(w/2-.02),c+s*.25)),-.02,.066,z,z+.09,IRONS,'iron')
        bar(h,X,c-w/2-.2,c+w/2+.2,-.1,.45,-.5,.05,'paint:#b3a592','step'); win(X,1.75,1.25); win(F,0,1.2); beam_(H); win(F,0,H+.6,.5,.65,cross=False); win(Q,.4,1.2,back=True); h.mark('sacks',(W+.75,3.0,0),math.pi/2)
    if long: # the long side looks to -Y
        for o in h.solids: turn(o,((0,1,0),(-1,0,0),(0,0,1)),(0,0,0))
        h.empties=[(n,V(p[1],-p[0],p[2]),y-math.pi/2) for n,p,y in h.empties]
    return h
BUILD={k:(lambda k=k,i=i:small(k,False,60+i),lambda k=k:small(k,True),(0,0,0)) for i,k in enumerate(KIND)}
