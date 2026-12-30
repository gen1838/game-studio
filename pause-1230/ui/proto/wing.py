from brush import *
# The kite as Tam sees it, 340 x 110 for 136 x 44 units. Row 0 the frame, rows 1 to 5 one bay each, rows 6 to 10 the rag a lost bay leaves.
W,H=340,110
spar=[(12,46),(52,24),(104,16),(170,30),(236,16),(288,24),(328,46)]
top=[(18,43),(72,20),(134,22),(206,22),(268,20),(322,43)]; foot=[(24,92),(84,70),(140,92),(200,92),(256,70),(316,92)]
def mid(a,b,t): return (a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t)
s=Sheet(W,H*11,21); j=s.rng.uniform; off=lambda p,r:(p[0],p[1]+r*H)
s.curve(spar,9,load=3.5,dry=1.2,lift=.95,rough=.5)
for a,b in zip(top,foot): s.curve([a,mid(a,b,.5),b],5.5,load=3.3,dry=1.0,lift=.95,rough=.5)
for i in range(5):
    a,b,c,d=top[i],top[i+1],foot[i+1],foot[i]; n=5; w=(b[0]-a[0]-7)/n*1.35
    for q in range(n):
        t=(q+.5)/n*.80+.10; p0=mid(a,b,t); p1=mid(d,c,t); up=14*(1-(2*t-1)**2)
        s.curve([off((p0[0],p0[1]+3-(6 if i in(1,3) else 0)*(1-abs(2*t-1))),i+1),off(mid(p0,p1,.5),i+1),off((p1[0],p1[1]-2-up),i+1)],w,load=3.6,dry=1.3,lift=.86,rough=.6,tone=j(-.05,.03))
    m=mid(a,b,.24); s.curve([off((m[0],m[1]+7),i+6),off((m[0]+5,m[1]+20),i+6),off((m[0]+1,m[1]+34),i+6)],8,load=3.0,dry=1.6,lift=.7,rough=.9)
s.save('out/wing.png')
im=np.asarray(Image.open('out/wing.png')).astype(float); t=im[...,:1]/255
o=Image.fromarray(np.dstack([np.array([205,187,150])*(1-t)+np.array([255,250,236])*t,im[...,3]]).astype('uint8'),'RGBA')
R=lambda r:o.crop((0,r*H,W,r*H+H))
V=Image.new('RGB',(1060,330),(33,53,84))
for x,lost in ((0,()),(350,(3,)),(700,(1,3,4))):
    for r in range(11):
        if r==0 or (1<=r<6 and r-1 not in lost) or (r>=6 and r-6 in lost): V.paste(R(r),(x,10),R(r))
V.paste(V.crop((0,0,1060,120)).resize((636,72),Image.LANCZOS),(0,170)); V.save('out/see_wing.png')
