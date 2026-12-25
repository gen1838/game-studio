# Geometry kit: seeded noise, rounded/chiselled stones, beams, ropes, ribbons, walls with modelled stones.
import bpy, numpy as np, math
RNG=np.random.default_rng(11)
def U(a,b,n=None): return RNG.uniform(a,b,n)
def _h(ix,iy,iz,s):
    h=(ix*374761393+iy*668265263+iz*1440662683+s*1274126177)&0xffffffff
    h=((h^(h>>13))*1103515245)&0xffffffff; h=((h^(h>>16))*2246822519)&0xffffffff
    return (h^(h>>13))/4294967295.0
def vn(p,seed=0):
    p=np.asarray(p,float); ip=np.floor(p).astype(np.int64); f=p-ip; u=f*f*f*(f*(f*6-15)+10)
    r=0
    for a in (0,1):
        wx=u[...,0] if a else 1-u[...,0]
        for b in (0,1):
            wy=u[...,1] if b else 1-u[...,1]
            for c in (0,1):
                wz=u[...,2] if c else 1-u[...,2]
                r=r+wx*wy*wz*_h(ip[...,0]+a,ip[...,1]+b,ip[...,2]+c,seed)
    return r*2-1
def fbm(p,o=3,seed=0):
    p=np.asarray(p,float); a=1;t=0;n=0
    for i in range(o): t=t+a*vn(p*(2.03**i)+i*7.3,seed+i); n+=a; a*=.5
    return t/n
def P3(x,y,z=0.):
    x,y,z=np.broadcast_arrays(np.asarray(x,float),np.asarray(y,float),np.asarray(z,float)); return np.stack([x,y,z],-1)
def sst(x,a,b):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def norm(v): return v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-9)

class Bag:
    def __init__(s): s.d={}
    def add(s,mat,v,f,lc=None,dat=None,grp='house'):
        v=np.asarray(v,float).reshape(-1,3); n=len(v)
        lc=v if lc is None else np.broadcast_to(np.asarray(lc,float),(n,3))
        dat=np.zeros((n,3)) if dat is None else np.broadcast_to(np.asarray(dat,float),(n,3))
        b=s.d.setdefault((mat,grp),dict(v=[],f3=[],f4=[],lc=[],dat=[],n=0))
        for ff in (f if isinstance(f,(list,tuple)) else [f]):
            ff=np.asarray(ff); 
            if len(ff): b['f%d'%ff.shape[1]].append(ff+b['n'])
        b['v'].append(v); b['lc'].append(lc); b['dat'].append(dat); b['n']+=n
    def build(s,mats,warp=None,smooth=lambda m:True):
        tris=0
        for (mat,grp),b in s.d.items():
            v=np.concatenate(b['v'])
            if warp and grp=='house': v=warp(v)
            f3=np.concatenate(b['f3']) if b['f3'] else np.zeros((0,3),int)
            f4=np.concatenate(b['f4']) if b['f4'] else np.zeros((0,4),int)
            me=bpy.data.meshes.new(mat+'_'+grp); me.vertices.add(len(v)); me.vertices.foreach_set('co',v.astype(np.float32).ravel())
            nl=len(f3)*3+len(f4)*4; me.loops.add(nl); me.loops.foreach_set('vertex_index',np.concatenate([f3.ravel(),f4.ravel()]).astype(np.int32))
            me.polygons.add(len(f3)+len(f4))
            st=np.concatenate([np.arange(len(f3))*3,len(f3)*3+np.arange(len(f4))*4]).astype(np.int32); me.polygons.foreach_set('loop_start',st)
            me.polygons.foreach_set('use_smooth',np.full(len(st),bool(smooth(mat))))
            for nm,k in (('lc','lc'),('dat','dat')):
                a=me.attributes.new(nm,'FLOAT_VECTOR','POINT'); a.data.foreach_set('vector',np.concatenate(b[k]).astype(np.float32).ravel())
            me.update(calc_edges=True); me.validate()
            ob=bpy.data.objects.new(mat+'_'+grp,me); bpy.context.scene.collection.objects.link(ob); me.materials.append(mats[mat])
            t=len(f3)+2*len(f4); tris+=t; print('  %-12s %-7s %8d tris'%(mat,grp,t))
        return tris

