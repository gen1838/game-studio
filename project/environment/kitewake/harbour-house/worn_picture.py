# python3 worn_picture.py -> worn.png, the one picture of the material `worn` for all islands. 4 x 4 m, 1024 x 1024, own colours:
# the island does not tint it. Main houses only, never in a far version.
# Lower half: bare patches of Shrug's plaster (outlines in ../shrug-house/worn.py). Upper half: painted doors and lintels of Sunday, the door leaf, arch and hearth wall of Ladle.
import os, sys, math, numpy as np; from PIL import Image, ImageDraw
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(HERE,'..','shrug-house')); from worn import WORN,SIZE,field
LEAF=(2.45,2.72,.42,1.2,2.98); ARCH=(.05,3.395,.6,3.75,.97); HEARTH=(2.99,2.72,.5,2.0,2.3) # Ladle: place, scale, size; as in ../ladle-house/ladle.py
ARCH_S=(0.,.54,.90,1.26,1.56,1.91,2.27,2.72,3.07,3.50,3.75) # joints of the arch, from its foot
SCALE=.6; DOORS=((.05,2.05),(.82,2.05),(1.59,2.05)); DW,DH=1.20,2.20; BEAMS=((2.40,2.05),(2.40,2.27),(2.40,2.49)); BW,BH=2.0,.28 # places from the lower left; sizes in real metres. The same numbers are in ../sunday-house/stonework.py
def patches():
    r=np.random.default_rng(8); w_,h_=1024,512; k=4; q=w_*k/SIZE[0]; im=Image.new('RGB',(w_*k,h_*k),(217,178,143)); d=ImageDraw.Draw(im)
    def blot(x,y,a,b,c,n=16):
        t=np.linspace(0,2*math.pi,n+1)[:-1]; e=1+.16*np.sin(2*t+r.uniform(0,6))+.10*np.sin(3*t+r.uniform(0,6))+r.normal(0,.04,n); d.polygon([((x+a*g*math.cos(u))*q,(y+b*g*math.sin(u))*q) for u,g in zip(t,e)],fill=c)
    for i in range(46): blot(r.uniform(0,4),r.uniform(0,2),r.uniform(.10,.34),r.uniform(.06,.16),[(227,194,160),(206,166,132),(222,186,151)][i%3])
    for x,y in ((3.42+.24,2-(1.26+.30)),(3.42-.12,2-(1.26+.22)),(3.70-.12,2-(.50+.33)),(.40,2-.24),(2.95,2-.22)): blot(x,y,.055,.08,(190,152,121))
    for i in range(60): blot(r.uniform(0,4),r.uniform(0,2),r.uniform(.006,.013),r.uniform(.005,.010),(188,148,116),7)
    for name,(pl,at,P) in WORN.items():
        hid=lambda p,o:p[0]==o[0] and p[0] in (.06,-.06,.99,4.14,-.1,.84) or p[1]==o[1]==0
        S=[(p,o) for p,o in zip(P,P[1:]+P[:1]) if not hid(p,o)]+([((0,P[0][1]),(0,P[-1][1]))] if name.endswith('gable') else []) # and one on the corner itself
        for a,b in S: # broken line, half of it outside the patch
            a,b=[(u*w_*k,(2-4*v)*q) for u,v in (field(name,*a),field(name,*b))]
            L=math.dist(a,b); n=max(1,round(L/q/.035))
            for i in range(n):
                if r.random()<.30: continue
                g=lambda t:(a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t); w=int(q*r.uniform(.016,.026)); d.line([g(i/n),g((i+1)/n)],fill=(104,62,44),width=w)
    return im.resize((w_,h_),Image.LANCZOS)
