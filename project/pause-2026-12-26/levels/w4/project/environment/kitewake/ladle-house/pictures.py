# python3 pictures.py -> stone.png, 5 x 5 m, near white; the island's wall colour makes it granite. Laid out as Sunday's (../sunday-house/pictures.py):
# squared blocks in courses of about .42 m from 0 to 3.9 m, repeating sideways, and every 3.3 m upwards; two strips of corner stones above,
# lying on their side; between them a line in the mean tone for the far versions. The lowest .4 m is the damp foot.
import os, math, numpy as np; from PIL import Image, ImageDraw
HERE=os.path.dirname(os.path.abspath(__file__)); N=1024; K=2; M=N*K
PERIOD=3.3; HIGH=3.9; STRIP=(3.96,4.52); WIDE=.46; FOOT=.4
def pebble(r,x0,y0,x1,y1,k=.48):
    """a stone: rectangle with round, uneven corners"""
    w,h=x1-x0,y1-y0; c=min(w*.45,h*k); P=[]
    for cx,cy,a in ((x1,y1,0),(x0,y1,1),(x0,y0,2),(x1,y0,3)):
        q=c*r.uniform(.45,1.2); e=min(w*.45,q*r.uniform(.9,1.7)); sx=(1,-1,-1,1)[a]; sy=(1,1,-1,-1)[a]
        for t in np.linspace(0,math.pi/2,4): u=a*math.pi/2+t; P.append((cx-sx*e+e*math.cos(u)+r.normal(0,h*.015),cy-sy*q+q*math.sin(u)+r.normal(0,h*.02)))
    return P
def stone():
    r=np.random.default_rng(4); pm=M/5.; MORTAR=(168,161,153); D=(98,92,88); T=[(240,238,232),(228,227,224),(250,246,236),(216,217,220),(240,234,224),(224,221,214)]
    def draw(d,P,c,H):
        for ox in (-M,0,M):
            for oy in (-H,0,H) if H else (0,):
                Q=[(x+ox,y+oy) for x,y in P]
                if max(q[0] for q in Q)>0 and min(q[0] for q in Q)<M: d.polygon(Q,fill=tuple(map(int,c)))
    def put(d,x0,y0,x1,y1,H,k=.19,g=.007,bend=lambda x,y:0.,turn=False):
        """one block: dark edge, tone, a lighter rim on its upper side, a few softer dabs"""
        c=np.array(T[int(r.choice(6,p=[.28,.24,.12,.13,.13,.10]))]); P=np.array([(x,y+bend(x,y)) for x,y in pebble(r,x0+g,y0+g,x1-g,y1-g,k)])*pm; m=P.mean(0); w,h=(x1-x0)*pm,(y1-y0)*pm
        draw(d,[tuple(p) for p in P],D,H); e=.011*pm; inner=m+(P-m)*np.array([1-2*e/w,1-2*e/h]); draw(d,[tuple(p) for p in inner],np.minimum(255,c+12),H)
        s=np.array([1-3.2*e/w,1-4.6*e/h]); off=np.array([.9*e,0]) if turn else np.array([.3*e,1.2*e]); draw(d,[tuple(p) for p in m+(P-m)*s+off],c,H) # y runs down
        for _ in range(2):
            if r.random()<.65: a,b=r.uniform(.08,.20),r.uniform(.10,.22); o=m+np.array([r.uniform(-.25,.25)*w,r.uniform(-.2,.2)*h]); draw(d,[(o[0]+math.cos(t)*w*a*r.uniform(.7,1.2),o[1]+math.sin(t)*h*b*r.uniform(.7,1.2)) for t in np.linspace(0,2*math.pi,10)[:-1]],np.clip(c+(9 if r.random()<.45 else -13),0,255),H)
        if r.random()<.10: o=m+np.array([r.uniform(-.2,.2)*w,-.42*h]); q=[o]; [q.append(q[-1]+np.array([r.uniform(-.05,.07)*w,.13*h])) for _ in range(4)]; d.line([tuple(p) for p in q],fill=(150,143,136),width=int(.006*pm)) # a crack
    H=round(PERIOD*pm); im=Image.new('RGB',(M,H),MORTAR); d=ImageDraw.Draw(im); w1,w2=2*math.pi/5,2*math.pi/PERIOD
    bend=lambda x,y:.014*math.sin(w1*2*x+w2*y+1.)+.008*math.sin(w1*5*x-w2*2*y+2.)
    rows=np.array([r.uniform(.35,.48) for _ in range(8)]); rows*=PERIOD/rows.sum(); y=0.
    for h in rows:
        x=o=r.uniform(0,.6)
        while x<o+5-.01:
            w=r.uniform(*((.32,.48),(.52,.72),(.72,1.0))[int(r.choice(3,p=[.26,.46,.28]))]); left=o+5-x; w=left if left-w<.30 else w; t=r.uniform(-.012,.012)
            if r.random()<.13: q=r.uniform(.42,.58); put(d,x,y,x+w,y+h*q,H,bend=bend); put(d,x,y+h*q,x+w,y+h,H,bend=bend)
            else: put(d,x,y+max(0,t),x+w,y+h+min(0,t),H,bend=bend)
            x+=w
        y+=h
    whole=Image.new('RGB',(M,M),MORTAR); whole.paste(im,(0,M-H)); whole.paste(im,(0,M-2*H)); whole.paste(MORTAR,(0,0,M,M-round(HIGH*pm)))
    big=[q for q in np.r_[rows,rows] ]; big=np.array([q for q,e in zip(big,np.cumsum(big)-np.array(big)) if e<5]); strips=[] # in line with the courses
    for s in range(2):
        im=Image.new('RGB',(M,round(.48*pm)),MORTAR); d=ImageDraw.Draw(im); z=0.; Y=lambda a:.46-a
        for i,q in enumerate(big):
            l=((.45,.27),(.29,.45))[i%2][s]+r.uniform(-.03,.01); l<.36 and put(d,z,Y(WIDE+.004),z+q,Y(l),None,turn=True); put(d,z,Y(l),z+q,Y(-.14),None,.20,turn=True); z+=q
        strips.append(im)
    def damp(im,side):
        a=np.asarray(im).astype(float); k=np.arange(M)
        for top,var,c in ((FOOT-.08,.06,(.90,.92,.88)),(.17,.05,(.86,.89,.82))):
            g=sum(q*np.interp(k*m/M,np.arange(m+1),np.r_[(u:=r.uniform(-1,1,m)),u[0]]) for m,q in ((7,1.),(17,.6),(43,.35)))
            if side: e=np.interp(np.arange(a.shape[0]),np.linspace(0,a.shape[0],12),(top+var*r.uniform(-1,1,12))*pm); w=np.clip((e[:,None]-np.arange(M)[None])/10,0,1)
            else: w=np.clip(((top+var*g)*pm)[None]/10-(a.shape[0]-1-np.arange(a.shape[0]))[:,None]/10,0,1)
            a*=1-w[...,None]*(1-np.array(c))
        return Image.fromarray(np.uint8(a))
    whole=damp(whole,False)
    for im,base in zip(strips,STRIP): whole.paste(damp(im,True),(0,M-round((base+.46)*pm)))
    mean=tuple(int(q) for q in np.asarray(whole.crop((0,M-round(3.8*pm),M,M-round(.7*pm)))).reshape(-1,3).mean(0)); whole.paste(mean,(0,M-round(4.495*pm),M,M-round(4.445*pm)))
    whole.resize((N,N),Image.LANCZOS).quantize(96).save(os.path.join(HERE,'stone.png'),optimize=True); print('stone mean',mean)
