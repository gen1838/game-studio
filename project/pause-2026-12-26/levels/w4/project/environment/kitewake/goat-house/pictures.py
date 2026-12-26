# Paints the pictures of Mind the Goat's houses. python3 pictures.py
# timber.png, 4 x 4 m, from below: red stones 0-1 m, lying boards 1-2.75 m, five strips of timber grain to 4 m. In their own colours.
# shingle.png: 8 columns and 5 rows of shingles, near white, the roof colour of the island is laid over it.
import os,sys,math,numpy as np
from PIL import Image,ImageDraw
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(HERE,'..','harbour-house'))
from worn_picture import soft
I=lambda c:tuple(int(u) for u in np.clip(c,0,255))
def timber():
    K=2; q=256*K; n=1024*K; im=Image.new('RGB',(n,n),(84,48,35)); d=ImageDraw.Draw(im); r=np.random.default_rng(4); F=lambda P:[(x*q,n-y*q) for x,y in P]
    # stones, four courses; the last one ends at the seam of the picture
    z=0.
    for row,h in enumerate((.27,.25,.23,.25)):
        W=[]; 
        while sum(W)<3.75: W.append(r.uniform(.34,.64))
        W=np.array(W)*4/sum(W); x=0. ; off=0.
        for i,w in enumerate(W):
            c=np.array([(203,146,119),(192,133,107),(212,156,128),(186,126,102)][int(r.integers(4))])*r.uniform(.97,1.03); c=np.array((170,152,140)) if (row,i)==(1,4) else c
            P=soft(r,x+.005,z+.005,x+w-.005,z+h-.005,.080); m=np.array((x+w/2,z+h/2)); s=lambda e,dx=0,dy=0:[tuple(m+(np.array(p)-m)*(1-2*e/np.array([w,h]))+(dx,dy)) for p in P]
            d.polygon(F(P),fill=I(c*.80)); d.polygon(F(s(.010,-.003,.004)),fill=I(c*1.10)); d.polygon(F(s(.022,.003,-.005)),fill=I(c))
            for _ in range(3):
                u,v,A,B=x+r.uniform(.25,.75)*w,z+r.uniform(.3,.7)*h,r.uniform(.03,.08),r.uniform(.02,.045); d.polygon(F([(u+A*math.cos(t)*r.uniform(.6,1.2),v+B*math.sin(t)*r.uniform(.6,1.2)) for t in np.linspace(0,2*math.pi,10)[:-1]]),fill=I(c*r.choice([.90,.94,1.05])))
            x+=w
        z+=h
    def grain(x0,x1,y0,y1,c,k):
        for _ in range(k):
            y=r.uniform(y0+.02,y1-.02); l=r.uniform(.12,.7); x=r.uniform(x0,x1-l*.5); m=r.choice([.72,.82,.88,1.08]); P=[(x+l*t,y+.005*math.sin(5*t+x*7)) for t in np.linspace(0,1,6)]; d.line(F([(min(a,x1),b) for a,b in P]),fill=I(c*m),width=int(q*r.choice([.005,.007,.010])))
    # boards
    for i in range(7):
        y0,y1=1+.25*i,1.25+.25*i; J=[0.,r.uniform(1.,2.6),4.]
        for a,b in zip(J,J[1:]):
            c=np.array((176,146,118))*r.uniform(.94,1.05); d.rectangle(F([(a,y1),(b,y0)]),fill=I(c)); grain(a,b,y0,y1,c,int((b-a)*13)); d.line(F([(b,y0),(b,y1)]),fill=(78,57,42),width=int(q*.012))
        d.line(F([(0,y1-.016),(4,y1-.016)]),fill=(196,166,136),width=int(q*.010)); d.line(F([(0,y0),(4,y0)]),fill=(70,50,37),width=int(q*.020))
    d.rectangle(F([(0,1.012),(4,.996)]),fill=(70,50,37))
    # timber
    for i in range(5):
        y0,y1=2.75+.25*i,3.+.25*i; c=np.array((168,136,108))*(1.,.96,1.03,.98,1.01)[i]; d.rectangle(F([(0,y1),(4,y0)]),fill=I(c)); grain(0,4,y0,y1,c,46)
        for _ in range(1): x,y=r.uniform(.2,3.8),r.uniform(y0+.06,y1-.06); d.ellipse(F([(x-.03,y+.014),(x+.03,y-.014)]),fill=I(c*.62))
    im=im.resize((1024,1024),Image.LANCZOS); im.quantize(200).save(os.path.join(HERE,'timber.png'),optimize=True)
def shingle():
    n=1024; K=2; r=np.random.default_rng(6); im=Image.new('RGB',(n*K,n*K)); d=ImageDraw.Draw(im); cw,ch=n*K/8,n*K/5
    for i in range(8):
        for j in range(5): # from the ridge down
            x0,y0=i*cw,j*ch; c=np.array([(232,230,224),(216,214,210),(244,238,226),(240,222,208),(204,206,206)][int(r.choice(5,p=[.34,.22,.2,.12,.12]))]); d.rectangle([x0,y0,x0+cw,y0+ch],fill=I(c)); P=lambda Q:[(x0+a*cw,y0+b*ch) for a,b in Q]
            for _ in range(3): a=r.uniform(.15,.8); w=r.uniform(.06,.16); t0=r.uniform(0,.5); d.polygon(P([(a,t0),(a+w,t0+.05),(a+w*.8,t0+.4),(a+w*.2,t0+.5)]),fill=I(c*r.choice([.92,1.05])))
            for _ in range(9): a=r.uniform(.05,.95); t0=r.uniform(0,.8); l=r.uniform(.1,.45); d.line(P([(a+.006*math.sin(9*t),t0+l*t) for t in np.linspace(0,1,5) if t0+l*t<1]),fill=I(c*r.choice([.66,.78,.86])),width=int(K*r.choice([2,3,4])))
            for s in (0,1): e=[(s+(1 if s==0 else -1)*(.020+r.uniform(-.008,.008)),t) for t in np.linspace(0,1,8)]; d.polygon(P([(s,0)]+e+[(s,1)]),fill=I(c*.70))
            d.polygon(P([(0,0),(1,0)]+[(1-t,.09+r.uniform(-.015,.02)) for t in np.linspace(0,1,7)]),fill=I(c*np.array((.60,.56,.55))))
            d.line(P([(0,.945),(1,.945)]),fill=I(c*.42),width=int(K*4)); d.rectangle([x0,y0+.955*ch,x0+cw,y0+ch],fill=I(c*.84)) # the end of the shingle
    im=im.resize((n,n),Image.LANCZOS); im.quantize(96).save(os.path.join(HERE,'shingle.png'),optimize=True)
if __name__=='__main__': timber(); shingle()
