# python3 pictures.py -> stone.png and slate.png. Both are near white; the island's colours make them grey.
# stone.png, 5 x 5 m: rubble from 0 to 3.9 m, repeating sideways, and every 3.3 m upwards. Its lowest half metre is the foot of the wall,
# damp and a little green, so walls above 3.9 m go on at 0.6. Above lie two strips of the larger stones at corners and openings, lying on
# their side: left to right is up the wall, from the lower edge of the strip upwards is away from the corner. Both strips have the same
# joints; where one has a long stone, the other has a short one. Between the strips a line in the mean tone, for the far versions.
# slate.png, 6.7 m along the roof x 4.2 m from the ridge down (the ridge is the upper edge): stains and moss over parts of several slates.
# The mean tone lies in its lowest 10 cm. The numbers are also in stonework.py.
import os, math, numpy as np; from PIL import Image, ImageDraw, ImageFilter
HERE=os.path.dirname(os.path.abspath(__file__)); N=1024; K=2; M=N*K
PERIOD=3.3; HIGH=3.9; STRIP=(3.96,4.52); WIDE=.46; FOOT=.5
def pebble(r,x0,y0,x1,y1,k=.48):
    """a stone: rectangle with round, uneven corners"""
    w,h=x1-x0,y1-y0; c=min(w*.45,h*k); P=[]
    for cx,cy,a in ((x1,y1,0),(x0,y1,1),(x0,y0,2),(x1,y0,3)):
        q=c*r.uniform(.45,1.2); e=min(w*.45,q*r.uniform(.9,1.7)); sx=(1,-1,-1,1)[a]; sy=(1,1,-1,-1)[a]
        for t in np.linspace(0,math.pi/2,4): u=a*math.pi/2+t; P.append((cx-sx*e+e*math.cos(u)+r.normal(0,h*.015),cy-sy*q+q*math.sin(u)+r.normal(0,h*.02)))
    return P
