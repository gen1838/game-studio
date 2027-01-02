"""Preview renderer: flat colour, two tones, ink lines, the rules of look-anime.md. numpy + Pillow only."""
import numpy as np
from PIL import Image
def hexrgb(h): h=h.lstrip('#');return np.array([int(h[i:i+2],16) for i in(0,2,4)],float)/255
def raster(P,T,W,H):
    """P (n,3): pixel x, pixel y, depth (bigger = farther). returns tri id, barycentrics, depth"""
    zb=np.full((H,W),1e9);ib=np.full((H,W),-1,int);bb=np.zeros((H,W,3),'f')
    A,B,C=P[T[:,0]],P[T[:,1]],P[T[:,2]];x0=np.floor(np.minimum(np.minimum(A[:,0],B[:,0]),C[:,0])).astype(int);x1=np.ceil(np.maximum(np.maximum(A[:,0],B[:,0]),C[:,0])).astype(int)
    y0=np.floor(np.minimum(np.minimum(A[:,1],B[:,1]),C[:,1])).astype(int);y1=np.ceil(np.maximum(np.maximum(A[:,1],B[:,1]),C[:,1])).astype(int)
    det=(B[:,1]-C[:,1])*(A[:,0]-C[:,0])+(C[:,0]-B[:,0])*(A[:,1]-C[:,1])
    for i in range(len(T)):
        if abs(det[i])<1e-9: continue
        a,b,c,d=max(x0[i],0),min(x1[i]+1,W),max(y0[i],0),min(y1[i]+1,H)
        if a>=b or c>=d: continue
        X=np.arange(a,b)+.5-C[i,0];Y=(np.arange(c,d)+.5-C[i,1])[:,None]
        u=((B[i,1]-C[i,1])*X+(C[i,0]-B[i,0])*Y)/det[i];v=((C[i,1]-A[i,1])*X+(A[i,0]-C[i,0])*Y)/det[i];w=1-u-v
        m=(u>=-1e-6)&(v>=-1e-6)&(w>=-1e-6)
        if not m.any(): continue
        z=u*A[i,2]+v*B[i,2]+w*C[i,2];s=zb[c:d,a:b];m&=z<s
        if m.any(): s[m]=z[m];ib[c:d,a:b][m]=i;q=bb[c:d,a:b];q[m]=np.stack([u,v,w],-1)[m]
    return ib,bb,zb
def merge(parts):
    """parts -> triangles with corner normals, colours, line regions"""
    V=[];T=[];N=[];Cc=[];Rg=[];UV=[];M=[];A=[];o=0;r0=0;pid=[]
    for k,p in enumerate(parts):
        v=p['V'];F=p['F'];col=np.array([hexrgb(c) if isinstance(c,str) else c for c in p['C']]);n=corner_normals(p);reg=regions(p);al=p.get('A');al=np.ones(len(v)) if al is None else al
        for fi,f in enumerate(F):
            for j in range(1,len(f)-1):
                T.append((o+f[0],o+f[j],o+f[j+1]));N.append((n[fi][0],n[fi][j],n[fi][j+1]));Cc.append(col[fi]);Rg.append(r0+reg[fi]);A.append((al[f[0]],al[f[j]],al[f[j+1]]));pid.append(k)
                UV.append(tuple(p['UV'][fi][q] for q in(0,j,j+1)) if p.get('UV') else ((0,0),)*3);M.append(1 if fi<p.get('nface',0) else 0)
        V.append(v);o+=len(v);r0+=max(reg)+1
    return dict(V=np.concatenate(V),T=np.array(T),N=np.array(N),C=np.array(Cc),R=np.array(Rg),A=np.array(A,float),UV=np.array(UV,float),M=np.array(M),P=np.array(pid),thin=np.array([p['name'] in('rim','glint','wisp','pencil') for p in parts]))
def facen(v,F):
    out=np.zeros((len(F),3))
    for i,f in enumerate(F):
        q=v[list(f)];n=np.zeros(3)
        for j in range(1,len(f)-1): n+=np.cross(q[j]-q[0],q[j+1]-q[0])
        out[i]=n
    return out
def edgemap(F):
    e={}
    for i,f in enumerate(F):
        for j in range(len(f)): a,b=f[j],f[(j+1)%len(f)];e.setdefault((min(a,b),max(a,b)),[]).append(i)
    return e
