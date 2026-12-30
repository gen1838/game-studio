from brush import *
import sys
def fringe(s,y,e,w,t,wander=9,load=1.55):   # the brush comes back almost empty along an edge
    j=s.rng.uniform; s.stroke((-60,y+j(-wander,wander)),(e,y+j(-wander,wander)),w,t,min(1,t+.4),load=load,dry=1.6,lift=.5,bend=j(-9,9),tone=.05)
def broad(seed,H,rows,ends):   # calm strokes in from the edge of the screen; 2.5 pixels for one unit of the game
    s=Sheet(1200,H,seed); j=s.rng.uniform; n=len(rows); body=(H-52)/n
    fringe(s,24,j(860,1010),26,.05,4); fringe(s,H-25,j(800,960),28,.5,4)
    for i,(o,e) in enumerate(zip(rows,ends)):
        y=26+body*(i+.5)+o; s.stroke((-60,y+j(-3,3)),(e+j(-15,15),y+j(-7,7)),body*1.30,i*.6/n,i*.6/n+.42,bend=j(-7,7),tone=j(-.04,.05),load=3.8,dry=3.4,lift=.70,rough=.95)
    return s
def low(seed): return broad(seed,180,[0,0],[1130,1050])
def talk(seed): return broad(seed,300,[0,0,0],[1060,1150,1010])
def tall(seed): return broad(seed,425,[0,0,0,0],[1050,1150,1110,1000])
def red(seed):     # one strong sweep, fast, wide at the edge of the screen and dry at the tip
    s=Sheet(1400,400,seed); j=s.rng.uniform
    fringe(s,66,j(820,980),44,.25,7); fringe(s,332,j(760,940),50,.3,7)
    for i,(y,yt,w,e,l) in enumerate([(200,196,214,1370,3.8),(132,172,96,1130,3.1),(270,226,100,1040,3.1)]):
        s.stroke((-80,y),(e,yt),w,i*.10,i*.10+.75,bend=j(-9,6),taper=.5,load=l,dry=3.7,lift=.60,rough=1.15,tone=j(-.03,.04))
    return s
if __name__=='__main__':
    P={'dark':((20,32,54),(33,53,84),(84,108,142)),'red':((104,20,22),(154,32,32),(202,86,74))}
    bg=Image.open('/home/user/game-studio/project/kitewake/ui/backdrops/flight-calm.jpg').convert('RGB')
    for name,f,col in (('tall',tall,'dark'),('talk',talk,'dark'),('low',low,'dark'),('red',red,'red')):
        for n in (1,2):
            im=f(n*7+len(name)).save(f'out/{name}_{n}.png'); t=im[...,:1]
            c=[np.array(x,float) for x in P[col]]; rgb=np.where(t<.45,c[0]+(c[1]-c[0])*np.clip(t/.45,0,1),c[1]+(c[2]-c[1])*np.clip((t-.45)/.55,0,1))
            o=Image.fromarray(np.dstack([rgb,im[...,3]*255]).astype('uint8'),'RGBA'); b=bg.crop((0,300,o.width,300+o.height)).convert('RGBA'); b.alpha_composite(o); b.convert('RGB').save(f'out/see_{name}_{n}.png')
    W=Image.new('RGB',(1536,300+180+400)); y=0
    for n in ('talk','low','red'): i=Image.open(f'out/see_{n}_1.png'); W.paste(i,(0,y)); y+=i.height
    W.save('out/see.png')
