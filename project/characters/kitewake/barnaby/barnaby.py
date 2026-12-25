"""Barnaby, after project/kitewake/new-designs/barnaby-gemini.png. Uses Tam's scripts (../tam) with his own measures.
python3 barnaby.py faces | parts | look"""
import os,sys,pickle,numpy as np
HERE=os.path.dirname(os.path.abspath(__file__))
for q in('tam','tam-game'):
    if os.path.isdir(os.path.join(HERE,'..',q)): sys.path.insert(1,os.path.abspath(os.path.join(HERE,'..',q)));break
sys.path.insert(1,os.path.join(HERE,'..'))
import shape as S,headshape as H,facepaint as F,crewhair
from shape import nrm,sm,ring,loft,part,ribbon,rowedges,chainw,X,Y,Z
C=S.COL;C.update(hair='#dcaa52',skin='#f3b494',jacket='#365943',jacketB='#3b5f49',trouser='#6d5139',leather='#5f4132',belt='#54362a',shirt='#efe2c8',shirtB='#e8dabd',red='#b93a2f',redB='#a5322a',gold='#d0a144',goldB='#a57f3a',blue='#3d5f9c',yellow='#dcb040',white='#f4eedd',sole='#3f342b',brass='#b8914a')
H.HAIR2='#c58d3a';S.FOLD='#58402d'
TJ={k:v.copy() for k,v in S.J.items()};TH=S.HEAD.copy()
# ---------------------------------------------------------------- his joints
N={'Hips':(0,0,.930),'Spine':(0,.010,1.040),'Chest':(0,.015,1.150),'UpperChest':(0,.012,1.270),'Neck':(0,.014,1.420),'Head':(0,.004,1.474)}
for s,x in(('Left',1),('Right',-1)):
    a=np.array([x*.205,.014,1.350]);m=np.array([1,1,1.]);o=lambda n,f:(TJ[s+n]-TJ[s+f]);el=a+o('LowerArm','UpperArm')*1.17;ha=el+o('Hand','LowerArm')*1.15
    N.update({s+'Shoulder':(x*.045,.012,1.400),s+'UpperArm':a,s+'LowerArm':el,s+'Hand':ha});N.update({s+k:ha+o(k,'Hand')*1.24 for k in('Fingers1','Fingers2','Thumb1','Thumb2')})
    N.update({s+'UpperLeg':(x*.125,.002,.870),s+'LowerLeg':(x*.138,-.006,.500),s+'Foot':(x*.150,.014,.121),s+'Toes':(x*.180,-.117,.040)})
for k in('Satchel','Bell'): S.PAR.pop(k,None);S.J.pop(k,None)
S.J.update({k:np.array(v,float) for k,v in N.items()});S.HEAD[:]=(0,-.018,1.474);J=S.J
S.TORSO.update(zs=[1.015,1.130,1.250],soft=[.05,.055,.055])
import posing as G
from posing import rx,ry,rz,limb,hand,curl
def remap(p,f): p['V']=f(p['V'].copy());return p
def grab(fn,*a):
    """runs one of Tam's part makers with her joints and hands back the new parts"""
    n=len(S.parts);keep={k:v.copy() for k,v in J.items()}
    for k in J: J[k][:]=TJ[k]
    fn(*a)
    for k in J: J[k][:]=keep[k]
    return S.parts[n:]
# ---------------------------------------------------------------- body
VEST=[(.972,.236,.178,.156),(1.000,.234,.180,.156),(1.045,.226,.182,.150),(1.095,.226,.186,.148),(1.150,.231,.190,.150),(1.205,.236,.190,.152),(1.260,.236,.182,.152),(1.310,.230,.168,.148),(1.355,.236,.146,.138),(1.395,.216,.122,.120),(1.424,.184,.098,.100),(1.446,.138,.080,.086),(1.462,.085,.066,.074)]
def torso_y(x,z,front):
    q=np.array(VEST);w,f,b=(np.interp(z,q[:,0],q[:,i]) for i in(1,2,3));k=np.clip(1-np.abs(np.asarray(x)/w)**2.5,0,1)**(1/2.5);return .004-f*k if front else .004+b*k