def leaf(im):
    """the open door leaf of Ladle's foundry, 1.2 x 2.98 m at scale .42, hinges on the left; the fire lights its free edge"""
    x0,y0,k,w,h=LEAF; K=4; q=256*K*k; r=np.random.default_rng(7); o=Image.new('RGB',(round(w*q),round(h*q)),(133,105,81)); d=ImageDraw.Draw(o); n=5; b=w/n
    for i in range(n): d.rectangle([i*b*q,0,(i+1)*b*q,h*q],fill=((139,108,82),(124,96,72),(143,112,86),(130,101,77),(146,113,85))[i])
    for i in range(n):
        for c,m,a in (((106,79,58),9,.012),((158,126,98),5,.012),((80,58,43),3,.010)):
            for _ in range(m): x=(i+r.uniform(.12,.88))*b; y=r.uniform(-.3,h); l=r.uniform(.25,1.1); d.line([((x+.008*math.sin(4*t+x*9))*q,(y+t*l)*q) for t in np.linspace(0,1,7)],fill=c,width=int(q*a))
        x=(i+r.uniform(.3,.7))*b; y=r.uniform(.5,h-.4); d.ellipse([(x-.016)*q,(y-.034)*q,(x+.016)*q,(y+.034)*q],fill=(86,61,44)) # a knot
    d.polygon([((w-.10+.02*math.sin(7*t))*q,t*h*q) for t in np.linspace(.30,1,14)]+[(w*q,h*q),(w*q,.30*h*q)],fill=(196,122,72)); d.polygon([((w-.045+.01*math.sin(9*t))*q,t*h*q) for t in np.linspace(.38,.95,12)]+[(w*q,.95*h*q),(w*q,.38*h*q)],fill=(238,162,92)) # firelight
    for i in range(1,n): d.line([(i*b*q,0),(i*b*q,h*q)],fill=(52,34,25),width=int(q*.026)); d.line([((i*b+.020)*q,0),((i*b+.020)*q,h*q)],fill=(160,127,98),width=int(q*.009))
    for i in range(8): x=r.uniform(0,w); l=r.uniform(.03,.09); d.polygon([((x-.09)*q,h*q),((x-.05)*q,(h-l*.8)*q),((x+.03)*q,(h-l)*q),((x+.10)*q,h*q)],fill=(108,82,62)) # damp foot
    o=o.resize((round(w*256*k),round(h*256*k)),Image.LANCZOS); im.paste(o,(round(x0*256),1024-round(y0*256)-o.height))
def soft(r,x0,y0,x1,y1,c):
    """a stone with worn, uneven corners"""
    P=[]
    for cx,cy,sx,sy,a in ((x1,y1,-1,-1,0),(x0,y1,1,-1,1),(x0,y0,1,1,2),(x1,y0,-1,1,3)):
        q=c*r.uniform(.6,1.5); e=c*r.uniform(.6,1.5); m=(cx+sx*e,cy+sy*q)
        for t in np.linspace(0,math.pi/2,5): u=a*math.pi/2+t; P.append((m[0]+e*math.cos(u)+r.normal(0,c*.05),m[1]+q*math.sin(u)+r.normal(0,c*.05)))
    return P