_T={}
def _tmpl(n):
    if n in _T: return _T[n]
    N=np.array(n); idx={};vs=[];fs=[]
    def vid(t):
        if t not in idx: idx[t]=len(vs); vs.append(t)
        return idx[t]
    for ax in range(3):
        a,b=(ax+1)%3,(ax+2)%3
        for side in (0,1):
            for i in range(N[a]):
                for j in range(N[b]):
                    q=[]
                    for di,dj in ((0,0),(1,0),(1,1),(0,1)):
                        t=[0,0,0]; t[ax]=N[ax]*side; t[a]=i+di; t[b]=j+dj; q.append(vid(tuple(t)))
                    fs.append(q if side else q[::-1])
    _T[n]=(np.array(vs),np.array(fs)); return _T[n]
def rbox(B,mat,size,loc,R=None,bev=.02,k=2,m=(1,1,1),cuts=0,cd=.12,nz=0.,nf=3.,rnd=None,cov=0.,grp='house',taper=0.,fn=None):
    h=np.asarray(size,float)/2; r=min(bev,h.min()*.98); n=tuple(2*k+mm for mm in m)
    iv,f=_tmpl(n); q=np.empty(iv.shape)
    sj=1-np.cos(np.linspace(0,np.pi/2,k+1)); sj=np.linspace(0,1,k+1)
    for a in range(3):
        c=np.concatenate([-h[a]+r*sj, np.linspace(-h[a]+r,h[a]-r,m[a]+1)[1:], h[a]-r+r*sj[1:]]); q[:,a]=c[iv[:,a]]
    inn=np.clip(q,-(h-r),h-r); d=q-inn; ad=np.sort(np.abs(d),1); e=ad[:,1]/max(r,1e-6)
    # smooth normalise
    p=inn+norm(np.tan(np.clip(d/r,-1,1)*np.pi/4))*r
    rn=RNG.random() if rnd is None else rnd; sd=int(RNG.integers(1<<30))
    if cuts:
        g=np.random.default_rng(sd); D=norm(g.normal(size=(cuts,3)))
        for dd in D:
            sup=np.abs(dd*h).sum()*.86; c=sup*(1-g.uniform(.0,cd)); t=p@dd-c; t=np.maximum(t,0); p=p-t[:,None]*dd; e=np.where(t>0,np.maximum(e*.6,0),e)
    if taper: p[:,1:]*=(1-taper*(p[:,:1]/h[0]))
    lc=p.copy()
    if nz:
        o=sd%997; p=p+nz*np.stack([vn(p*nf+o,1),vn(p*nf+o,2),vn(p*nf+o,3)],1)
    if fn: p=fn(p)
    if R is not None: p=p@np.asarray(R).T
    B.add(mat,p+np.asarray(loc),f,lc,np.stack([np.full(len(p),rn),e,np.full(len(p),cov)],1),grp)
def rotz(a): c,s=math.cos(a),math.sin(a); return np.array([[c,-s,0],[s,c,0],[0,0,1.]])
def rotx(a): c,s=math.cos(a),math.sin(a); return np.array([[1.,0,0],[0,c,-s],[0,s,c]])
def roty(a): c,s=math.cos(a),math.sin(a); return np.array([[c,0,s],[0,1.,0],[-s,0,c]])
def rrand(a): return rotz(U(-a,a))@rotx(U(-a,a))@roty(U(-a,a))
def look(d,up=(0,0,1)):
    x=norm(np.asarray(d,float)); up=np.asarray(up,float)
    if abs(x@up)>.98: up=np.array([0,1.,0])
    y=norm(np.cross(up,x)); z=np.cross(x,y); return np.stack([x,y,z],1)
def beam(B,p0,p1,w,h=None,mat='wood',bev=None,bend=.015,roll=0,cuts=0,ext=0,taper=0,grp='house',k=2,nz=.006,cov=0.):
    p0=np.asarray(p0,float);p1=np.asarray(p1,float);h=h or w; d=p1-p0;L=np.linalg.norm(d);d=d/L
    p0=p0-d*ext;p1=p1+d*ext;L+=2*ext; R=look(d)@rotx(roll); m=max(1,int(L/.18)); ph=U(0,6.28);b2=U(-1,1)
    def fn(p):
        t=p[:,0]/L; p=p.copy(); s=np.cos(t*np.pi)*bend*L; p[:,2]+=s*b2; p[:,1]+=s*math.sin(ph)
        return p
    rbox(B,mat,(L,w,h),(p0+p1)/2,R,bev if bev else min(w,h)*.18,k,(m,1,1),cuts,.1,nz,5,grp=grp,taper=taper,fn=fn,cov=cov)
