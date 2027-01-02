"""Two checks of what the eye would call dirt, in all four poses, from 36 sides. Pixels are about 3 mm.
lining: the inner side of coat or cloak lies less than 12 mm before the outside of the same piece (cloth that shows through itself).
through: islands of 3 to 40 pixels of a lower layer in the middle of a layer that belongs over it."""
import sys,numpy as np,fergus as B,toon as T
from fergus import C
P=B.build(True);bad=0
RANK=dict(shirt=1,seat=1,legLeft=1,legRight=1,forearmLeft=1,forearmRight=1,coat=3,belt=4,sleeveLeft=5,sleeveRight=5,cuffLeft=5,cuffRight=5,cloak=7,cowl=8,hood=9,skull=1,mass=2);ON=('fold','coatline','shirtline','rim')
def islands(a):
    h,w=a.shape;L=np.arange(h*w).reshape(h,w)
    while True:
        N=L.copy()
        for ax in(0,1):
            for s in(1,-1): m=np.roll(L,s,ax);e=np.roll(a,s,ax)==a;N=np.where(e&(m<N),m,N)
        N=N.ravel()[N]
        if (N==L).all(): return L
        L=N
for n in B.POSES:
    Q=B.posed(P,n);M=T.merge(Q);V,F=M['V'],M['T'];own=np.array([i for i,p in enumerate(Q) for f in p['F'] for _ in range(len(f)-2)]);lin=np.array([p['name'] in('coat','cloak') and c==C['inside'] for p in Q for f,c in zip(p['F'],p['C']) for _ in range(len(f)-2)]);nm=np.array([p['name'] for p in Q])
    rank=np.array([RANK.get(p['name'],0) for p in Q])
    c=(V.max(0)+V.min(0))/2;k=760/np.linalg.norm(np.ptp(V,axis=0));w1=(0,);tot=0;spots={}
    for az in range(-180,180,30):
        for el in(-20,5,35):
            a,e=np.radians([az,el]);f=np.array([-np.sin(a)*np.cos(e),np.cos(a)*np.cos(e),-np.sin(e)]);r=np.array([np.cos(a),np.sin(a),0]);u=np.cross(r,f);q=np.stack([400+(V-c)@r*k,400-(V-c)@u*k,(V-c)@f],1);ib,_,zb=T.raster(q,F,800,800);see=(ib>=0)&lin[ib]
            if see.any():
                ie=np.nonzero(~lin)[0];i2,_,z2=T.raster(q,F[ie],800,800);t=F[ie][i2];toward=np.einsum('...i,i',np.cross(V[t[...,1]]-V[t[...,0]],V[t[...,2]]-V[t[...,0]]),f)<0;m=see&(i2>=0)&toward&(own[ie][i2]==own[ib])&(z2-zb<.012);h=int(m.sum())
                if h>w1[0]: y,x=np.nonzero(m);w1=(h,az,el,V[F[ib[y[len(y)//2],x[len(y)//2]]]].mean(0).round(2).tolist())
            lab=np.where(ib>=0,rank[own[ib]]*2-(lin[ib]&(ib>=0)),-1);L=islands(lab);v,first,cnt=np.unique(L,return_index=True,return_counts=True)
            for x,i,m in zip(v,first,cnt):
                if not 3<=m<=40: continue
                y,x_=divmod(int(i),800);s=lab[y,x_]
                if s<=0 or not 2<y<797: continue
                I=L==x;ring=(np.roll(I,1,0)|np.roll(I,-1,0)|np.roll(I,1,1)|np.roll(I,-1,1))&~I;o=lab[ring]
                if (o>s).mean()>.9 and np.unique(o).size==1 and o[0]//2*2==o[0]: t=nm[own[ib[y,x_]]]+(' lining' if lin[ib[y,x_]] else '');spots.setdefault(str(t),[]).append((int(m),az,el,V[F[ib[y,x_]]].mean(0).round(2).tolist()));tot+=1
    print(n,'| lining through its own cloth: at most',w1,'| lower layer through',tot,{s:(len(v),sorted(v)[::-1][:4]) for s,v in spots.items()},flush=True);bad+=(w1[0]>40)+(tot>6)
sys.exit(bad>0)
