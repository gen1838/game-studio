"""Does the lining of the coat come through the cloth on the chest and round the collar? Counts pixels in three poses, from in front and above:
lining that lies before cloth facing the eye. Lining seen from inside, through the slit of the collar, is no fault and is only told."""
import sys,numpy as np,vesna as B,toon as T
from vesna import G,C
P=[p for p in B.build() if p['obj'] in('pilot','head')];lin=[];bad=0
for p in P:
    for f,c in zip(p['F'],p['C']): lin+=[p['name']=='coat' and c==C['lining'] and p['V'][list(f)][:,2].min()>1.20 and p['V'][list(f)][:,1].mean()<.02]*(len(f)-2)
lin=np.array(lin)
for n in('stand','caught','hang'):
    M=T.merge(G.moved(P,*G.bones(getattr(B,n)())));V=M['V'];F=M['T'];c=V[F[lin]].mean((0,1));k=inside=0
    for az in(-60,-30,0,24,60):
        for el in(-10,2,20,45):
            a,e=np.radians([az,el]);f=np.array([-np.sin(a)*np.cos(e),np.cos(a)*np.cos(e),-np.sin(e)]);r=np.array([np.cos(a),np.sin(a),0]);u=np.cross(r,f);q=np.stack([400+(V-c)@r*1500,400-(V-c)@u*1500,(V-c)@f],1);ib=T.raster(q,F,800,800)[0];seen=(ib>=0)&lin[ib]
            ie=np.nonzero(~lin)[0];ib2=T.raster(q,F[ie],800,800)[0];t=F[ie][ib2];away=np.einsum('...i,i',np.cross(V[t[...,1]]-V[t[...,0]],V[t[...,2]]-V[t[...,0]]),f)>0;h=int((seen&(ib2>=0)&~away).sum());inside=max(inside,int(seen.sum())-h)
            if h>k: k=h;at=(az,el)
    print(n,'lining seen:',k,'pixels'+(' from %s'%(at,) if k else ''),'| inside of the coat seen through the slit:',inside);bad=max(bad,k)
sys.exit(bad>40)