def corner_normals(p):
    """smooth, split at sharp edges; p['NV'] overrides per vertex (copied normals)"""
    if p.get('NV') is not None:
        nv=p['NV'];return [np.stack([nv[i] for i in f]) for f in p['F']]
    v,F=p['V'],p['F'];fn=facen(v,F);sharp=p.get('S') or set()
    if not sharp:
        n=np.zeros_like(v)
        for i,f in enumerate(F):
            for a in f:n[a]+=fn[i]
        n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-12);return [n[list(f)] for f in F]
    vf={}
    for i,f in enumerate(F):
        for a in f: vf.setdefault(a,[]).append(i)
    grp={}
    for a,fs in vf.items():
        par={i:i for i in fs}
        def find(x):
            while par[x]!=x:x=par[x]
            return x
        for x in range(len(fs)):
            for y in range(x):
                i,j=fs[x],fs[y];sh=[b for b in F[i] if b in F[j] and b!=a and _adj(F[i],a,b) and _adj(F[j],a,b)]
                if sh and not any((min(a,b),max(a,b)) in sharp for b in sh): par[find(i)]=find(j)
        for i in fs: grp.setdefault((a,find(i)),np.zeros(3));grp[(a,find(i))]+=fn[i];grp[(a,'f',i)]=(a,find(i))
    out=[]
    for i,f in enumerate(F):
        q=np.stack([grp[grp[(a,'f',i)]] for a in f]);out.append(q/np.maximum(np.linalg.norm(q,axis=1,keepdims=True),1e-12))
    return out
def _adj(f,a,b): i=f.index(a);return f[(i+1)%len(f)]==b or f[i-1]==b
def regions(p):
    F=p['F'];C=[c if isinstance(c,str) else tuple(np.round(c,4)) for c in p['C']];S=p.get('S') or set();par=list(range(len(F)));fn=facen(p['V'],F);fn/=np.maximum(np.linalg.norm(fn,axis=1,keepdims=True),1e-12)
    def find(x):
        while par[x]!=x:par[x]=par[par[x]];x=par[x]
        return x
    for (a,b),fs in edgemap(F).items():
        for i in fs[1:]:
            line=C[i]!=C[fs[0]] or ((a,b) in S and fn[i]@fn[fs[0]]<.94)
            if not line: par[find(i)]=find(fs[0])
    m={};return np.array([m.setdefault(find(i),len(m)) for i in range(len(F))])
SH=np.array([.66,.60,.62])
def shade(c,sh=.0): return c*SH
def clean(m,least):
    """drops specks of ink: connected bits of fewer than `least` pixels"""
    ys,xs=np.nonzero(m);at={(y,x):i for i,(y,x) in enumerate(zip(ys.tolist(),xs.tolist()))};seen=np.zeros(len(ys),bool);o=m.copy()
    for k in range(len(ys)):
        if seen[k]: continue
        seen[k]=True;todo=[k];bit=[k]
        while todo:
            i=todo.pop();y,x=int(ys[i]),int(xs[i])
            for a in(-1,0,1):
                for b in(-1,0,1):
                    j=at.get((y+a,x+b))
                    if j is not None and not seen[j]: seen[j]=True;todo.append(j);bit.append(j)
        if len(bit)<least: o[ys[bit],xs[bit]]=False
    return o
