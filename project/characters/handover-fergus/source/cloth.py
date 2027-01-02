"""The cloak in the two hanging poses, laid by the computer as real cloth. It starts from the rough shape
of fergus.drape (front edges thrown back over the shoulders); the arms grow to their full thickness while the cloth finds its true lengths and falls.
python3 cloth.py hang|rope [bending]  -> sim_<pose>_out.npy, read by fergus.py. The cloth is points and lengths; the body pushes it out along its own surface."""
import sys,os,time,numpy as np
at=sys.argv[1];BEND=.15;TOP,SOFT,THICK=[(1.23,.06,.8),(1.23,.03,.95),(1.20,.06,1.),(1.26,.02,.9)][int(sys.argv[2]) if len(sys.argv)>2 and sys.argv[2].isdigit() else 0];f=os.path.dirname(os.path.abspath(__file__))+'/sim_%s_out.npy'%at
OLD=np.load(f) if os.path.exists(f) else None
if OLD is not None: os.remove(f)
sys.path.append(os.path.dirname(os.path.abspath(__file__))+'/../pylib');from scipy.spatial import cKDTree
import fergus as B,cross as X
from fergus import G,J,nrm,sm
rng=np.random.default_rng(3);P=B.build(True);ck,uv,F=B.cloak.made;n=len(uv);poses={k:G.bones(q()) for k,q in B.POSES.items()};KEY,MOVE,REST=6,200,160;GAP=.0135
def line(V,a,b): d=nrm(b-a);k=((V-a)@d).clip(0,np.linalg.norm(b-a));return a+k[:,None]*d
def centre(p,V):
    q=p['name'];s='Left' if q.endswith('Left') else 'Right'
    if q.startswith(('sleeve','cuff','forearm')): a,b=line(V,J[s+'UpperArm'],J[s+'LowerArm']),line(V,J[s+'LowerArm'],J[s+'Hand'])
    elif q.startswith('leg'): a,b=line(V,J[s+'UpperLeg'],J[s+'LowerLeg']),line(V,J[s+'LowerLeg'],J[s+'Foot'])
    elif q.startswith(('coat','shirt','collar')): return np.stack([0*V[:,0],B.CT.mid(V[:,2]),V[:,2]],1)
    else: return np.broadcast_to(p['V'].mean(0),V.shape)
    return np.where((np.linalg.norm(V-a,axis=1)<np.linalg.norm(V-b,axis=1))[:,None],a,b)
# points on the outside of the body, about 9 mm apart
who=[i for i,p in enumerate(P) if p['name'].startswith(('coat','sleeve','cuff','leg','seat','forearm','palm','bag','flap','collar')) and p['name'] not in('coatline','coatfold') and not p.get('on') and p.get('only') is None]
def spread(V,T,cell):
    a,b,c=V[T[:,0]],V[T[:,1]],V[T[:,2]];k=np.ceil(np.linalg.norm(np.cross(b-a,c-a),axis=1)/2/cell**2).astype(int)+1;i=np.repeat(np.arange(len(T)),k);r=rng.random((len(i),2));m=r.sum(1)>1;r[m]=1-r[m];return i,np.c_[1-r.sum(1),r]
pick=[]
for i in who:
    V=P[i]['V'];T=X.tris(P[i]['F']);t,w=spread(V,T,.009);N=nrm(np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]])+1e-15)[t];x=(V[T[t]]*w[...,None]).sum(1);o=x-centre(P[i],x);k=(N*nrm(o+1e-12)).sum(1)>.15;pick.append((i,T[t[k]],w[k][...,None]))
def surface(M):
    x,m=[],[]
    for i,t,w in pick: q=M[i]['V'][t];x.append((q*w).sum(1));m.append(nrm(np.cross(q[:,1]-q[:,0],q[:,2]-q[:,0])+1e-15))
    return np.vstack(x),np.vstack(m)
C=poses[at];ic=next(i for i,p in enumerate(P) if p is ck);keys=[];wh=np.concatenate([np.full(len(t),{'sleeveLeft':1,'cuffLeft':1,'forearmLeft':1,'palmLeft':1,'sleeveRight':2,'cuffRight':2,'forearmRight':2,'palmRight':2,'legLeft':3,'legRight':3,'seat':3,'bag':4,'flap':4}.get(P[i]['name'],0)) for i,t,w in pick])
def buried(x,m):
    """points of one part that lie inside another do not touch the cloth"""
    b=np.zeros(len(x),bool)
    for g in(0,1,2,3):
        o=wh==g;d,i=cKDTree(x[o]).query(x[~o]);v=((x[~o]-x[o][i])*m[o][i]).sum(1);b[np.nonzero(~o)[0][(v<-.001)&(d<.09)]]=True
    return b
