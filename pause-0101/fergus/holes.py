"""No hole in the clothes in any flying pose, seen from behind, above and below, also with the legs swung.
holes.py [module]   beside the person's script. For every pixel it looks which part is in front. A fault: a part that lies under the clothes is seen
farther back than it may be (LIMIT: place along the body; from straight behind and below skin may not be seen at all), or the back of a face of a closed part is seen."""
import sys,os;HERE=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,HERE);os.chdir(HERE)
import importlib,glob,numpy as np
from collections import Counter
name=sys.argv[1] if len(sys.argv)>1 else next(n for n in('fergus','barnaby','vesna','tam') if os.path.exists(n+'.py'))
B=importlib.import_module(name);import toon as T
G=B.G;ALL=B.build();P=[p for p in ALL if p['obj'] in('pilot','head')]
LIMIT=dict(barnaby=dict(underwear=-.42,chest=-.42,vestskin=-.42,shirt=.06),vesna=dict(neck=-.42,inner=-.36),fergus={})[name]
def closed(p):
    k=np.unique(np.round(p['V']*5000),axis=0,return_inverse=True)[1].ravel();e=Counter(tuple(sorted((k[f[i]],k[f[i-1]]))) for f in p['F'] for i in range(len(f)));return all(n!=1 for n in e.values())
def vol(p):
    s=0.;c=p['V'].mean(0)
    for f in p['F']:
        for i in range(1,len(f)-1): a,b,d=p['V'][[f[0],f[i],f[i+1]]]-c;s+=a@np.cross(b,d)
    return s
def swung(a,b):
    D,A,r=B.hang();D=dict(D)
    for s,x in(('Left',a),('Right',b)):
        for k in('UpperLeg','LowerLeg','Foot','Toes'):
            if s+k in A: A[s+k]=B.rx(x)@A[s+k]
            if s+k in D and k=='UpperLeg': D[s+k]=B.rx(x)@D[s+k]
    return D,A,r
bad=0
for nm,pose in dict(hang=B.hang(),legs_up=swung(-14,-14),legs_down=swung(14,14),scissor=swung(-14,14),scissor_other=swung(14,-14)).items():
    B.POSES['hang']=lambda:pose
    P=[q for q in B.posed(ALL,'hang')];shut=np.array([(1 if vol(p)>0 else -1) if closed(p) else 0 for p in P]);M=T.merge(P);V=M['V'];F=M['T'];mid=(V.min(0)+V.max(0))/2;pid=np.array([i for i,p in enumerate(P) for f in p['F'] for _ in range(len(f)-2)]);n=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]);my=V[F][:,:,1].mean(1);sum_=Counter();at={}
    for az in range(90,271,30):
        for el in(-85,-60,-35,-10,-5,0,5,10,35,60,85):
            a,e=np.radians([az,el]);f=np.array([-np.sin(a)*np.cos(e),np.cos(a)*np.cos(e),-np.sin(e)]);r=np.array([np.cos(a),np.sin(a),0]);u=np.cross(r,f);ib=T.raster(np.stack([350+(V-mid)@r*380,350-(V-mid)@u*380,(V-mid)@f],1),F,700,700)[0];t=ib[ib>=0];pi=pid[t]
            for i in np.unique(pi):
                q=t[pi==i];s=P[i]['name'];c=int((my[q]>(-9 if el<=0 and abs(az-180)<=30 and s not in('shirt','inner') else LIMIT[s])).sum()) if s in LIMIT else 0;b=int(((n[q]@f)*shut[i]>0).sum()) if shut[i] and P[i]['obj']=='pilot' and s!='watchchain' else 0      # the chain is made of thin rings
                if c>3: sum_[s]+=c;at[s]=max(at.get(s,(0,)),(c,az,el,round(float(my[q].max()),2)))
                if b>100:      # fewer are single pixels at the edges of thin cloth
                    sum_[s+' from inside']+=b;at[s+' from inside']=max(at.get(s+' from inside',(0,)),(b,az,el))
    print(nm,'no hole' if not sum_ else {k:(v,'worst',at[k]) for k,v in sum_.items()});bad+=sum(sum_.values())
print('no hole in the clothes in any flying pose' if not bad else 'HOLES: %d pixels'%bad);sys.exit(bad>0)