def vest():
    n=32;R=np.stack([ring((0,.004,z),X,Y,w,w,f,b,n,2.5) for z,w,f,b in VEST]);m=len(VEST);z0=np.array([r[0] for r in VEST]);vr=10     # row 10 of the front follows the neck opening
    for j in range(n):
        x,y=R[4,j,0],R[4,j,1]
        if y<0 and abs(x)<.128:
            v=1.245+.175*(abs(x)/.115)**1.1;zz=np.where(np.arange(m)<=vr,z0[0]+(z0-z0[0])*(v-z0[0])/(z0[vr]-z0[0]),v+(z0-z0[vr])*(z0[-1]-v)/(z0[-1]-z0[vr]));q=np.array(VEST)
            for i in range(m):
                w,f,b=(np.interp(zz[i],q[:,0],q[:,k]) for k in(1,2,3));t=2*np.pi*j/n;e=2/2.5;R[i,j]=(np.sign(np.sin(t))*abs(np.sin(t))**e*w,.004-abs(np.cos(t))**e*f,zz[i])
        if y<0: g_=np.exp(-((abs(x)-.066)/.046)**2);R[0,j,2]-=.062*g_;R[0,j,1]-=.012;R[1,j,2]-=.030*g_;R[1,j,1]-=.006
    inn=R[0]*[.86,.86,0]+[0,0,1.012];R=np.concatenate([inn[None],R]);V,F0=loft(R);c=[C['jacketB']]*n;F1=F0[n:]
    for i in range(m-1):
        for j in range(n):
            x=V[list(F1[i*n+j])].mean(0);c.append(C['skin'] if i>=vr+1 and x[1]<0 and abs(x[0])<.062 else C['shirt'] if i>=vr and x[1]<0 and abs(x[0])<.135 else C['jacket'] if j<n/2 else C['jacketB'])
    part('pilot','vest',V,F0,c+[C['jacket'],C['shirt']],S.torsow(V),S=rowedges(1,n))
    disc=lambda x,z,r,h,col,k=10,name='button':flat(name,(x,float(torso_y(x,z,True)),z),r,h,col,k)
    for z in(1.215,1.150,1.085,1.020): disc(.012,z,.0085,.006,C['goldB'],6)
    for x in(-1,1):
        q=[(x*(.098+.068*t),1.036+.010*t) for t in(0,.5,1)];ribbon('pocket',[(a,float(torso_y(a,z,True))+.001,z) for a,z in q],[(x*.5,-1,0)]*3,.022,.004,C['jacket'],S.torsow)
def flat(name,c,r,h,col,k=10,n=None,W=None,obj='pilot',ry_=1.):
    """a round thing lying on the chest"""
    c=np.asarray(c,float);n=nrm(np.array([c[0]*2.2,-1,(c[2]-1.2)*.5]) if n is None else n);u=nrm(np.cross(Z,n));v=np.cross(n,u);R=[ring(c+n*q,u,v,r*f,r*f,r*f*ry_,r*f*ry_,k,2) for q,f in((-.004,1.),(h*.7,1.),(h,.86))];V,F_=loft(R);return part(obj,name,V,F_,col,S.torsow(V) if W is None else W,S=rowedges(1,k))
DK=dict(blue='#2f4c82',red='#932a22',yellow='#bd9230')
def strip(c,dx,L,w,col,off=.004,name='ribbon'):
    x,z=c;q=[(x+dx*t,z-L*t) for t in(0,.5,1)];ribbon(name,[(a,float(torso_y(a,b,True))-.001,b) for a,b in q],[(x*2.2,-1,0)]*3,w,off,col,S.torsow)
def striped(c,dx,L,w,cols,off=.004,notch=0.):
    """a hanging ribbon with painted stripes; notch: swallow tail"""
    x,z=c;m=len(cols);u=np.linspace(-1,1,m+1);R=[]
    for t in(0,.5,1):
        cx,cz=x+dx*t,z-L*t;P=[]
        for v in u: a=cx+v*w/2;b=cz+(notch*(1-abs(v))*1.6 if t==1 else 0);P.append((a,float(torso_y(a,b,True))-off,b))
        P+=[(a,y+off+.003,b) for a,y,b in P[::-1]];R.append(P)
    V,F_=loft(np.array(R));k=2*(m+1);C_=[C[cols[i%k]] if i<2*k and i%k<m else C[cols[0]] for i in range(len(F_))]
    part('pilot','ribbon',V,F_,C_,S.torsow(V),S=[(i*k+j,(i+1)*k+j) for i in(0,1) for j in(0,m)]+[(2*k+j,2*k+j+1) for j in range(m)],A=None)
