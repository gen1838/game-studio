"""Moves the layers of Fergus's clothes apart where one comes through another, and writes fit.pkl, which fergus.py reads.
python3 fitlayers.py rest | hang | rope     (in this order; rest: standing, second pose and the way between. The two hanging poses have a fit of their own)
A lower layer gives way inwards, only as far as needed and at most CAP; in the hanging poses the cloak, which is laid anew there, gives way outwards."""
import sys,os,pickle,numpy as np
at=sys.argv[1];HERE=os.path.dirname(os.path.abspath(__file__));f=HERE+'/fit.pkl'
if os.path.exists(f):
    o=pickle.load(open(f,'rb'))
    for k in({'rest':('rest','hang','rope'),'hang':('hang',),'rope':('rope',)}[at]): o.pop(k,None)
    pickle.dump(o,open(f,'wb'))
import fergus as B,cross as X
from fergus import G,J,nrm,sm
CAP,STEP=.042,.003
RANK=['skin','hair','plait','shirt','trousers','shoes','collar','coat','belt','sleeve','cuff','cloak','cowl','bags','hood']
P=B.build(True);poses={n:G.bones(q()) for n,q in B.POSES.items()};grp={}
for g,L in X.layers(P).items():
    for p in L: grp[p['key']]=g
def mover(g,h):
    a,b=sorted((g,h),key=RANK.index)
    if b=='hood': return ('hood',1) if a in('skin','bags') else (a,-1)
    if at!='rest':
        if b=='cloak' and a not in('collar',): return b,1
        if (a,b)==('trousers','coat') or b=='cowl': return b,1
    if rnd in(3,5,7) and b in out_ok: return b,1     # where the lower layer cannot give way any more, the upper one does
    return a,-1
out_ok=('coat','sleeve','cloak','cowl','bags');rnd=0
def line(V,a,b):
    d=nrm(b-a);k=((V-a)@d).clip(0,np.linalg.norm(b-a));return a+k[:,None]*d
def outward(p,g):
    """away from the middle of the limb or the body, in the resting shape"""
    V=p['V'];n=p['name'];s='Left' if n.endswith('Left') else 'Right'
    if g in('sleeve','cuff') or n.startswith('forearm'): c1,c2=line(V,J[s+'UpperArm'],J[s+'LowerArm']),line(V,J[s+'LowerArm'],J[s+'Hand']);c=np.where((np.linalg.norm(V-c1,axis=1)<np.linalg.norm(V-c2,axis=1))[:,None],c1,c2)
    elif n.startswith('leg'): c1,c2=line(V,J[s+'UpperLeg'],J[s+'LowerLeg']),line(V,J[s+'LowerLeg'],J[s+'Foot']);c=np.where((V[:,2]>J[s+'LowerLeg'][2])[:,None],c1,c2)
    elif p['obj']=='head': c=np.broadcast_to(B.HEAD+[0,.02,.06],V.shape)
    else: c=np.stack([np.interp(V[:,2],[1.0,1.2,1.3,1.4],[0,0,-.005,-.012]),B.CT.mid(V[:,2]),V[:,2]],1)
    return nrm(V-c+1e-12)
out={p['key']:outward(p,grp[p['key']]) for p in P if p['key'] in grp};amt={k:np.zeros(len(v)) for k,v in out.items()}
def turned(p,d,R): return nrm(sum(w[:,None]*(d@R[b].T) for b,w in p['W'].items())+1e-12)
def place(name,R=None,Tr=None):
    """the figure in a pose with the present fit"""
    if at=='rest':
        Q=[]
        for p in P:
            if p.get('only')==('rope',): continue
            q=dict(p)
            if p['key'] in amt: q['V']=p['V']+out[p['key']]*amt[p['key']][:,None]
            Q.append(q)
        M=G.moved(Q,R,Tr);return M,None
    M=[dict(q) for q in base];D={}
    for q in M:
        k=q['key']
        if k in amt: q['V']=q['V']+dirs[k]*amt[k][:,None]
    return M,None
if at!='rest':
    base=B.posed(P,at);R,Tr=poses[at];dirs={}
    for q in base:
        k=q['key']
        if k in out:
            if q['name']=='cloak': n=len(q['V'])//2;v=q['V'][:n]-q['V'][n:];dirs[k]=nrm(np.vstack([v,v]))
            else: dirs[k]=turned(P[q['src']],out[k],R)
    runs=[(at,R,Tr)]
else:
    runs=[('stand',*poses['stand']),('sorry',*poses['sorry']),('stand > sorry .5',*X.between(poses['stand'],poses['sorry'],.5))]
def crossings(M):
    L=X.layers(M);names=list(L);r=[]
    for i,g in enumerate(names):
        for h in names[:i]:
            if {g,h} in X.SEWN: continue
            for p in L[g]:
                for q in L[h]:
                    if (p['V'].min(0)>q['V'].max(0)).any() or (q['V'].min(0)>p['V'].max(0)).any(): continue
                    pt=np.concatenate([X.hits(p['V'],X.edges(p['F']),q['V'],X.tris(q['F']))[0],X.hits(q['V'],X.edges(q['F']),p['V'],X.tris(p['F']))[0]])
                    if len(pt): r.append((g,h,p,q,pt))
    return r
