"""One layout of the Crack: a line with widths becomes grey rock. python3 make.py <layout.json> <out folder>
Writes field.bin (the empty space, for cutting Doorstep open) and rock.bin (triangles)."""
import json,sys,numpy as np,struct
L=json.load(open(sys.argv[1])); out=sys.argv[2]
C=2.5; lo=np.array(L.get('lo',[-300,60,-190])); hi=np.array(L.get('hi',[-20,275,60]))
n=((hi-lo)/C).astype(int)+1
# the line: straights and arcs seen from above, [length] or [length, degrees to the right]; heights, widths by the metre
def walk(flight):
    at=np.array(flight['from'],float); h=np.radians(flight['heading']); P=[at.copy()]; H=[h]; step=.5; marks=[]
    for seg in flight['way']:
        k=max(1,round(seg[0]/step)); turn=np.radians(seg[1] if len(seg)>1 else 0)/k
        for _ in range(k): h+=turn/2; at=at+step*np.array([np.sin(h),-np.cos(h)]); h+=turn/2; P.append(at.copy()); H.append(h)
        marks.append(len(P)-1)
    return np.array(P),np.array(H),marks
P2,H2,marks=walk(L); flatfar=np.arange(len(P2))*.5
K=L['knots']; at_=[k['m'] for k in K]
prop=lambda k,d: np.interp(flatfar,at_,[p.get(k,d) for p in K])
from numpy import convolve
def soft(v,w=30):
    q=np.pad(v,w,mode='edge'); return convolve(q,np.ones(2*w+1)/(2*w+1),'valid')
way=np.stack([P2[:,0],soft(prop('y',150),24),P2[:,1]],1); s=flatfar
outer=soft(np.interp(flatfar,at_,[p.get('outer',p.get('top',30)) for p in K]),10)
half,up,down,thick,top,lean=[soft(prop(*q),10) for q in [('half',20),('up',15),('down',15),('thick',12),('top',30),('lean',0)]]
inrock=(flatfar>=L['rock'][0])&(flatfar<=L['rock'][1])
tan=np.gradient(way,axis=0); tan/=np.linalg.norm(tan,axis=1)[:,None]
right=np.cross(tan,[0,1,0]); right/=np.linalg.norm(right,axis=1)[:,None]; upv=np.cross(right,tan)
bold=[]
if 'bold' in L:
    j=int(L['bold']['join']*2); Q=np.array([way[j-40],way[j]]+L['bold']['points'],float); m=len(Q)
    for i in range(1,m-1):
        p0,p1,p2,p3=Q[i-1],Q[i],Q[i+1],Q[min(i+2,m-1)]
        for t in np.linspace(0,1,40,endpoint=False): bold.append(.5*(2*p1+(p2-p0)*t+(2*p0-5*p1+4*p2-p3)*t*t+(3*p1-p0-3*p2+p3)*t**3))
    bold=np.array(bold); bf=np.r_[0,np.linalg.norm(np.diff(bold,axis=0),axis=1).cumsum()]; bold=np.stack([np.interp(np.arange(0,bf[-1],3),bf,bold[:,k]) for k in range(3)],1).round(2).tolist()
json.dump({'bold_from':L.get('bold',{}).get('join',0),'bold':bold,'knots':K,'way':way[::6].round(2).tolist(),'half':half[::6].round(1).tolist()},open(out+'/way.json','w'))
X,Y,Z=np.meshgrid(*[lo[k]+C*np.arange(n[k]) for k in range(3)],indexing='ij')
G=np.stack([X,Y,Z],-1).reshape(-1,3)
idx=np.flatnonzero(inrock)[::4]; W=way[idx]
void=np.full(len(G),1e3); fin=np.full(len(G),1e3)
flat=L.get('flat',True)
for a in range(0,len(G),20000):
    g=G[a:a+20000]; w=np.array([1,.25 if flat else 1,1.])
    j=idx[((g[:,None,:]-W[None])**2*w).sum(-1).argmin(1)]
    d=g-way[j]
    u=(d*right[j]).sum(1)
    if flat: v=d[:,1]; along=np.abs((d[:,[0,2]]*(tan[j][:,[0,2]]/np.linalg.norm(tan[j][:,[0,2]],axis=1)[:,None])).sum(1))
    else: v=(d*upv[j]).sum(1); along=np.abs((d*tan[j]).sum(1))
    u=u-lean[j]*v
    void[a:a+20000]=np.maximum.reduce([np.abs(u)-half[j],v-up[j],-v-down[j],along-30])
    fin[a:a+20000]=np.maximum.reduce([np.abs(u)-half[j]-thick[j],v-np.where(u<0,outer[j],top[j])+1.5*np.sin(G[a:a+20000,0]*.21)*np.cos(G[a:a+20000,2]*.17),-v-down[j]-14,along-3])
def box(b):
    c,h=np.array(b['at']),np.array(b['size'])/2; q=G-c; y=np.radians(b.get('yaw',0))
    qx=q[:,0]*np.cos(y)+q[:,2]*np.sin(y); qz=-q[:,0]*np.sin(y)+q[:,2]*np.cos(y)
    p=np.radians(b.get('roll',0)); qx,qy=qx*np.cos(p)+q[:,1]*np.sin(p),-qx*np.sin(p)+q[:,1]*np.cos(p)
    return np.maximum.reduce([abs(qx)-h[0],abs(qy)-h[1],abs(qz)-h[2]])
