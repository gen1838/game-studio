"""The card of a step, dabs behind a few words in the sky, and the ring of "start again"."""
import math
from brush import *
D={'red':((104,20,22),(154,32,32),(202,86,74)),'blue':((20,32,54),(33,53,84),(84,108,142)),'cream':((205,187,150),(240,230,204),(255,250,236))}
def bake(im,cols):
    a=np.asarray(im).astype(float); t=a[...,:1]/255; c=[np.array(x,float) for x in cols]
    rgb=np.where(t<.45,c[0]+(c[1]-c[0])*np.clip(t/.45,0,1),c[1]+(c[2]-c[1])*np.clip((t-.45)/.55,0,1))
    return Image.fromarray(np.dstack([rgb,np.clip(a[...,3]*1.45,0,255)]).round().astype('uint8'),'RGBA')
def card(path):      # in from the left edge like the others (the game turns it round); it stops short and ragged
    s=Sheet(1100,620,31); j=s.rng.uniform; n=5; body=(620-110)/n
    for y,e in ((48,900),(574,860)): s.stroke((-60,y),(e,y+j(-6,6)),30,.1,.5,load=2.0,dry=1.6,lift=.6,bend=j(-6,6),tone=.05)
    for i in range(n):
        y=55+body*(i+.5); s.stroke((-60,y+j(-3,3)),(930+j(-22,24),y+j(-7,7)),body*1.27,i*.11,i*.11+.42,bend=j(-7,7),tone=j(-.04,.05),load=7.5,dry=2.2,lift=.75,rough=.9)
    s.save(path)
def dab(path,col,seed):
    s=Sheet(420,120,seed); j=s.rng.uniform
    for y,a,b in ((42,32,350),(78,24,358)): s.stroke((a,y+j(-2,2)),(b,y+j(-4,4)),52,0,.5,load=6.5,dry=1.8,lift=.8,rough=.9,bend=j(-4,4),tone=j(-.03,.04))
    s.save('out/dab.png'); bake(Image.open('out/dab.png').convert('RGBA'),D[col]).save(path)
def ring(path):      # one turn of the brush, from the top round with the clock; it begins full and ends dry
    N=512; r=np.random.default_rng(8); Y,X=np.mgrid[0:N,0:N]-N/2+.5; q=(np.arctan2(X,-Y)/(2*np.pi))%1; d=np.hypot(X,Y)
    t=np.linspace(0,1,2000); w=gf(r.standard_normal((1,2000)),(0,40))[0]; w/=w.std(); hair=gf(r.standard_normal((400,2000)),(1.6,120)); hair/=hair.std()
    v=(d-182-1.4*w[(q*1999).astype(int)])/34; h=hair[np.clip((v*100+200).astype(int),0,399),(q*1999).astype(int)]
    ink=2.3-1.9*q**2.2+h*.55-np.clip(np.abs(v)-.82,0,None)*14; ink-=np.where(q<.012,(.012-q)*220*(1+.5*h),0); a=ss(.2,.9,ink)
    o=np.dstack([np.clip(.5+h*.10,0,1),np.clip(q,0,1),0*q,a]); Image.fromarray((o*255).round().astype('uint8'),'RGBA').resize((256,256),Image.LANCZOS).save(path)
if __name__=='__main__':
    import sys,math; o=sys.argv[1]
    card(o+'/card.png'); dab(o+'/dab_blue.png','blue',3); dab(o+'/dab_cream.png','cream',12); dab(o+'/dab_red.png','red',7); ring(o+'/ring.png')
    V=Image.new('RGB',(1500,760),(150,200,222)); y=10
    c=bake(Image.open(o+'/card.png').convert('RGBA'),D['blue']); V.paste(c,(0,10),c)
    for i,n in enumerate(('dab_blue','dab_cream')): d=Image.open(f'{o}/{n}.png'); V.paste(d,(1090,20+i*130),d)
    a=np.asarray(Image.open(o+'/ring.png')); r=bake(Image.open(o+'/ring.png').convert('RGBA'),D['cream']); V.paste(r,(1090,300),r)
    g=Image.fromarray(np.where(a[...,3:]>40,np.repeat(a[...,1:2],3,2),0).astype('uint8')); V.paste(g,(1090,500)); V.save('out/see_more.png')