def view(M,az,el,center,span,W,H,light=(-.42,-.80,.62),ss=2,ink='#2a1a16',line=2.4,face=None,bg=(.89,.89,.89),persp=6.,shadow=True,alpha=False):
    """az: camera turns to her left (degrees). span: metres over the picture height"""
    W2,H2=W*ss,H*ss;a=np.radians(az);e=np.radians(el);f=np.array([-np.sin(a)*np.cos(e),np.cos(a)*np.cos(e),-np.sin(e)]);r=np.array([np.cos(a),np.sin(a),0]);u=np.cross(r,f)
    def proj(V):
        q=V-center;d=q@f;k=persp/(persp+d) if persp else 1.;s=H2/span;return np.stack([W2/2+q@r*k*s,H2/2-q@u*k*s,d],1)
    V,T=M['V'],M['T'];ib,bb,zb=raster(proj(V),T,W2,H2);hit=ib>=0;t=ib[hit];b=bb[hit]
    L=np.array(light,float);L=L[0]*r-L[1]*(-f)*-1*0+(-f)*(-L[1])+np.array([0,0,1])*L[2];L/=np.linalg.norm(L)   # light fixed to the camera
    n=(M['N'][t]*b[...,None]).sum(1);n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9);nl=n@L;lit=nl>.02
    if shadow:
        # shadow map
        S=4200;lr=np.cross(L,[0,0,1.]);lr/=np.linalg.norm(lr);lu=np.cross(lr,L);q=V-V.mean(0);px=q@lr;py=q@lu;sc=S/ (max(np.ptp(px),np.ptp(py))*1.02);ox,oy=px.min(),py.min()
        SP=np.stack([(px-ox)*sc,(py-oy)*sc,-(q@L)],1);sb=raster(SP,T[~M['thin'][M['P']]],S,S)[2]   # wire, loose hair and pencil throw no shadow: too thin for the game's shadow map
        pos=(V[T[t]]*b[...,None]).sum(1)+n*.004;q=pos-V.mean(0);ix=np.clip(((q@lr)-ox)*sc,0,S-1).astype(int);iy=np.clip(((q@lu)-oy)*sc,0,S-1).astype(int);lit&=(-(q@L))<sb[iy,ix]+.012
    c=M['C'][t].copy()
    if face is not None:
        fm=M['M'][t]==1;uv=(M['UV'][t[fm]]*b[fm][...,None]).sum(1);fi=np.asarray(face.convert('RGB'),float)/255;h,w=fi.shape[:2];x=np.clip(uv[:,0]*w-.5,0,w-1.01);y=np.clip((1-uv[:,1])*h-.5,0,h-1.01);xi=x.astype(int);yi=y.astype(int);fx=(x-xi)[:,None];fy=(y-yi)[:,None]
        c[fm]=(fi[yi,xi]*(1-fx)+fi[yi,xi+1]*fx)*(1-fy)+(fi[yi+1,xi]*(1-fx)+fi[yi+1,xi+1]*fx)*fy
    img=np.zeros((H2,W2,3));img[:]=bg;img[hit]=np.where(lit[:,None],c,shade(c))
    # ink
    R=np.full((H2,W2),-1);R[hit]=M['R'][t];Pp=np.full((H2,W2),-1);Pp[hit]=M['P'][t];Al=np.ones((H2,W2));Al[hit]=(M['A'][t]*b).sum(1);out=np.zeros((H2,W2),bool);inn=np.zeros((H2,W2),bool)
    for ax in(0,1):
        s0=[slice(None)]*2;s1=[slice(None)]*2;s0[ax]=slice(0,-1);s1[ax]=slice(1,None);s0,s1=tuple(s0),tuple(s1)
        dz=np.abs(zb[s0]-zb[s1]);far=np.where(zb[s0]>zb[s1],1,0);jump=(dz>.022)&((Al[s0]>.3)|(Al[s1]>.3)|(Pp[s0]!=Pp[s1]))|((Pp[s0]!=Pp[s1])&(dz>.010));reg=(R[s0]!=R[s1])&~jump&(Al[s0]>.3)&(Al[s1]>.3)&(Pp[s0]==Pp[s1])
        out[s0]|=jump;out[s1]|=jump;inn[s0]|=reg
    out=clean(out,int(16*ss));inn=clean(inn,int(8*ss))
    img[dil(out,line*ss/2)]=hexrgb(ink);k=dil(inn,line*ss/4);img[k]=img[k]*.25+hexrgb(ink)*.75
    im=Image.fromarray((np.clip(img,0,1)*255).astype('uint8'))
    if alpha:
        im.putalpha(Image.fromarray(((hit|dil(out,line*ss/2))*255).astype('uint8')))
        q=np.asarray(im,float);q[...,:3]*=q[...,3:]/255;q=q.reshape(H,ss,W,ss,4).mean((1,3));q[...,:3]/=np.maximum(q[...,3:]/255,1e-6);return Image.fromarray(np.clip(q,0,255).astype('uint8'),'RGBA')
    return im.resize((W,H),Image.BOX)
def dil(m,r):
    o=m.copy();k=int(np.ceil(r))
    for dx in range(-k,k+1):
        for dy in range(-k,k+1):
            if dx*dx+dy*dy<=r*r+.3 and (dx or dy):
                s=np.zeros_like(m);H,W=m.shape;s[max(dy,0):H+min(dy,0),max(dx,0):W+min(dx,0)]=m[max(-dy,0):H+min(-dy,0),max(-dx,0):W+min(-dx,0)];o|=s
    return o
def tris(parts): return sum(len(f)-2 for p in parts for f in p['F'])
