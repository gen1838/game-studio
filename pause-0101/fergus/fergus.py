"""Fergus, after project/kitewake/new-designs/fergus-gemini.png (clothes, stance) and fergus-sorry-gemini.jpg (second face, close details).
Uses Tam's helpers with his own measures, taken from the drawing: 1 pixel of the calm picture = 1.66 mm. He is modelled bent forward, as drawn: his resting shape has the stoop in it.
python3 fergus.py parts | draw | turn | poses"""
import os,sys,pickle,numpy as np
HERE=os.path.dirname(os.path.abspath(__file__))
for q in('tam','tam-game'):
    if os.path.isdir(os.path.join(HERE,'..',q)): sys.path.insert(1,os.path.abspath(os.path.join(HERE,'..',q)));break
import shape as S
from shape import nrm,sm,ring,loft,part,ribbon,rowedges,X,Y,Z
C=S.COL;C.update(skin='#e4ba96',cloak='#75784f',cloakL='#8f9165',fold='#54583a',inside='#343829',coat='#6b6e4a',coatD='#4d5137',shirt='#574c44',shirtD='#3d342f',collar='#4a3f39',cuff='#7a6b5a',cuffD='#5f5245',trouser='#47403a',trouserD='#2f2a26',leather='#76523a',leatherD='#5c3e2b',leatherL='#8b6547',brass='#b7924f',steel='#b9b8b2',paper='#eadfbd',paperD='#c9b98d',shoe='#4a3f34',shoeD='#352c25',sole='#241e19',ink='#241a16',wax='#a8413f',thread='#c9a45e',tan='#86694a',tanD='#6d5134',mud='#75603f',tie='#8a6a3c')
I=np.interp;TJ={k:v.copy() for k,v in S.J.items()}
N={'Hips':(0,0,.900),'Spine':(0,-.004,1.005),'Chest':(0,-.022,1.105),'UpperChest':(0,-.045,1.205),'Neck':(0,-.078,1.325),'Head':(-.006,-.150,1.392)}
for s,x in(('Left',1),('Right',-1)):
    a=np.array([x*.182,-.055,1.285]);o=lambda n,f:(TJ[s+n]-TJ[s+f]);el=a+nrm(o('LowerArm','UpperArm'))*.278;ha=el+nrm(o('Hand','LowerArm'))*.238
    N.update({s+'Shoulder':(x*.040,-.055,1.315),s+'UpperArm':a,s+'LowerArm':el,s+'Hand':ha});N.update({s+k:ha+o(k,'Hand')*1.22 for k in('Fingers1','Fingers2','Thumb1','Thumb2')})
    N.update({s+'UpperLeg':(x*.094,.002,.880),s+'LowerLeg':(x*.104,-.006,.490),s+'Foot':(x*.118,.014,.100),s+'Toes':(x*.142,-.110,.034)})
for k in('Satchel','Bell'): S.PAR.pop(k,None);S.J.pop(k,None)
S.J.update({k:np.array(v,float) for k,v in N.items()});J=S.J;HEAD=np.array([-.018,-.195,1.381]);S.TORSO.update(zs=[.985,1.10,1.21],soft=[.05,.05,.05])
import posing as G,clothes as K
from posing import rx,ry,rz,limb,hand,curl
MPP,YAW,EL,CX,GY=.0016596,23.,5.,440.,1098.
_a,_e=np.radians(YAW),np.radians(EL);CR=np.array([np.cos(_a),np.sin(_a),0]);CD=np.array([np.sin(_a),-np.cos(_a),0]);CU=Z*np.cos(_e)-CD*np.sin(_e);CV=CD*np.cos(_e)+Z*np.sin(_e)
def px(P): P=np.asarray(P,float);return np.stack([CX+P@CR/MPP,GY-P@CU/MPP],-1)      # place -> the drawing
def at3(x,y,d):
    """the place that the drawing shows at x, y when it lies d metres before the middle of him, towards the eye"""
    return CR*((x-CX)*MPP)+CU*((GY-y)*MPP)+CV*d
def grab(fn,*a):
    n=len(S.parts);keep={k:v.copy() for k,v in J.items()}
    for k in J: J[k][:]=TJ[k]
    fn(*a)
    for k in J: J[k][:]=keep[k]
    return S.parts[n:]
class Bent(K.Torso):
    """a body whose middle leans forward with the height"""
    def __init__(s,rows,lean,weight,ex=2.4,side=((0,0),(2,0))): super().__init__(rows,0.,weight,ex);s.lean=np.array(lean,float);s.side=np.array(side,float)
    def aside(s,z): return I(z,s.side[:,0],s.side[:,1])
    def mid(s,z): return I(z,s.lean[:,0],s.lean[:,1])
    def at(s,u,z): P=super().at(u,z);P[...,0]+=s.aside(P[...,2]);P[...,1]+=s.mid(P[...,2]);return P
    def normal(s,u,z):
        n=super().normal(u,z);z=np.broadcast_to(np.asarray(z,float),n.shape[:-1]);d=(s.mid(z+.02)-s.mid(z-.02))/.04;g=(s.aside(z+.02)-s.aside(z-.02))/.04;n=n.copy();n[...,2]-=n[...,1]*d+n[...,0]*g;return nrm(n)
class Pic:
    """from the drawing to the place (u, z) on a body"""
    def __init__(s,T): s.T=T
    def __call__(s,x,y,off=0.):
        z=(GY-y)*MPP;u=np.radians(np.linspace(-130,130,2601))
        for _ in range(6):
            z=float(np.clip(z,s.T.t[0,0],s.T.t[-1,0]));P=s.T.on(u,np.full(len(u),z),np.full(len(u),off));see=s.T.normal(u,np.full(len(u),z))@CV>.0;q=px(P);i=(np.abs(q[:,0]-x)+(~see)*999).argmin();z+=(q[i,1]-y)*MPP/np.cos(_e)
        return np.array([u[i],z])
    def many(s,p,off=0.): return np.array([s(x,y,off) for x,y in p])
LEAN=[(.50,.012),(.75,.008),(.90,0),(1.0,-.004),(1.10,-.020),(1.20,-.044),(1.30,-.068),(1.40,-.092)]
def weight(P):
    x,z=np.abs(P[:,0]),P[:,2];Q=S.torsow(P);sh=.45*sm((x-.08)/.09)*sm((z-1.20)/.10);Q={k:v*(1-sh) for k,v in Q.items()};Q['LeftShoulder']=sh*(P[:,0]>0);Q['RightShoulder']=sh*(P[:,0]<0);n=.5*sm((z-1.32)/.06)*(1-sm((x-.09)/.05));Q={k:v*(1-n) for k,v in Q.items()};Q['Neck']=n;return Q
# ---------------------------------------------------------------- shirt: closed in front with buttons, its hem torn, as drawn
T=Bent([(.722,.196,.152,.150),(.80,.186,.146,.146),(.885,.170,.132,.134),(.930,.166,.128,.128),(1.00,.164,.126,.122),(1.10,.172,.128,.124),(1.20,.180,.126,.126),(1.27,.176,.112,.120),(1.315,.146,.092,.106),(1.345,.104,.074,.090),(1.365,.066,.058,.072)],LEAN,weight);PT=Pic(T)
def tear(u,seed,h,w=.05):
    """the torn edge: small teeth and a few deep notches; the same for a place each time"""
    r=np.random.default_rng(seed);u=np.asarray(u,float);k=np.arange(-4,4,w);t=r.uniform(-.35,1,len(k))*h;t[r.random(len(k))<.10]+=h*1.6;return I(u,k+r.uniform(-.3,.3,len(k))*w,t)
def shirt():
    n=40;t=np.linspace(-np.pi,np.pi,n,endpoint=False);zs=[.722,.765,.82,.885,.93,1.0,1.10,1.20,1.265,1.31,1.338,1.355];uv,F=K.grid(np.repeat(t[None],len(zs),0),zs,True)
    uv=np.array(uv);low=uv[:,1]<.74;uv[low,1]+=.012+tear(uv[low,0],5,.013,.13)+.030*np.exp(-((uv[low,0]-.10)/.07)**2)
    # deep V at the neck
    P=T.at(uv[:,0],uv[:,1]);v=(np.abs(uv[:,0])<1.2);uv[:,1]-=np.where(v,.085*np.clip(1-np.abs(uv[:,0])/.55,0,1)*sm((uv[:,1]-1.18)/.17),0)
    mu=float(PT(411,620)[0]);uv,F=K.cut(uv,F,lambda q:np.maximum(np.abs(q[:,0]-mu)-.8*np.clip(.862-q[:,1],0,1),q[:,1]-.862)+1e-9);uv=np.array(uv)
    p=K.shell(T,'shirt',uv,F,0.,-.004,C['shirt'],colin=C['shirtD']);shirt.made=(p,uv,[tuple(f) for f in F])
    L=[(0.0,z) for z in np.linspace(.87,1.262,8)];K.plate(T,'shirtline',[(u-.012/.15,z) for u,z in L],[(u-.022/.15,z) for u,z in L],.0004,.0010,[C['shirtD']])['A'][:]=0
    for x,y in((420,521),(413,470),(405,430)): c=PT(x,y);K.disc(T,'button',c,.0085,.0004,.004,'#2b2420',10)['S'].clear()
def legs():
    n=20;ce=lambda z:I(z,[.08,.30,.50,.78],[.118,.110,.100,.092]);wd=[(.70,.080,.094,.096),(.62,.078,.090,.088),(.56,.078,.086,.082),(.52,.079,.086,.076),(.487,.078,.083,.072),(.455,.069,.072,.074),(.42,.071,.067,.078),(.38,.0725,.066,.080),(.34,.0685,.064,.076),(.29,.061,.062,.068),(.245,.059,.063,.065),(.212,.0665,.070,.070),(.185,.0615,.064,.066),(.155,.067,.072,.073),(.128,.064,.069,.070),(.100,.070,.077,.078),(.078,.068,.074,.076)]
    rows=[(1.000,-.050,.140,.112,.106),(.955,-.050,.146,.114,.110),(.900,-.046,.156,.112,.116),(.860,-.022,.166,.110,.116),(.830,.004,.170,.108,.112),(.78,.012,.172,.104,.106)]+[(z,ce(z)-h,ce(z)+h,f,b) for z,h,f,b in wd]
    for s,x in(('Left',1),('Right',-1)):
        R=[];t=np.arange(n)*2*np.pi/n
        for i,(z,a,b,f,bk) in enumerate(rows):
            h=(b-a)/2;r=ring((x*(a+b)/2,.004,z),X,Y,h,h,f,bk,n,2.5 if z>.84 else 2.2);c=r.mean(0);g=.035*np.exp(-((z-.48)/.05)**2)+.055*np.exp(-((z-.16)/.07)**2);r=c+(r-c)*(1+g*np.sin(2*t*x+z*50+(x>0)*1.7))[:,None];r[:,2]+=.012*np.exp(-((z-.15)/.05)**2)*np.sin(2*t+x)+(.010*np.sin(3*t+x*2) if i==len(rows)-1 else 0);R.append(r)
        V,F=loft(R);z=V[:,2];k=sm((.490+.05-z)/.10);h=sm((z-.79)/.10);p=part('pilot','leg'+s,V,F,C['trouser'],{'Hips':h,s+'UpperLeg':(1-h)*(1-k),s+'LowerLeg':(1-h)*k});legs.made[s]=(p,n,len(rows))
        ph=np.tile(np.degrees(t),len(rows));ph=np.where(ph>180,ph-360,ph)*x;q=np.stack([ph,np.repeat([r[0] for r in rows],n)],1);Fq=[f for f in p['F'] if len(f)==4 and np.ptp(q[list(f),0])<100]
        def fold(poly,c='trouserD'): painted('fold',poly,V,q,Fq,p['W'],C[c],180.)
        # places as degrees from the front towards the outside, height. Folds of the knee, the shin and the pile over the shoe as drawn, more behind after them
        for y in((70,.575,26,.528,-24,.505),(66,.490,20,.492,-16,.468),(-66,.470,-30,.440,6,.442)): fold([(y[0],y[1]),(y[2],y[3]),(y[4],y[5]),(y[2],y[3]-.026),(y[0]-4,y[1]-.030)])
        for a,z0,w in((-62,.70,16),(66,.66,14)): fold([(a,z0+.13),(a+w*.5,z0),(a+w*.7,z0-.14),(a-w*.1,z0-.17),(a-w*.4,z0-.02)])
        for a,z0 in((40,.40),(-46,.36)): fold([(a,z0),(a+13,z0-.08),(a+10,z0-.17),(a-4,z0-.16),(a-3,z0-.07)])
        for a,b,z0 in((60,-10,.215),(-58,6,.185),(50,-25,.150),(-60,-5,.128)): fold([(a,z0+.014),((a+b)/2,z0+.004),(b,z0-.010),((a+b)/2,z0-.012),(a,z0-.006)])
        for a,b,z0 in((112,165,.505),(-112,-165,.485),(115,160,.19),(-110,-160,.16)): fold([(a,z0+.012),((a+b)/2,z0+.006),(b,z0-.012),((a+b)/2,z0-.012),(a,z0-.010)])
        for a,z0 in((120,.70),(-128,.66),(140,.36),(-135,.33)): fold([(a,z0+.13),(a+9,z0),(a+7,z0-.13),(a-6,z0-.13),(a-5,z0)])
        for a,b,c_,d in((-20,20,.60,.045),(20,16,.24,.03)): fold([(a-b,c_),(a-b*.3,c_+d),(a+b*.7,c_+d*.6),(a+b,c_-d*.4),(a,c_-d)],'mudD')
