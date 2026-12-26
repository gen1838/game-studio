# Paints the pictures of Halfloaf's houses. python3 pictures.py
# plaster.png, 4 x 4 m, for all houses, from below: plain plaster 0-2 m, 2-2.7 m stone for corners (left) and the door leaf (right, lying, scale .59), timber 2.75-4 m.
# crust.png, main house and mill only: worn walls of the house 5.5 x 6.4 m and of the mill 3.66 x 6.4 m at 110 dots a metre, above them the arch and the shingles of the mill.
# All in their own colours. The tiles are Ladle's roof.png.
import os,sys,math,numpy as np
from PIL import Image,ImageDraw
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(HERE,'..','harbour-house'))
import worn_picture as wp
from worn_picture import soft
I=lambda c:tuple(int(u) for u in np.clip(c,0,255)); BASE=np.array((226,189,137)); MILL=np.array((213,197,168)); WOOD=np.array((157,126,100)); STONE=np.array((198,181,157))
def blob(r,x,y,a,b,n=14): return [(x+a*math.cos(t)*k,y+b*math.sin(t)*k) for t,k in zip(np.linspace(0,2*math.pi,n+1)[:-1],r.uniform(.6,1.25,n))]
def mottle(d,F,r,x0,x1,y0,y1,c,k,wrap=None):
    """large soft-edged patches, as the wall is painted"""
    for i in range(k):
        t=[(1.035,1.06,1.12),(.955,.92,.88),(1.02,1.04,1.07),(.90,.84,.78),(.965,.94,.91)][int(r.choice(5,p=[.42,.20,.24,.05,.09]))]; big=r.uniform(.15,.55); P=blob(r,r.uniform(x0,x1),r.uniform(y0,y1),big,big*r.uniform(.45,1.2))
        for dx in ((-wrap[0],0,wrap[0]) if wrap else (0,)):
            for dy in ((-wrap[1],0,wrap[1]) if wrap else (0,)): d.polygon(F([(x+dx,y+dy) for x,y in P]),fill=I(c*np.array(t)))
def stones(d,F,r,q,L,c):
    """stones that show through the plaster. L: x, y, width, height"""
    for x,y,w,h in L:
        P=soft(r,x-w/2,y-h/2,x+w/2,y+h/2,.06); f=c*np.array([(.93,.95,.99),(.88,.88,.92),(.97,.99,1.02)][int(r.integers(3))]); d.polygon(F(P),fill=I(f)); m=np.array((x,y)); d.polygon(F([tuple(m+(np.array(p)-m)*(.72,.66)+(-.01,.01)) for p in P]),fill=I(f*1.05)); n=len(P); a=int(r.integers(n))
        for k0,k1 in ((a,a+int(n*.55)),(a+int(n*.62),a+int(n*.92))): d.line(F([P[k%n] for k in range(k0,k1)]),fill=I(c*(.47,.40,.38)),width=max(1,round(q*.016)))
def cracks(d,F,r,q,L,c):
    for x,y,l in L:
        a=r.uniform(-2.4,-.7); P=[(x,y)]
        for _ in range(5): a+=r.uniform(-.8,.8); P.append((P[-1][0]+l/5*math.cos(a),P[-1][1]+l/5*math.sin(a)))
        d.line(F(P),fill=I(c*(.52,.44,.40)),width=max(1,round(q*.012)))
def plaster():
    K=2; q=256*K; n=1024*K; r=np.random.default_rng(11); im=Image.new('RGB',(n,n),I(BASE)); d=ImageDraw.Draw(im); F=lambda P:[(x*q,n-y*q) for x,y in P]
    mottle(d,F,r,0,4,0,2,BASE,64,(4,2)); cracks(d,F,r,q,[(.7,1.25,.35),(2.3,1.0,.3),(3.3,1.35,.3)],BASE)
    d.rectangle(F([(0,4),(4,2)]),fill=I(STONE))
    d.rectangle(F([(0,2.72),(2.42,2.0)]),fill=I(BASE*.97))
    for i in range(6): # six corner stones, each with its round edge on the plaster
        x=.4*i; c=STONE*(1,.95,1.04,.98,1.02,.92)[i]; P=soft(r,x+.012,2.012,x+.388,2.69,.075); d.polygon(F(P),fill=I(c*.92)); m=np.array((x+.2,2.351)); Q=[tuple(m+(np.array(p)-m)*(.86,.90)+(-.008,.012)) for p in P]; d.polygon(F(Q),fill=I(c))
        for _ in range(5): B=blob(r,x+r.uniform(.12,.28),r.uniform(2.15,2.55),r.uniform(.04,.09),r.uniform(.04,.09),9); d.polygon(F(B),fill=I(c*r.choice([.94,.97,1.04])))
        d.line(F(P+P[:2]),fill=(70,52,42),width=int(q*.016))
    # door leaf, 1.2 wide and 2.2 high, lying: its foot at x 2.5
    k=.59; c0=np.array((160,126,98)); X=lambda P:F([(2.5+z*k,2.0+u*k) for u,z in P])
    for i in range(5):
        u=.24*i; c=c0*(1,.93,1.06,.97,1.04)[i]; d.polygon(X([(u,0),(u+.24,0),(u+.24,2.3),(u,2.3)]),fill=I(c))
        for _ in range(8): a=r.uniform(u+.03,u+.21); z=r.uniform(0,1.8); l=r.uniform(.2,.8); d.line(X([(a+.006*math.sin(5*t+a*9),min(2.3,z+t*l)) for t in np.linspace(0,1,6)]),fill=I(c*r.choice([.74,.84,1.12])),width=int(q*.006))
    for i in range(6): d.line(X([(.24*i,0),(.24*i,2.3)]),fill=(56,38,28),width=int(q*.014)); d.line(X([(.24*i+.018,0),(.24*i+.018,2.3)]),fill=I(c0*1.18),width=int(q*.006))
    d.rectangle(F([(3.88,2.14),(4,2.0)]),fill=I(BASE*(.985,.97,.955))) # mean tone, for the far versions
    for i in range(5): # timber
        y0,y1=2.75+.25*i,3.+.25*i; c=WOOD*(1.,.94,1.05,.97,1.02)[i]; d.rectangle(F([(0,y1),(4,y0)]),fill=I(c))
        for _ in range(46): y=r.uniform(y0+.02,y1-.02); l=r.uniform(.15,.8); x=r.uniform(0,3.8); d.line(F([(min(4,x+l*t),y+.005*math.sin(5*t+x*7)) for t in np.linspace(0,1,6)]),fill=I(c*r.choice([.70,.80,.88,1.09])),width=int(q*r.choice([.005,.007,.010])))
    im.resize((1024,1024),Image.LANCZOS).quantize(220).save(os.path.join(HERE,'plaster.png'),optimize=True)
