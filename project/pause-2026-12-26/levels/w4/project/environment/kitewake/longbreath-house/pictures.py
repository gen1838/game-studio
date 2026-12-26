# Paints the pictures of Long Breath's houses. python3 pictures.py
# pine.png, 4 x 4 m, from below: grey stones 0-1 m (chimney), seven boards 1-2.75 m (used standing), five strips of timber grain to 4 m.
# basalt.png: six stone columns of .47 x 4.8 m side by side (600 dots wide), at the right the door leaf and a strip of plain dark stone. All in their own colours.
# The shingles are Mind the Goat's shingle.png.
import os,sys,math,numpy as np
from PIL import Image,ImageDraw
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(HERE,'..','harbour-house'))
from worn_picture import soft
I=lambda c:tuple(int(u) for u in np.clip(c,0,255)); INK=(38,32,30)
def blob(r,x,y,a,b,n=10): return [(x+a*math.cos(t)*k,y+b*math.sin(t)*k) for t,k in zip(np.linspace(0,2*math.pi,n+1)[:-1],r.uniform(.6,1.25,n))]
def pine():
    K=2; q=256*K; n=1024*K; im=Image.new('RGB',(n,n),(70,58,48)); d=ImageDraw.Draw(im); r=np.random.default_rng(8); F=lambda P:[(x*q,n-y*q) for x,y in P]
    d.rectangle(F([(0,1),(4,0)]),fill=(92,90,86)); z=0.
    for h in (.21,.19,.20,.20,.20): # stones of the chimney
        W=[]
        while sum(W)<3.8: W.append(r.uniform(.22,.40))
        W=np.array(W)*4/sum(W); x=0.
        for w in W:
            c=np.array([(150,146,136),(160,155,144),(140,137,130),(154,147,134)][int(r.integers(4))])*r.uniform(.96,1.03); P=soft(r,x+.006,z+.006,x+w-.006,z+h-.006,.06); m=np.array((x+w/2,z+h/2)); d.polygon(F(P),fill=I(c*.84)); d.polygon(F([tuple(m+(np.array(p)-m)*(.88,.82)+(.004,.006)) for p in P]),fill=I(c)); d.polygon(F(blob(r,x+w*r.uniform(.3,.7),z+h*.5,.05,.03)),fill=I(c*r.choice([.94,1.05]))); d.line(F(P+P[:2]),fill=INK,width=int(q*.012)); x+=w
        z+=h
    def grain(y0,y1,c,k):
        for _ in range(k):
            y=r.uniform(y0+.02,y1-.02); l=r.uniform(.10,.6); x=r.uniform(0,4); m=r.choice([.62,.74,.84,1.12]); P=[(x+l*t,y+.004*math.sin(5*t+x*7)) for t in np.linspace(0,1,6)]; 
            for dx in (0,-4): d.line(F([(a+dx,b) for a,b in P]),fill=I(c*m),width=int(q*r.choice([.005,.007,.010])))
        for _ in range(4): # broad soft streaks
            y=r.uniform(y0+.05,y1-.05); x=r.uniform(0,3.2); l=r.uniform(.3,.8); w=r.uniform(.02,.04); d.polygon(F([(x,y),(x+l*.3,y+w),(x+l*.8,y+w*.8),(x+l,y),(x+l*.6,y-w)]),fill=I(c*r.choice([.93,1.06])))
    for i in range(7):
        y0,y1=1+.25*i,1.25+.25*i; c=np.array((134,115,98))*(1,.93,1.04,.97,.90,1.02,.95)[i]; d.rectangle(F([(0,y1),(4,y0)]),fill=I(c)); grain(y0,y1,c,34); d.line(F([(0,y1-.018),(4,y1-.018)]),fill=I(c*1.13),width=int(q*.008)); d.line(F([(0,y0),(4,y0)]),fill=INK,width=int(q*.020))
    d.rectangle(F([(0,1.012),(4,.996)]),fill=INK)
    for i in range(5): y0,y1=2.75+.25*i,3.+.25*i; c=np.array((134,113,95))*(1.,.95,1.04,.98,1.01)[i]; d.rectangle(F([(0,y1),(4,y0)]),fill=I(c)); grain(y0,y1,c,44)
    im.resize((1024,1024),Image.LANCZOS).quantize(200).save(os.path.join(HERE,'pine.png'),optimize=True)