def stone():
    r=np.random.default_rng(6); pm=M/5.; MORTAR=(132,128,120); D=(92,88,84); T=[(242,244,244),(226,230,232),(254,254,247),(211,217,224),(240,234,220),(219,217,205)]
    def draw(d,P,c,H):
        for ox in (-M,0,M):
            for oy in (-H,0,H) if H else (0,):
                Q=[(x+ox,y+oy) for x,y in P]
                if max(q[0] for q in Q)>0 and min(q[0] for q in Q)<M: d.polygon(Q,fill=tuple(map(int,c)))
    def put(d,x0,y0,x1,y1,H,k=.48,g=.009,bend=lambda x,y:0.):
        c=np.array(T[int(r.choice(6,p=[.28,.24,.12,.14,.12,.10]))]); P=[(x,y+bend(x,y)) for x,y in pebble(r,x0+g,y0+g,x1-g,y1-g,k)]; P=[np.array(p)*pm for p in P]; m=np.mean(P,0); out=lambda p:m+(p-m)*(1+.011*pm/max(1,np.linalg.norm(p-m)))
        draw(d,[tuple(out(p)) for p in P],D,H); draw(d,[tuple(p) for p in P],c,H)
        for _ in range(1+(x1-x0>.4)): # softer tones in the stone
            if r.random()<.6: f=r.uniform(-.3,.3); a,b=r.uniform(.10,.22),r.uniform(.14,.26); draw(d,[(m[0]+f*(x1-x0)*pm+math.cos(t)*(x1-x0)*pm*a*r.uniform(.8,1.2),m[1]+math.sin(t)*(y1-y0)*pm*b*r.uniform(.8,1.2)) for t in np.linspace(0,2*math.pi,11)[:-1]],np.minimum(255,c+(10 if r.random()<.5 else -15)),H)
    # rubble: courses of very different height that wander; some long stones, some that reach through two courses
    H=round(PERIOD*pm); im=Image.new('RGB',(M,H),MORTAR); d=ImageDraw.Draw(im); w1,w2=2*math.pi/5,2*math.pi/PERIOD
    bend=lambda x,y:.026*math.sin(w1*2*x+w2*y+1.)+.016*math.sin(w1*5*x-w2*2*y+2.)+.009*math.sin(w1*11*x+w2*3*y)
    rows=[]
    while sum(rows)<PERIOD-.10: rows.append(r.choice([.095,.115,.135,.16,.19],p=[.18,.26,.26,.20,.10]))
    rows=np.array(rows)*PERIOD/sum(rows); tops=np.r_[0,np.cumsum(rows)]; taken=[[] for _ in rows]
    for i,h in enumerate(rows):
        for _ in range(2): # stones through two courses
            if i<len(rows)-1 and h+rows[i+1]<.30 and r.random()<.45:
                x=r.uniform(.3,4.2); w=r.uniform(.22,.42)
                if all(x+w<a-.12 or x>b+.12 for a,b in taken[i]+taken[i+1]): taken[i].append((x,x+w)); taken[i+1].append((x,x+w)); put(d,x,tops[i],x+w,tops[i+2],H,.40,bend=bend)
    for i,h in enumerate(rows):
        T_=sorted(taken[i]); o_=r.uniform(0,.5); gaps=[(b,c) for (a,b),(c,e) in zip(T_,T_[1:])]+[(T_[-1][1],T_[0][0]+5)] if T_ else [(o_,o_+5.)]
        for a,b in gaps:
            x=a
            while x<b-.01:
                w=max(h*r.uniform(1.35,1.9),r.uniform(*((.16,.26),(.26,.44),(.46,.80))[int(r.choice(3,p=[.26,.48,.26]))])); w=b-x if b-x-w<max(.14,h*1.2) else w; t=r.uniform(-.013,.013)
                if h>.165 and w>.35 and r.random()<.4: q=r.uniform(.35,.65); put(d,x,tops[i],x+w,tops[i]+h*q,H,bend=bend); f=r.uniform(.3,.7); put(d,x,tops[i]+h*q,x+w*f,tops[i+1],H,bend=bend); put(d,x+w*f,tops[i]+h*q,x+w,tops[i+1],H,bend=bend)
                else: put(d,x,tops[i]+max(0,t),x+w,tops[i+1]+min(0,t),H,bend=bend)
                x+=w
    whole=Image.new('RGB',(M,M),MORTAR); whole.paste(im,(0,M-H)); whole.paste(im,(0,M-2*H)); whole.paste(MORTAR,(0,0,M,M-round(HIGH*pm)))
    # the two strips
    big=[]
    while sum(big)<4.85: big.append(r.uniform(.20,.35))
    big=np.array(big)*5/sum(big); strips=[]
    for s,base in enumerate(STRIP):
        im=Image.new('RGB',(M,round(.48*pm)),MORTAR); d=ImageDraw.Draw(im); z=0.; Y=lambda a:.46-a # a: metres away from the corner
        for i,q in enumerate(big):
            l=((.44,.25),(.27,.42))[i%2][s]+r.uniform(-.03,.02); n=0 if l>.36 else 2 if q>.25 else 1
            for k in range(n): put(d,z+q*k/n,Y(WIDE+.01),z+q*(k+1)/n,Y(l),None,.40)
            put(d,z,Y(l),z+q,Y(-.14),None,.22); z+=q # drawn past the corner: the stone goes round it
        strips.append(im)
    # the foot of the wall: two damp tones with an uneven edge, then moss in the joints
    def damp(im,side):
        a=np.asarray(im).astype(float); n=M; k=np.arange(n)
        for top,var,c in ((FOOT-.08,.07,(.89,.91,.86)),(.20,.06,(.83,.87,.78))):
            g=sum(q*np.interp(k*m/n,np.arange(m+1),np.r_[(u:=r.uniform(-1,1,m)),u[0]]) for m,q in ((7,1.),(17,.6),(43,.35))); e=(top+var*g)*pm
            if side: e=np.interp(np.arange(a.shape[0]),np.linspace(0,a.shape[0],12),(top+var*r.uniform(-1,1,12))*pm); w=np.clip((e[:,None]-np.arange(M)[None])/10,0,1)
            else: w=np.clip((e[None]-(a.shape[0]-1-np.arange(a.shape[0]))[:,None])/10,0,1)
            a*=1-w[...,None]*(1-np.array(c))
        return Image.fromarray(np.uint8(a))
    whole=damp(whole,False)
    for im,base in zip(strips,STRIP): whole.paste(damp(im,True),(0,M-round((base+.46)*pm)))
    mean=tuple(int(q) for q in np.asarray(whole.crop((0,M-round(3.8*pm),M,M-round(.7*pm)))).reshape(-1,3).mean(0)); whole.paste(mean,(0,M-round(4.495*pm),M,M-round(4.445*pm)))
    whole.resize((N,N),Image.LANCZOS).quantize(96).save(os.path.join(HERE,'stone.png'),optimize=True); print('stone mean',mean)
