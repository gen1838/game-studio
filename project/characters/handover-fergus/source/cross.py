"""Automatic crossing check for Fergus's clothes: no layer may be crossed by a layer that belongs under it, in the poses and on the way between them.
python3 cross.py [steps]   prints every pair of layers that crosses where it can be seen from any of 26 directions; exit code 1 if any does. Hidden places
(the trousers inside the boots, the glove inside the cuff) are only counted"""
import sys,numpy as np,fergus as B,toon
from fergus import S,G
STEPS=int(sys.argv[1]) if len(sys.argv)>1 and sys.argv[1].isdigit() else 9
def tris(F): return np.array([(f[0],f[i],f[i+1]) for f in F for i in range(1,len(f)-1)])
def edges(F): return np.array(sorted({tuple(sorted((f[i],f[(i+1)%len(f)]))) for f in F for i in range(len(f))}))
def hits(V,E,W,T):
    """edges of V that pass through triangles of W: indices and points"""
    a,b=V[E[:,0]],V[E[:,1]];t0,t1,t2=W[T[:,0]],W[T[:,1]],W[T[:,2]];lo,hi=np.minimum(a,b),np.maximum(a,b);tl=np.minimum(np.minimum(t0,t1),t2);th=np.maximum(np.maximum(t0,t1),t2)
    i,j=np.nonzero(((lo[:,None]<=th[None])&(hi[:,None]>=tl[None])).all(2))
    if not len(i): return np.zeros((0,3)),i
    o=a[i];d=b[i]-o;e1=t1[j]-t0[j];e2=t2[j]-t0[j];p=np.cross(d,e2);det=(e1*p).sum(1);ok=np.abs(det)>1e-14;det=np.where(ok,det,1);s=o-t0[j];u=(s*p).sum(1)/det;q=np.cross(s,e1);v=(d*q).sum(1)/det;t=(e2*q).sum(1)/det;m=ok&(u>=0)&(v>=0)&(u+v<=1)&(t>=0)&(t<=1);return (o+d*t[:,None])[m],i[m]
def mixR(a,b,t):
    M=a.T@b;c=np.clip((np.trace(M)-1)/2,-1,1);w=np.arccos(c)
    if w<1e-6: return a
    if w>np.pi-1e-4: return a@G.ax([1,0,0],np.degrees(w*t))
    k=np.array([M[2,1]-M[1,2],M[0,2]-M[2,0],M[1,0]-M[0,1]])/(2*np.sin(w));return a@G.ax(k,np.degrees(w*t))
def between(A,C,t):
    """the game turns every bone on its own from one pose to the next; the same is done here, joint after joint"""
    (Ra,Ta),(Rc,Tc)=A,C;R,T={},{}
    for b in G.ORD:
        p=S.PAR.get(b)
        if p is None: R[b]=mixR(Ra[b],Rc[b],t);at=(Ra[b]@B.J[b]+Ta[b])*(1-t)+(Rc[b]@B.J[b]+Tc[b])*t
        else: R[b]=R[p]@mixR(Ra[p].T@Ra[b],Rc[p].T@Rc[b],t);at=R[p]@B.J[b]+T[p]     # the joint stays where its parent has it
        T[b]=at-R[b]@B.J[b]
    return R,T
