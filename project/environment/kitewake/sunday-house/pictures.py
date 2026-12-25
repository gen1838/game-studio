# python3 pictures.py -> stone.png and slate.png (4 x 4 m, tiles). Both are near white; the island's colours make them grey.
# stone.png, 5 x 5 m: the lowest 3.9 m are rubble and repeat both ways. Above lie two strips of the larger stones at corners and
# openings, lying on their side: left to right is up the wall, from the lower edge of the strip upwards is away from the corner.
# Both strips have the same joints; where one has a long stone, the other has a short one.
import os, math, numpy as np; from PIL import Image, ImageDraw
HERE=os.path.dirname(os.path.abspath(__file__)); N=1024; K=2; M=N*K
def wrap(d,P,c,H=M):
    for ox in (-M,0,M):
        for oy in (-H,0,H) if H else (0,):
            Q=[(x+ox,y+oy) for x,y in P]
            if max(q[0] for q in Q)>0 and min(q[0] for q in Q)<M: d.polygon(Q,fill=c)
def pebble(r,x0,y0,x1,y1,k=.48):
    """a stone: rectangle with round, uneven corners"""
    w,h=x1-x0,y1-y0; c=min(w*.45,h*k); P=[]
    for cx,cy,a in ((x1,y1,0),(x0,y1,1),(x0,y0,2),(x1,y0,3)):
        q=c*r.uniform(.55,1.15); sx=(1,-1,-1,1)[a]; sy=(1,1,-1,-1)[a]
        for t in np.linspace(0,math.pi/2,4): u=a*math.pi/2+t; P.append((cx-sx*q+q*math.cos(u)+r.normal(0,h*.018),cy-sy*q+q*math.sin(u)+r.normal(0,h*.018)))
    return P
HIGH=3.9; STRIP=(3.96,4.52); WIDE=.46 # metres from the lower edge of the picture; the same numbers are in stonework.py
def stone():
    r=np.random.default_rng(5); pm=M/5.; H=round(HIGH*pm); MORTAR=(150,142,129); D=(104,96,88); T=[(244,244,240),(230,232,232),(255,254,246),(214,220,226),(242,234,218),(222,218,204)]
    whole=Image.new('RGB',(M,M),MORTAR)
    def put(d,x0,y0,x1,y1,H,k=.48,g=.013):
        c=np.array(T[int(r.choice(6,p=[.28,.24,.12,.14,.12,.10]))]); P=pebble(r,(x0+g)*pm,(y0+g)*pm,(x1-g)*pm,(y1-g)*pm,k); m=np.mean(P,0); out=lambda p:m+(p-m)*(1+.012*pm/max(1,np.linalg.norm(p-m)))
        wrap(d,[tuple(out(np.array(p))) for p in P],D,H); wrap(d,P,tuple(c),H)
        if r.random()<.55: # one softer tone in the stone
            a,b=r.uniform(.10,.24),r.uniform(.14,.28); s=r.choice((-1,1)); q=[(m[0]+s*(x1-x0)*pm*.16+math.cos(t)*(x1-x0)*pm*a*r.uniform(.8,1.2),m[1]+math.sin(t)*(y1-y0)*pm*b*r.uniform(.8,1.2)) for t in np.linspace(0,2*math.pi,11)[:-1]]; wrap(d,q,tuple(np.minimum(255,c+(12 if r.random()<.5 else -16))),H)
    # rubble
    im=Image.new('RGB',(M,H),MORTAR); d=ImageDraw.Draw(im); rows=[]
    while sum(rows)<HIGH-.12: rows.append(r.choice([.13,.15,.17,.20]))
    y=0.; j=lambda:r.uniform(-.012,.012)
    for h in np.array(rows)*HIGH/sum(rows):
        x=r.uniform(0,.4); end=x+5.
        while x<end-.05:
            w=r.uniform(1.8,4.0)*min(h,.155); w=end-x if end-x-w<.24 else w
            if h>.15 and r.random()<.14 and w>.3: put(d,x,y+j(),x+w,y+h*.5,H); put(d,x,y+h*.5,x+w*.55,y+h+j(),H); put(d,x+w*.55,y+h*.5,x+w,y+h+j(),H)
            else: put(d,x,y+j(),x+w,y+h+j(),H)
            x+=w
        y+=h
    whole.paste(im,(0,M-H))
    # the two strips
    big=[]
    while sum(big)<4.85: big.append(r.uniform(.22,.33))
    big=np.array(big)*5/sum(big)
    for s,base in enumerate(STRIP):
        im=Image.new('RGB',(M,round(.50*pm)),MORTAR); d=ImageDraw.Draw(im); z=0.; Y=lambda a:.48-a # a: metres away from the corner
        for i,q in enumerate(big):
            l=((.44,.25),(.27,.42))[i%2][s]+r.uniform(-.025,.02); n=0 if l>.36 else 2 if q>.26 else 1
            for k in range(n): put(d,z+q*k/n,Y(WIDE+.01),z+q*(k+1)/n,Y(l),None,.40)
            put(d,z,Y(l),z+q,Y(-.14),None,.22); z+=q # drawn past the corner: the stone goes round it
        whole.paste(im,(0,M-round((base+.48)*pm)))
    whole.resize((N,N),Image.LANCZOS).quantize(48).save(os.path.join(HERE,'stone.png'),optimize=True)
def slate():
    r=np.random.default_rng(9); pm=M/4.; im=Image.new('RGB',(M,M),(240,241,240)); d=ImageDraw.Draw(im)
    for i in range(150):
        x,y=r.uniform(0,4,2); a,b=r.uniform(.07,.26),r.uniform(.05,.14); e=r.uniform(-.5,.5); P=[]
        for t in np.linspace(0,2*math.pi,14)[:-1]: q=r.uniform(.72,1.2); u,v=a*q*math.cos(t),b*q*math.sin(t); P.append(((x+u*math.cos(e)-v*math.sin(e))*pm,(y+u*math.sin(e)+v*math.cos(e))*pm))
        wrap(d,P,[(255,255,250),(228,230,232),(248,248,240),(219,220,218)][i%4])
    for i in range(26): # scratches
        x,y=r.uniform(0,4,2); a=r.uniform(.05,.12); e=r.uniform(-.4,.4); wrap(d,[((x-a)*pm,(y-e*a)*pm),(x*pm,(y+.016)*pm),((x+a)*pm,(y+e*a)*pm),(x*pm,(y-.014)*pm)],(186,188,188))
    im.resize((N,N),Image.LANCZOS).quantize(32).save(os.path.join(HERE,'slate.png'),optimize=True)
if __name__=='__main__': stone(); slate()