def tiles():
    """roof.png: 8 columns of 9 tiles, each with its own dabs. A tile is dark in the hollows at both sides and under the end of the tile above"""
    r=np.random.default_rng(9); n=1024; k=2; im=Image.new('RGB',(n*k,n*k)); d=ImageDraw.Draw(im); cw,ch=n*k/8,n*k/9
    for i in range(8):
        for j in range(9): # j counts from the ridge down
            x0,y0=i*cw,j*ch; c=np.array([(236,232,226),(224,216,208),(246,240,228),(212,200,192)][int(r.choice(4,p=[.4,.28,.2,.12]))]); d.rectangle([x0,y0,x0+cw,y0+ch],fill=tuple(int(u) for u in c))
            P=lambda Q:[(x0+a*cw,y0+b*ch) for a,b in Q]; e=lambda s,w:[(s+(1 if s==0 else -1)*(w+r.uniform(-.025,.025)),t) for t in np.linspace(0,1,8)]
            for _ in range(4):
                a,b,A,B=r.uniform(.28,.72),r.uniform(.25,.9),r.uniform(.04,.10),r.uniform(.07,.2); m=(1.08,.86,.90)[int(r.integers(3))]; t=np.linspace(0,2*math.pi,11)[:-1]; d.polygon(P([(a+A*math.cos(u)*r.uniform(.7,1.2),b+B*math.sin(u)*r.uniform(.7,1.2)) for u in t]),fill=tuple(int(u) for u in np.minimum(255,c*m)))
            for w,m in ((.27,(.80,.74,.74)),(.15,(.50,.42,.44))):
                for s in (0,1): d.polygon(P([(s,0)]+e(s,w)+[(s,1)]),fill=tuple(int(u) for u in c*np.array(m)))
            d.polygon(P([(0,0),(1,0)]+[(1-t,.17+.10*abs(2*t-1)+r.uniform(-.02,.02)) for t in np.linspace(0,1,9)]),fill=tuple(int(u) for u in c*np.array((.56,.48,.49))))
    im=im.resize((n,n),Image.LANCZOS); im.quantize(96).save(os.path.join(HERE,'roof.png'),optimize=True); print('roof mean',np.asarray(im).reshape(-1,3).mean(0).round())
if __name__=='__main__': stone(); tiles()