def arch(im,fire=True):
    """half of Ladle's arch, from the foot of the pier to the crown; the other half is its mirror. Upwards in the cell: from the inner end of
    the opening (warm from the fire) to the front edge at .37, then outwards over the front. Near white: the model gives the wall's grey"""
    x0,y0,k,w,h=ARCH; K=4; q=256*K*k; r=np.random.default_rng(15); o=Image.new('RGB',(round(w*q),round(h*q)),(150,143,134)); d=ImageDraw.Draw(o); T=[(244,238,228),(231,226,218),(250,244,232),(224,221,215),(240,231,218),(229,222,211)]
    F=lambda P:[(x*q,(h-y)*q) for x,y in P]
    for i,(a,b) in enumerate(zip(ARCH_S,ARCH_S[1:])):
        b=b if i<len(ARCH_S)-2 else b+.3; c=np.array(T[(i*5+2)%6]) # the last one is half of the middle stone
        for y0_,y1_,f in ((-.2,.366,.93),(.376,h+.3,1.)): # the inner side, the front
            P=soft(r,a+.012,y0_,b-.012,y1_,.085); m=np.mean(P,0); d.polygon(F(P),fill=(92,85,78)); s=lambda e:[tuple(m+(np.array(p)-m)*np.maximum(.2,1-2*e/np.array([b-a,min(y1_,h)-max(0,y0_)]))) for p in P]
            d.polygon(F(s(.012)),fill=tuple(int(u) for u in np.minimum(255,c*f+10))); d.polygon(F([(u-.006,v-.012) for u,v in s(.026)]),fill=tuple(int(u) for u in c*f))
            for _ in range(5): # worn tones
                u,v=r.uniform(a+.06,b-.06),r.uniform(max(0,y0_)+.06,min(h,y1_)-.06); A,B=r.uniform(.03,.09),r.uniform(.02,.06); d.polygon(F([(u+A*math.cos(t)*r.uniform(.6,1.2),v+B*math.sin(t)*r.uniform(.6,1.2)) for t in np.linspace(0,2*math.pi,10)[:-1]]),fill=tuple(int(u) for u in np.clip(c*f+r.choice([9,-12,-20]),0,255)))
        if i in (2,6): x=a+.4*(b-a); d.line(F([(x,.95),(x+.03,.84),(x+.01,.78),(x+.05,.68)]),fill=(120,112,104),width=int(q*.010)) # a crack
    a=np.asarray(o).astype(float); y=(a.shape[0]-1-np.arange(a.shape[0]))/q; x=np.arange(a.shape[1])/q
    for reach,m in ((.21,.45),(.10,.55)) if fire else (): # firelight in two steps with an uneven edge
        e=reach*(1+.25*np.sin(x*5+1)+.15*np.sin(x*13)); g=np.clip((e[None]-y[:,None])/.012,0,1)[...,None]*m; a=a*(1-g)+a*np.array((1.06,.74,.50))*g
    o=Image.fromarray(np.uint8(np.clip(a,0,255))).resize((round(w*256*k),round(h*256*k)),Image.LANCZOS); im.paste(o,(round(x0*256),1024-round(y0*256)-o.height))
def hearth(im):
    """the wall of Ladle's hearth, 2 m wide and 2.3 high, seen through the door: bricks, the ring round the fire, light and soot"""
    x0,y0,k,w,h=HEARTH; K=4; q=256*K*k; r=np.random.default_rng(3); o=Image.new('RGB',(round(w*q),round(h*q)),(86,54,40)); d=ImageDraw.Draw(o); F=lambda P:[(x*q,(h-y)*q) for x,y in P]; cy,cz,R=.92,1.44,.36
    y=0; row=0
    while y<h: # plain brickwork, lighter near the fire
        t=.15; x=-.17*(row%2)
        while x<w: near=math.exp(-((x+.17-cy)**2+(y+.07-cz)**2)/.42); c=np.array((126,82,60))*(1-near)+np.array((206,124,74))*near+r.uniform(-7,7); d.polygon(F(soft(r,x+.008,y+.008,x+.332,y+t-.008,.018)),fill=tuple(int(u) for u in c)); x+=.34
        y+=t; row+=1
    n=9; A=lambda R_,a:(cy+R_*math.cos(a),cz+R_*math.sin(a))
    d.polygon(F([(cy-R-.23,1.2),(cy+R+.23,1.2)]+[A(R+.23,a) for a in np.linspace(0,math.pi,20)]),fill=(92,52,36))
    for i in range(n): a0,a1=math.pi*i/n+.025,math.pi*(i+1)/n-.025; d.polygon(F([A(R,a) for a in np.linspace(a0,a1,4)]+[A(R+.20,a) for a in np.linspace(a1,a0,4)]),fill=((226,144,86),(238,160,96),(218,132,78))[i%3]); d.polygon(F([A(R,a) for a in np.linspace(a0,a1,4)]+[A(R+.07,a) for a in np.linspace(a1,a0,4)]),fill=(255,196,116))
    for s in (-1,1): u,v=sorted((cy+s*R,cy+s*(R+.20))); d.polygon(F([(u,1.23),(v,1.23),(v,1.43),(u,1.43)]),fill=(236,156,92))
    lo=1.15; d.polygon(F([(lo-.40,0),(lo+.40,0)]+[(lo+.40*math.cos(a),.52+.40*math.sin(a)) for a in np.linspace(0,math.pi,16)]),fill=(74,46,35)); d.line(F([(lo+.36*math.cos(a),.52+.36*math.sin(a)) for a in np.linspace(0,math.pi,16)]),fill=(176,106,68),width=int(q*.035)) # the lower opening
    o=o.resize((round(w*256*k),round(h*256*k)),Image.LANCZOS); im.paste(o,(round(x0*256),1024-round(y0*256)-o.height))