def frames(P):
    T=norm(np.gradient(P,axis=0)); n=np.zeros_like(P); a=np.array([0,0,1.]) if abs(T[0,2])<.9 else np.array([1.,0,0])
    n[0]=norm(np.cross(np.cross(T[0],a),T[0]))
    for i in range(1,len(P)):
        v=n[i-1]-T[i]*(n[i-1]@T[i]); n[i]=norm(v)
    return T,n,np.cross(T,n)
def resamp(P,ds):
    P=np.asarray(P,float); L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]; n=max(3,int(L[-1]/ds)+1); t=np.linspace(0,L[-1],n)
    return np.stack([np.interp(t,L,P[:,i]) for i in range(3)],1)
def rope(B,P,r,mat='rope',ds=None,c=12,tw=None,grp='house',strands=3):
    ds=ds or r*.8; P=resamp(P,ds); n=len(P); T,N,Bn=frames(P); th=np.linspace(0,2*np.pi,c,endpoint=False); s=np.arange(n)*ds
    tw=tw or 1.1/r; a=th[None]; ph=strands*a+ (s*tw)[:,None]
    rr=r*(.80+.20*np.abs(np.cos(ph/2))) if strands else np.full((n,c),r)
    v=P[:,None]+rr[...,None]*(np.cos(a)[...,None]*N[:,None]+np.sin(a)[...,None]*Bn[:,None])
    i=np.arange(n-1)[:,None]*c; j=np.arange(c)[None]; f=np.stack([i+j,i+(j+1)%c,i+c+(j+1)%c,i+c+j],-1).reshape(-1,4)
    dat=np.stack(np.broadcast_arrays(np.full((n,c),RNG.random()),1-np.abs(np.cos(ph/2)) if strands else np.zeros((n,c)),np.zeros((n,c))),-1).reshape(-1,3)
    lc=np.stack(np.broadcast_arrays(s[:,None],a*r,np.zeros((n,c))),-1).reshape(-1,3)
    B.add(mat,v.reshape(-1,3),f,lc,dat,grp)
def ribbons(B,mat,P,D,N,L,W,H=0.,segs=2,prof=2,droop=0.,tone=None,taper=.25,grp='house',belly=.0,rnd=None,blunt=False):
    """N chunky or flat blades: P base, D direction, N surface normal."""
    n=len(P); D=norm(D); X=norm(np.cross(N,D)); Nn=np.cross(D,X); L=np.broadcast_to(L,(n,)); W=np.broadcast_to(W,(n,)); H=np.broadcast_to(H,(n,))
    t=np.linspace(0,1,segs+1); hf=np.sin(np.clip(t*1.0+.12,0,1)*np.pi*.9)
    if blunt: t=np.r_[t[:-1],.93,1.,1.]; hf=np.r_[.35+.65*np.linspace(0,1,segs+1)[:-1],1.,.72,-.1]; segs=segs+2
    u=np.linspace(-1,1,prof); hp=1-u**2 if prof>2 else np.zeros(prof)
    w=(1-(1-taper)*np.clip((t-.45)/.55,0,1)**1.6)
    v=(P[:,None,None]+D[:,None,None]*(L[:,None]*t)[...,None,None]
       +X[:,None,None]*((W[:,None]*w)[...,None]*u*.5)[...,None]
       +Nn[:,None,None]*((H[:,None]*(w*hf))[...,None]*hp+ (belly*L[:,None]*np.sin(t*np.pi))[...,None])[...,None])
    v[...,2]-=(np.broadcast_to(droop,(n,))[:,None]*L[:,None]*t**2)[...,None]
    m=(segs+1)*prof; b=np.arange(n)[:,None,None]*m; i=np.arange(segs)[None,:,None]*prof; j=np.arange(prof-1)[None,None]
    f=np.stack([b+i+j,b+i+j+1,b+i+j+prof+1,b+i+j+prof],-1).reshape(-1,4)
    rn=(RNG.random(n) if rnd is None else rnd)[:,None,None]; tone=np.zeros(n) if tone is None else tone
    dat=np.stack(np.broadcast_arrays(rn,t[None,:,None],tone[:,None,None]+0*u),-1).reshape(-1,3)
    lc=np.stack(np.broadcast_arrays((L[:,None]*t)[...,None],(W[:,None]*w)[...,None]*u,rn*10),-1).reshape(-1,3)
    B.add(mat,v.reshape(-1,3),f,lc,dat,grp)

