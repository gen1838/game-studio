"""painted folds: a place is cut out of the cloth itself, so it lies on it in every pose"""
def earclip(P):
    P=np.asarray(P,float);n=len(P);A=0.5*np.sum(P[:,0]*np.roll(P[:,1],-1)-P[:,1]*np.roll(P[:,0],-1));ix=list(range(n)) if A>0 else list(range(n))[::-1];F=[];cr=lambda a,b,c:(b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])
    while len(ix)>3:
        best=None
        for k in range(len(ix)):
            i,j,l=ix[k-1],ix[k],ix[(k+1)%len(ix)];a,b,c=P[i],P[j],P[l];q=cr(a,b,c)
            if q<=1e-12: continue
            R=[P[m] for m in ix if m not in(i,j,l)]
            if any(cr(a,b,p)>=0 and cr(b,c,p)>=0 and cr(c,a,p)>=0 for p in R): continue
            e=[np.hypot(*(b-a)),np.hypot(*(c-b)),np.hypot(*(a-c))];g=q/max(e)**2
            if best is None or g>best[0]: best=(g,k,(i,j,l))
        if best is None: k=1;best=(0,k,(ix[0],ix[1],ix[2]))
        F.append(best[2]);ix.pop(best[1])
    return F+[tuple(ix)]
def clip(P,tri):
    """the part of the polygon P (any shape) inside a convex face with its corners against the clock"""
    for a,b in zip(tri,np.roll(tri,-1,0)):
        if len(P)<3: return P
        e=b-a;d=(P[:,1]-a[1])*e[0]-(P[:,0]-a[0])*e[1];o=[]
        for i in range(len(P)):
            j=(i+1)%len(P)
            if d[i]>=0: o.append(P[i])
            if (d[i]>0)!=(d[j]>0) and d[i]!=d[j]: o.append(P[i]+(P[j]-P[i])*d[i]/(d[i]-d[j]))
        P=np.array(o) if o else np.zeros((0,2))
    return P
def paint(name,poly,V,q,F,Wt,col,scale=1.,lift=.0007):
    """a painted place: the polygon is cut out of the cloth itself, face by face, so it lies on it everywhere. q: the cloth's corners in the plane of the polygon"""
    k=np.array([1.,scale]);poly=np.asarray(poly,float)*k;q=q*k;tr=[f for f in F];lo,hi=poly.min(0),poly.max(0);N_=np.zeros_like(V)
    for f in tr: m=np.cross(V[f[1]]-V[f[0]],V[f[2]]-V[f[0]]);N_[list(f)]+=m
    N_=nrm(N_+1e-15);key={};PV=[];PN=[];PW=[];PB=[];G_=[]
    for f in tr:
        t=q[list(f)]
        if (t.max(0)<lo).any() or (t.min(0)>hi).any(): continue
        ar=.5*np.sum(t[:,0]*np.roll(t[:,1],-1)-t[:,1]*np.roll(t[:,0],-1));g=list(f)
        if abs(ar)<1e-9: continue
        if ar<0: t=t[::-1];g=g[::-1]
        c=clip(poly,t)
        if len(c)<3: continue
        ix=[]
        for p in c:
            for i in range(1,len(g)-1):
                A,B_,C_=t[0],t[i],t[i+1];D=(B_[0]-A[0])*(C_[1]-A[1])-(B_[1]-A[1])*(C_[0]-A[0])
                if abs(D)<1e-12: continue
                v=((B_[0]-A[0])*(p[1]-A[1])-(B_[1]-A[1])*(p[0]-A[0]))/D;u=((p[0]-A[0])*(C_[1]-A[1])-(p[1]-A[1])*(C_[0]-A[0]))/D;w=np.array([1-u-v,u,v])
                if w.min()>-1e-3 or i==len(g)-2: break
            w=np.clip(w,0,1);w/=w.sum();j=[g[0],g[i],g[i+1]];P=w@V[j];h=tuple(np.round(P/2e-5).astype(int))
            if h not in key: key[h]=len(PV);PV.append(P);PN.append(w@N_[j]);PB.append((j,w));PW.append({m:float(w@x[j]) for m,x in Wt.items()})
            h=key[h]
            if h not in ix: ix.append(h)
        # corners on a straight line carry nothing
        ch=True
        while ch and len(ix)>3:
            ch=False
            for i in range(len(ix)):
                a,b,c_=PV[ix[i-1]],PV[ix[i]],PV[ix[(i+1)%len(ix)]]
                if np.linalg.norm(np.cross(b-a,c_-a))<2e-3*np.linalg.norm(c_-a)*.05: pass
            break
        if len(ix)<3: continue
        n_=nrm(np.mean([PN[i] for i in ix],0));e1=nrm(np.cross(n_,[.3,.2,.9]));e2=np.cross(n_,e1);pl=np.array([[PV[i]@e1,PV[i]@e2] for i in ix]);a2=np.sum(pl[:,0]*np.roll(pl[:,1],-1)-pl[:,1]*np.roll(pl[:,0],-1))
        if a2<0: ix=ix[::-1];pl=pl[::-1]
        if abs(a2)<4e-7: continue
        for tr_ in earclip(pl):
            G_.append(tuple(ix[i] for i in tr_))
    if not G_: print('nothing painted',name,poly[0]);return
    PV,PN=np.array(PV),nrm(np.array(PN));p=part('pilot',name,PV+PN*lift,G_,col,{m:np.array([w.get(m,0) for w in PW]) for m in Wt},A=np.zeros(len(PV)),NV=nrm(PN*.7+Z*.9));p['F']=G_;p['host']=V;p['bary']=(np.array([b[0] for b in PB]),np.array([b[1] for b in PB]),lift);return p      # turned upwards, so that the painted tone does not darken once more on the side away from the light