def basalt():
    K=2; n=1024*K; im=Image.new('RGB',(n,n),(112,113,114)); d=ImageDraw.Draw(im); r=np.random.default_rng(3); s=1024/4.8*K; C0=np.array((127,129,130))
    for i in range(6): # columns: a broad face with a darker flank on both sides
        x0=100*i*K; X=lambda P:[(x0+u*100*K,n-z*s) for u,z in P]; z=0.; c=C0*(1,.94,1.05,.97,1.03,.91)[i]
        d.rectangle([x0,0,x0+100*K,n],fill=I(c))
        for _ in range(26): d.polygon(X(blob(r,r.uniform(.1,.9),r.uniform(0,4.8),r.uniform(.12,.35),r.uniform(.05,.28))),fill=I(c*r.choice([.93,.96,1.04,1.08])))
        for side in (0,1): d.polygon(X([(side,0)]+[(abs(side-(.15+r.uniform(-.02,.02))),t) for t in np.linspace(0,4.8,14)]+[(side,4.8)]),fill=I(c*(.80 if side else .88)))
        while z<4.4: # joints across, a little crooked, with a worn edge above and below
            z+=r.uniform(.65,1.25)
            if z>4.65: break
            t=r.uniform(-.05,.05); P=[(0,z+t+.03),(.16,z+t),(.5,z+r.uniform(-.03,.03)),(.84,z-t),(1,z-t+.03)]; d.polygon(X([(a,b+.045) for a,b in P]+[(a,b-.012) for a,b in P[::-1]]),fill=I(c*1.12)); d.polygon(X([(a,b-.010) for a,b in P]+[(a,b-.055) for a,b in P[::-1]]),fill=I(c*.84)); d.line(X(P),fill=INK,width=int(4.4*K))
        for _ in range(4): a,b=r.uniform(.2,.75),r.uniform(.3,4.5); d.line(X([(a,b),(a+r.uniform(-.1,.12),b-.09),(a+r.uniform(-.1,.15),b-.2)]),fill=I(c*.45),width=int(2*K))
        for u in (0,1): d.line(X([(u,0),(u,4.8)]),fill=INK,width=int(5*K))
    w=170*K; D=lambda P:[(620*K+u*w,n-(.02*w+v*w)) for u,v in P] # door leaf 1.3 x 2.3 m, standing, 170 dots a metre
    d.rectangle([606*K,n-2.36*w,n,n],fill=(118,92,70))
    for i in range(6):
        u=1.3*i/6-.02; c=np.array((140,122,104))*(1,.92,1.05,.96,1.03,.94)[i]; d.polygon(D([(u-.03*(i==0),-.02),(u+.26,-.02),(u+.26,2.34),(u-.03*(i==0),2.34)]),fill=I(c))
        for _ in range(26): a=r.uniform(u+.03,u+.19); b=r.uniform(0,2.1); d.line(D([(a+.005*math.sin(6*t),b+t*r.uniform(.98,1.02)) for t in np.linspace(0,r.uniform(.1,.5),5)]),fill=I(c*r.choice([.66,.78,1.1])),width=int(2*K))
        if i: d.line(D([(u,-.02),(u,2.34)]),fill=INK,width=int(3.4*K))
    im.resize((1024,1024),Image.LANCZOS).quantize(200).save(os.path.join(HERE,'basalt.png'),optimize=True)
if __name__=='__main__': pine(); basalt()