legs.made={};C['mudD']='#4b4136'
def painted(name,poly,V,q,F,Wt,col,scale=1.,lift=.0008): return paint(name,poly,V,q,F,Wt,col,scale,lift)
exec(open(os.path.join(HERE,'paint.py')).read())
def seat():
    R=[ring((0,.004,z),X,Y,w*1.06,w*1.06,f,b,8,2.6,np.pi/8) for z,w,f,b in((.775,.012,.070,.070),(.830,.040,.092,.094),(.920,.090,.100,.100))];V,F=loft(R);h=sm((V[:,2]-.775)/.10);part('pilot','seat',V,F,C['trouser'],{'Hips':h,'LeftUpperLeg':(1-h)/2,'RightUpperLeg':(1-h)/2})
def shoes():
    n=18
    for s,x in(('Left',1),('Right',-1)):
        a=J[s+'Foot'];fd=nrm(np.array([x*.20,-1,0]));sd=np.array([-fd[1],fd[0],0])
        q=[(.004,.170,4,.0420,.0440,.0470),(.004,.148,6,.0440,.0470,.0490),(.006,.124,16,.0440,.0500,.0530),(.016,.100,38,.0435,.0510,.0900),(.044,.076,62,.0460,.0450,.0740),(.080,.060,77,.0490,.0380,.0460),(.118,.050,84,.0500,.0310,.0370),(.152,.043,88,.0480,.0260,.0310),(.182,.038,92,.0400,.0210,.0260),(.202,.034,95,.0240,.0130,.0190)];R=[]
        for f,h,t,w,fr,bk in q: t=np.radians(t);d=fd*np.cos(t)+Z*np.sin(t);R.append(ring(np.array([a[0],a[1],0])+fd*f*.95+Z*h,sd,-d,w,w,fr,bk,n,2.3))
        R=np.array(R);R[...,2]=np.maximum(R[...,2],.018);V,F=loft(R);O=np.array([a[0],a[1],0]);g=(V-O)@fd;k=sm((.150-V[:,2]+.02)/.05);toe=sm((g-.110)/.05)*(V[:,2]<.12);Wt={s+'LowerLeg':1-k,s+'Foot':k*(1-toe),s+'Toes':k*toe};part('pilot','shoe'+s,V,F,C['shoe'],Wt)
        n2=22;t=np.linspace(0,2*np.pi,n2,endpoint=False);out=[]
        for u in t: c,sn=-np.cos(u),np.sin(u);ex=I(c,[-.2,.3],[.80,1.]);L=.138 if c>0 else .106;w=.0440+.0075*np.clip(c,0,1)-.0090*np.exp(-((c+.15)/.3)**2);out.append(O+fd*(.058+L*np.sign(c)*abs(c)**ex)+sd*(w*np.sign(sn)*abs(sn)**ex))
        out=np.array(out);g=(out-O)@fd;lo=out+Z*(.014*sm((g-.018)/.010)*sm((.080-g)/.05))[:,None];V,F=loft([lo,out+Z*.019,out-(out-out.mean(0))*.05+Z*.022]);g=(V-O)@fd;toe=sm((g-.110)/.05);part('pilot','sole'+s,V,F,C['sole'],{s+'Foot':1-toe,s+'Toes':toe},S=rowedges(0,n2)+rowedges(1,n2))
        # laces: four rungs and a bow over the instep, seam of the toe cap
        VV=np.array(R);top=lambda f:np.array([I(f,[r.mean(0)@fd-O@fd for r in VV],[r[r[:,2].argmax()][k_] for r in VV]) for k_ in range(3)])
        for f in(.030,.046,.062,.078):
            c=top(f);w=.017;P=np.array([c+sd*w*q_+Z*(-.0050*abs(q_)**2+.0012)+fd*.004*q_ for q_ in(-1,-.5,0,.5,1)]);tube('lace',P,.0023,3,C['shoeD'],{s+'Foot':1.})
        c=top(.022)+Z*.003
        for q_ in(1,-1): P=np.array([c,c+sd*q_*.016+Z*.004+fd*.006,c+sd*q_*.027-Z*.006+fd*.012,c+sd*q_*.018-Z*.004+fd*.018,c+fd*.003]);tube('lace',P,.0024,3,C['shoeD'],{s+'Foot':1.})
def tube(name,P,r,k,col,W_,flat=1.,up=None,obj='pilot'):
    P=np.asarray(P,float);n=len(P);r=np.broadcast_to(r,n);t=nrm(np.gradient(P,axis=0));u=np.array(up if up is not None else [0,0,1.]);u=np.broadcast_to(u,P.shape);u=u-t*(u*t).sum(1,keepdims=True);bad=np.linalg.norm(u,axis=1)<.1;u=np.where(bad[:,None],np.cross(t,[1.,0,0]),u);u=nrm(u);w=np.cross(t,u);a=np.arange(k)*2*np.pi/k;V=np.concatenate([P[i]+r[i]*(np.cos(a)[:,None]*u[i]*flat+np.sin(a)[:,None]*w[i]) for i in range(n)]);F=[(i*k+j,i*k+(j+1)%k,(i+1)*k+(j+1)%k,(i+1)*k+j) for i in range(n-1) for j in range(k)]+[tuple(range(k))[::-1],tuple((n-1)*k+j for j in range(k))];v=0
    for f in F:
        q=V[list(f)]
        for i in range(1,len(q)-1): v+=q[0]@np.cross(q[i],q[i+1])
    F=F if v>0 else [f[::-1] for f in F];return part(obj,name,V,F,col,W_(V) if callable(W_) else {k_:np.full(len(V),float(v_)) for k_,v_ in W_.items()})
# ---------------------------------------------------------------- the long green coat without sleeves, open in front
def cweight(P): return weight(P)
CT=Bent([(.535,.292,.190,.200),(.62,.272,.180,.190),(.75,.245,.170,.176),(.88,.212,.153,.160),(.95,.200,.146,.150),(1.05,.194,.143,.143),(1.15,.198,.143,.145),(1.23,.202,.136,.145),(1.285,.186,.116,.136),(1.325,.150,.098,.118),(1.350,.112,.082,.098)],LEAN,cweight);PC=Pic(CT)
CE={-1:PC.many([(378,372),(362,420),(354,470),(352,520),(346,600),(332,680),(316,762)]),1:PC.many([(428,385),(448,425),(462,480),(474,535),(487,600),(500,690),(513,771)])}
def cedge(z,s): q=CE[s][::-1];return I(z,q[:,1],q[:,0])
def coat():
    n=46;t=np.linspace(-np.pi,np.pi,n,endpoint=False);zs=[.535,.585,.65,.73,.81,.88,.95,1.03,1.11,1.18,1.24,1.285,1.318,1.342];uv,F=K.grid(np.repeat(t[None],len(zs),0),zs,True);uv=np.array(uv);low=uv[:,1]<.55;uv[low,1]+=tear(uv[low,0],9,.011,.16)
    wr=lambda u:(u+np.pi)%(2*np.pi)-np.pi
    F=[f for f in F if np.ptp(uv[f,0])<3]+[f for f in F if np.ptp(uv[f,0])>=3];uv2=uv
    g=lambda q:np.where(q[:,0]<-2.9,.3,np.maximum(cedge(q[:,1],-1)-q[:,0],q[:,0]-cedge(q[:,1],1)))
    # the ring is closed behind, so the seam of the angles is shifted there
    k=len(uv);dup={i:None for i in range(k) if uv[i,0]<-np.pi+1e-6};pts=list(uv)
    for i in dup: dup[i]=len(pts);pts.append([np.pi,uv[i,1]])
    F=[[dup[v] if np.ptp(uv[f,0])>3 and v in dup else v for v in f] for f in F];uv,F=K.cut(np.array(pts),F,g)
    key={};m=[]
    for i,(u,z) in enumerate(uv): h=(round(float(np.cos(u)),5),round(float(np.sin(u)),5),round(float(z),5)) if abs(abs(u)-np.pi)<1e-4 else i;m.append(key.setdefault(h,len(key)))
    use=[0]*len(key)
    for i,a in enumerate(m): use[a]=i
    rip=lambda P,q:.010*sm((.90-q[:,1])/.35)*np.sin(q[:,0]*7+1.0)*(np.abs(wr(q[:,0]))>.9);p=K.shell(CT,'coat',uv[use],[[m[v] for v in f] for f in F],lambda P,q:.003+rip(P,q),lambda P,q:-.002+rip(P,q),C['coat'],colin=C['inside']);coat.made=(p,uv[use],[tuple(m[v] for v in f) for f in F])
    for s in(1,-1):
        zs_=np.linspace(.575,1.20,9);d=.115*s;L=[(cedge(z,s)+d,z) for z in zs_];R=[(cedge(z,s)+d+.012*s,z) for z in zs_];K.plate(CT,'coatline',(R if s>0 else L),(L if s>0 else R),.0034,.0010,[C['coatD']])['A'][:]=0
    for x,y in((343,550),(332,602)): c=PC(x,y);K.disc(CT,'button',c,.0100,.0034,.0045,C['brass'],8)['S'].clear()
    for x,y in((503,617),(517,665)): c=PC(x,y);K.plate(CT,'hole',[(c[0]-.045,c[1]+.0012),(c[0]+.045,c[1]+.0012)],[(c[0]-.045,c[1]-.0012),(c[0]+.045,c[1]-.0012)],.0034,.0010,[C['ink']])['A'][:]=0
