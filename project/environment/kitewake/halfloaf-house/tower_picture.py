# Paints tower.png for the bell tower, 1024 x 1024, 72 dots a metre. python3 tower_picture.py
# CELLS: name: (left, bottom in dots from below, width, height in metres)
import os,math,numpy as np
HERE=os.path.dirname(os.path.abspath(__file__)); D=72
CELLS=dict(up=(0,632,10.4,5.4),low=(0,300,7.0,4.4),pil=(764,392,1.7,8.6),pil2=(894,392,1.7,8.6),pier=(520,300,1.7,4.4),pier2=(650,300,1.5,4.4),rim=(0,212,14.2,1.1),plank=(0,112,8.0,1.3),ivy=(600,8,2.6,2.6),dark=(800,8,3.0,2.6),slab=(0,8,8.0,1.3))
if __name__=='__main__':
    from PIL import Image,ImageDraw
    from pictures import mottle,stones,cracks,soft,blob,I
    K=3; im=Image.new('RGB',(1024*K,1024*K),(190,170,140)); q=D*K; BASE=np.array((221,196,150)); ST=np.array((203,183,152)); r=np.random.default_rng(31)
    def cell(n,draw,bg):
        x,y,w,h=CELLS[n]; o=Image.new('RGB',(round(w*q),round(h*q)),I(bg)); d=ImageDraw.Draw(o); draw(d,lambda P:[(a*q,(h-b)*q) for a,b in P],w,h); im.paste(o,(x*K,1024*K-y*K-o.size[1]))
    def block(d,F,x0,y0,x1,y1,c,line=.022):
        c=c*r.choice([1.,.95,1.04,.98,.92])*np.array([(1,1,1),(1.02,1,.95),(1.,1,1.01)][int(r.integers(3))]); P=soft(r,x0+.012,y0+.012,x1-.012,y1-.012,.07); d.polygon(F(P),fill=I(c*.92)); m=np.array(((x0+x1)/2,(y0+y1)/2)); Q=[tuple(m+(np.array(p)-m)*(.90,.86)+(-.01,.012)) for p in P]; d.polygon(F(Q),fill=I(c))
        for _ in range(int(3+6*(x1-x0)*(y1-y0))): d.polygon(F([(min(x1-.05,max(x0+.05,a)),min(y1-.05,max(y0+.05,b))) for a,b in blob(r,r.uniform(x0+.1,x1-.1),r.uniform(y0+.08,y1-.08),r.uniform(.04,.14),r.uniform(.03,.08),9)]),fill=I(c*r.choice([.94,.97,1.04])))
        d.line(F(P+P[:2]),fill=(82,64,50),width=int(q*line))
    def loose(w,h,n,keep=lambda x,y:True): # stones in the plaster, in small groups
        L=[]
        while len(L)<n:
            x,y=r.uniform(.3,w-.3),r.uniform(.3,h-.3); a,b=r.uniform(.34,.62),r.uniform(.22,.32)
            if keep(x,y) and all(abs(x-u)>(a+c)/2+.02 or abs(y-v)>(b+e)/2+.02 for u,v,c,e in L): L.append((x,y,a,b))
        return L
    def wall(n):
        def f(d,F,w,h): mottle(d,F,r,0,w,0,h,BASE,int(w*h*2.6)); stones(d,F,r,q,loose(w,h,n),BASE); cracks(d,F,r,q,[(r.uniform(.5,w-.5),r.uniform(.6,h-.3),.4) for _ in range(5)],BASE)
        return f
    cell('up',wall(44),BASE); cell('low',wall(26),BASE)
    def pillar(d,F,w,h): # plaster with stones, a chain of stones on both edges
        mottle(d,F,r,0,w,0,h,BASE,30); stones(d,F,r,q,loose(w,h,16,lambda x,y:.6<x<w-.6),BASE)
        for s in (0,1):
            y=0; i=s
            while y<h-.2: a=r.uniform(.42,.54); y1=min(h,y+a) if h-y-a>.25 else h; l=(.62,.40)[i%2]*r.uniform(.9,1.1); block(d,F,*((0,y,l,y1) if s==0 else (w-l,y,w,y1)),ST); y=y1; i+=1
    cell('pil',pillar,BASE); cell('pil2',pillar,BASE)
    def ashlar(row):
        def f(d,F,w,h):
            y=0; i=0
            while y<h-.2:
                a=r.uniform(*row); y1=min(h,y+a) if h-y-a>.3 else h; cut=[0,w*r.uniform(.36,.46) if i%2 else w*r.uniform(.56,.66),w]
                for x0,x1 in zip(cut,cut[1:]): block(d,F,x0,y,x1,y1,ST)
                y=y1; i+=1
        return f
    cell('pier',ashlar((.46,.62)),(110,92,74)); cell('pier2',ashlar((.46,.62)),(110,92,74))
    def line_of(d,F,w,h):
        x=0
        while x<w-.3: l=r.uniform(.85,1.35); x1=min(w,x+l) if w-x-l>.6 else w; block(d,F,x,0,x1,.52,ST); block(d,F,x,.56,x1,1.08,ST*1.04); x=x1
    cell('rim',line_of,(110,92,74)); cell('slab',lambda d,F,w,h:[block(d,F,x,y,x+1.0,y+.65,ST*.97) for y in (0,.65) for x in np.arange(-.5*(y>0),w,1.0)],(110,92,74))
    def plank(d,F,w,h):
        for i in range(5):
            c=np.array((132,104,80))*(1,.92,1.05,.96,1.02)[i]; d.rectangle([0,i*h/5*q,w*q,(i+1)*h/5*q],fill=I(c))
            for _ in range(40): a=r.uniform(0,w); y=(i+r.uniform(.1,.9))*h/5; d.line(F([(a,y),(a+r.uniform(.2,.9),y+r.uniform(-.01,.01))]),fill=I(c*r.choice([.72,.84,1.1])),width=int(q*.01))
            d.line([(0,i*h/5*q),(w*q,i*h/5*q)],fill=(60,43,32),width=int(q*.02))
    cell('plank',plank,(132,104,80))
    def ivy(d,F,w,h):
        for k in range(330):
            x,y,s,a=r.uniform(0,w),r.uniform(0,h),r.uniform(.09,.16),r.uniform(-.6,.6)-math.pi/2; g=np.array([(122,142,84),(106,126,74),(138,156,94),(94,114,68)][int(r.integers(4))]); P=[(x+s*m*math.cos(a+t),y+s*m*math.sin(a+t)) for t,m in ((0,1.25),(.75,.62),(1.25,1.0),(2.1,.62),(math.pi,.45),(-2.1,.62),(-1.25,1.0),(-.75,.62))]; d.polygon(F(P),fill=I(g)); d.line(F(P+P[:1]),fill=(60,70,46),width=int(q*.012)); d.line(F([P[4],P[0]]),fill=I(g*.72),width=int(q*.008))
    cell('ivy',ivy,(82,96,60))
    cell('dark',lambda d,F,w,h:(mottle(d,F,r,0,w,0,h,np.array((104,91,78)),30),stones(d,F,r,q,loose(w,h,14),np.array((104,91,78)))),(104,91,78))
    im.resize((1024,1024),Image.LANCZOS).quantize(256).save(os.path.join(HERE,'tower.png'),optimize=True)
