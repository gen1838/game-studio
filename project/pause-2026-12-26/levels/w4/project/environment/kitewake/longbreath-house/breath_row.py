# The simpler houses of Long Breath for the rows: low, two floors, and a timber store with a wide door in its long side.
# Origin mid-base on the ground, door side towards -Y. The columns go 2 m down, a plain block below them to 8 m, for slopes.
from pinewood import *
KIND=dict(longbreath_low=dict(w=4.8,d=5.4,f=1.05,h=1.75,p=1.25),longbreath_tall=dict(w=4.6,d=5.0,f=2.55,h=1.75,p=1.3),longbreath_store=dict(w=4.8,d=6.6,f=.85,h=2.05,p=1.1,turn=True))
def small(name,far=False,seed=1):
    k=KIND[name]; h=Pine(seed); h.flat=far; w,d,F,p,t=k['w']/2,k['d']/2,k['f'],k['p'],k.get('turn'); T=F+k['h']; E=w+.42; z0=T+.14+1.12*w*p # height of the boards at the ridge
    R=Kick(h,0.,[(0,z0),(E*.42,z0-1.22*p*E*.42),(E,z0-1.22*p*E*.42-.95*p*E*.58)],-d-.32,d+.38,.06); q=T-R.z(w)+.16; R.P[:,1]+=q; R.ap+=q
    FR=(V(0,-d,0),V(1,0,0),V(0,-1,0)); SI=(V(w,0,0),V(0,1,0),V(1,0,0)); BK=(V(0,d,0),V(1,0,0),V(0,1,0)); LE=(V(-w,0,0),V(0,1,0),V(-1,0,0)); g=.09
    if far: nm(h.box((-w+.05,-d+.05,-8.),(w-.05,d-.05,F),'worn:#ffffff@f'),'columns')
    else: columns(h,-w+g,w-g,-d+g,d-g,-2.,F,w=.60); nm(h.box((-w+g,-d+g,-8.),(w-g,d-g,-1.95),ROCK),'foundation')
    D=[(-w,F-.03),(w,F-.03)]+[(x,R.z(abs(x))-.14) for x in ((w,E*.42,0,-E*.42,-w))]; o=h.prism(D,'y',-d,d,'wall:#ffffff@k'); h._volume(o); nm(o,'wall')
    if not far: fields(o,1.75,-w+.1)
    # roof
    if far:
        S=[(E+.03,R.z(E)+.10),(E*.42,R.z(E*.42)+.10),(0,R.z(0)+.2),(-E*.42,R.z(E*.42)+.10),(-E-.03,R.z(E)+.10),(-E-.03,R.z(E)-.08),(-E*.42,R.z(E*.42)-.12),(0,R.z(0)-.12),(E*.42,R.z(E*.42)-.12),(E+.03,R.z(E)-.08)]; o=h.solid([(x,y,z) for y in (R.y0,R.y1) for x,z in S],[tuple(range(10)),tuple(range(10,20))[::-1]]+[(j,(j+1)%10,10+(j+1)%10,10+j) for j in range(10)],[OAK]*2+['roof:#dcd8d2']*4+[OAK]+[DARKW]*4+[OAK]); h._volume(o)
    else:
        R.deck(parts=1); R.rows(6,4,.55 if d<3 else .60); R.pole(R.y0-.06,R.y1+.04,1,((-.17,-.20),(-.11,.13),(.11,.13),(.17,-.20)))
        for s in (1,-1):
            for a,b in ((R.y0-.02,R.y0+.06),(R.y1-.06,R.y1+.02)): R.edge(s,a,b)
    zb=lambda *q,**k_:h.B(*q,**k_)
    for s in (-1,1): zb(-w-.06,w+.06,*sorted((s*(d+.06),s*(d-.2))),F-.02,F+.20,'belt')
    if not far:
        for s in (-1,1): zb(*sorted((s*(w+.06),s*(w-.2))),-d+.201,d-.201,F-.02,F+.20,'belt')
        for x in (-w-.03,w-.22):
            for y in (-d-.03,d-.22): zb(x,x+.25,y,y+.25,F+.18,T-.10,'post')
        for s in (-1,1): zb(-w+.12,w-.12,*sorted((s*(d+.07),s*(d-.1))),T-.10,T+.10,'tie')
    # openings
    def win(pl,u,z,a=.56,b=.74):
        l,r=u-a/2,u+a/2
        if far: bar(h,pl,l,r,-.05,.05,z,z+b,PANE,'pane')
        else: framed(h,pl,l,r,z,z+b,(l-.20,r+.20,z+b+.03,z+b+.17),(l-.20,r+.20,z-.15,z-.02),l-.15,r+.15,cross=False)
    def door(pl,u,a,z0,z1):
        l,r=u-a/2,u+a/2; bar(h,pl,l,r,-.3,.02 if not far else .06,z0,z1,'wall:#efeae6@k%.2f'%((-.875 if pl is SI else l-.02)) if not far else 'paint:#75614f','door')
        if far: return
        bar(h,pl,l-.17,l,-.3,.08,z0,z1,OAK,'frame'); bar(h,pl,r,r+.17,-.3,.08,z0,z1,OAK,'frame'); bar(h,pl,l-.26,r+.26,-.3,.11,z1,z1+.18,OAK,'frame')
        for z in (z0+.40,z1-.40): bar(h,pl,l+.04,l+a*(.72 if a<1.3 else .42),-.02,.055,z-.045,z+.045,IRONS,'iron')
    if t:
        door(SI,-1.0,1.7,.02,2.15); win(SI,1.7,F+.75); win(FR,.0,F+.80); win(BK,0,F+.8); win(LE,-1.4,F+.75) if not far else 0
        if not far: o=h.solids[[i for i,o in enumerate(h.solids) if o['name']=='belt'][3 if len([1 for o in h.solids if o['name']=='belt'])>3 else -1]]; h.solids=[x for x in h.solids if x is not o]; zb(w-.2,w+.06,-d+.201,-2.03,F-.02,F+.20,'belt'); zb(w-.2,w+.06,.03,d-.201,F-.02,F+.20,'belt')
    else:
        low=F<1.5; door(FR,-1.0,.95,.02,2.0 if low else 1.98)
        if low and not far: b=[o for o in h.solids if o['name']=='belt'][0]; h.solids=[x for x in h.solids if x is not b]; zb(-w-.06,-1.645,-d-.06,-d+.2,F-.02,F+.20,'belt'); zb(-.355,w+.06,-d-.06,-d+.2,F-.02,F+.20,'belt')
        win(FR,.95,F+.62 if low else 1.05); win(SI,.0 if low else -1.1,F+.62); win(LE,0,F+.62) if not far else 0; win(BK,.7,F+.62) if not far else 0
        if not low: win(FR,-1.0,F+.62); win(FR,.95,F+.62); win(SI,1.1,F+.62)
        win(FR,0.,T+.62,.42,.55)
    if name!='longbreath_store': # chimney
        o=h.box((-.95,d-1.5,R.z(1.)-.35),(-.35,d-.9,R.z(0)+.55),'wall:#ffffff@c'); o['z0']=R.z(0)-.42; nm(o,'chimney')
        if not far: level(o,(o['z0'],)); o=h.box((-1.02,d-1.57,R.z(0)+.53),(-.28,d-.83,R.z(0)+.74),'wall:#f4f4f6@c'); o['z0']=R.z(0)+.54; nm(o,'chimney'); nm(h.box((-.80,d-1.35,R.z(0)+.6),(-.50,d-1.05,R.z(0)+.755),'paint:#3a3836'),'chimney')
    if not far:
        s=SI if t else FR; u,a=(-1.0,1.0) if t else (-1.0,.7); O_,U_,N=s; nm(h.hull([O_+U_*(u+x)+N*y+V(0,0,z) for x,y in ((-a,-.05),(-a+.08,.55),(a-.05,.60),(a,-.05)) for z in (-.4,.06)],'paint:#6d747b'),'step')
    light(h,(.93,.95,.95),(.90,.89,.86),(.95,.93,.88)) # they stand every way round, so less difference than on the bakery
    if t:
        M=np.array([[0,1,0],[-1,0,0],[0,0,1.]])
        for o in h.solids:
            o['v0']=o['v']; o['v']=o['v']@M.T; f=o['n']; z=o['q']; o['back']=True; o['q']=(lambda p,z=z:z(M.T@V(*p))) if z else None
            if callable(f): o['n']=lambda p,fn,f=f:M@V(*f(M.T@V(*p),M.T@V(*fn)))
        base=h.uv; h.uv=lambda c,p,fn,o:base(c,M.T@V(*p),M.T@V(*fn),o)
    h.empties=[]; return h
BUILD={k:(lambda k=k,i=i:small(k,False,80+i),lambda k=k,i=i:small(k,True,80+i),(0,0,0)) for i,k in enumerate(KIND)}