def on(made,name,poly,col,sc=5.,lift=.0008):
    lift=.0015 if col in('mudG','coatM') else .0012 if col=='cloakL' else lift
    p,uv,F=made;n=len(uv);poly=np.asarray(poly,float);u=np.array(uv[:,0]);
    if np.abs(poly[:,0]).max()>2.6: u=np.where(u*np.sign(poly[:,0].mean())<-.3,u+2*np.pi*np.sign(poly[:,0].mean()),u)
    q=np.stack([u,uv[:,1]],1);return paint(name,poly,p['V'][:n],q,[f for f in F if np.ptp(q[list(f),0])<1.2],{k:v[:n] for k,v in p['W'].items()},C.get(col,col),sc,lift)
def strips(L,R): return np.vstack([np.array(L,float),np.array(R,float)[::-1]])
def coatfolds():
    f=lambda L,R,c='coatD':on(coat.made,'fold',strips(PC.many(L),PC.many(R)),c)
    f([(535,470),(545,540),(552,620),(556,700),(553,768)],[(560,470),(572,540),(585,620),(590,700),(588,755)]);f([(490,480),(500,530),(512,570)],[(500,480),(514,530),(518,572)]);f([(322,700),(312,735),(304,756)],[(330,690),(326,735),(314,760)])
    f([(520,730),(540,722),(565,735),(590,738)],[(520,768),(540,765),(565,762),(590,752)],'coatM');f([(300,690),(318,680)],[(296,715),(312,712)],'coatM')
    for x in(1,-1):
        for u,w,z0 in((1.9,.10,.98),(2.5,.12,.93),(3.05,.07,.99)): on(coat.made,'fold',np.array([(u,z0),(u+w,.76),(u+w*1.2,.56),(u-w*.6,.56),(u-w*.4,.76)])*[x,1],'coatD')
C['coatM']='#6b643f'
def belt():
    n=36;r=np.linspace(0,2*np.pi,n,endpoint=False);uv,F=K.grid(np.repeat(r[None],2,0),[.8865,.9255],True);K.shell(T,'belt',uv,F,.0055,.0005,C['leatherD'])
    c=PT(407,552);S.buckle(T.on(*c,.0095),T.normal(*c),Z,.046,.046,{'Hips':1.},col='brass',t=.0038);u=c[0];K.plate(T,'prong',[(u-.02,c[1]+.0025),(u+.16,c[1]+.0025)],[(u-.02,c[1]-.0025),(u+.16,c[1]-.0025)],.0085,.004,[C['brass']])
def slab(name,P,N_,th,col,W_,edge=None,obj='pilot'):
    """a grid of places (rows, columns, 3) as a closed sheet with thickness"""
    P=np.asarray(P,float);m,k=P.shape[:2];Q=P.reshape(-1,3);Nn=np.broadcast_to(N_,Q.shape);V=np.vstack([Q+Nn*th,Q]);o=m*k;F=[(i*k+j,i*k+j+1,(i+1)*k+j+1,(i+1)*k+j) for i in range(m-1) for j in range(k-1)];g=np.cross(V[F[0][1]]-V[F[0][0]],V[F[0][2]]-V[F[0][0]])@Nn[0];F=F if g>0 else [f[::-1] for f in F];s={e for f in F for e in zip(f,f[1:]+f[:1])};B=[e for e in s if (e[1],e[0]) not in s];c=col if isinstance(col,list) else [col]*len(F)
    return part(obj,name,V,F+[tuple(i+o for i in f[::-1]) for f in F]+[(b,a,a+o,b+o) for a,b in B],c+c+[edge or c[0]]*len(B),{a:np.full(2*o,float(b)) for a,b in W_.items()},S=[e for a,b in B for e in((a,b),(a+o,b+o))])
def bag(c,n_,up,w,h,d,col,colD,W_,flap=.5,button=True,round_=2.8,lean=0.):
    """a pouch with a flap; c: the middle of its back, n_: away from the body"""
    n_=nrm(np.asarray(n_,float));up=np.asarray(up,float);up=nrm(up-n_*(up@n_));r=np.cross(up,n_);R=[]
    for q,sw,sd in((-.5,.50,.35),(-.47,.80,.75),(-.36,.97,1.05),(0,1.0,1.0),(.30,.95,.80),(.47,.93,.62),(.5,.86,.45)): R.append(ring(c+up*q*h+n_*(d*.5),r,n_,w/2*sw,w/2*sw,d/2*sd,d/2*sd,10,round_))
    V,F=loft(R);part('pilot','bag',V,F,col,{a:np.full(len(V),float(b)) for a,b in W_.items()})
    if flap:
        rows=[];t=np.linspace(-1,1,7)
        for q in(0,.18,.42,.72,1.):
            z=.515-flap*q*(1-.32*np.abs(t)**2.2*sm(q));y=I(q,[0,.18,.42,1],[.18,.86,1.02,1.06])*d+.001;rows.append(np.stack([c+r*(a*w*.495)+up*(zz*h)+n_*(y-.10*d*abs(a)**3) for a,zz in zip(t,z)]))
        slab('flap',np.array(rows),n_*.8+up*.2,.0035,colD,W_)
        if button:
            b=c+up*(.515-flap*.80)*h+n_*(1.06*d+.004);V,F=loft([ring(b+n_*e,r,up,g,g,g,g,6,2) for e,g in((-.003,.0075),(.002,.0072),(.0038,.0040))]);part('pilot','button',V,F,C['brass'],{a:np.full(len(V),float(b_)) for a,b_ in W_.items()})
    return r,up,n_
def card(c,r,up,w,h,W_,col='paper',th=.0012,marks=None,obj='pilot',name='letter'):
    n_=np.cross(r,up);P=np.array([[c+r*a*w/2+up*b*h/2 for a in(-1,1)] for b in(-1,1)]);slab(name,P,n_,th,C[col],W_,obj=obj)
    if marks=='envelope':
        for s in(1,-1):
            for a,b in(((-.5,.5),(0,-.06)),((.5,.5),(0,-.06)),((-.5,-.5),(-.10,.03)),((.5,-.5),(.10,.03))):
                a,b=np.array(a)*[w,h]*.97,np.array(b)*[w,h];d=nrm(b-a);e=np.array([-d[1],d[0]])*.0007;q=np.array([[a-e,a+e],[b-e,b+e]]);X_=np.array([[c+r*v[0]+up*v[1]+n_*((th+.0004) if s>0 else -.0004) for v in l] for l in q]);sheet('mark',X_,n_*s,C['paperL'],W_,obj)
C['paperL']='#7a6845'
def sheet(name,P,n_,col,W_,obj='pilot'):
    """a painted place of its own: open, no ink"""
    P=np.asarray(P,float);m,k=P.shape[:2];V=P.reshape(-1,3);F=[(i*k+j,i*k+j+1,(i+1)*k+j+1,(i+1)*k+j) for i in range(m-1) for j in range(k-1)];g=np.cross(V[F[0][1]]-V[F[0][0]],V[F[0][2]]-V[F[0][0]])@n_;F=F if g>0 else [f[::-1] for f in F];return part(obj,name,V,F,col,{a:np.full(len(V),float(b)) for a,b in W_.items()},A=np.zeros(len(V)),NV=np.broadcast_to(n_,V.shape).copy())
def address(c,r,up,n_,w,h,W_):
    """the written side: a name whose third letter he has corrected in red, and one line under it"""
    for a,b,wd,ht,col in((.26,.30,.055,.075,'paperL'),(.17,.30,.050,.060,'paperL'),(.08,.31,.060,.105,'wax'),(-.02,.30,.050,.065,'paperL'),(-.11,.30,.055,.060,'paperL'),(-.20,.30,.045,.075,'paperL'),(.03,.14,.42,.018,'paperL')):
        q=c+r*a*w+up*b*h-n_*.0005;sheet('mark',np.array([[q+r*x*wd*w/2+up*y*ht*h/2 for x in(-1,1)] for y in(-1,1)]),-n_,C[col],W_)
def letters(c,r,up,n_,w,h,W_,k=5,seed=1,seal=None):
    g=np.random.default_rng(seed)
    for i in range(k):
        t=(i/(k-1)-.5) if k>1 else 0;a=np.radians(-t*34+g.uniform(-5,5));r2=r*np.cos(a)+up*np.sin(a);u2=np.cross(n_,r2);o_=c+r*t*w*.55+n_*(i*.0042-.008)+up*g.uniform(-.1,.08)*h;w_=w*g.uniform(.62,.75)
        if i==0 and k>4: address(o_,r2,u2,n_,w_,h,W_)      # only on the two full pockets
        card(o_,r2,u2,w_,h,W_,'paper' if i%2 else 'paperD',marks='envelope' if i==k-1 else None)
        if i==k-1: letters.last=(c+r*t*w*.55+n_*(i*.0042-.008)+n_*.0016,r2,u2)
def bags():
    # pouch on the belt, before his right hip
    c=PC(366,577);H={'Hips':1.};bag(T.on(c[0],.872,.006),T.normal(c[0],.872)*[1,1,0],Z,.062,.092,.036,C['leather'],C['leatherL'],H)
    # letters at his right hip, on the coat
    c=PC(302,650);p=CT.on(c[0],c[1],.004);n_=nrm(CT.normal(*c)*[1,1,0])+CV*[.7,.7,0];r,u,n_=bag(p,n_,Z,.085,.150,.050,C['leather'],C['leatherD'],H,flap=0);letters(p+u*.104+n_*.022,r,u,n_,.080,.070,H,4,3)
    # the large bag at his left hip, hung on the strap across his chest
    p=at3(578,648,.05);u0=PC(560,640);u0=PC(560,655);p=CT.on(u0[0],u0[1],.004);n_=nrm(CT.normal(*u0)*[1,1,0]+CV*[.5,.5,0]);r,u,n_=bag(p,n_,Z,.165,.165,.070,C['leather'],C['leatherL'],H,flap=.40,round_=2.3);letters(p+u*.108+n_*.030,r,u,n_,.125,.085,H,5,5);bags.big=(p,r,u,n_)
    for a0,a1,b0,b1 in((-.10,-.16,-.02,-.40),(.16,.22,-.06,-.42)):
        t=np.linspace(0,1,5);c_=[p+r*(a0+(a1-a0)*v+.02*np.sin(3*v))*.165+u*(b0+(b1-b0)*v)*.165+n_*(I(b0+(b1-b0)*v,[-.47,-.36,0,.3],[.88,1.03,1.0,.92])*.070+.0016) for v in t];sheet('mark',np.array([[q-r*.0035*w,q+r*.0035*w] for q,w in zip(c_,(.2,.8,1.,.8,.2))]),n_,C['leatherD'],H)
    q,r2,u2=letters.last
    for a,b in((-1,.5),(1,.5),(-.6,-1),(.6,-1)): e=r2*a*.012+u2*b*.010-u2*.012;sheet('mark',np.array([[q-u2*.012-r2*.0012,q-u2*.012+r2*.0012],[q+e-r2*.0012,q+e+r2*.0012]]) if abs(b)==1 else np.array([[q-u2*.012-u2*.0012,q-u2*.012+u2*.0012],[q+e-u2*.0012,q+e+u2*.0012]]),n_,C['wax'],H)
    # its strap: over the right shoulder, across the chest, over the coat to the bag
    S_=[(1.318,-.95),(1.28,-.72),(1.235,-.50),(1.19,-.30),(1.13,-.06),(1.06,.18),(.99,.42),(.92,.64),(.86,.80)];q=PC.many([(381,386),(400,412),(424,440),(452,474),(480,512),(505,552),(524,592)]);P=[(-1.05,1.312),(-.80,1.285)]+[(a,b) for a,b in q]+[(q[-1][0]+.03,q[-1][1]-.020)];P=np.array(P);d=np.gradient(P,axis=0)*[.19,1];d=nrm(d);e=np.stack([-d[:,1]/.19,d[:,0]],1)*.0135;K.plate(CT,'strap',P+e,P-e,.0045,.0040,[C['leatherD'],C['leather'],C['leather'],C['leatherD']],ws=(1,5,5,1))