M=G.moved(P,*C);x,m=surface(M);axis=x.copy()
for g,sd in((1,'Left'),(2,'Right')):
    a,b,c=(C[0][sd+q]@J[sd+q]+C[1][sd+q] for q in('UpperArm','LowerArm','Hand'));o=wh==g;p1,p2=line(x[o],a,b),line(x[o],b,c);axis[o]=np.where((np.linalg.norm(x[o]-p1,axis=1)<np.linalg.norm(x[o]-p2,axis=1))[:,None],p1,p2)
for k in np.linspace(.8 if at=='rope' else THICK,1,KEY): y=axis+(x-axis)*k;keys.append((y,m,M[ic]['V'][:n],buried(y,m)))
START=B.drape(at,M,*C)[0]
# round the root of each arm the cloth lies between arm and neck, over the shoulder and behind, never under the arm
for sd,x_ in(('Left',1.),('Right',-1.)):
    sh,el=(C[0][sd+q]@J[sd+q]+C[1][sd+q] for q in('UpperArm','LowerArm'));d=nrm(el-sh);b=np.array([0,0,1.]) if at=='hang' else np.array([0,1.,.25]);hi=nrm(b-d*(b@d));sidew=np.array([x_,0,0]);sidew=nrm(sidew-d*(sidew@d)-hi*(sidew@hi));U_=x_*uv[:,0];Z_=uv[:,1]
    th=np.interp(U_,[.45,1.1,1.75],[np.pi,np.pi/2,.0]);t_=np.interp(Z_,[1.23,1.372],[.055,-.02]);r_=np.interp(Z_,[1.23,1.372],[.092,.070]);g_=sm((U_-.40)/.25)*sm((1.95-U_)/.25)*sm((Z_-1.205)/.03);T_=sh+d*t_[:,None]+(sidew*np.cos(th)[:,None]+hi*np.sin(th)[:,None])*r_[:,None];START=START*(1-g_[:,None])+T_*g_[:,None]
def through(V):
    """does the middle line of an arm go through the cloth? 0 when it lies on the right side"""
    r=[];ch=C[0]['Chest']@np.array([0,-.02,1.12])+C[1]['Chest']
    for sd in('Left','Right'):
        L=np.array([C[0][sd+q]@J[sd+q]+C[1][sd+q] for q in('Hand','LowerArm','UpperArm')]+[ch]);h,e=X.hits(L,np.array([[0,1],[1,2],[2,3]]),V,X.tris(F));r.append((sd,[(int(i),uv[np.argmin(((V-p)**2).sum(1))].round(2).tolist()) for i,p in zip(e,h)]))
    return r
print('arms through the cloth at the start',through(START),flush=True)
if 'start' in sys.argv: np.save('_start_%s.npy'%at,START);raise SystemExit
O=ck['V'][:n];T=X.tris(F);E=X.edges([tuple(t) for t in T]);opp={}
for a,b,c_ in T:
    for i,j,k in((a,b,c_),(b,c_,a),(c_,a,b)): opp.setdefault((min(i,j),max(i,j)),[]).append(k)
BE=np.array(sorted({(min(v),max(v)) for v in opp.values() if len(v)==2 and v[0]!=v[1]}));AL=np.vstack([E,BE]);ST=np.r_[np.ones(len(E)),np.full(len(BE),BEND)];L0=np.linalg.norm(O[AL[:,0]]-O[AL[:,1]],axis=1)
u,z=uv[:,0],uv[:,1];pin=sm((z-1.315)/.03)*sm((np.abs(u)-2.1)/.4);pin=np.maximum(pin,((np.abs(u)<.25)&(z>1.232)).astype(float));w=1-pin
col=np.zeros(len(AL),int);used=[set() for _ in range(n)]
for e,(a,b) in enumerate(AL):
    k=0
    while k in used[a] or k in used[b]: k+=1
    col[e]=k;used[a].add(k);used[b].add(k)