def doors(im):
    K=4; q=256*K*SCALE; r=np.random.default_rng(4)
    def part(w,h,at,paint):
        o=Image.new('RGB',(round(w*q),round(h*q))); paint(ImageDraw.Draw(o),w,h); o=o.resize((round(w*256*SCALE),round(h*256*SCALE)),Image.LANCZOS); im.paste(o,(round(at[0]*256),1024-round(at[1]*256)-o.height))
    def grain(d,x0,x1,y0,y1,c,n,along): # thin strokes
        for i in range(n):
            if along: y=r.uniform(y0,y1); x=r.uniform(x0,x1); l=r.uniform(.12,.5); P=[(x+t*l,y+.006*math.sin(3*t+i)) for t in np.linspace(0,1,5)]
            else: x=r.uniform(x0+.015,x1-.015); y=r.uniform(y0,y1); l=r.uniform(.12,.5); P=[(x+.004*math.sin(3*t+i),y+t*l) for t in np.linspace(0,1,5)]
            d.line([(a*q,b*q) for a,b in P],fill=c,width=int(q*r.uniform(.006,.011)))
    def door(c0,c1,line,dark,bare,side):
        def paint(d,w,h): # y runs down from the top
            n=5; b=w/n
            for i in range(n): d.rectangle([i*b*q,0,(i+1)*b*q,h*q],fill=(c0,c1)[i%2]); grain(d,i*b,(i+1)*b,0,h,dark,4,False)
            def worn(x,y,a,c,m=11): t=np.linspace(0,2*math.pi,m+1)[:-1]; d.polygon([((x+a*r.uniform(.6,1.2)*math.cos(u))*q,(y+c*r.uniform(.7,1.2)*math.sin(u))*q) for u in t],fill=bare)
            for i in range(n): # the foot
                for k in range(2): x=(i+r.uniform(.1,.9))*b; l=r.uniform(.05,.34)*(1.25 if i in (1,3) else .7); e=r.uniform(.05,.10); d.polygon([((x-e)*q,h*q),((x-e*.7)*q,(h-l*.6)*q),((x-e*.35)*q,(h-l*.93)*q),((x+e*.15)*q,(h-l)*q),((x+e*.6)*q,(h-l*.62)*q),((x+e)*q,h*q)],fill=bare)
            hx=w-.13 if side>0 else .13; hy=h-1.10
            worn(hx,hy+.04,.085,.17); worn(hx+.03*side,hy+.27,.03,.08)
            for i in range(9): worn(r.uniform(.05,w-.05),r.uniform(.15,h-.3),r.uniform(.008,.02),r.uniform(.03,.10),7)
            for i in range(1,n): d.line([(i*b*q,0),(i*b*q,h*q)],fill=line,width=int(q*.014))
        return paint
    B=(146,124,101)
    part(DW,DH,DOORS[0],door((122,146,160),(114,138,153),(62,78,90),(104,127,141),B,-1)); part(DW,DH,DOORS[1],door((210,187,128),(201,177,117),(118,98,62),(186,162,106),(158,134,104),1)); part(DW,DH,DOORS[2],door((209,164,156),(200,154,146),(118,84,78),(187,141,134),(160,130,110),1))
    leaf(im); arch(im); hearth(im)
    for at in BEAMS:
        def paint(d,w,h): d.rectangle([0,0,w*q,h*q],fill=(151,136,113)); grain(d,-.2,w,.01,h-.01,(128,112,91),26,True); grain(d,-.2,w,.01,h-.01,(163,148,125),12,True); grain(d,0,w,.02,h-.02,(98,82,66),5,True)
        part(BW,BH,at,paint)
if __name__=='__main__':
    im=Image.new('RGB',(1024,1024),(217,178,143)); im.paste(patches(),(0,512)); doors(im); im.save(os.path.join(HERE,'worn.png'),optimize=True)