# ---------------------------------------------------------------- arms
def arm(s): a,b,c=J[s+'UpperArm'],J[s+'LowerArm'],J[s+'Hand'];return a,b,c,np.linalg.norm(b-a),np.linalg.norm(c-b),nrm(b-a),nrm(c-b)
def frame_at(s,q):
    x=1 if s=='Left' else -1;a,b,c,L1,L2,d1,d2=arm(s);k=sm((q-L1+.04)/.08);p=a+d1*min(q,L1)+d2*max(q-L1,0);d=nrm(d1*(1-k)+d2*k);out=nrm(np.cross(d,Y)*x*-1);out=out if out[2]>0 else -out;fr=np.cross(d,out);fr=fr if fr[1]<0 else -fr;return p,d,out,fr
def arms():
    n=18;t=np.arange(n)*2*np.pi/n
    for s,x in(('Left',1),('Right',-1)):
        a,b,c,L1,L2,d1,d2=arm(s);E=L1+L2
        def cr(q,r,k=1.): p,d,o,f=frame_at(s,q);return p+np.outer(np.cos(t)*r*k,o)+np.outer(np.sin(t)*r,f)
        def go(name,rows,col,cap=(1,1),wrk=None):
            R=np.array([cr(*r) for r in rows])
            if wrk is not None: R=np.array([R[i].mean(0)+(R[i]-R[i].mean(0))*(1+wrk(rows[i][0],t))[:,None] for i in range(len(R))])
            V,F=loft(R,cap=cap);g=np.repeat([r[0] for r in rows],n);k=sm((g-L1+.055)/.11);h=.40*sm((.06-g)/.09);return part('pilot',name+s,V,F,col,{s+'UpperArm':(1-k)*(1-h),s+'LowerArm':k,s+'Shoulder':(1-k)*h}),R,rows
        w=lambda q,t:.055*np.exp(-((q-L1)/.05)**2)*np.sin(3*t+q*60)+.030*np.sin(2*t+q*75)*sm((q-.10)/.05)
        p,R,rows=go('sleeve',[(-.040,.022),(-.030,.038),(-.010,.046),(.03,.0510),(.08,.0560),(.13,.060),(.17,.0585),(.205,.0595),(.235,.0580),(.262,.0605),(L1,.0625),(.318,.0600),(.345,.0585),(.375,.0555),(.405,.0530),(.440,.0480)],C['shirt'],wrk=w)
        q=np.stack([np.tile(np.arange(n)*20.,len(rows)),np.repeat(np.arange(len(rows))*20.,n)],1);bk=[f for f in p['F'] if len(f)==4 and np.ptp(q[list(f),0])<100]
        def fo(L): paint('fold',np.array(L,float)*[1,20],p['V'],q,bk,p['W'],C['shirtD'])
        for L in([(20,8.2),(60,9.0),(105,9.4),(66,9.8),(30,9.3)],[(35,10.9),(80,10.5),(120,11.0),(84,11.4),(40,11.6)],[(60,5.2),(95,6.2),(110,7.8),(85,7.0),(66,6.2)],[(205,9.4),(250,9.0),(300,9.8),(255,10.0),(212,10.2)],[(215,11.3),(260,11.8),(305,11.4),(262,12.4),(220,12.2)],[(240,4.8),(262,6.3),(258,8.0),(244,6.6)]): fo(L)
        go('cuff',[(E-.130,.0450),(E-.128,.0560),(E-.118,.0590),(E-.095,.0600),(E-.072,.0590),(E-.062,.0560),(E-.064,.0440),(E-.100,.0400)],C['cuff'],wrk=lambda q,t:.025*np.sin(3*t+q*40));p=S.parts[-1];q=np.stack([np.tile(np.arange(n)*20.,8),np.repeat(np.arange(8)*20.,n)],1);bk=[f for f in p['F'] if len(f)==4 and np.ptp(q[list(f),0])<100]
        for L in([(30,2.2),(70,2.9),(100,4.1),(62,3.6)],[(120,1.9),(150,2.6),(172,3.9),(140,3.2)],[(215,2.2),(255,3.0),(285,4.0),(250,3.6)]): paint('fold',np.array(L)*[1,20.],p['V'],q,bk,p['W'],C['cuffD'])
        go('forearm',[(E-.100,.0375,.95),(E-.070,.0355,.90),(E-.040,.0310,.86),(E-.015,.0275,.80),(E+.002,.0262,.76),(E+.014,.0240,.72)],C['skin'])
def hands():
    """an old man's bare hands: long fingers one by one, with thick joints, nails, and the sinews on the back"""
    for s,x in(('Left',1),('Right',-1)):
        h=J[s+'Hand'];k1=J[s+'Fingers1'];d=nrm(k1-h);pn=nrm(np.cross(d,Y));pn=pn if pn[2]<0 else -pn;pn=nrm(pn-d*(pn@d));fr=nrm(np.cross(pn,d));fr=fr if fr[1]<0 else -fr;K1=np.linalg.norm(k1-h);K2=np.linalg.norm(J[s+'Fingers2']-k1);R=[]
        for q,o,w,t in((-.034,0,.0262,.0205),(-.006,0,.0270,.0195),(.018,.001,.0330,.0190),(.050,.002,.0410,.0180),(.082,.001,.0430,.0160),(.100,0,.0420,.0135),(.110,0,.0370,.0085)): R.append(ring(h+d*q+fr*o,fr,pn,w,w,t,t,14,2.5))
        V,F=loft(np.array(R));b=.35*sm((.005-((V-h)@d))/.02);part('pilot','palm'+s,V,F,C['skin'],{s+'LowerArm':b,s+'Hand':1-b});BK={s+'Hand':1.}
        for o in(.026,.009,-.008,-.025):      # sinews
            P=[h+d*q+fr*(o*k)-pn*(I(q,[.018,.050,.082,.100],[.0190,.0180,.0160,.0135])*(1-abs(o*k/.042)**2.5)**.4+.0008) for q,k in((.040,.72),(.062,.90),(.085,1.))];e=fr*.0011;sheet('mark',np.array([[p-e*w,p+e*w] for p,w in zip(P,(.3,1.,.5))]),-pn,'#b58665',BK)
        for i,(o,L,r) in enumerate(((.0325,.089,.0096),(.0110,.100,.0098),(-.0108,.094,.0094),(-.0318,.076,.0085))):
            f=nrm(d+fr*o*3.2);b=h+d*(.096-abs(i-1.2)*.004)+fr*o;c=nrm(fr-f*(fr@f));j2=K1+K2-.096;rw=[(-.014,1.0),(.004,1.12),(.020,.90),(j2-.006,.98),(j2+.004,1.02),(j2+.013,.86),(L*.80,.88),(L*.92,.72),(L,.36)];R=[ring(b+f*q-pn*(.0012 if abs(q-j2)<.007 or q==.004 else 0),c,pn,r*k,r*k,r*k*.96,r*k*.96,7,2) for q,k in rw];V,F=loft(np.array(R));g=(V-b)@f;f1=sm((g+.010)/.016);f2=sm((g-j2+.007)/.014);part('pilot','finger',V,F,C['skin'],{s+'Hand':1-f1,s+'Fingers1':f1*(1-f2),s+'Fingers2':f1*f2})
            n_=nrm(-pn+f*.12);P=np.array([[b+f*q+c*a*r*wd-pn*(r*k*.96+.0006) for a in(-1,1)] for q,wd,k in((L*.74,.50,.88),(L*.86,.55,.80),(L*.95,.38,.55))]);sheet('mark',P,n_,'#f1d3b4',{s+'Fingers2':1.});P=np.array([[b+f*q+c*a*r*.55-pn*(r*.88*.96+.0008) for a in(-1,1)] for q in(L*.725,L*.745)]);sheet('mark',P,n_,'#9c6f52',{s+'Fingers2':1.})
            P=np.array([[b+f*q+c*a*r*.62-pn*(r*1.01+.0008) for a in(-1,1)] for q in(j2-.0006,j2+.0009)]);sheet('mark',P,-pn,'#b58665',{s+'Fingers1':.5,s+'Fingers2':.5})
        a,b=J[s+'Thumb1'],J[s+'Thumb2'];dt=nrm(b-a);L=np.linalg.norm(b-a);u=nrm(np.cross(dt,pn));V,F=loft(np.array([ring(a+dt*q,u,np.cross(dt,u),r,r,r*.95,r*.95,8,2) for q,r in((-.026,.0150),(.000,.0142),(.022,.0118),(L-.004,.0118),(L+.008,.0120),(L+.022,.0108),(L+.032,.0080),(L+.038,.0040))]));g=(V-a)@dt;f1=sm((g+.012)/.02);f2=sm((g-L+.008)/.016);part('pilot','thumb'+s,V,F,C['skin'],{s+'Hand':1-f1,s+'Thumb1':f1*(1-f2),s+'Thumb2':f1*f2})
# ---------------------------------------------------------------- the cloak: one cloth from the neck to the torn hem, thrown open over the arms
def kweight(P):
    Q=weight(P);x,z=np.abs(P[:,0]),P[:,2];g=.35*sm((x-.17)/.10)*sm((z-1.08)/.12);Q={k:v*(1-g) for k,v in Q.items()};Q['LeftUpperArm']=g*(P[:,0]>0);Q['RightUpperArm']=g*(P[:,0]<0);return {k:v for k,v in Q.items()}
CK=Bent([(.25,.425,.230,.300),(.40,.418,.222,.285),(.60,.398,.212,.258),(.80,.380,.208,.236),(.95,.370,.206,.222),(1.05,.366,.206,.212),(1.12,.362,.200,.212),(1.20,.350,.172,.204),(1.265,.336,.158,.202),(1.315,.300,.142,.186),(1.355,.222,.116,.156),(1.385,.095,.090,.112)],[(.25,.050),(.50,.035),(.75,.020),(.90,.010),(1.0,.002),(1.10,-.016),(1.20,-.042),(1.30,-.066),(1.40,-.090)],kweight,2.25,((1.0,0),(1.20,.022),(1.30,.036),(1.40,.030)));PK=Pic(CK)
KE={-1:PK.many([(377,349),(368,372),(348,392),(318,416),(290,434),(268,455),(253,500),(247,560),(253,640),(262,740),(272,840),(279,917)]),1:PK.many([(420,350),(432,372),(452,398),(475,422),(505,444),(548,455),(600,466),(626,500),(631,560),(632,640),(626,760),(614,860),(605,925)])}
def kedge(z,s): q=KE[s][::-1];z_=np.maximum.accumulate(q[:,1]);u=I(z,z_,q[:,0]);t=I(z,[1.262,1.30,1.343,1.373],[0,.36,.56,1.1]);return np.where(z>1.262,s*np.maximum(s*u,t),u)
_hl,_hr=PK.many([(279,917),(262,893),(241,872),(222,840)]),PK.many([(605,925),(622,903),(642,884),(670,862),(694,828)]);_h=np.vstack([[-3.142,.452],[-2.6,.455],[-2.05,.445],_hl[::-1],[_hl[0,0]+.4,_hl[0,1]-.02],[_hr[0,0]-.4,_hr[0,1]-.02],_hr,[2.1,.440],[2.6,.455],[3.142,.452]]);_h=_h[np.argsort(_h[:,0])]
def hemline(u): return I(u,_h[:,0],_h[:,1])
def ripple(u,z):
    """the long folds: they start under the shoulders and are deepest at the hem"""
    a=np.asarray(u,float);k=sm((1.18-np.asarray(z,float))/.75);o=0.
    for c,w,h in((1.18,.10,.020),(1.50,.13,.028),(1.95,.15,.030),(2.42,.14,.026),(2.85,.13,.030),(-1.15,.10,.022),(-1.52,.14,.030),(-2.02,.15,.026),(-2.48,.15,.031),(-2.92,.13,.024)): o=o+h*np.exp(-((a-c-.05*np.sin(np.asarray(z)*7+c))/w)**2)
    return k*(o-.012)