if at!='rest':     # the hood's folds on the shoulders lie on the cloak where the raised arms lift it
    c=next(q for q in base if q['name']=='cloak');n=len(c['V'])//2;T=X.tris(B.cloak.made[2]);V=c['V'];N=nrm(np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]])+1e-15);w=np.array([(a,b,1-a-b) for a in np.linspace(0,1,6) for b in np.linspace(0,1,6) if a+b<1.001]);pt=(V[T][:,None]*w[None,:,:,None]).sum(2).reshape(-1,3);pn=np.repeat(N,len(w),0)
    if ((V[:n]-V[n:])*0+1).size and (pn*np.repeat((V[T]-V[T+n]).mean(1),len(w),0)).sum()<0: pn=-pn
    q=next(q for q in base if q['name']=='cowl');k=q['key'];a=np.zeros(len(q['V']))
    for _ in range(26):
        y=q['V']+dirs[k]*a[:,None];i=np.array([np.argmin(((pt-v)**2).sum(1)) for v in y]);d=y-pt[i];bad=((d*pn[i]).sum(1)<.005)&(np.linalg.norm(d,axis=1)<.07)
        if not bad.any(): break
        a[bad]+=.003
    D=np.linalg.norm(q['V'][:,None]-q['V'][None],axis=2);amt[k]=(a[None]*np.exp(-(D/.03)**2)).max(1);print('cowl lifted at most %.0f mm'%(1000*amt[k].max()))
def cap(k):
    if k[0]=='cowl' and at!='rest': return .13
    if at=='rest' or not k[0].startswith('sleeve'): return CAP
    p=next(p for p in P if p['key']==k);return np.where(np.linalg.norm(p['V']-J[k[0][6:]+'UpperArm'],axis=1)<.14,.075,CAP)     # hidden under the cloak
left=0
best=None
for rnd in range(9):
    todo=0;start={k:v.copy() for k,v in amt.items()}
    for name,R,Tr in runs:
        M,_=place(name,R,Tr);C=crossings(M)
        if not C: continue
        vis=X.seen(M,np.concatenate([c[4] for c in C]),500);n=0;zone={}
        for g,h,p,q,pt in C:
            v=vis[n:n+len(pt)];n+=len(pt)
            if v.any(): zone.setdefault((p['key'],q['key']),[]).append(pt[v])
        c0=sum(len(np.concatenate(z)) for z in zone.values());todo+=c0;print('round',rnd,name,'seen',c0,flush=True)
        if not c0: continue
        zone={k:np.concatenate(v) for k,v in zone.items()}
        for it in range(12):
            any_=False;inc={}
            for g,h,p,q,pt in C:
                z=zone.get((p['key'],q['key']))
                if z is None: continue
                pt=pt[(np.linalg.norm(pt[:,None]-z[None],axis=2).min(1)<.03)]
                if not len(pt): continue
                m,sg=mover(g,h);w=p if g==m else q;any_=True;d=np.linalg.norm(w['V'][:,None]-pt[None],axis=2);b=np.exp(-(d.min(1)/.022)**2);b[np.unique(np.argsort(d,0)[:3])]=1.;e=inc.setdefault(w['key'],np.zeros(len(b)));np.copyto(e,np.where(np.abs(e)>b,e,b*sg))
            if not any_: break
            for k,e in inc.items(): amt[k]=np.clip(amt[k]+e*STEP,-cap(k),cap(k))
            M,_=place(name,R,Tr);C=crossings(M)
    if best is None or todo<best[0]: best=(todo,start)
    if not todo: break
amt=best[1];print('rounds',rnd+1,'best round left',best[0])
# what lies on a layer goes with it
fit={};rest={p['key']:p['V'] for p in P};ks=[k for k in amt if grp[k]!='skin'];one=lambda k:(out if at=='rest' else dirs)[k]*amt[k][:,None]
def field(keys,X_):
    V=np.vstack([rest[k] for k in keys]);D=np.vstack([one(k) for k in keys]);r=[]
    for x in X_: d=((V-x)**2).sum(1);i=np.argsort(d)[:3];w=1/(d[i]+1e-8);r.append((D[i]*w[:,None]).sum(0)/w.sum())
    return np.array(r)
have=[k for k in ks if at=='rest' or k in dirs];ck=[k for k in have if grp[k] in('cloak','cowl')]
for p in P if at=='rest' else base:
    k=p['key'];p0=P[p['src']]
    if k in grp and grp[k]!='bags':
        if (at=='rest' or k in dirs) and np.abs(amt[k]).max()>0: fit[k]=one(k)
        continue
    if k[0].startswith('R'): continue
    if p0['name'] in('mark','envelope') and any(b.endswith(('Hand','Fingers1','Fingers2')) for b in p0['W']): continue
    ks_=ck if p0.get('on') else have
    if p0.get('bary') is not None: j,w,l=p0['bary'];d=(w[...,None]*field(ks_,p0['host'][j.reshape(-1)]).reshape(*j.shape,3)).sum(1)
    elif p0['obj']=='head': continue
    else:
        d=field(ks_,rest[k])
        if p0.get('on')=='stiff' or np.ptp(rest[k],0).max()<.06: d=np.broadcast_to(d.mean(0),d.shape).copy()
        elif k in grp: continue
    if np.abs(d).max()>1e-5: fit[k]=d
o=pickle.load(open(f,'rb')) if os.path.exists(f) else {};o[at]=fit;pickle.dump(o,open(f,'wb'))
for k in sorted(amt,key=lambda k:-np.abs(amt[k]).max())[:14]: print(k,'moved at most %.1f mm'%(1000*np.abs(amt[k]).max()))