def courses(Lt,Ht,sw,sh,seed):
    g=np.random.default_rng(seed); z=[-.6]
    while z[-1]<Ht+.6: z.append(z[-1]+sh*g.uniform(.7,1.35))
    rows=[]
    for k in range(len(z)-1):
        s=[-g.uniform(0,sw)]
        while s[-1]<Lt+sw: s.append(s[-1]+sw*g.uniform(.55,1.6)*(z[k+1]-z[k])/sh)
        n=len(s)-1; rows.append((np.array(s),g.random(n),g.uniform(-1,1,(n,2)),g.random(n)))
    return np.array(z),rows
def stonefield(S,Z,Lt,Ht,sw,sh,rad,joint,tilt,seed,warp=.05):
    q=P3(S*1.7,Z*1.7,seed%50); S2=S+warp*vn(q*1.4,seed+3)+warp*.5*vn(q*4,seed+5); Z2=Z+warp*.8*vn(q*1.4,seed+4)+warp*.4*vn(q*4,seed+6)
    zc,rows=courses(Lt,Ht,sw,sh,seed); K=np.clip(np.searchsorted(zc,Z2,side='right')-1,0,len(rows)-1)
    e=np.zeros(S.shape); rid=np.zeros(S.shape); hh=np.zeros(S.shape)
    for k,(sb,r1,tl,pr) in enumerate(rows):
        mk=K==k
        if not mk.any(): continue
        s=S2[mk]; z=Z2[mk]; j=np.clip(np.searchsorted(sb,s,side='right')-1,0,len(r1)-1)
        a=np.minimum(s-sb[j],sb[j+1]-s)-joint/2; b=np.minimum(z-zc[k],zc[k+1]-z)-joint/2
        ax=np.clip(1-a/rad,0,1.4); bx=np.clip(1-b/rad,0,1.4); d=np.clip(1-np.sqrt(ax*ax+bx*bx),0,1); pf=np.sqrt(np.clip(1-(1-d)**2,0,1))
        u=(s-(sb[j]+sb[j+1])/2)/sw; w=(z-(zc[k]+zc[k+1])/2)/sh
        e[mk]=pf; rid[mk]=r1[j]; hh[mk]=pf*(.55+.45*pr[j]+tilt*(tl[j,0]*u+tl[j,1]*w))
    return hh,e,rid
def fillet(pts,rc,closed,ds):
    pts=[np.asarray(p,float) for p in pts]; n=len(pts); out=[]
    for i,p in enumerate(pts):
        if not closed and i in (0,n-1): out.append(p); continue
        a=pts[i-1]; b=pts[(i+1)%n]; da=norm(a-p); db=norm(b-p)
        for t in np.linspace(0,1,9): q0=p+da*rc;q1=p+db*rc; out.append((1-t)**2*q0+2*t*(1-t)*p+t*t*q1)
    if closed: out.append(out[0])
    P=np.array(out); L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]; N=int(L[-1]/ds)+1; s=np.linspace(0,L[-1],N)
    return s,np.stack([np.interp(s,L,P[:,0]),np.interp(s,L,P[:,1])],1),L[-1]
