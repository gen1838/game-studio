"""Paints Tam's face pictures: calm, grin, afraid. Millimetres, 0,0 = chin, x to her left. Pillow only."""
import numpy as np
from PIL import Image,ImageDraw,ImageFilter
from headshape import FW,FZ0,FH
SK=(253,213,186);INK=(58,30,26);LINE=(150,84,66)
N=3072
def P(p):
    p=np.asarray(p,float);return [tuple(q) for q in np.stack([(.5+p[:,0]/1000/FW)*N,(1-(p[:,1]/1000-FZ0)/FH)*N],1)]
def px(mm): return mm/1000/FW*N
def spline(p,n=24):
    p=np.asarray(p,float);q=np.vstack([2*p[0]-p[1],p,2*p[-1]-p[-2]]);o=[]
    for i in range(1,len(q)-2):
        t=np.linspace(0,1,n,endpoint=False)[:,None];a,b,c,d=q[i-1:i+3];o.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t**2+(3*b-a-3*c+d)*t**3))
    return np.vstack(o+[p[-1:]])
def stroke(d,p,w,col):
    """line with changing width: w list along the points"""
    q=spline(p);k=np.linspace(0,1,len(q));ww=np.interp(k,np.linspace(0,1,len(w)),w);t=np.gradient(q,axis=0);t/=np.maximum(np.linalg.norm(t,axis=1,keepdims=True),1e-9);n=np.stack([-t[:,1],t[:,0]],1)
    d.polygon(P(np.vstack([q+n*ww[:,None]/2,(q-n*ww[:,None]/2)[::-1]])),fill=col)
def eye(im,s,cx,cz,up=1.,low=1.,ir=1.,dx=0.,dz=0.,arch=0.):
    """s: +1 her left. up/low: how far the lids are open"""
    K=1.22;m=lambda p:[(cx+s*x*K,cz+z*K) for x,z in p]
    U=[(-19.5,-3),(-15,8*up),(-5,15.2*up+arch),(6,15.5*up),(15,10*up),(21,1.5)];Lo=[(21,1.5),(18,-8*low),(9,-15*low),(-3,-16.2*low),(-13,-11.5*low),(-19.5,-3)]
    u=spline(m(U));l=spline(m(Lo));op=np.vstack([u,l]);mask=Image.new('L',im.size,0);ImageDraw.Draw(mask).polygon(P(op),fill=255)
    e=Image.new('RGB',im.size,(252,250,246));d=ImageDraw.Draw(e)
    # shade under the upper lid
    d.polygon(P(np.vstack([u,(u-[0,4.6])[::-1]])),fill=(222,212,214))
    ix,iz=cx+s*.5+dx,cz-.8+dz;rx,rz=15.4*ir,20.8*ir
    el=lambda kx,kz,ox=0,oz=0:P([(ix+ox+rx*kx*np.cos(t),iz+oz+rz*kz*np.sin(t)) for t in np.linspace(0,2*np.pi,72)])
    d.polygon(el(1,1),fill=(33,66,40));d.polygon(el(.86,.90,0,-.4),fill=(70,128,68));d.polygon(el(.74,.60,0,-4.6*ir),fill=(116,176,92));d.polygon(el(.50,.30,0,-9.2*ir),fill=(168,212,122))
    top=[(ix+rx*1.02*np.cos(t),iz+rz*1.02*np.sin(t)) for t in np.linspace(.12,np.pi-.12,40)]+[(ix-rx*.5,iz+3.5*ir),(ix+rx*.5,iz+3.5*ir)]
    ov=Image.new('L',im.size,0);ImageDraw.Draw(ov).polygon(P(top),fill=110);e.paste((24,50,34),mask=ov);d=ImageDraw.Draw(e)
    d.polygon(el(.43,.47,0,.6),fill=(18,34,24))
    d.polygon(P([(ix-5.2*ir+4.1*np.cos(t),iz+7.4*ir+4.9*np.sin(t)) for t in np.linspace(0,2*np.pi,40)]),fill=(255,255,255));d.polygon(P([(ix+5.4*ir+1.9*np.cos(t),iz-7.6*ir+2.3*np.sin(t)) for t in np.linspace(0,2*np.pi,30)]),fill=(236,250,228))
    im.paste(e,mask=mask);d=ImageDraw.Draw(im)
    # lashes: thick towards the outer corner
    stroke(d,m([(-20.5,-4.5),(-15.5,8*up+.6),(-5,15.4*up+arch+.8),(6,16*up+.6),(15.5,10.8*up+.4),(22.5,2.2)]),[1.0,2.2,3.2,3.8,4.4,2.2],INK)
    for a,b,w in(((15,10.5*up),(24.5,11.5*up),3.0),((19,5.5*up),(27,5.8*up),2.8),((21,1.5),(26.5,-.2),2.4)): stroke(d,m([a,((a[0]+b[0])/2,(a[1]+b[1])/2-1.0),b]),[w,w*.7,.2],INK)
    stroke(d,m([(21.5,0),(18.5,-8*low),(10,-14.8*low),(1,-16.6*low)]),[1.8,1.7,1.2,.3],INK)
    stroke(d,m([(-13,16.5*up+2.6+arch),(-2,21*up+1.5+arch),(9,20.5*up+1),(18,14.5*up)]),[.4,1.1,1.1,.4],LINE)