def crust():
    K=3; q=110*K; n=1024; r=np.random.default_rng(8); im=Image.new('RGB',(n,n),(200,181,150))
    def part(w,h,c,k,S,C,seed):
        r=np.random.default_rng(seed); o=Image.new('RGB',(round(w*q),round(h*q)),I(c)); d=ImageDraw.Draw(o); F=lambda P:[(x*q,(h-y)*q) for x,y in P]; mottle(d,F,r,0,w,0,h,c,k); stones(d,F,r,q,S,c); cracks(d,F,r,q,C,c)
        for i in range(14): x=r.uniform(0,w); d.polygon(F([(x-.4,0),(x-.2,.10+r.uniform(0,.12)),(x+.2,.12+r.uniform(0,.14)),(x+.4,0)]),fill=I(c*(.90,.85,.80))) # damp foot
        return o.resize((round(w*110),round(h*110)),Image.LANCZOS)
    # as on the long wall of the drawing: distance from the near corner, height
    S=[(1.02,1.05,.62,.42),(1.42,1.62,.50,.30),(.85,2.05,.50,.28),(.62,2.33,.46,.28),(1.30,2.20,.40,.24),(.62,1.35,.42,.26),(1.05,.62,.36,.22),(3.05,2.55,.50,.28),(3.65,2.42,.36,.22),(.70,4.35,.40,.22),(1.75,4.52,.48,.28),(3.2,4.28,.42,.24),(3.62,4.42,.30,.18),(2.35,5.40,.36,.22),(.72,5.62,.34,.2),(2.6,3.3,.3,.18),(4.55,3.4,.36,.22),(4.4,1.1,.42,.24),(4.75,1.36,.34,.22),(4.62,5.3,.36,.2),(2.7,.62,.44,.24),(3.15,.75,.34,.2)]
    im.paste(part(5.5,6.4,BASE,95,S,[(2.4,5.9,.5),(2.3,3.6,.4),(3.0,3.1,.5),(1.6,3.2,.4),(4.2,2.7,.5),(2.6,1.7,.4),(.9,4.9,.3)],21),(0,1024-704))
    S=[(.5,1.2,.5,.28),(.95,1.0,.42,.26),(.4,.85,.4,.24),(2.5,2.1,.6,.3),(2.0,2.4,.4,.24),(2.6,3.3,.52,.3),(2.1,3.05,.46,.26),(2.9,2.95,.4,.24),(1.0,3.7,.46,.26),(1.35,3.95,.34,.22),(.6,3.85,.3,.2),(3.1,4.6,.4,.24),(.5,5.2,.44,.26),(.85,5.45,.32,.2),(2.3,5.6,.36,.22),(1.7,.6,.5,.3),(1.25,.35,.44,.26),(2.2,.4,.42,.26),(3.2,.7,.4,.26),(3.25,1.6,.3,.2)]
    im.paste(part(3.66,6.4,MILL,60,S,[(1.5,4.6,.4),(2.6,1.5,.4),(.8,2.6,.3)],5),(1024-403,1024-704))
    # the arch as in the shared picture, without firelight
    t=Image.new('RGB',(1024,1024)); wp.arch(t,False); x0,y0,k,w,h=wp.ARCH; a=t.crop((round(x0*256),1024-round(y0*256)-round(h*256*k),round(x0*256)+round(w*256*k),1024-round(y0*256))); im.paste(a,(0,160)); print('arch cell',a.size)
    o=Image.new('RGB',(1024*K,150*K)); d=ImageDraw.Draw(o); cw=1024*K/12; ch=150*K # shingles
    for i in range(12):
        c=np.array((134,106,82))*(1,.92,1.08,.97,1.03,.88,1.05,.95,1.1,.9,1.,.96)[i]; x=i*cw; d.rectangle([x,0,x+cw,ch],fill=I(c))
        for _ in range(7): a=x+r.uniform(.1,.9)*cw; y=r.uniform(0,.7)*ch; d.line([(a,y),(a+r.uniform(-4,4),y+r.uniform(.15,.4)*ch)],fill=I(c*r.choice([.7,.82,1.1])),width=K*2)
        d.rectangle([x,0,x+cw,ch*.10],fill=I(c*.55)); d.line([(x,0),(x,ch)],fill=I(c*.45),width=K*3); d.line([(x,ch*.95),(x+cw,ch*.95)],fill=I(c*.5),width=K*2)
    im.paste(o.resize((1024,150),Image.LANCZOS),(0,0)); im.quantize(256).save(os.path.join(HERE,'crust.png'),optimize=True)
if __name__=='__main__': plaster(); crust()