def cloak():
    n=66;t=np.linspace(-np.pi,np.pi,n+1);v=np.r_[0,.03,.09,.17,.26,.35,.44,.53,.62,.70,.77,.83,.88,.925,.965,1.];uv=np.array([(u,z) for q in v for u,z in zip(t,(lambda h:h+(1.372-h)*q)(hemline(t)))]);k=n+1;F=[[i*k+j,i*k+j+1,(i+1)*k+j+1,(i+1)*k+j] for i in range(len(v)-1) for j in range(n)]
    low=np.arange(len(uv))<k;d=tear(uv[:,0],23,.022,.105)+.055*np.exp(-((uv[:,0]+3.0)/.035)**2)+.05*np.exp(-((uv[:,0]-1.95)/.03)**2)+.045*np.exp(-((uv[:,0]+1.62)/.03)**2)+.04*np.exp(-((uv[:,0]-1.28)/.03)**2);d[k-1]=d[0];uv[low,1]+=d[low]
    g=lambda q:np.where(np.abs(q[:,0])>2.6,.3,np.maximum(kedge(q[:,1],-1)-q[:,0],q[:,0]-kedge(q[:,1],1)));uv,F=K.cut(uv,F,g);key={};m=[]
    for i,(u,z) in enumerate(uv): m.append(key.setdefault(('b',round(float(z),5)) if abs(abs(u)-np.pi)<1e-4 else i,len(key)))
    F=[(f[0],f[i],f[i+1]) for f in F for i in range(1,len(f)-1)];F=[f for f in F if len({m[a] for a in f})==3];use=[0]*len(key)
    for i,a in enumerate(m): use[a]=i
    q=uv[use];r=ripple(q[:,0],q[:,1]);p=K.shell(CK,'cloak',q,[[m[a] for a in f] for f in F],r+.004,r-.003,C['cloak'],colin=C['inside']);cloak.made=(p,q,[tuple(m[a] for a in f) for f in F])
    # light band along both front edges, as drawn
def cloakfolds():
    f=lambda L,R,c='fold':on(cloak.made,'fold',strips(PK.many(L),PK.many(R)),c)
    f([(368,378),(340,396),(305,408),(280,412)],[(366,385),(338,406),(302,420),(278,422)]);f([(372,366),(345,370),(318,364),(302,352)],[(372,372),(343,379),(316,374),(302,358)])
    f([(272,440),(262,520),(262,640),(258,740),(252,835)],[(262,452),(252,520),(250,640),(244,740),(238,850)],'fold');f([(262,540),(268,640),(276,740),(282,820)],[(258,560),(260,660),(266,760),(274,850)],'cloakD')
    f([(430,366),(460,392),(500,418),(545,432)],[(430,373),(458,402),(498,429),(545,440)]);f([(432,358),(470,366),(510,372),(545,368)],[(432,363),(470,374),(512,381),(546,375)])
    def g(L,w,c='fold'): q=PK.many(L);k=np.linspace(0,1,len(q));return on(cloak.made,'fold',strips(q,np.c_[q[:,0]+w*(.25+.75*k),q[:,1]]),c)
    g([(640,480),(646,560),(650,680),(656,790),(660,838)],.16);g([(630,620),(632,700),(626,800),(620,880)],.07)
    # lights
    f([(300,322),(284,355),(272,395)],[(306,324),(292,356),(281,396)],'cloakL');f([(248,520),(246,620),(240,720),(232,800)],[(252,520),(250,620),(245,720),(238,800)],'cloakL');f([(560,460),(600,462),(625,482)],[(560,455.5),(602,455),(629,478)],'cloakL')
    # earth at the hem
    f([(236,800),(238,840),(262,892)],[(256,790),(262,850),(272,900)],'mudG');f([(612,850),(640,820),(676,790)],[(612,905),(645,868),(686,835)],'mudG')
    # behind: my own reading, in the troughs between the long folds
    for c,w,z0 in((1.72,.09,1.02),(2.20,.09,1.05),(2.64,.08,.98),(3.06,.075,1.02),(-1.76,.09,1.00),(-2.26,.09,1.04),(-2.71,.08,.99)):
        z=np.array([z0,z0-.22,z0-.42,z0-.58]);on(cloak.made,'fold',strips(np.c_[c+np.array([0,.4,.8,1.])*w+.03*np.sin(z*7),z],np.c_[c-np.array([0,.5,.8,1.])*w+.03*np.sin(z*7),z]),'fold')
    for s in(1,-1):
        for L in([(1.55,1.20),(2.0,1.165),(2.5,1.150),(2.0,1.145),(1.57,1.175)],[(1.9,1.28),(2.3,1.235),(2.8,1.215),(2.35,1.215),(1.95,1.255)],[(2.2,1.09),(2.6,1.075),(3.0,1.075),(2.6,1.055),(2.2,1.070)]): on(cloak.made,'fold',np.array(L)*[s,1],'fold')
C.update(cloakD='#434730',mudG='#776a40')
# ---------------------------------------------------------------- hood bunched round the neck, over the shoulders
import fhead as VH
def cowl():
    m=29;R=[];W_=[];tt=np.linspace(-1,1,m);L=np.concatenate([VH.HNK[:-1]*[-1,1,1],[VH.HNK[-1]],VH.HNK[-2::-1]])
    ip=VH.along(L,np.linspace(0,1,m))+HEAD;ab=np.abs(tt);zo=I(ab,[0,.25,.55,.65,.78,.9,.95,1.],[1.320,1.335,1.370,1.369,1.353,1.311,1.290,1.264]);uo=I(ab,[0,.3,.58,.78,.9,1.],[np.pi,2.45,1.60,.80,.44,.18])*np.where(tt<0,-1,1);po=CK.on(uo,zo,-.004);h=I(ab,[0,.3,.55,.75,.88,1.],[.098,.120,.104,.056,.022,.008])
    for i in range(m):
        a,b=ip[i],po[i];o=b-a;out=nrm(np.array([o[0],o[1],0])+1e-9);g=h[i]*(1+.10*np.sin(tt[i]*9+.6));hi=max(a[2],b[2]);e=lambda f,q:a+o*f+Z*(q*g)+Z*((a[2]-(a+o*f)[2])*.45*np.sin(np.pi*min(f*1.15,1)))
        R.append([a-out*.004-Z*.012,a+Z*g*.45-out*.002,e(.14,.98),e(.30,1.0),e(.42,.62),e(.54,.78),e(.68,.88),e(.80,.56),e(.90,.42),e(1.0,.16)+out*.004,b,a+o*.5-Z*.004])
    R=np.array(R);k=R.shape[1];V,F=loft(R);Q=weight(np.stack([V[:,0],V[:,1],np.minimum(V[:,2],1.33)],1));nk=np.tile([.75,.75,.65,.5,.35,.2,.1,0,0,0,0,.3],m);Q={a:v*(1-nk)/np.maximum(1-Q['Neck'],1e-9) for a,v in Q.items() if a!='Neck'};Q['Neck']=nk;v=0
    q=V[np.array([f[:3] for f in F])];c=[C['cloakL'] if (j%k)==1 else C['cloak'] for j in range(len(F)-2)]+[C['cloak']]*2;cowl.made=part('pilot','cowl',V,F,c,Q)
    G_=[f for f in cowl.made['F'] if len(f)==4];uv=np.stack([np.repeat(tt,k),np.tile(np.arange(k)*.1,m)],1);J_=[f for f in G_ if np.ptp(uv[list(f),1])<.2]
    for a,b in((-.80,-.35),(-.28,.30),(.36,.80)): paint('fold',strips([(a,.37),((a+b)/2,.335),(b,.37)],[(a,.40),((a+b)/2,.47),(b,.41)]),V,uv,J_,Q,C['fold'])
    for a,b in((-.8,-.1),(.1,.78)): paint('fold',strips([(a,.74),((a+b)/2,.70),(b,.75)],[(a,.77),((a+b)/2,.83),(b,.78)]),V,uv,J_,Q,C['fold'])