GROUP={'skull':'skin','forearmLeft':'skin','forearmRight':'skin','palmLeft':'skin','palmRight':'skin','finger':'skin','thumbLeft':'skin','thumbRight':'skin','shirt':'shirt','collar':'collar','coat':'coat','cloak':'cloak','cowl':'cowl','hood':'hood','legLeft':'trousers','legRight':'trousers','seat':'trousers','shoeLeft':'shoes','shoeRight':'shoes','soleLeft':'shoes','soleRight':'shoes','sleeveLeft':'sleeve','sleeveRight':'sleeve','cuffLeft':'cuff','cuffRight':'cuff','mass':'hair','cap':'hair','beard':'hair','braid':'plait','belt':'belt'}
PINNED=('bag','flap')
# sewn together, one piece of cloth, or tucked in
SEWN=[{'coat','collar'},{'coat','skin'},{'cloak','cowl'},{'cowl','hood'},{'cloak','hood'},{'sleeve','shirt'},{'sleeve','cuff'},{'sleeve','skin'},{'cuff','skin'},{'collar','shirt'},{'collar','skin'},{'shirt','skin'},{'trousers','shirt'},{'trousers','shoes'},{'hair','skin'},{'shirt','belt'},{'hair','plait'},{'skin','plait'},{'coat','belt'},{'coat','bags'},{'cloak','bags'}]
def layers(P):
    L={}
    for p in P:
        g='bags' if p['name'] in PINNED else GROUP.get(p['name'])
        if g: L.setdefault(g,[]).append(p)
    return L
DIR=[np.array([np.sin(a)*np.cos(e),-np.cos(a)*np.cos(e),np.sin(e)]) for e,n in((0,12),(.7,7),(-.7,7)) for a in np.linspace(0,2*np.pi,n,endpoint=False)]
def seen(M,pt,size=700,tol=.0025):
    """which of the points lie on the outside of the whole figure, from at least one direction"""
    m=toon.merge(M);out=np.zeros(len(pt),bool);lo,hi=pt.min(0),pt.max(0);c=(lo+hi)/2;half=max(np.linalg.norm(hi-lo)/2,.03)*1.05;V=m['V'];k=size/2/half
    for d in DIR:
        s=B.nrm(np.cross([0,0,1.],d));u=np.cross(d,s);f=lambda v:np.stack([(v-c)@s*k+size/2,size/2-(v-c)@u*k,-(v-c)@d],1);z=toon.raster(f(V),m['T'],size,size)[2];q=f(pt);x,y=q[:,0].astype(int).clip(1,size-2),q[:,1].astype(int).clip(1,size-2);out|=q[:,2]<z[y,x]+tol
    return out
def tell(v):
    """how far the points lie apart"""
    return '%d mm wide'%(1000*np.linalg.norm(v.max(0)-v.min(0)))
if __name__=='__main__':
    poses={n:G.bones(f()) for n,f in B.POSES.items()};P=B.build(True);found={};hid=0
    run=[(n,[q for q in B.posed(P,n)]) for n in('stand','sorry','hang','rope')]
    for t in np.linspace(0,1,STEPS)[1:-1]: run.append(('stand > sorry %.2f'%t,[q for q in G.moved(P,*between(poses['stand'],poses['sorry'],t)) if 'only' not in q or 'stand' in q['only']]))
    for at,Q in run:
        M=layers(Q);names=list(M);here=[]
        for i,g in enumerate(names):
            for h in names[:i]:
                if {g,h} in SEWN: continue
                pt=[np.zeros((0,3))]
                for p in M[g]:
                    for q in M[h]:
                        if (p['V'].min(0)>q['V'].max(0)).any() or (q['V'].min(0)>p['V'].max(0)).any(): continue
                        pt+=[hits(p['V'],edges(p['F']),q['V'],tris(q['F']))[0],hits(q['V'],edges(q['F']),p['V'],tris(p['F']))[0]]
                pt=np.concatenate(pt)
                if len(pt): here.append((h,g,pt))
        if not here: continue
        vis=seen(Q,np.concatenate([x[2] for x in here]));n=0
        for h,g,pt in here:
            v=vis[n:n+len(pt)];n+=len(pt);hid+=int((~v).sum())
            if v.any(): found.setdefault((h,g),[]).append((int(v.sum()),at,pt[v]))
    for (h,g),v in sorted(found.items(),key=lambda k:-max(x[0] for x in k[1])):
        for n,at,p in v: print('CROSSED %-9s %-9s %-18s %4d places, %s, about (%.2f %.2f %.2f)'%(h,g,at,n,tell(p),*p.mean(0)))
    print('hidden places',hid);print('no layer is crossed where it can be seen' if not found else '%d pairs cross'%len(found));sys.exit(bool(found))