def pleats(q,r,a,k=24):
    q=np.array(q,float);n=nrm(np.array([q[0]*2.2,-1,(q[2]-1.2)*.5]));u=nrm(np.cross(Z,n));v=np.cross(n,u);t=np.arange(k)*2*np.pi/k;w=1-.07*(np.arange(k)%2);R=[q+n*h+np.outer(np.cos(t)*w*f*r,u)+np.outer(np.sin(t)*w*f*r,v) for h,f in((-.006,.97),(.004,1.),(.010,.50))];V,F_=loft(np.array(R));return part('pilot','rosette',V,F_,[C[a] if i>=2*k or (i%k)//2%2 else DK[a] for i in range(len(F_))],S.torsow(V),A=np.zeros(len(V)))
def medals():
    for x,z,r,a,b in((-.150,1.308,.038,'blue',('blue',)),(.150,1.302,.044,'red',('red','yellow','red')),(.088,1.140,.035,'yellow',('yellow','gold','yellow'))):      # rosettes
        for dx in(-.017,.017): striped((x+dx*.6,z-r*.6),dx,.088,.024,b,notch=.012)
        q=(x,float(torso_y(x,z,True))-.004,z);p=pleats(q,r,a);flat('rosette',np.array(q)+[x*.02,-.008,0],r*.55,.006,C['gold'],10)
    for x,z,a in((-.112,1.222,('red','yellow','red')),(.092,1.236,('blue','white','red','white','blue')),(-.120,1.134,('blue','yellow','blue')),(.152,1.150,('red','white','red','white','red'))):
        ribbon('bar',[(x+q,float(torso_y(x+q,z,True))-.001,z) for q in(-.014,.014)],[(x*2.2,-1,0)]*2,.007,.008,C['gold'],S.torsow);striped((x,z-.004),0,.032,.028,a);flat('medal',(x,float(torso_y(x,z-.047,True))-.002,z-.047),.0155,.006,C['gold'],8)
    flat('badge',(.158,float(torso_y(.158,1.368,True)),1.368),.013,.006,C['goldB'],8)
def arms():
    for s,x in(('Left',1),('Right',-1)):
        a,b,c=J[s+'UpperArm'],J[s+'LowerArm'],J[s+'Hand'];L1=np.linalg.norm(b-a);d1,d2=nrm(b-a),nrm(c-b)
        def tube(name,rows,n,col,sharp=()):
            R=[]
            for q,r,k2 in rows:
                k=sm((q-L1+.035)/.07);p=a+d1*min(q,L1)+d2*max(q-L1,0);d=nrm(d1*(1-k)+d2*k);out=nrm(np.cross(d,Y)*x*-1);out=out if out[2]>0 else -out;fr=np.cross(d,out);fr=fr if fr[1]<0 else -fr;R.append(ring(p,-fr,-out,r*k2,r*k2,r,r,n,2.1))
            V,F_=loft(R);st=np.repeat([q[0] for q in rows],n);k=sm((st-L1+.055)/.11);sh=.4*sm((.02-st)/.09);part('pilot',name+s,V,F_,col,{s+'Shoulder':(1-k)*sh,s+'UpperArm':(1-k)*(1-sh),s+'LowerArm':k},S=[e for i in sharp for e in rowedges(i,n)])
        tube('sleeve',[(-.075,.052,1),(-.045,.056,1),(-.010,.070,1),(.030,.081,1),(.070,.087,1),(.110,.085,1),(.150,.083,1),(.185,.087,1),(.205,.092,1),(.222,.090,1),(.232,.084,1),(.240,.092,1),(.262,.096,1),(.284,.092,1),(.290,.080,1),(.286,.062,1)],14,C['shirt'],(10,13))
        tube('forearm',[(.225,.056,1),(.262,.064,1),(.300,.068,1),(.345,.065,1),(.400,.055,1),(.455,.045,1),(.505,.040,.86),(.545,.040,.80)],12,C['skin'])
def hands():
    for p in grab(S.hands):
        s='Left' if any(k.startswith('Left') for k in p['W']) else 'Right';p['V']=J[s+'Hand']+(p['V']-TJ[s+'Hand'])*1.24;p['C']=[C['skin']]*len(p['F'])
def legs():
    # Tam's trousers with their folds, stretched to his measures. inner, outer, depth of each height
    tz=[.318,.342,.400,.475,.545,.690,.785,.860,.945];bz=[.292,.318,.395,.500,.575,.690,.760,.850,.958]
    ta=np.array([.066,.046,.042,.043,.035,.015,.002,0,0]);tb=np.array([.166,.184,.179,.167,.166,.175,.169,.152,.116]);ba=np.array([.078,.046,.040,.044,.032,.014,.002,0,0]);bb=np.array([.215,.248,.246,.234,.238,.248,.246,.236,.210]);ky=[1.42,1.45,1.42,1.40,1.42,1.45,1.48,1.50,1.60]
    for p in grab(S.legs):
        if p['name']=='welt': p['drop']=1;continue
        V=p['V'];x=1 if p['name'].endswith('Left') else -1;z=V[:,2];i=lambda t:np.interp(z,tz,t);u=(V[:,0]*x-i(ta))/(i(tb)-i(ta));V=np.stack([x*(i(ba)+u*(i(bb)-i(ba))),.002+(V[:,1]-.002)*i(ky),np.interp(z,tz,bz)],1);p['V']=V;s='Left' if x>0 else 'Right'
        z=V[:,2];k=sm((.500+.055-z)/.11);h=sm((z-.845)/.11)*.9+.1*sm((z-.76)/.06);p['W']={'Hips':h,s+'UpperLeg':(1-h)*(1-k),s+'LowerLeg':(1-h)*k}
def boots():
    for p in grab(S.boots):
        s='Left' if any(k.startswith('Left') for k in p['W']) else 'Right';x=1 if s=='Left' else -1
        if p['name'] in('strap','buckle') and p['V'][:,2].mean()>.2: p['drop']=1;continue
        V=p['V'];c=TJ[s+'Foot'];t=J[s+'Foot'];V=np.stack([t[0]+(V[:,0]-c[0])*(1.22+.12*sm((V[:,2]-.14)/.06)),t[1]+(V[:,1]-c[1])*(1.13+.12*sm((V[:,2]-.14)/.06)),V[:,2]*1.0],1);p['V']=V
        if p['name'].startswith('boot'): p['V'][:,2]*=1.;p['C']=[C['leather']]*len(p['F'])
def belt():
    n=28;P=ring((0,.004,.930),X,Y,.222,.222,.166,.150,n,2.5);W=lambda V:{'Hips':np.ones(len(V))};ribbon('belt',P,P-[0,.004,.934],.056,.010,C['belt'],W,closed=True);y=.004-.166-.008;S.buckle((.030,y,.926),(0,-1,0),Z,.076,.070,{'Hips':1.},col='brass',t=.008);ribbon('belt',[(.030,y-.002,.926),(.060,y+.001,.926)],[(0,-1,0)]*2,.010,.007,C['brass'],W)
def neck():
    # open collar
    d=np.array([33,40,48,58,72,90,115,145,180.]);d=np.concatenate([d,360-d[-2::-1]]);t=np.radians(d);e=np.minimum(d,360-d);R=[]
    for q,k in zip(t,e):
        i=np.array([np.sin(q)*.092,.010-np.cos(q)*(.092 if k<90 else .088),np.interp(k,[33,60,100,180],[1.424,1.450,1.474,1.492])]);r=np.interp(k,[33,40,48,60,90,180],[.205,.196,.178,.160,.142,.132]);z=np.interp(k,[33,40,48,58,72,90,180],[1.338,1.366,1.398,1.432,1.458,1.462,1.456])
        x=np.sin(q)*r;y=.010-np.cos(q)*np.interp(k,[33,90,180],[.12,.13,.128])
        if k<80: y=min(y,float(torso_y(x,z,True))-.018);i[1]=min(i[1],float(torso_y(i[0],i[2],True))-.012)
        o=np.array([x,y,z]);m=(i+o)/2+np.array([np.sin(q)*.006,-np.cos(q)*.012,.012]);u=np.array([0,0,-.008]);R.append([i,m,o,o+u*.8+[0,.004*np.cos(q),0],m+u,i+u])
    V,F_=loft(np.array(R));k=6;part('pilot','collar',V,F_,C['shirt'],{'UpperChest':np.full(len(V),.85),'Neck':np.full(len(V),.15)},S=[(i*k+2,(i+1)*k+2) for i in range(len(R)-1)]+[(a_,b_) for r_ in(0,len(R)-1) for a_,b_ in((r_*k,r_*k+1),(r_*k+1,r_*k+2))])
    # red neckerchief: ring, knot, two ends
    n=20;a=np.linspace(0,2*np.pi,n,endpoint=False);P=np.stack([np.sin(a)*(.096-.016*(np.cos(a)<.3)),.004-np.cos(a)*(.098-.030*(np.cos(a)<0)+.034*(np.cos(a)>0)*np.cos(a)),1.440-.060*np.clip(np.cos(a),0,1)**1.6+.018*np.clip(-np.cos(a),0,1)],1);nn=np.stack([np.sin(a),-np.cos(a),np.full(n,.3)],1);W=lambda V:{'UpperChest':np.ones(len(V))};ribbon('scarfband',P,nn,.040,.016,C['red'],W,closed=True,sharp=False)
    ribbon('fold',P[[1,2,3,4]]+nrm(nn[[1,2,3,4]])*.012+[0,0,-.006],nn[[1,2,3,4]],[.006,.012,.014,.004],.006,C['redB'],W,sharp=False);ribbon('fold',P[[-1,-2,-3,-4]]+nrm(nn[[-1,-2,-3,-4]])*.012+[0,0,.004],nn[[-1,-2,-3,-4]],[.006,.012,.014,.004],.006,C['redB'],W,sharp=False)
    k=P[0]+[0,-.022,-.014];R=[ring(k+Z*q+X*q*.12,X,Y,r,r,r*.80,r*.80,10,2.5) for q,r in((-.031,.012),(-.022,.022),(-.004,.026),(.014,.024),(.027,.014))];V,F_=loft(R);part('pilot','knot',V,F_,[C['red'] if i%10 not in(1,2,8) else C['redB'] for i in range(len(F_))],{'UpperChest':1.},A=np.zeros(len(V)))
    v=np.linspace(-1,1,7);a_=v*1.25;q=np.stack([k[0]+np.sin(a_)*.027,k[1]-np.cos(a_)*.0215,k[2]+.004+.013*v],1);ribbon('wrap',q,np.stack([np.sin(a_),-np.cos(a_),0*v],1),[.020,.026,.029,.030,.029,.025,.018],.006,C['red'],W)
    for x,L_ in((-1,.150),(1,.168)):
        t=np.array([0,.12,.25,.40,.55,.72,.88,1]);xx=x*(.008+.054*t**.8);zz=k[2]-.014-L_*t;yy=np.minimum(torso_y(xx,zz,True)-.012,k[1]+.006+.03*t);p=np.stack([xx,yy,zz],1);nx=[(x*.25,-1,.1)]*8;ribbon('end',p,nx,np.interp(t,[0,.2,.55,1],[.022,.042,.066,.003]),.011,C['red'],W,sharp=False)
        ribbon('fold',p[:5]+[x*.004,-.010,0],nx[:5],[.006,.013,.014,.009,.002],.005,C['redB'],W,sharp=False)
def watch():
    """hangs from his right hand; the chain is fixed to the vest"""
    s='Right';h=J[s+'Hand'];f=nrm(J[s+'Fingers1']-h);p=nrm(np.cross(f,[0,1.,0]));p=p if p[2]<0 else -p;fr=np.cross(f,p);c=h+f*.085+p*.050;W={s+'Hand':1.}
    # it must hang straight down when the hand is up: direction from the pose
    R,T=G.bones(stand());dn=R[s+'Hand'].T@np.array([0,0,-1.]);out=R[s+'Hand'].T@nrm(np.array([.15,-1,0]));e=c+dn*.070
    ribbon('chain',[c,c+dn*.036],[out]*2,.005,.005,C['goldB'],lambda V:{s+'Hand':np.ones(len(V))});flat('watch',e,.033,.012,C['goldB'],14,out,W);flat('dial',e+out*.012,.026,.003,C['white'],12,out,W)
    u=nrm(np.cross(out,dn))
    for a,L in((.5,.019),(-1.9,.013)): q=e+out*.0155;ribbon('hands',[q,q+(-dn*np.cos(a)+u*np.sin(a))*L],[out]*2,.0035,.0015,'#3b2c24',lambda V:{s+'Hand':np.ones(len(V))})
# ---------------------------------------------------------------- head
KX,KY,KZ=1.24,1.17,1.17
def blade(name,p,n,w,t=.45,col=None,k=6,A=0):
    p=np.asarray(p,float);n=np.asarray(n,float);tn=nrm(np.gradient(p,axis=0));n=nrm(n-tn*(n*tn).sum(1,keepdims=True));sd=np.cross(tn,n);an=np.linspace(0,2*np.pi,k,endpoint=False)+np.pi/2;V,F_=loft([p[i]+np.outer(np.cos(an),sd[i])*w[i]/2+np.outer(np.sin(an),n[i])*w[i]*t/2 for i in range(len(p))]);part('head',name,V+S.HEAD,F_,col or C['hair'],H.HW,A=np.full(len(V),float(A)))
def head():
    n0=len(S.parts);old=H.jaw;H.jaw=lambda x:np.interp(np.abs(x),[0,.022,.038,.052,.066],[0,.002,.011,.026,.046]);H.face();H.jaw=old
    for p in S.parts[n0:]:
        v=(p['V']-S.HEAD);b=v[:,2]<-.012;wide=1+.20*np.exp(-((v[:,2]-.044)/.048)**2)*(v[:,2]>-.012);q=v*[KX,KY,KZ];q[:,0]*=wide
        nk=sm((-.002-v[:,2])/.03);r=np.maximum(np.hypot(q[:,0],q[:,1]-.004),1e-6);q[:,0]*=1+nk*.36;q[:,1]=.004+(q[:,1]-.004)*(1+nk*.36)
        g=lambda cx,cz,sx,sz:np.exp(-((q[:,0]-cx)/sx)**2-((q[:,2]-cz)/sz)**2)*(q[:,1]<-.05)
        if p['name']=='ear': sg=np.sign(q[:,0].mean());m=q.mean(0);q=m+(q-m)*1.28+[sg*.009,.004,0]
        q[:,1]-=.013*g(0,.090,.021,.017)+.007*g(0,.120,.011,.024)+.004*g(0,.018,.03,.016);p['V']=q+S.HEAD
    sk=S.parts[n0];h=crewhair.Hair(sk['V']-S.HEAD,sk['F'],[(0,46),(18,46),(34,50),(48,57),(60,70),(70,84),(82,84),(98,88),(116,112),(135,128),(180,134)],.016,top=.012,back=.010,dark=H.HAIR2,light='#e8bd64');h.scalp();L=h.lock
    # the back and the crown: broad locks like roof tiles, falling back and down, the ends a little loose
    for ph,n,ln,w,li in((112,6,30,.052,.020),(90,7,36,.060,.024),(66,7,40,.066,.024),(42,6,44,.072,.020),(18,5,46,.074,.018)):
        for i in range(n): t=180+(i-(n-1)/2)*(182 if ph>40 else 200)/n;x=np.sign(t-180) if abs(t-180)>1 else 0;L([(t,ph-8),(t+5*x,ph+ln*.45),(t-8*x+5*(-1)**i,ph+ln)],w,.010,li,curl=.016*(-1)**i)
    # sides: from the temple back over the ear, ends standing off
    for x in(-1,1): L([(x*58,58),(x*78,62),(x*98,70),(x*116,86)],.048,.009,.032,curl=-x*.018);L([(x*48,50),(x*72,50),(x*96,56),(x*114,72)],.054,.010,.036,curl=-x*.016);L([(x*62,66),(x*76,70),(x*92,76)],.030,.006,.016);L([(x*96,42),(x*110,56),(x*120,78)],.052,.009,.032,curl=x*.016);L([(x*126,82),(x*126,102),(x*120,122)],.044,.009,.024,curl=-x*.014)
    # the top: from the forehead up and over to his left; low at the root, the ends loose and pointed
    L([(-44,50),(-64,44),(-88,48),(-104,64)],.054,.010,.036,curl=-.018);L([(-36,46),(-56,33),(-92,32),(-114,46)],.060,.013,.040,curl=.018);L([(-28,44),(-42,24),(-110,18),(-140,36)],.062,.017,.036,curl=-.016)
    L([(-18,43),(-20,23),(-60,5),(160,20)],.062,.021,.038,curl=.018);L([(-8,42),(-2,25),(40,10),(120,28)],.062,.024,.042,curl=-.018);L([(2,42),(10,27),(50,20),(100,38)],.060,.024,.042,curl=.018);L([(12,43),(24,31),(60,29),(94,50)],.058,.021,.042,curl=-.014);L([(23,44),(38,36),(68,39),(94,60)],.054,.016,.038,curl=.018);L([(33,48),(50,44),(74,51),(96,68)],.048,.011,.034,curl=-.014)
    # loose ends on the outline, as drawn
    for P,w,l,c in(([(-60,26),(-50,14),(-20,4)],.042,.066,-.030),([(-24,24),(0,10),(80,8)],.044,.072,.030),([(20,26),(50,18),(84,24)],.042,.066,-.026),([(150,10),(70,20),(84,40)],.040,.058,.024),([(-66,40),(-84,44),(-96,56)],.042,.060,.024),([(-60,54),(-82,62),(-94,76)],.038,.050,.020),([(72,42),(88,52),(98,68)],.042,.058,-.022),([(-130,24),(-112,34),(-100,46)],.040,.054,-.022)): L(P,w,.020,l,curl=c,full=.3)
    # strands on the forehead
    L([(6,30),(-2,44),(-15,57),(-31,67)],.034,.016,.012,curl=.012,k=10);L([(4,32),(10,47),(19,59),(17,70)],.027,.013,.016,curl=-.006,k=9);L([(-16,34),(-28,48),(-46,60)],.028,.012,.016,curl=-.010,k=8);L([(20,38),(31,49),(44,57)],.024,.010,.014,curl=.008,k=7)
    # sideburns: on the skin, from the temple in front of the ear down the jaw, narrowing to a point on the cheek
    for x in(-1,1): L([(x*65,68),(x*67,90),(x*62,112),(x*44,127)],.060,.010,.005,on='skin',root=.5,full=.5,tip=.12);L([(x*75,80),(x*75,104),(x*68,126)],.036,.010,.016,on='skin',k=7);L([(x*69,92),(x*66,112),(x*54,129)],.040,.011,.014,on='skin',k=7)
    tufts(h)
def tufts(h):
    for x in(-1,1):
        for P,w,li,c in(([(66,98),(74,112),(84,120)],.030,.020,.010),([(63,108),(69,122),(78,131)],.030,.022,.010),([(56,114),(59,128),(66,140)],.028,.020,.010),([(46,118),(46,130),(50,140)],.024,.012,.008),([(70,86),(78,98),(87,104)],.022,.012,.006)): h.lock([(x*a,b) for a,b in P],w,.010,li,curl=x*c,on='skin',k=6,root=.8,full=.3)
def build():
    S.parts.clear();legs();boots();belt();vest();medals();arms();hands();neck();watch();head();S.parts[:]=[p for p in S.parts if not p.get('drop')];return S.parts
# ---------------------------------------------------------------- face pictures: measures in his own millimetres
def faces():
    from PIL import Image,ImageDraw,ImageFilter
    P0=F.P;F.P=lambda p:P0(np.asarray(p,float)/[KX,1.25]);F.SK=tuple(int(C['skin'][i:i+2],16) for i in(1,3,5));P,st,sp=F.P,F.stroke,F.spline;INK,LINE=F.INK,(168,84,60);NN=F.N
    def eye(im,s,cx,cz,op,iris):
        m=lambda p:[(cx+s*x,cz+z*op) for x,z in p];u=sp(m([(-20,-3),(-13,8),(0,13.5),(12,11),(21,1)]));lo=sp(m([(21,1),(14,-8),(0,-11.5),(-12,-9.5),(-20,-3)]));k=Image.new('L',im.size,0);ImageDraw.Draw(k).polygon(P(np.vstack([u,lo])),fill=255);e=Image.new('RGB',im.size,(252,250,246));d=ImageDraw.Draw(e);d.polygon(P(np.vstack([u,(u-[0,3.4])[::-1]])),fill=(224,212,210))
        el=lambda rx,rz,ox=0,oz=0:P([(cx+s*-1+ox+rx*np.cos(t),cz+.5+oz+rz*np.sin(t)) for t in np.linspace(0,6.283,60)]);r=iris
        d.polygon(el(r,r*1.15),fill=(38,82,52));d.polygon(el(r*.84,r*.98),fill=(84,150,92));d.polygon(el(r*.46,r*.55),fill=(20,34,26));d.polygon(el(r*.28,r*.30,-r*.35,r*.45),fill=(255,255,255));im.paste(e,mask=k);d=ImageDraw.Draw(im)
        st(d,m([(-21,-4),(-13,8.4),(0,14),(12,11.5),(22.5,.5)]),[1.,2.6,3.2,3.6,2.2],INK);st(d,m([(20,-1),(13,-8.6),(0,-12),(-9,-11)]),[1.4,1.6,1.4,.4],INK);st(d,m([(-13,15),(0,20),(14,16)]),[.4,1.3,.4],LINE)
    for kind in('calm','lost'):
        im=Image.new('RGB',(NN,NN),F.SK);b=Image.new('L',(NN,NN),0);d=ImageDraw.Draw(b);d.polygon(P(sp([(-76,118),(-40,124),(0,116),(40,124),(76,118),(62,88),(20,92),(0,96),(-20,92),(-62,88),(-76,118)])),fill=150 if kind=='calm' else 60);im.paste((232,122,98),mask=b.filter(ImageFilter.GaussianBlur(F.px(6))));d=ImageDraw.Draw(im)
        for s in(-1,1):
            for i in range(6): x=34+i*6.2;st(d,[(s*x,101),(s*(x+4),110)],[.4,1.1],(208,98,76))
        rng=np.random.default_rng(4)
        for i in range(70):
            x,z=rng.uniform(-56,56),rng.uniform(8,36);z+=max(0,abs(x)-26)*.55;st(d,[(x,z),(x+rng.uniform(-1,1),z-3.4)],[.9,.5],(214,146,104))
        # nose
        d.polygon(P(sp([(-3,132),(-9,108),(-15,96),(-6,90),(-7,102),(-3,132)])),fill=(222,146,118));st(d,[(-6,134),(-11,112),(-17,100),(-14,92),(-6,90)],[.5,1.5,2.,1.9,1.],LINE);st(d,[(5,89.5),(13,91.5),(15.5,98)],[1.7,1.5,.5],LINE)
        for s in(-1,1): eye(im,s,s*44,147,1. if kind=='calm' else 1.22,8.2 if kind=='calm' else 6.0)
        d=ImageDraw.Draw(im);h=0 if kind=='calm' else 6
        for s in(-1,1):   # worried: high in the middle
            q=[(s*13,191+h),(s*27,187+h),(s*47,174+h*.6),(s*71,156+h*.3)];st(d,q,[7,13.,11.5,3.5],(138,82,34));st(d,q,[4.6,10.4,9.,1.6],(206,146,58));st(d,[(s*6,188+h),(s*8,177+h),(s*7,170+h)],[.4,1.6,.5],LINE);st(d,[(s*8,203+h),(s*18,206+h),(s*28,203+h)],[.4,1.3,.4],LINE)
        for x,z in((60,196),(76,137)): q=sp([(x,z+9),(x+4,z),(x,z-5),(x-4,z),(x,z+9)]);d.polygon(P(q),fill=(238,240,240));st(d,[(x,z+9),(x+4,z),(x,z-5),(x-4,z),(x,z+9)],[.6,1.2,1.3,1.2,.6],(120,110,112))
        if kind=='calm':
            g_=lambda q:[(x*1.13,66+(z-66)*1.18) for x,z in q];sp0=sp;st0=st;sp=lambda q:sp0(g_(q));st=lambda d,q,*k:st0(d,g_(q),*k)
            up=sp([(-41,71),(-24,67),(0,66),(24,70),(42,79)]);lo=sp([(42,79),(36,60),(18,49),(-6,46.5),(-28,53),(-41,71)]);d.polygon(P(np.vstack([up,lo])),fill=(255,253,247));st(d,[(-36,60.5),(-16,57),(8,57.5),(38,67)],[.5,1.1,1.1,.5],(190,176,170))
            for a,z in((-16,8),(0,8),(16,8)): st(d,[(a,57+8+a*.06),(a,57-6+a*.06)],[.6,.6],(214,204,198))
            st(d,[(-44,74),(-39,70),(-24,67),(0,66),(24,70),(41,78),(45,83)],[1,2.2,2.,2.,2.,2.2,1],INK);st(d,[(42,79),(36,60),(18,49),(-6,46.5),(-28,53),(-41,71)],[1.8,2.1,2.1,2.1,2.1,1.6],INK);st(d,[(-52,84),(-54,70),(-47,60)],[.4,1.3,.4],LINE);st(d,[(53,92),(56,78),(50,66)],[.4,1.3,.4],LINE)
            sp,st=sp0,st0
        else:
            q=np.vstack([sp([(-22,62),(-10,72),(0,74),(10,72),(22,62)]),sp([(22,62),(16,46),(0,43),(-16,46),(-22,62)])]);d.polygon(P(q),fill=(112,38,36));d.polygon(P(sp([(-16,67),(0,72),(16,67),(10,63),(-10,63),(-16,67)])),fill=(255,253,247));st(d,[(-23,61),(-10,72),(0,74),(10,72),(23,61)],[1.4,2.2,2,2.2,1.4],INK);st(d,[(22,62),(16,46),(0,43),(-16,46),(-22,62)],[1.4,2,1.7,2,1.4],INK)
        st(d,[(-10,30),(0,28.5),(10,30)],[.4,1.5,.4],LINE);im.resize((1536,1536),Image.LANCZOS).save(f'{HERE}/face-{kind}-big.png');im.resize((512,512),Image.LANCZOS).save(f'{HERE}/barnaby_face_{kind}.png')
# ---------------------------------------------------------------- poses
def feet(D,A,root,l,r):
    A['LeftFoot']=rz(16);A['RightFoot']=rz(-26);A['LeftToes']=A['LeftFoot'];A['RightToes']=A['RightFoot'];limb(D,A,root,'RightUpperLeg','RightLowerLeg','RightFoot',r,(-.3,-1,0));limb(D,A,root,'LeftUpperLeg','LeftLowerLeg','LeftFoot',l,(.3,-1,0))
def stand():
    """as drawn: the watch held up, the other hand at the belt"""
    D={'Hips':ry(-2),'Spine':rx(-2),'Chest':rx(-3),'UpperChest':ry(1),'Neck':rx(5),'Head':rx(-3)@rz(6)@ry(2),'LeftShoulder':ry(2),'RightShoulder':ry(4)};A={};root=np.array([0,0,-.008]);feet(D,A,root,(.215,-.075,.121),(-.195,.040,.121))
    limb(D,A,root,'RightUpperArm','RightLowerArm','RightHand',(-.395,-.215,1.375),(-.6,.35,-1));limb(D,A,root,'LeftUpperArm','LeftLowerArm','LeftHand',(.215,-.215,1.000),(1,.25,-.2));hand(A,'Right',(.10,-.05,1),(.75,-.65,0));hand(A,'Left',(-.80,-.10,-.55),(.0,1,-.3));curl(D,'Right',62,74,24,24);curl(D,'Left',20,34,4,8);return D,A,root
def lost():
    """terrified: hands at his neckerchief, head drawn in"""
    D={'Hips':rx(5),'Spine':rx(6),'Chest':rx(6),'UpperChest':rx(3),'Neck':rx(-4),'Head':rx(-10)@rz(-5),'LeftShoulder':ry(-12)@rz(6),'RightShoulder':ry(12)@rz(-6)};A={};root=np.array([0,.045,-.040]);feet(D,A,root,(.150,-.070,.121),(-.165,.080,.121))
    limb(D,A,root,'RightUpperArm','RightLowerArm','RightHand',(-.110,-.345,1.230),(-1,.1,-.9));limb(D,A,root,'LeftUpperArm','LeftLowerArm','LeftHand',(.110,-.350,1.200),(1,.1,-.9));hand(A,'Right',(.45,.10,.9),(.45,1,0));hand(A,'Left',(-.45,.10,.9),(-.45,1,0));curl(D,'Right',50,62,20,20);curl(D,'Left',50,62,20,20);return D,A,root
def hang():
    g=G.hang();return g
def parts():
    P=build();o=dict(name='barnaby',parts=[{k:p.get(k) for k in('obj','name','V','F','C','A','S','W','UV','NV','nface')} for p in P],J=J,PAR=S.PAR,ORD=G.ORD,poses={n:G.bones(f()) for n,f in(('stand',stand),('hang',hang),('lost',lost))},objects=['pilot','head'],face=HERE+'/barnaby_face_calm.png');o['poses']['rest']=G.bones(({},{},np.zeros(3)));pickle.dump(o,open(HERE+'/parts.pkl','wb'))
def look():
    import toon as T
    from PIL import Image
    from collections import Counter
    P=build();c=Counter()
    for p in P: c[p['name'].replace('Left','').replace('Right','')]+=T.tris([p])
    print('tris',T.tris(P),c.most_common())
    for p in P:
        d=[(f[i],f[(i+1)%len(f)]) for f in p['F'] for i in range(len(f))];s=set(d);bad=[k for k in d if (k[1],k[0]) not in s]
        if bad: print('open',p['name'],len(bad))
    f=Image.open(HERE+'/face-calm-big.png');o=Image.new('RGB',(2300,1000));x=0
    for pose,az in((stand,0),(stand,38),(stand,180),(hang,150)):
        R,Tr=G.bones(pose());M=T.merge(G.moved(P,R,Tr));m=M['V'].mean(0)*[1,1,0]+[0,0,.95 if pose is stand else 1.0];o.paste(T.view(M,az,3,m,2.0,575,1000,face=f),(x,0));x+=575
    o.save(HERE+'/_look.png')
if __name__=='__main__': {'faces':faces,'parts':parts,'look':look}[sys.argv[1]]()