def brow(d,s,pts,w=(4.6,7.4,6.4,4.2,.8)):
    stroke(d,[(s*x,z) for x,z in pts],[k+1.5 for k in w],(112,52,30));stroke(d,[(s*x,z) for x,z in pts],w,(178,88,52))
def paint(kind):
    im=Image.new('RGB',(N,N),SK);bl=Image.new('L',(N,N),0);d=ImageDraw.Draw(bl)
    for s in(-1,1): d.ellipse([*P([(s*45-17,79)])[0],*P([(s*45+17,61)])[0]],fill=95 if kind!='afraid' else 45)
    im.paste((246,172,146),mask=bl.filter(ImageFilter.GaussianBlur(px(5))));d=ImageDraw.Draw(im);rng=np.random.default_rng(12)
    for s in(-1,1):
        n=0
        while n<24:
            x,z=rng.uniform(10,64),rng.normal(72,5.0)
            if 8<x<66 and 60<z<83 and not(28<x<52 and z>84): r=rng.uniform(.7,1.25);d.ellipse([*P([(s*x-r,z+r)])[0],*P([(s*x+r,z-r)])[0]],fill=(224,142,108));n+=1
    for x,z in((-6,80),(5,83),(-2,75),(8,77),(-11,74)): d.ellipse([*P([(x-1.0,z+1.0)])[0],*P([(x+1.0,z-1.0)])[0]],fill=(224,142,108))
    ex,ez=43.0,108.5
    # nose: one small stroke and a dot of shade
    d.polygon(P(spline([(-1.5,79),(-6.5,68),(-7.5,62),(-2,59.5),(-3.4,66),(-1.5,79)])),fill=(236,178,150))
    stroke(d,[(-3.4,84),(-5.6,70),(-6.4,63.5),(-1.8,60.0)],[.3,1.4,1.8,.6],LINE);stroke(d,[(1.5,59.8),(4.2,60.4)],[1.3,.4],LINE)
    if kind=='calm':
        for s in(-1,1): eye(im,s,s*ex,ez,.97,1.);
        d=ImageDraw.Draw(im);brow(d,1,[(14,135),(26,140),(41,145.5),(55,145),(69,137.5)],(5.0,7.8,6.8,4.4,.9));brow(d,-1,[(14,134),(26,138.5),(41,143),(55,142.5),(69,135.5)],(5.0,7.8,6.8,4.4,.9))
        stroke(d,[(-22.5,45.5),(-11,42.0),(0,41.4),(12,42.8),(23.5,48.0)],[.6,1.6,1.7,1.7,1.0],INK);stroke(d,[(22,50.3),(24.6,47.8),(25,45.4)],[.3,1.3,.3],LINE);stroke(d,[(-4.5,31.5),(4.5,31.8)],[.4,1.5,.4],LINE)
    elif kind=='grin':
        for s in(-1,1): eye(im,s,s*ex,ez-1,.86,.80)
        d=ImageDraw.Draw(im);brow(d,1,[(15,140),(27,146),(41,150),(55,148),(68,140)]);brow(d,-1,[(15,139),(27,144),(41,147.5),(55,145.5),(68,138)])
        up=spline([(-24,48),(-12,44.5),(0,43.5),(13,45.5),(26,52)]);lo=spline([(26,52),(18,36),(4,28.5),(-10,31),(-24,48)]);d.polygon(P(np.vstack([up,lo])),fill=(122,40,38))
        te=np.vstack([up,(up-np.stack([0*up[:,0],6.8*np.clip(1-(np.abs(up[:,0]-1)/25)**4,0,1)],1))[::-1]]);d.polygon(P(te),fill=(255,252,246));t=spline([(-11,34),(0,37.5),(13,36),(4,28.8),(-8,30.6)]);d.polygon(P(t),fill=(226,120,104))
        stroke(d,[(-25.5,50),(-23,47.6),(-12,44.5),(0,43.5),(13,45.5),(25,51.2),(27.5,54.5)],[.8,2,1.8,1.8,1.8,2,.8],INK);stroke(d,[(26,52),(18,36),(4,28.5),(-10,31),(-24,48)],[1.4,1.7,1.7,1.7,1.4],INK);stroke(d,[(-3,22.5),(5,22.6)],[.4,1.3,.4],LINE)
    else:
        for s in(-1,1): eye(im,s,s*ex,ez+1,1.16,1.10,.74,dz=.5,arch=1)
        d=ImageDraw.Draw(im)
        for s in(-1,1): brow(d,s,[(14,152),(25,153.5),(39,151),(53,145.5),(66,137.5)],(3.6,5.2,4.4,3.0,.8))
        stroke(d,[(-5,148),(-3.8,142)],[.3,1.1,.3],LINE);stroke(d,[(5,148),(3.8,142)],[.3,1.1,.3],LINE)
        q=np.vstack([spline([(-13,37),(-7,43),(0,44.4),(7,43),(13,37)]),spline([(13,37),(8,30.6),(0,32),(-8,30.6),(-13,37)])]);d.polygon(P(q),fill=(110,36,36));d.polygon(P(spline([(-9.5,41),(0,43),(9.5,41),(6,38.8),(-6,38.8),(-9.5,41)])),fill=(255,252,246))
        stroke(d,[(-13.5,36.5),(-7,43),(0,44.4),(7,43),(13.5,36.5)],[1.2,2,1.9,2,1.2],INK);stroke(d,[(13,37),(8,30.6),(0,32),(-8,30.6),(-13,37)],[1.2,1.8,1.5,1.8,1.2],INK);stroke(d,[(-4,24),(4,24)],[.4,1.3,.4],LINE)
        # one drop of sweat
        d.polygon(P(spline([(71,134),(74.5,127),(71,123.5),(67.5,127),(71,134)])),fill=(214,236,240));stroke(d,[(71,134),(74.5,127),(71,123.5),(67.5,127),(71,134)],[.8,1.1,1.1,1.1,.8],(92,120,130))
    return im
if __name__=='__main__':
    o=Image.new('RGB',(1536,512))
    for i,k in enumerate(('calm','grin','afraid')):
        im=paint(k);im.resize((1536,1536),Image.LANCZOS).save(f'face-{k}-big.png');s=im.resize((512,512),Image.LANCZOS);s.save(f'tam_face_{k}.png');o.paste(s,(i*512,0))
    o.save('_faces.png')