for b in L.get('void',[]): void=np.minimum(void,box(b)); fin=fin if b.get('fin')==False else np.minimum(fin,box({**b,'size':[k+20 for k in b['size']]}))
# the mountain as it is, roughly
h=G[:,1]-148; r=np.hypot(G[:,0]+150,G[:,2])
hill=np.maximum(r-(95-.546*np.clip(h,0,130)),np.maximum(h-130,-h-12))
r2=np.hypot(G[:,0]+135,G[:,2]); under=np.maximum(r2-125*np.clip(1+h/130,0,1)**.62,h)
keep=void-L.get('lining',13)
mass=np.minimum(np.maximum(np.minimum(hill,under),keep),fin)
for b in L.get('cut',[]): mass=np.maximum(mass,-box(b))
f=np.maximum(mass,-void)
for b in L.get('add',[]): f=np.minimum(f,box(b))
for b in L.get('last_cut',[]): f=np.maximum(f,-box(b)); void=np.minimum(void,box(b))
f=f.reshape(n); void=void.reshape(n)
np.savez_compressed(out+'/f.npz',f=f.astype('f4'),lo=lo,c=C)
with open(out+'/field.bin','wb') as o:
    o.write(struct.pack('<3i4f',*n,*lo,C)); o.write(void.astype('<f4').tobytes())
# surface nets
f=np.pad(f,1,constant_values=50.); lo2=lo-C; m=f.shape
ins=f<0
cnt=np.zeros([k-1 for k in m]); acc=np.zeros([k-1 for k in m]+[3])
cs=[(i,j,k) for i in(0,1) for j in(0,1) for k in(0,1)]
sl=lambda c:tuple(slice(c[q],m[q]-1+c[q]) for q in range(3))
for a in cs:
    for q in range(3):
        if a[q]: continue
        b=list(a); b[q]=1; A,B=f[sl(a)],f[sl(b)]; x=(A<0)!=(B<0); t=np.where(x,A/np.where(x,A-B,1),0)
        p=np.zeros(A.shape+(3,)); 
        for e in range(3): p[...,e]=a[e]
        p[...,q]=t; acc+=p*x[...,None]; cnt+=x
has=cnt>0; num=-np.ones(cnt.shape,int); num[has]=np.arange(has.sum())
ijk=np.argwhere(has); V=lo2+C*(ijk+acc[has]/cnt[has][:,None])
T=[]
for q in range(3):
    a,b=[(1,2),(2,0),(0,1)][q]
    s0=[slice(1,-1)]*3; s0[q]=slice(0,-1); s1=[slice(1,-1)]*3; s1[q]=slice(1,None)
    A,B=ins[tuple(s0)],ins[tuple(s1)]; e=np.argwhere(A!=B); fl=A[tuple(e.T)]
    base=e.copy(); 
    for k in range(3):
        if k!=q: base[:,k]+=1
    def g(da,db):
        c=base.copy(); c[:,a]-=da; c[:,b]-=db; return num[tuple(c.T)]
    q0,q1,q2,q3=g(1,1),g(0,1),g(0,0),g(1,0)
    quad=np.stack([q0,q1,q2,q3],1); quad[~fl]=quad[~fl][:,::-1]
    T.append(quad[:,[0,2,1]]);T.append(quad[:,[0,3,2]])
T=np.concatenate(T)
V[T.reshape(-1)].astype('<f4').tofile(out+'/rock.bin')
# lengths, slopes and the tightest way through
seg=np.linalg.norm(np.diff(way,axis=0),axis=1); far=np.r_[0,seg.cumsum()]
head=np.unwrap(np.arctan2(tan[:,0],-tan[:,2])); 
print('triangles',len(T),'rock from',round(far[idx[0]]),'to',round(far[idx[-1]]),'m, height',way[idx[0],1].round(),'->',way[idx[-1],1].round())
rad=lambda k:1/max(abs(np.gradient(np.unwrap(H2),far)[k]),1e-3)
for k in K:
    i=min(int(k['m']*2),len(way)-1); print('%-10s'%k.get('name',''),way[i].round(),'m %d'%k['m'],'heading %d'%np.degrees(H2[i]),'pitch %d'%np.degrees(np.arcsin(tan[i,1])),'radius %d'%rad(i),'rim',round(float(np.hypot(way[i,0]+135,way[i,2]))),'hill',round(float(np.hypot(way[i,0]+150,way[i,2]))))
# Nell's way in, y 181 falling: nothing may stand there
for name,at,yaw in [('nell',(-197,181,57),135),('sten',(-226,151,80),140),('bea',(-93,210,-17),335),('ada',(-118,241,34),45),('pasco',(-148,273,4),90),('hob',(-102,179,70),45)]:
    w=np.array([np.sin(np.radians(yaw)),0,-np.cos(np.radians(yaw))]); q=G-np.array(at); al=q@w; si=np.abs(q[:,0]*w[2]-q[:,2]*w[0])
    line=np.where(al<0,-al*.19,0)
    bad=(f[1:-1,1:-1,1:-1].reshape(-1)<0)&(al>-150)&(al<100)&(si<12)&(q[:,1]>1+line-6)&(q[:,1]<line+30)
    if bad.any(): print('IN THE WAY of',name,bad.sum(),G[bad].min(0),G[bad].max(0))
