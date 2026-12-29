"""Takes triangles out of the skull where the hair always covers it (hidden.npy from hidden.py). Nothing that can be seen is touched: only corners whose faces are all
hidden are merged into a hidden neighbour, shortest edges first, and the body stays closed."""
import numpy as np
gone={}
def thin(p,hid,want):
    V=p['V'];nf=p['nface'];keep=p['F'][:nf];T=[];C=[]
    for f,c in zip(p['F'][nf:],p['C'][nf:]):
        for i in range(1,len(f)-1): T.append([f[0],f[i],f[i+1]]);C.append(c)
    hid=set(int(i) for i in hid);inc={}
    for j,t in enumerate(T):
        for v in t: inc.setdefault(v,set()).add(j)
    nb=lambda v:{w for j in inc[v] for w in T[j]}-{v};fixed={v for f in keep for v in f};hid-=fixed;gone=0;dead=set()
    n_=lambda t:np.cross(V[t[1]]-V[t[0]],V[t[2]]-V[t[0]])
    while gone<want:
        best=None
        for u in hid:
            if u not in inc: continue
            for v in nb(u):
                d=np.linalg.norm(V[u]-V[v])
                if best is not None and d>=best[0]: continue
                if len(nb(u)&nb(v))!=2: continue
                ok=True
                for j in inc[u]:
                    if v in T[j]: continue
                    a=n_(T[j]);b=n_([v if w==u else w for w in T[j]])
                    if a@b<.35*np.linalg.norm(a)*np.linalg.norm(b) or np.linalg.norm(b)<1e-9: ok=False;break
                if ok: best=(d,u,v)
        if best is None: break
        _,u,v=best
        for j in list(inc[u]):
            if v in T[j]:
                dead.add(j);gone+=1
                for w in T[j]: inc[w].discard(j)
            else: T[j]=[v if w==u else w for w in T[j]];inc[v].add(j)
        del inc[u]
    live=[j for j in range(len(T)) if j not in dead];F=[tuple(f) for f in keep]+[tuple(T[j]) for j in live];use=sorted({v for f in F for v in f});m={v:i for i,v in enumerate(use)};q=dict(p);q['V']=V[use];q['F']=[tuple(m[v] for v in f) for f in F];q['C']=list(p['C'][:nf])+[C[j] for j in live];q['NV']=p['NV'][use];q['W']={b:np.asarray(w)[use] for b,w in p['W'].items()};q['A']=np.asarray(p['A'])[use];q['UV']=list(p['UV'][:nf])+[[p['UV'][nf][0]]*3 for _ in live];return q,gone

def thinbody(p,hid,want,cap=.08):
    """the same for a layer of the clothes: a corner goes only when it and all its neighbours are hidden (the hair keeps its own shading, there the corner itself is enough), so no visible face, shading or ink line can change.
    A corner may only join one that hangs on the same bones, and a crease under the clothes goes with its corners"""
    V=p['V'];T=[];C=[];nb0=[set() for _ in V]
    for f,c in zip(p['F'],p['C']):
        for i,v in enumerate(f): nb0[v]|=set(f)-{v}
        for i in range(1,len(f)-1): T.append([f[0],f[i],f[i+1]]);C.append(c)
    h=set(map(int,hid));edge={}
    for f in p['F']:
        for a,b in zip(f,tuple(f[1:])+(f[0],)): edge[frozenset((a,b))]=edge.get(frozenset((a,b)),0)+1
    rim={v for e,n in edge.items() if n!=2 for v in e};cre={v for s in p['S'] for v in s};cand={v for v in h if nb0[v]<=h or p.get('NV') is not None}-rim;own=list(range(len(V)))
    WM=np.stack([np.asarray(w) for w in p['W'].values()],1);inc={}
    for j,t in enumerate(T):
        for v in t: inc.setdefault(v,set()).add(j)
    nb=lambda v:{w for j in inc[v] for w in T[j]}-{v};n_=lambda t:np.cross(V[t[1]]-V[t[0]],V[t[2]]-V[t[0]]);dead=set();gone=0
    while gone<want:
        L=sorted((np.linalg.norm(V[u]-V[v]),u,v) for u in cand if u in inc for v in nb(u) if v in h);hit=False
        for d,u,v in L:
            if d>cap: break
            if np.abs(WM[u]-WM[v]).max()>.30 or len(nb(u)&nb(v))!=2: continue
            if any(v not in T[j] and n_(T[j])@n_([v if w==u else w for w in T[j]])<.6*np.linalg.norm(n_(T[j]))*np.linalg.norm(n_([v if w==u else w for w in T[j]])) for j in inc[u]): continue
            for j in list(inc[u]):
                if v in T[j]:
                    dead.add(j);gone+=1
                    for w in T[j]: inc[w].discard(j)
                else: T[j]=[v if w==u else w for w in T[j]];inc[v].add(j)
            del inc[u];own[u]=v;hit=True;break
        if not hit: break
    # faces that were not touched stay as they were drawn (four corners), the others become triangles
    F=[];CC=[];j=0
    for f,c in zip(p['F'],p['C']):
        k=len(f)-2;tr=[(f[0],f[i],f[i+1]) for i in range(1,len(f)-1)]
        if all(j+i not in dead and tuple(T[j+i])==tr[i] for i in range(k)): F.append(tuple(f));CC.append(c)
        else:
            for i in range(k):
                if j+i not in dead: F.append(tuple(T[j+i]));CC.append(c)
        j+=k
    def end(v):
        while own[v]!=v: v=own[v]
        return v
    use=sorted({v for f in F for v in f});m={v:i for i,v in enumerate(use)};ed={frozenset(e) for f in F for e in zip(f,tuple(f[1:])+(f[0],))};S=[(end(a),end(b)) for a,b in p['S']];q=dict(p);q['V']=V[use];q['F']=[tuple(m[v] for v in f) for f in F];q['C']=CC;q['NV']=None if p.get('NV') is None else p['NV'][use];q['A']=np.asarray(p['A'])[use];q['W']={b:np.asarray(w)[use] for b,w in p['W'].items()};q['S']=type(p['S'])((m[a],m[b]) for a,b in S if frozenset((a,b)) in ed);return q,gone