def slate():
    r=np.random.default_rng(12); X=6.7; Y=4.2; g=np.zeros((N,N,3))+(222,227,238); xx=np.arange(N)/N*X; yy=np.arange(N)/N*Y
    def noise(cx,cy):
        c=r.uniform(-1,1,(cy,cx)); tx=np.arange(N)*cx/N; ty=np.arange(N)*cy/N; i=tx.astype(int); j=ty.astype(int); f=tx-i; e=ty-j; f=f*f*(3-2*f); e=e*e*(3-2*e); I=(i+1)%cx; J=(j+1)%cy
        return (c[np.ix_(j,i)]*(1-f)+c[np.ix_(j,I)]*f)*(1-e)[:,None]+(c[np.ix_(J,i)]*(1-f)+c[np.ix_(J,I)]*f)*e[:,None]
    def lay(m,c): g[:]=g*(1-m[...,None])+np.array(c)*m[...,None]
    n1=noise(24,18)+.5*noise(60,44); lay(np.clip((n1-.42)/.08,0,1)*.8,(238,241,248)); n2=noise(22,20)+.5*noise(58,46); lay(np.clip((n2-.48)/.08,0,1)*.8,(204,209,221)); lay(np.clip((noise(17,15)-.62)/.1,0,1)*.7,(206,217,240))
    fine=.55*noise(52,38)+.4*noise(110,80); moss=np.zeros((N,N)) # moss: soft spots, more towards the eave
    for x,y,a,b,k in ((.75,3.55,.42,.24,1.),(2.1,3.15,.30,.16,.8),(3.7,1.75,.62,.30,1.),(4.35,2.15,.35,.2,.9),(5.9,3.5,.55,.22,1.),(1.5,2.2,.25,.14,.7),(5.2,2.75,.28,.15,.8),(3.0,3.75,.35,.14,.8),(.3,1.2,.22,.13,.6),(6.2,1.5,.25,.13,.6),(2.6,.9,.2,.12,.5)):
        dx=np.abs(xx-x); dx=np.minimum(dx,X-dx); moss=np.maximum(moss,k-np.sqrt((dx[None]/a)**2+((yy-y)[:,None]/b)**2)*k*.75)
    m=np.clip((moss+fine*.55-.28)/.30,0,1); lay(m*.75,(252,246,196)); m=np.clip((moss+fine*.5-.62)/.25,0,1); lay(m*.8,(246,234,158))
    mean=g[:int(N*.95)].reshape(-1,3).mean(0); g[int(N*4.1/Y):]=mean; Image.fromarray(np.uint8(np.clip(g,0,255))).quantize(96).save(os.path.join(HERE,'slate.png'),optimize=True); print('slate mean',mean.astype(int))
if __name__=='__main__': stone(); slate()
