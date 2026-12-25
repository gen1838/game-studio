# python3 worn_picture.py -> worn.png, the one picture of the material `worn` for all islands. 4 x 4 m, 1024 x 1024, own colours:
# the island does not tint it. Main houses only, never in a far version.
# Lower half: bare patches of Shrug's plaster (outlines in ../shrug-house/worn.py). Upper half: painted doors and lintels of Sunday, the door leaf of Ladle.
import os, sys, math, numpy as np; from PIL import Image, ImageDraw
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(HERE,'..','shrug-house')); from worn import WORN,SIZE,field
LEAF=(2.45,2.72,.42,1.2,2.98) # as in ../ladle-house/ladle.py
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
    for i in range(n): d.rectangle([i*b*q,0,(i+1)*b*q,h*q],fill=((133,105,81),(125,98,75),(137,108,84),(130,102,79),(144,113,86))[i])
    for c,m,a in (((108,82,61),34,.010),((153,123,96),16,.010),((84,62,46),7,.008)):
        for _ in range(m): x=r.uniform(.01,w-.01); y=r.uniform(-.2,h); l=r.uniform(.2,.9); d.line([((x+.006*math.sin(3*t+x*9))*q,(y+t*l)*q) for t in np.linspace(0,1,6)],fill=c,width=max(1,int(q*a)))
    for i in range(1,n): d.line([(i*b*q,0),(i*b*q,h*q)],fill=(66,42,31),width=int(q*.016))
    d.polygon([((w-.05+.012*math.sin(9*t))*q,t*h*q) for t in np.linspace(.45,1,12)]+[(w*q,h*q),(w*q,.45*h*q)],fill=(196,128,78)) # firelight
    for i in range(8): x=r.uniform(0,w); l=r.uniform(.03,.09); d.polygon([((x-.09)*q,h*q),((x-.05)*q,(h-l*.8)*q),((x+.03)*q,(h-l)*q),((x+.10)*q,h*q)],fill=(118,92,70)) # damp foot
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
    leaf(im)
    for at in BEAMS:
        def paint(d,w,h): d.rectangle([0,0,w*q,h*q],fill=(151,136,113)); grain(d,-.2,w,.01,h-.01,(128,112,91),26,True); grain(d,-.2,w,.01,h-.01,(163,148,125),12,True); grain(d,0,w,.02,h-.02,(98,82,66),5,True)
        part(BW,BH,at,paint)
if __name__=='__main__':
    im=Image.new('RGB',(1024,1024),(217,178,143)); im.paste(patches(),(0,512)); doors(im); im.quantize(200).save(os.path.join(HERE,'worn.png'),optimize=True)