def wall(B,mat,pts,rc,closed,top,zb,ds,opens,st,coverf,hs,fill,batter,seed,plh=.6,rough=.006,grp='house',reveal=.3,inner=True):
    """Continuous wall skin with modelled stones under a lime coat. opens: dict(x,y,w,z0,z1,arch,depth)."""
    s,P,Lt=fillet(pts,rc,closed,ds); tn=norm(np.gradient(P,axis=0)); 
    if closed: tn[0]=tn[-1]=norm(tn[0]+tn[-1])
    nm=np.stack([tn[:,1],-tn[:,0]],1); tp=top(P[:,0],P[:,1]); Zm=tp.max(); nz=int((Zm-zb)/ds)+1; zz=np.linspace(zb,Zm,nz)
    S,Z=np.meshgrid(s,zz,indexing='ij'); Z=np.minimum(Z,tp[:,None]); keep=(Z[:-1,1:]-Z[:-1,:-1]+Z[1:,1:]-Z[1:,:-1])>1e-5
    cs=(S[1:,1:]+S[:-1,:-1])/2; cz=(zz[1:]+zz[:-1])[None]/2+0*cs; dep=np.zeros(S.shape); near=np.full(S.shape,9.)
    for o in opens:
        so=s[np.argmin((P[:,0]-o['x'])**2+(P[:,1]-o['y'])**2)]; o['s']=so; hw=o['w']/2; ar=o.get('arch',0)
        def sd(S,Z):
            dx=S-so; a=np.abs(dx)-hw; b=o['z0']-Z; c=Z-(o['z1']-ar*np.clip(dx/hw,-1,1)**2); return a,b,c
        a,b,c=sd(cs,cz); ins=(np.maximum(np.maximum(a,b),c)<0); 
        T=np.zeros(S.shape,int); full=np.zeros((S.shape[0]+1,S.shape[1]+1),int); full[1:-1,1:-1]=ins
        T=full[:-1,:-1]+full[1:,:-1]+full[:-1,1:]+full[1:,1:]; bd=(T>0)&(T<4)
        a,b,c=sd(S,Z); w=np.argmax(np.stack([a,b,c]),0); mv=bd&(w==0); S[mv]-=(np.sign(S-so)*a)[mv]; mv=bd&(w==1); Z[mv]=o['z0']; mv=bd&(w==2); Z[mv]=(o['z1']-ar*np.clip((S-so)/hw,-1,1)**2)[mv]
        dep[bd]=o.get('depth',reveal); keep&=~ins; a,b,c=sd(S,Z); near=np.minimum(near,np.maximum(np.maximum(a,b),c))
    X=np.stack([np.interp(S,s,P[:,i]) for i in (0,1)],-1); NN=norm(np.stack([np.interp(S,s,nm[:,i]) for i in (0,1)],-1))
    hh,e,rid=stonefield(S,Z,Lt,Zm,*st,seed); pw=np.concatenate([X,Z[...,None]],-1)
    cov=coverf(pw,S,Z,near); 
    pl=plh+.35*fbm(pw*1.3,3,seed+20); hv=hh*(1-cov*fill)+pl*cov*fill+ (1-cov)*0
    hv=hv*hs+rough*fbm(pw*11,3,seed+9)+rough*2.5*fbm(pw*2.2,2,seed+10)
    off=hv+batter(Z); V=np.concatenate([X+NN*off[...,None],Z[...,None]],-1)
    n0,n1=S.shape; I=np.arange(n0*n1).reshape(n0,n1); q=np.stack([I[:-1,:-1],I[1:,:-1],I[1:,1:],I[:-1,1:]],-1)[keep]
    lc=np.stack([S,Z,off],-1); dat=np.stack([rid,1-e,cov],-1); B.add(mat,V.reshape(-1,3),q,lc.reshape(-1,3),dat.reshape(-1,3),grp)
    if opens and inner:
        E=[]
        K=np.zeros((n0+1,n1+1),bool); K[1:-1,1:-1]=keep; db=dep>0
        for (i,j) in np.argwhere(db):
            if i+1<n0 and db[i+1,j]:
                u,d=K[i+1,j+1],K[i+1,j]
                if u!=d: E.append((I[i,j],I[i+1,j]) if d else (I[i+1,j],I[i,j]))
            if j+1<n1 and db[i,j+1]:
                r,l=K[i+1,j+1],K[i,j+1]
                if r!=l: E.append((I[i,j],I[i,j+1]) if r else (I[i,j+1],I[i,j]))
        E=np.array(E); v=V.reshape(-1,3); nn=np.concatenate([NN,0*Z[...,None]],-1).reshape(-1,3); dd=dep.reshape(-1)
        rows=[v[E]-nn[E]*(dd[E]*t)[...,None] for t in (0,.33,.66,1)]
        A=np.concatenate([r.reshape(-1,3) for r in rows]); ne=len(E); f=[]
        for r in range(3):
            a0=r*2*ne+np.arange(ne)*2; f.append(np.stack([a0,a0+1,a0+1+2*ne,a0+2*ne],1))
        B.add(mat,A,np.concatenate(f)[:,::-1],None,(.5,.1,.92),grp)