def clasp():
    a,b=PK(374,349),PK(421,350);H={'UpperChest':1.};A,B_=CK.on(*a,.013),CK.on(*b,.013)
    for q in(a,b):
        d=K.disc(CK,'clasp',q,.0135,.004,.012,C['brass'],14,rows=((0,1.),(.5,1.),(.9,.82),(1.,.55)));d['S'].clear();c=CK.on(*q,.0165);n_=CK.normal(*q);u=nrm(np.cross(Z,n_));w=np.cross(n_,u);g=np.linspace(0,2*np.pi,9)[:-1];ring_=lambda r:np.array([c+u*np.cos(e)*r+w*np.sin(e)*r for e in g]);S.parts[-1]['W']={k:v for k,v in d['W'].items()}
    n_=nrm(CK.normal(*a)+CK.normal(*b));t=np.linspace(0,1,9)
    for dz,h in((.0065,.010),(-.0065,.017)): P=A+(B_-A)*t[:,None]+Z*(dz*np.minimum(1,4*t*(1-t)*1.4)-h*4*t*(1-t))[:,None]+n_*(.012*4*t*(1-t))[:,None];p=tube('rope',P,.0052,6,C['tie'],H);p['C']=[('#a07f4b' if (i//6)%2==0 else C['tie']) for i in range(len(p['F']))]
def shoulderthings():
    def hold_(c,k,h=.004):
        for p in S.parts[k:]: STIFF[id(p)]=CK.on(*c,h)
    k0=len(S.parts)
    # strap with buckle and pouch on his left shoulder
    q=PK.many([(533,275),(522,279),(510,284),(501,293),(494,306),(488,328),(485,350),(483,372)]);X3=CK.on(q[:,0],q[:,1],.0045);nn=CK.normal(q[:,0],q[:,1]);tg=nrm(np.gradient(X3,axis=0));sd=nrm(np.cross(nn,tg));w={a:v[0] for a,v in CK.weight(CK.at(*q[5])[None]).items()}
    slab('strap',np.stack([X3+sd*b for b in(-.0165,-.0135,.0,.0135,.0165)],1),np.repeat(nn,5,0),.0045,[C['leatherD'],C['leather'],C['leather'],C['leatherD']]*7,w);c=q[5]
    p=S.buckle(CK.on(*c,.0140),CK.normal(*c),nrm(CU+CR*.12),.040,.046,{'UpperChest':1.},t=.004);[k.update(C=[C['steel']]*len(k['F'])) for k in S.parts[-1:]];hold_(c,k0);k0=len(S.parts)
    c=PK(483,405);n_=CK.normal(*c);up=nrm(CU+CR*.03);w=CK.weight(CK.at(*c)[None]);w={a:v[0] for a,v in w.items()};bag(CK.on(*c,.004),n_,up,.080,.108,.034,C['leather'],C['leatherL'],w);hold_(c,k0)
    q=PK.many([(485,436),(485,456),(484,478)]);K.plate(CK,'strap',q+[.045,0],q-[.045,0],.0045,.0040,[C['leather'],C['leather']],notch=-.012)
    # pockets on both shoulders: letters in the left one
    k0=len(S.parts);c=PK(580,368);n_=nrm(CK.normal(*c)+[0,0,-.15]+CV*.25);up=nrm(CU-CR*.10);w={a:v[0] for a,v in CK.weight(CK.at(*c)[None]).items()};p=CK.on(*c,.002);r,up,n_=bag(p,n_,up,.118,.105,.034,C['cloak'],C['cloakL'],w,flap=0);R_=[p+up*.034+n_*.0355+r*a for a in(-.052,-.02,.02,.052)];sheet('fold',np.array([[p+up*z+n_*(.0350+.0010)+r*a for a in(-.050,-.017,.017,.050)] for z in(.036,.0385)]),n_,C['fold'],w);letters(p+up*.062+n_*.017-r*.008,r,up,n_,.084,.080,w,5,8);q,r2,u2=letters.last;V,F=loft([ring(q+n_*e-u2*.002,r2,u2,g,g,g,g,9,2) for e,g in((0,.0068),(.0022,.0060))]);part('pilot','seal',V,F,C['wax'],{a:np.full(len(V),float(b)) for a,b in w.items()})
    b=p+up*.020+n_*.040+r*.004;V,F=loft([ring(b+n_*e,r,up,g,g,g,g,6,2) for e,g in((-.004,.0075),(.001,.0072),(.0028,.0040))]);part('pilot','button',V,F,C['brass'],{a:np.full(len(V),float(b_)) for a,b_ in w.items()})
    hold_(c,k0);k0=len(S.parts);c=PK(289,376);n_=nrm(CK.normal(*c)+[0,0,-.1]);up=nrm(CU+CR*.10);w={a:v[0] for a,v in CK.weight(CK.at(*c)[None]).items()};bag(CK.on(*c,.002),n_,up,.080,.108,.036,C['tan'],C['tan'],w,flap=.42);hold_(c,k0)
    # the mended seam: a dark line with eight coarse stitches
    q=PK.many([(569,271),(560,276),(550,281),(538,290),(528,303),(520,317),(516,333),(513,350)]);f=lambda t,o=0.,h=.0044:CK.on(*I(t,k,q[:,0])[None],I(t,k,q[:,1])[None],h)[0] if False else CK.on(np.array([I(t,k,q[:,0])]),np.array([I(t,k,q[:,1])]),h)[0]
    W3=CK.on(q[:,0],q[:,1],.0044);k=np.r_[0,np.cumsum(np.linalg.norm(np.diff(W3,axis=0),axis=1))];ts=np.linspace(0,k[-1],15);X3=np.array([f(t) for t in ts]);nn=np.array([CK.normal(float(I(t,k,q[:,0])),float(I(t,k,q[:,1]))) for t in ts]);tg=nrm(np.gradient(X3,axis=0));sd=nrm(np.cross(nn,tg));w={a:v[0] for a,v in CK.weight(CK.at(*q[4])[None]).items()};k1=len(S.parts)
    sheet('fold',np.stack([X3-sd*.0009,X3+sd*.0009],1),nrm(nn.mean(0)),C['ink'],w)
    for t in np.linspace(.04,.96,8)*k[-1]: x=np.array([I(t,ts,X3[:,a]) for a in range(3)]);n0=nrm(np.array([I(t,ts,nn[:,a]) for a in range(3)]));s0=nrm(np.array([I(t,ts,sd[:,a]) for a in range(3)]));tube('stitch',np.array([x+s0*.0120*a+n0*h for a,h in((-1,-.001),(-.5,.003),(.5,.003),(1,-.001))]),.0024,5,C['thread'],w)
    hold_(q[4],k1)
# ---------------------------------------------------------------- collar of the shirt, head
def collar():
    m=23;R=[];c0=np.array([-.010,-.112,0])
    for t in np.linspace(-1,1,m):
        u=np.pi-abs(t)*(np.pi-.36);u*=np.sign(t) if t else 1;ab=abs(t);d=np.array([np.sin(u),-np.cos(u),0]);r=I(ab,[0,.6,1],[.060,.066,.074]);z=I(ab,[0,.4,.75,1.],[1.386,1.378,1.338,1.285]);y0=I(ab,[0,1],[.012,-.020]);b=c0+[0,y0,0]+d*r;fall=I(ab,[0,.6,1],[.040,.042,.052]);R.append([b+Z*(z-.050)-d*.003,b+Z*z-d*.003,b+Z*(z+.004)+d*.003,b+Z*(z-fall*.45)+d*.017,b+Z*(z-fall)+d*.021,b+Z*(z-fall)+d*.016,b+Z*(z-.012)+d*.002,b+Z*(z-.050)+d*.001])
    V,F=loft(np.array(R));Q=weight(V);nk=sm((V[:,2]-1.29)/.09)*.7;Q={a:v*(1-nk)/np.maximum(1-Q['Neck'],1e-9) for a,v in Q.items() if a!='Neck'};Q['Neck']=nk;part('pilot','collar',V,F,C['collar'],Q)
def head():
    for p in VH.head():
        V=p['V']+HEAD;n=len(V);H={'Head':1.};nm=p['name']
        if nm=='skull': z=V[:,2];b=V[:,1]-HEAD[1];k=np.where((b<-.05)&(z>HEAD[2]-.004),0,sm((HEAD[2]+.030-z)/.055));c=sm((HEAD[2]-.045-z)/.05);H={'Head':1-k,'Neck':k*(1-.5*c),'UpperChest':k*.5*c}
        elif nm=='hood': st=p['st'];a=sm((np.abs(st[:,0])-.45)/.50)*(.35+.65*sm(st[:,1]/.5));a=np.maximum(a,sm((st[:,1]-.45)/.55)*sm((np.abs(st[:,0])-.30)/.6));H={'Head':1-a,'Neck':a*.5,'UpperChest':a*.5};hoodp=p
        elif nm in('braid','tie') or (nm=='glint' and V[:,2].min()<HEAD[2]-.15): k=.9*sm((HEAD[2]+.02-V[:,2])/.16);H={'Head':1-k,'UpperChest':k}
        if nm=='skull': d=np.maximum(HEAD[2]+.010-V[:,2],0)*np.where((V[:,1]-HEAD[1]>-.045)&(V[:,2]<HEAD[2]-.004),1,0);V=V.copy();V[:,1]+=d*.75+np.maximum(HEAD[2]-.092-V[:,2],0)*np.where(V[:,1]-HEAD[1]<.09,1.1,0);t_=sm(d/.05);V[:,0]=HEAD[0]+(V[:,0]-HEAD[0])*(1-.14*t_)
        if nm=='skull':      # the throat stays inside the shirt collar
            c_=np.array([-.010,-.100]);d_=V[:,:2]-c_;r_=np.hypot(*d_.T);a_=np.abs(np.degrees(np.arctan2(d_[:,0],-d_[:,1])));z_=V[:,2];lm=I(a_,[0,18,45,65,90],[.079,.078,.071,.061,.050])+I(z_,[1.318,1.345,1.372],[0,.022,.12]);k_=np.where(z_<1.372,np.minimum(1,lm/np.maximum(r_,1e-6)),1);V[:,:2]=c_+d_*k_[:,None]
        q=part('head',nm,V,p['F'],p['C'],{a:np.broadcast_to(np.asarray(b,float),n).copy() for a,b in H.items()},A=np.zeros(n) if nm in('glint','ear','rim') else p.get('A',np.full(n,.5) if nm in('wisp','pencil','braid','tie') else np.ones(n) if nm!='skull' else np.zeros(n)),NV=p.get('NV'),UV=p.get('UV'),S=p.get('S'))
        if p.get('nface'): q['nface']=p['nface']
        if nm=='hood': hq=q
    st,F=VH.hood.q;W_={a:b for a,b in hq['W'].items()}
    def fo(L,col='fold'):
        for s in(1,-1): p=paint('fold',np.array(L,float)*[s,1],hq['V'],st,F,W_,C[col],1.);p['obj']='head'
    fo([(.18,.30),(.32,.40),(.50,.47),(.68,.50),(.70,.545),(.50,.54),(.32,.47)]);fo([(.30,.60),(.48,.68),(.70,.72),(.86,.74),(.86,.78),(.66,.79),(.46,.75)]);fo([(.42,.24),(.56,.31),(.72,.33),(.56,.365)]);fo([(.62,.88),(.78,.90),(.92,.92),(.92,.96),(.76,.96)]);fo([(.10,.16),(.17,.20),(.26,.21),(.17,.235)])
def envelope():
    """in his right hand, made where he holds it"""
    k=len(S.parts);q=[at3(x,y,d) for x,y,d in((360,487,.312),(385,533,.330),(455,490,.330),(427,445,.312))];c=sum(q)/4;r=nrm((q[2]+q[3]-q[0]-q[1]));w,h=np.linalg.norm(q[3]-q[0]),np.linalg.norm(q[1]-q[0]);up=nrm(q[0]-q[1]);up=nrm(up-r*(up@r));card(c,r,up,w,h,{'RightHand':1.},'paper',.0022,'envelope',name='envelope');R,Tr=G.bones(stand())
    for p in S.parts[k:]:
        p['V']=(p['V']-Tr['RightHand'])@R['RightHand']
        if p.get('NV') is not None: p['NV']=p['NV']@R['RightHand']
def bootletters():
    """on the rope only: letters pushed into both shoes, outside the trousers"""
    for s,x in(('Left',1),('Right',-1)):
        a=J[s+'Foot']
        for i,(g,h) in enumerate(((78,.030),(-8,.016),(150,.022))):
            t=np.radians(g);n_=np.array([x*np.sin(t),-np.cos(t),0]);p=np.array([a[0],a[1],0])+n_*(.090 if g<100 else .092)+Z*(.168+h);r=np.cross(Z,n_);letters(p,r,Z,n_,.075,.105,{s+'LowerLeg':1.},3,20+i+(x>0)*5)
def lean_():
    """fewer triangles where nothing can be seen: skull and hair under the hood, shirt under the coat, the linings"""
    import thin
    for k,p in enumerate(S.parts):
        V=p['V'];nm=p['name'];n=len(V);i=np.arange(n);q=None
        if nm=='skull': q=thin.thin(p,np.nonzero((V[:,1]>HEAD[1]-.015)&(V[:,2]>HEAD[2]+.005)|(V[:,1]>HEAD[1]+.05)|(V[:,2]>HEAD[2]+.085))[0],1285)
        elif nm=='mass': q=thin.thinbody(p,np.nonzero(V[:,1]>HEAD[1]-.025)[0],520)
        elif nm=='shirt': uv=shirt.made[1];m=len(uv);q=thin.thinbody(p,np.nonzero((np.abs(uv[i%m,0])>1.0)&(V[:,2]>.80)|(i>=m)&(V[:,2]>.78))[0],1400)
        elif nm=='coat': uv=coat.made[1];m=len(uv);q=thin.thinbody(p,np.nonzero((i>=m)&(V[:,2]>.70)|(np.abs(uv[i%m,0])>1.5)&(V[:,2]>.95))[0],900)
        elif nm.startswith('leg'): q=thin.thinbody(p,np.nonzero(V[:,2]>.74)[0],200)
        if q is not None: S.parts[k]=q[0]
def build(rope=False):
    S.parts.clear();shirt();legs();seat();shoes();k=len(S.parts);bootletters() if rope else None
    for p in S.parts[k:]: p['only']=('rope',)
    coat();coatfolds();belt();bags();arms();hands();collar();cloak();S.parts[-1]['on']='cloak';k=len(S.parts);cloakfolds()
    for p in S.parts[k:]: p['on']='cloak'
    cowl();clasp();k=len(S.parts);shoulderthings();g=0
    # strap and seam lie on the cloth and bend with it; pouch, pockets, letters and stitches keep their shape
    for p in S.parts[k:]: p['on']='soft' if p['name'] in('strap','fold') and p.get('bary') is None and np.ptp(p['V'],0).max()>.06 and p['name']!='pocketline' else 'stiff'
    head();k=len(S.parts);envelope()
    for p in S.parts[k:]: p['only']=('stand','sorry')
    lean_();c={}
    for p in S.parts:      # the coat's upper edge lies outside the shirt collar, not across the throat
        if p['name']=='coat': V=p['V'];c_=np.array([-.010,-.100]);d_=V[:,:2]-c_;r_=np.hypot(*d_.T);a_=np.abs(np.degrees(np.arctan2(d_[:,0],-d_[:,1])));k_=sm((V[:,2]-1.245)/.03)*(1-sm((a_-85)/30));V[:,:2]=c_+d_*(1+k_*(np.maximum(r_,I(a_,[15,50],[VAR[0],.107])+.10*(r_-.06))/r_-1))[:,None];V[:,2]-=(1-sm((a_-85)/30))*np.maximum(V[:,2]-I(a_,[30,60],[VAR[1],1.285]),0)*I(a_,[30,60],[.95,.55])
    for i,p in enumerate(S.parts):
        p['src']=i;k=('R' if p.get('only')==('rope',) else '')+p['name'];c[k]=c.get(k,-1)+1;p['key']=(k,c[k]);p['V0']=p['V'].copy();d=fitted('rest',p)
        if d is not None: p['V']=p['V']+d
    return S.parts
VAR=[float(x) for x in os.environ.get('VAR','.100,1.255').split(',')]
FIT=pickle.load(open(HERE+'/fit.pkl','rb')) if os.path.exists(HERE+'/fit.pkl') else {}
def fitted(at,p):
    """what fitlayers.py moved, so that no layer comes through another"""
    d=FIT.get(at,{}).get(p['key'])
    if d is None: return None
    if len(d)!=len(p['V']): raise SystemExit('fit.pkl is older than the parts: run fitlayers.py again (%s)'%(p['key'],))
    return d
# ---------------------------------------------------------------- the cloak when he flies and when he hangs: the same cloth, laid anew
def vnormals(V,F):
    n=np.zeros_like(V)
    for f in F:
        for i in range(1,len(f)-1): n[[f[0],f[i],f[i+1]]]+=np.cross(V[f[i]]-V[f[0]],V[f[i+1]]-V[f[0]])
    return nrm(n+1e-15)
def top(parts,cell=.012):
    """height of whatever lies under the cloth, seen from above"""
    V=np.vstack([p['V'] for p in parts]);lo=V[:,:2].min(0)-.05;n=np.ceil((V[:,:2].max(0)+.05-lo)/cell).astype(int);H=np.full(n,-9.)
    for p in parts:
        for f in p['F']:
            for i in range(1,len(f)-1):
                T_=p['V'][[f[0],f[i],f[i+1]]];k=int(np.ceil(np.linalg.norm(np.ptp(T_[:,:2],axis=0))/cell*1.5))+1;a,b=np.meshgrid(np.linspace(0,1,k+1),np.linspace(0,1,k+1));o=a+b<=1.0001;a,b=a[o],b[o];Q=T_[0]+a[:,None]*(T_[1]-T_[0])+b[:,None]*(T_[2]-T_[0]);ij=((Q[:,:2]-lo)/cell).astype(int);np.maximum.at(H,(ij[:,0],ij[:,1]),Q[:,2])
    def f(P,r=1):
        ij=((P[:,:2]-lo)/cell).astype(int);o=np.full(len(P),-9.)
        for a in range(-r,r+1):
            for b in range(-r,r+1): i,j=ij[:,0]+a,ij[:,1]+b;ok=(i>=0)&(j>=0)&(i<n[0])&(j<n[1]);o[ok]=np.maximum(o[ok],H[i[ok],j[ok]])
        return o
    return f
def drape(name,Q,R,Tr):
    """new places for the cloak's corners. Q: the other parts in this pose"""
    f=HERE+'/sim_%s_out.npy'%name
    if os.path.exists(f):     # laid by simin.py and sim.py, as real cloth over the body
        P=np.load(f).astype(float);F=cloak.made[2]
        if len(P)!=len(cloak.made[1]): raise SystemExit('the cloak has changed: run simin.py and sim.py again')
        n_=vnormals(P,F);O=cloak.made[0]['V'][:len(P)];o_=vnormals(O,F);return P,n_*(np.sign((o_*(O-O.mean(0))).sum()) or 1)
    p,uv,F=cloak.made;n=len(uv);D=G.skin(p,R,Tr)[:n];u,z=uv[:,0],uv[:,1];sg=np.where(u<0,-1.,1.);ed=np.where(u<0,-kedge(z,-1),kedge(z,1));a=np.clip((np.abs(u)-ed)/(np.pi-ed),0,1);W1=CK.weight(CK.at(np.full(n,np.pi),z));mid=CK.on(np.full(n,np.pi),z,.004);M=sum(w[:,None]*(mid@R[b].T+Tr[b]) for b,w in W1.items());P=D.copy()
    zs=[1.246,1.205,1.15,1.08,1.00,.88,.70,.50,.28];up=np.array([0,0,1.])
    for s,x in(('Left',1.),('Right',-1.)):
        sh,el=(R[s+b]@J[s+b]+Tr[s+b] for b in('UpperArm','LowerArm'));d=nrm(el-sh);c=CK.on(np.array([x*.32]),np.array([1.246]),.004);w=CK.weight(CK.at(np.array([x*.32]),np.array([1.246])));c=sum(v[:,None]*(c@R[b].T+Tr[b]) for b,v in w.items())[0];o=np.array([x,0,0])
        if name=='hang':
            out=nrm(np.cross(d,up))*1.;out=out if out[0]*x>0 else -out;hi=nrm(np.cross(out,d));hi=hi if hi[2]>0 else -hi;b=np.array([0,1.,0])
            K_=[c,sh+d*.02+hi*.085-o*.035,sh+d*.13+hi*.082+out*.012,sh+d*.155+hi*.030+out*.088,sh+d*.06-hi*.030+out*.105,sh+b*.14+o*.120-up*.070,sh+b*.33+o*.140-up*.085,sh+b*.54+o*.150-up*.075,sh+b*.78+o*.165-up*.055]
        else:
            b=np.array([0,1.,0]);K_=[c,sh-o*.075-b*.035+up*.080,sh-o*.020+b*.080+up*.075,sh+o*.075+b*.085-up*.005,sh+o*.105+b*.040-up*.105,sh+o*.120-b*.010-up*.24,sh+o*.135-b*.035-up*.42,sh+o*.150-b*.045-up*.62,sh+o*.165-b*.050-up*.84]
        K_=np.array(K_);k=np.array(zs);E=np.stack([I(z,k[::-1],K_[::-1,j]) for j in range(3)],1);k_=.018;E=sum(np.stack([I(z+q*k_,k[::-1],K_[::-1,j]) for j in range(3)],1) for q in(-1,0,1))/3;E=np.where((z>1.235)[:,None],np.stack([I(z,k[::-1],K_[::-1,j]) for j in range(3)],1),E)
        L=np.linalg.norm(M-E,axis=1)[:,None];t=a[:,None];m0=((up*.95+o*.25) if name=='hang' else (np.array([0,.95,0])+o*.45))*L;m1=-o*L*1.05;H=(2*t**3-3*t**2+1)*E+(t**3-2*t**2+t)*m0+(3*t**2-2*t**3)*M+(t**3-t**2)*m1;g=sm((1.262-z)/.05)[:,None];P=np.where((sg==x)[:,None],D*(1-g)+H*g,P)
    # folds that run towards the hem
    n_=vnormals(P,F);n_*=np.sign((n_*(D-Tr['Hips']-R['Hips']@J['Hips'])).sum()) or 1;ph=sg*a*np.pi*4.5+z*(5. if name=='hang' else 1.5);am=(.030 if name=='hang' else .024)*sm((1.10-z)/.6);P=P+n_*(am*np.sin(ph)*(a>.02))[:,None]
    if name=='hang': P[:,2]+=.035*sm((.95-z)/.6)*np.sin((.95-z)*7.5)
    body=[q for q in Q if q['name'].startswith(('sleeve','coat','leg','seat','shoe','cuff')) and q.get('on') is None and q['name']!='coatline']
    if name=='hang':
        H=top(body)
        for _ in range(5):
            h=H(P)+.016;lift=np.where((z<1.215)&(h>-5)&(P[:,2]<h)&(P[:,2]>h-.17),h-P[:,2],0);P[:,2]+=lift
            A=P.copy();cnt=np.ones(n)
            for f in F:
                for i,j in zip(f,f[1:]+f[:1]): A[i]+=P[j];cnt[i]+=1
            A/=cnt[:,None];P=np.where(((z<1.20)&(a>.03)&(z>.50))[:,None],P*.55+A*.45,P)
        h=H(P)+.014;P[:,2]=np.where((z<1.215)&(h>-5)&(P[:,2]<h)&(P[:,2]>h-.15),h,P[:,2])
    n_=vnormals(P,F);c=P.mean(0);s_=np.sign(((P-c)*n_).sum());n_=n_*(s_ or 1);return P,n_
def posed(P,name):
    """all parts in a pose; flying and hanging with the cloak laid anew"""
    R,Tr=G.bones(POSES[name]());Q=G.moved(P,R,Tr)
    keep=lambda q:name in q.get('only',(name,))
    if name not in('hang','rope'): return [q for q in Q if keep(q)]
    ck,uv,F=cloak.made;n=len(uv);O=ck['V'][:n];ON=vnormals(O,F);ON*=np.sign((ON*(O-O.mean(0))).sum());V,VN=drape(name,Q,R,Tr);tri=np.array([(f[0],f[i],f[i+1]) for f in F for i in range(1,len(f)-1)]);ce=O[tri].mean(1)
    def carry(X_):
        o=[]
        for v in X_:
            c=np.argsort(((ce-v)**2).sum(1))[:8];best=None
            for i in c:
                A,B_,C_=O[tri[i]];e1,e2,w=B_-A,C_-A,v-A;m=np.cross(e1,e2);k=np.linalg.solve(np.stack([e1,e2,nrm(m)],1),w);out=max(0,-k[0],-k[1],k[0]+k[1]-1);q=out*10+abs(k[2])
                if best is None or q<best[0]: best=(q,i,k)
            _,i,k=best;A,B_,C_=V[tri[i]];m=nrm(np.cross(B_-A,C_-A));o.append(A+(B_-A)*k[0]+(C_-A)*k[1]+m*k[2])
        return np.array(o)
    out=[]
    for p,q in zip(P,Q):
        if not keep(p): continue
        if p is ck: q['V']=np.vstack([V,V-VN*.0070])
        elif p.get('on')=='cloak': j,w,l=p['bary'];N_=nrm((w[...,None]*VN[j]).sum(1));q['V']=(w[...,None]*V[j]).sum(1)+N_*(l+.0004);q['NV']=N_
        elif p.get('on')=='soft': q['V']=carry(p['V']);q['NV']=None
        elif p.get('on')=='stiff':
            c=STIFF[id(p)];i=np.argsort(((O-c)**2).sum(1))[:14];a,b=O[i],V[i];U,_,Vt=np.linalg.svd((a-a.mean(0)).T@(b-b.mean(0))+.002*np.outer(ON[i].mean(0),VN[i].mean(0)));Rm=Vt.T@np.diag([1,1,np.sign(np.linalg.det(Vt.T@U.T))])@U.T;b0=carry(c[None])[0];q['V']=(p['V']-c)@Rm.T+b0;q['NV']=None if p.get('NV') is None else p['NV']@Rm.T
        d=fitted(name,p)
        if d is not None: q['V']=q['V']+d;q['fit']=True
        if p['name']=='stitch':      # a stitch never hangs in the air: back onto the nearest cloth
            X_=[x for o_ in out if o_['name'] in('cloak','cowl') for x in [o_['V'][[g[:3] for g in o_['F'] if len(g)<9]]]];X_=np.concatenate(X_);X_=np.concatenate([(X_*np.array(w_)[None,:,None]).sum(1) for w_ in((1,0,0),(0,1,0),(0,0,1),(.5,.5,0),(.5,0,.5),(0,.5,.5),(1/3,1/3,1/3))])
            m_=q['V'].mean(0);e_=X_-m_;l_=np.linalg.norm(e_,axis=1);i_=l_.argmin()
            if l_[i_]>.012: q['V']=q['V']+e_[i_]*(1-.004/l_[i_])
        out.append(q)
    return out
STIFF={}
# ---------------------------------------------------------------- poses
def asdrawn():
    import fform as F
    cam=np.stack([CR,-CV,CU]);own=np.stack([F.ROWU/F.s_,F.VIEW,-F.ROWV/F.s_]);U,_,Vt=np.linalg.svd(cam.T@own);return U@Vt
def feet(D,A,root,l,r,tl,tr):
    A['LeftFoot']=rz(tl);A['RightFoot']=rz(tr);A['LeftToes']=A['LeftFoot'];A['RightToes']=A['RightFoot'];limb(D,A,root,'RightUpperLeg','RightLowerLeg','RightFoot',r,(-.55,-1,0));limb(D,A,root,'LeftUpperLeg','LeftLowerLeg','LeftFoot',l,(.25,-1,0))
def stand():
    D={};A={'Head':asdrawn()};root=np.array([0,0,-.014]);feet(D,A,root,(.245,-.085,.100),(-.166,.130,.100),10,-44)
    limb(D,A,root,'RightUpperArm','RightLowerArm','RightHand',at3(333,470,.325),at3(277,487,.05)-J['RightUpperArm']);hand(A,'Right',CR*.86+Z*.16+CV*.30,-Z*.80-CV*.50+CR*.2);curl(D,'Right',42,30,14,18)
    limb(D,A,root,'LeftUpperArm','LeftLowerArm','LeftHand',at3(520,522,.325),at3(600,488,.215)-J['LeftUpperArm']);hand(A,'Left',-CR*.82-Z*.48+CV*.16,-Z*.84-CV*.34+CR*.45);curl(D,'Left',30,16,4,8);return D,A,root
def sorry():
    """found out: the head sinks, the envelope is held close with both hands"""
    D={'Spine':rx(2),'Chest':rx(3),'UpperChest':rx(3),'Neck':rx(5),'Head':rx(7)@rz(-3),'LeftShoulder':ry(-5),'RightShoulder':ry(5)};A={};root=np.array([0,.006,-.016]);feet(D,A,root,(.190,-.045,.100),(-.150,.050,.100),8,-32)
    limb(D,A,root,'RightUpperArm','RightLowerArm','RightHand',(-.110,-.330,1.050),(-.35,.35,-1));hand(A,'Right',nrm([.80,-.42,.22]),nrm([.25,.45,-.80]));curl(D,'Right',48,40,14,18)
    limb(D,A,root,'LeftUpperArm','LeftLowerArm','LeftHand',(.130,-.322,.995),(.35,.35,-1));hand(A,'Left',nrm([-.85,-.40,.16]),nrm([-.25,.40,-.85]));curl(D,'Left',30,36,8,12);return D,A,root
GRIP,DROP=.325,(.300,-.115)
def hang():
    """lies almost level under the kite: arms forward to the bar, the bent back stretched, head up, legs behind"""
    D={'Hips':rx(80),'Spine':rx(-7),'Chest':rx(-11),'UpperChest':rx(-11),'Neck':rx(-20),'Head':rx(-19),'LeftShoulder':rz(6)@ry(-8),'RightShoulder':rz(-6)@ry(8)};A={};root=np.zeros(3);R,Tr=G.fk(D,A,root);h=R['Hips']@J['Hips']+Tr['Hips'];dn=R['Hips']@np.array([0,0,-1.]);fw=R['Hips']@np.array([0,-1.,0])
    for s,x in(('Left',1),('Right',-1)):
        sh=R[s+'UpperArm']@J[s+'UpperArm']+Tr[s+'UpperArm'];limb(D,A,root,s+'UpperArm',s+'LowerArm',s+'Hand',(x*(GRIP+.005),sh[1]-DROP[0],sh[2]+DROP[1]),(x*1.,.25,-.55));hand(A,s,(x*-.05,-1,.10),(0,-.10,-1));curl(D,s,72,78,30,30)
        limb(D,A,root,s+'UpperLeg',s+'LowerLeg',s+'Foot',tuple(np.array([x*(.120+.015*(x>0)),*(h+dn*(.790 if x<0 else .784)-fw*(.016 if x<0 else -.004))[1:]])),(x*.15,-.1,-1));A[s+'Foot']=A[s+'LowerLeg']@rx(40);A[s+'Toes']=A[s+'Foot']@rx(6)
    return D,A,root
def rope():
    """hangs with both hands on a rope above him, one over the other"""
    D={'Hips':rx(4),'Spine':rx(-4),'Chest':rx(-6),'UpperChest':rx(-6),'Neck':rx(-8),'Head':rx(-12),'LeftShoulder':ry(-22),'RightShoulder':ry(22)};A={};root=np.zeros(3);R,Tr=G.fk(D,A,root);h=R['Hips']@J['Hips']+Tr['Hips'];c=np.array([0,-.365,0])
    for s,x,z in(('Left',1,1.730),('Right',-1,1.615)): limb(D,A,root,s+'UpperArm',s+'LowerArm',s+'Hand',c+[x*.058,.070,z],(x*1.,-.30,-.45));hand(A,s,nrm([x*-.35,-.93,.12]),nrm([x*-.93,.35,0]));curl(D,s,74,78,30,30)
    limb(D,A,root,'LeftUpperLeg','LeftLowerLeg','LeftFoot',h+[.112,-.040,-.745],(.15,-1,0));limb(D,A,root,'RightUpperLeg','RightLowerLeg','RightFoot',h+[-.110,.120,-.735],(-.15,-1,0))
    for s in('Left','Right'): A[s+'Foot']=A[s+'LowerLeg']@rx(28);A[s+'Toes']=A[s+'Foot']@rx(4)
    return D,A,root
POSES=dict(stand=stand,sorry=sorry,hang=hang,rope=rope)
def farparts(L):
    """the version for far away: every part made simple on its own; the painted folds stand off the coarse cloth a little more"""
    want=dict(legLeft=100,legRight=100,seat=30,shoeLeft=64,shoeRight=64,soleLeft=24,soleRight=24,shirt=90,coat=300,belt=36,cloak=640,cowl=160,hood=300,collar=60,sleeveLeft=110,sleeveRight=110,cuffLeft=44,cuffRight=44,forearmLeft=22,forearmRight=22,palmLeft=30,palmRight=30,finger=18,thumbLeft=16,thumbRight=16,skull=280,mass=110,plait=14,ear=22,beard=150,braid=14,tie=16,rim=44,pencil=16,wisp=16,bag=34,flap=12,strap=44,letter=12);out=[]
    for p in L:
        if 'hang' not in(p['only'] or ('hang',)): continue
        n=sum(len(f)-2 for f in p['F']);k=p['name'];V=p['V'];q=dict(p)
        if k=='fold':
            if np.ptp(V,0).max()<.20: continue
            q['V']=V+p['NV']*.004;w=max(4,int(n*.4))
            if p.get('posed'): v,m=p['posed']['hang'];q['posed']={'hang':(v+(m if m is not None else 0)*.004,m)}
        elif k in want: w=want[k]
        else: continue
        if k in('cloak','cowl','hood','coat'): q['C']=[C['cloak' if k!='coat' else 'coat'] if c in(C['inside'],C['coatD']) else c for c in p['C']]   # so coarse, the lining would show through: same colour as the cloth
        w=max(4,int(w*.80));q['A']=np.zeros(len(V));out.append((q,w,None))
    return out
def parts():
    """everything for build.py; the cloak and what lies on it have their own places in the two hanging poses"""
    P=build(True);L=[]
    for p in P: q={k:p.get(k) for k in('obj','name','V','F','C','A','S','W','UV','NV','nface','only')};q['cloak']=bool(p.get('on'));L.append(q)
    for n in('hang','rope'):
        for q in posed(P,n):
            if q.get('on') or q.get('fit'): L[q['src']].setdefault('posed',{})[n]=(q['V'],q.get('NV'))
    o=dict(name='fergus',far=farparts(L),parts=L,J=J,PAR=S.PAR,ORD=G.ORD,poses={n:G.bones(f()) for n,f in POSES.items()},objects=['pilot','head'],tie=np.array([0,-.365,1.80]));o['poses']['rest']=G.bones(({},{},np.zeros(3)));pickle.dump(o,open(HERE+'/parts.pkl','wb'))
    print('near',sum(len(f)-2 for q in L if 'rope' not in (q['only'] or ()) for f in q['F']))
def pict(P,face='calm'):
    from PIL import Image
    return Image.open(HERE+'/fergus_face_%s.png'%face)
def look(which):
    import toon as TN
    from PIL import Image
    from collections import Counter
    P=build();c=Counter()
    for p in P: c[p['obj']+' '+p['name'].replace('Left','').replace('Right','')]+=TN.tris([p])
    print('tris',TN.tris(P),c.most_common(30))
    for p in P:
        d=[(f[i],f[(i+1)%len(f)]) for f in p['F'] for i in range(len(f))];s=set(d);bad=[k for k in d if (k[1],k[0]) not in s]
        if (bad and p['name'] not in('mark','glint','fold')) or not np.isfinite(p['V']).all(): print('open',p['name'],len(bad))
    R,Tr=G.bones(stand());M=TN.merge(G.moved(P,R,Tr));f=pict(P);d=Image.open('/home/user/game-studio/project/kitewake/new-designs/fergus-gemini.png').convert('RGB')
    if which=='draw':
        c=at3(432,576,0);im=TN.view(M,YAW,EL,c,1152*MPP,864,1152,face=f,persp=40.);im.save(HERE+'/_model.png');q=Image.new('RGB',(864*3,1152));q.paste(d,(0,0));q.paste(im,(864,0));q.paste(Image.blend(d,im.convert('RGB'),.5),(1728,0));q.save(HERE+'/_draw.png')
    if which=='close':
        o=Image.new('RGB',(2400,2200),'white');k=0
        for (x,y,w,h) in((430,250,400,367),(430,520,400,367),(440,830,400,367)):
            im=TN.view(M,YAW,EL,at3(x,y,0),h*MPP,1200,1100,face=f,persp=40.);e=d.crop((x-w//2,y-h//2,x+w//2,y+h//2+1)).resize((1200,1100),3);q=Image.new('RGB',(2400,1100));q.paste(e,(0,0));q.paste(im,(1200,0));q.save(HERE+'/_c%d.png'%k);k+=1
    if which=='turn':
        o=Image.new('RGB',(2800,1240))
        for i,(az,el) in enumerate(((0,3),(90,3),(180,3),(-90,3))): o.paste(TN.view(M,az,el,np.array([0,.02,.85]),1.80,700,1240,face=f),(700*i,0))
        o.save(HERE+'/_turn.png')
if __name__=='__main__': parts() if sys.argv[1]=='parts' else look(sys.argv[1])