sets=[np.nonzero((col==k)&(w[AL[:,0]]+w[AL[:,1]]>1e-6))[0] for k in range(col.max()+1)]
top_=(uv[AL,1]>(1.29 if at=='rope' else TOP)).all(1)&(np.abs(uv[AL,0])>(.4 if at=='rope' else .3)).all(1)&(np.abs(uv[AL,0])<2.2).all(1);ST[top_]*=.12 if at=='rope' else SOFT     # gathered under the hood's folds: may give
ti,tw=spread(O,T,.016);ti=np.r_[ti,np.arange(len(T)).repeat(3)];tw=np.vstack([tw,np.tile(np.eye(3),(len(T),1))]);tv=T[ti];R0=np.linalg.norm(O[:,None]-O[None],axis=2);far=np.triu(R0>.045,1)
print(at,'buried',[int(k[3].sum()) for k in keys],'cloth',n,'lengths',len(AL),'steps in turn',len(sets),'body',len(keys[0][0]),'cloth points',len(ti),flush=True)
last=None
def out(V,x,m,tree,deep=.09,rounds=3):
    """push the cloth outside the body; returns how deep it still was"""
    global last
    worst=0
    for r in range(rounds):
        q=(V[tv]*tw[...,None]).sum(1);i=tree.query(q)[1]
        if last is not None:     # a point that slipped past the middle of an arm goes back out on the side it came from
            k=(((q-x[i])*m[i]).sum(1)<GAP)&((m[i]*m[last]).sum(1)<.3)&(np.linalg.norm(q-x[last],axis=1)<.11);i=np.where(k,last,i)
        d=((q-x[i])*m[i]).sum(1);l=np.linalg.norm(q-x[i],axis=1);k=(d<GAP)&(l<deep)
        if not k.any(): break
        worst=GAP-d[k].min();g=(tw[k]**2*w[tv[k]]).sum(1);s=(GAP-d[k])/np.maximum(g,.15);D=np.zeros_like(V);c_=np.zeros(n)
        for j in range(3): f_=tw[k][:,j]*w[tv[k][:,j]];np.add.at(D,tv[k][:,j],(m[i[k]]*(s*f_)[:,None])*f_[:,None]);np.add.at(c_,tv[k][:,j],f_)
        V=V+D/np.maximum(c_,1e-9)[:,None]
    return V,worst
g=np.array([0,8.5,-3.5]) if at=='hang' else np.array([0,0,-9.8]);dt=1/60;V=START.copy();LS=np.linalg.norm(V[AL[:,0]]-V[AL[:,1]],axis=1);LT=L0;U=np.zeros_like(V);t0=time.time()
for step in range(MOVE+REST):
    L0=LS+(LT-LS)*min(step/(.6*MOVE),1.);s=min(step/MOVE,1.)*(KEY-1);a=min(int(s),KEY-2);t=s-a;x=keys[a][0]*(1-t)+keys[a+1][0]*t;m=nrm(keys[a][1]*(1-t)+keys[a+1][1]*t+1e-12);D=keys[a][2]*(1-t)+keys[a+1][2]*t
    x[keys[a][3]|keys[a+1][3]]=99.;tree=cKDTree(x);old=V.copy();V=V+(U*dt+g*dt*dt)*w[:,None];V=V*w[:,None]+D*pin[:,None]
    for it in range(4):
        for _ in range(6):
            for e in sets:
                i,j=AL[e,0],AL[e,1];d=V[j]-V[i];l=np.linalg.norm(d,axis=1)+1e-12;c_=l-L0[e];st=ST[e]*np.where((c_<0)&(ST[e]!=BEND),.6,1);q=(d/l[:,None])*(c_*st/(w[i]+w[j]))[:,None];V[i]+=q*w[i][:,None];V[j]-=q*w[j][:,None]
        if it%2: 
            d=V[:,None]-V[None];l=np.sqrt((d**2).sum(2));i,j=np.nonzero(far&(l<.016))
            if len(i): q=d[i,j]/(l[i,j,None]+1e-9)*((.016-l[i,j])*.4)[:,None];np.add.at(V,i,q*w[i][:,None]);np.add.at(V,j,-q*w[j][:,None])
            V,deep=out(V,x,m,tree,rounds=3 if it<3 else 8)
    q=(V[tv]*tw[...,None]).sum(1);i=tree.query(q)[1];ok=((q-x[i])*m[i]).sum(1)>0
    last=i if last is None else np.where(ok&((m[i]*m[last]).sum(1)>-.2),i,last);U=(V-old)/dt*.965;v=np.linalg.norm(U,axis=1);U*=np.minimum(1,2.5/(v+1e-9))[:,None]
    if step%60==59: print(at,step+1,'%.0f s'%(time.time()-t0),V.min(0).round(2),V.max(0).round(2),'still inside %d of %d'%((~ok).sum(),len(ok)),'speed %.3f'%v.mean(),through(V),flush=True)
np.save(f,V)
bad=sum(len(v) for _,v in through(V));print('an arm goes through the cloth' if bad else 'both arms lie on the right side');sys.exit(bad>0)
