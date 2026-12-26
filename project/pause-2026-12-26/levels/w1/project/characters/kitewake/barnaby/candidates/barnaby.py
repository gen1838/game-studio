"""Barnaby, after project/kitewake/new-designs/barnaby-gemini.png. Uses Tam's scripts (../tam) with his own measures.
python3 barnaby.py faces | parts | look"""
import os,sys,pickle,numpy as np
HERE=os.path.dirname(os.path.abspath(__file__))
for up in('../..','..'):
    if os.path.isdir(os.path.join(HERE,up,'tam')): sys.path.insert(1,os.path.abspath(os.path.join(HERE,up,'tam')));sys.path.insert(1,os.path.abspath(os.path.join(HERE,up)));break
import shape as S,headshape as H,facepaint as F,crewhair
from shape import nrm,sm,ring,loft,part,ribbon,rowedges,chainw,X,Y,Z
C=S.COL;C.update(hair='#dcaa52',skin='#f3b494',jacket='#365943',jacketB='#3b5f49',trouser='#6d5139',leather='#5f4132',belt='#54362a',shirt='#efe2c8',shirtB='#e8dabd',red='#b93a2f',redB='#a5322a',gold='#d0a144',goldB='#a57f3a',blue='#3d5f9c',yellow='#dcb040',white='#f4eedd',sole='#3f342b',brass='#b8914a')
H.HAIR2='#c58d3a';S.FOLD='#58402d'
TJ={k:v.copy() for k,v in S.J.items()};TH=S.HEAD.copy()
# ---------------------------------------------------------------- his joints
N={'Hips':(0,0,.930),'Spine':(0,.010,1.040),'Chest':(0,.015,1.150),'UpperChest':(0,.012,1.270),'Neck':(0,.014,1.440),'Head':(0,.004,1.474)}
for s,x in(('Left',1),('Right',-1)):
    a=np.array([x*.210,.014,1.398]);m=np.array([1,1,1.]);o=lambda n,f:(TJ[s+n]-TJ[s+f]);el=a+o('LowerArm','UpperArm')*1.17;ha=el+o('Hand','LowerArm')*1.15
    N.update({s+'Shoulder':(x*.045,.012,1.440),s+'UpperArm':a,s+'LowerArm':el,s+'Hand':ha});N.update({s+k:ha+o(k,'Hand')*1.24 for k in('Fingers1','Fingers2','Thumb1','Thumb2')})
    N.update({s+'UpperLeg':(x*.125,.002,.870),s+'LowerLeg':(x*.138,-.006,.500),s+'Foot':(x*.150,.014,.121),s+'Toes':(x*.180,-.117,.040)})
for k in('Satchel','Bell'): S.PAR.pop(k,None);S.J.pop(k,None)
S.J.update({k:np.array(v,float) for k,v in N.items()});S.HEAD[:]=(0,-.018,1.474);J=S.J
S.TORSO.update(zs=[1.015,1.130,1.250],soft=[.05,.055,.055])
import posing as G,clothes as K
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
BODY=[(.850,.228,.172,.154),(.945,.230,.174,.155),(1.000,.232,.179,.156),(1.045,.226,.181,.150),(1.095,.226,.185,.148),(1.150,.231,.189,.150),(1.213,.236,.189,.152),(1.281,.236,.181,.152),(1.345,.234,.166,.148),(1.405,.234,.143,.138),(1.450,.217,.120,.122),(1.479,.186,.099,.104),(1.498,.142,.084,.092),(1.508,.108,.078,.084),(1.517,.085,.070,.076)]
VEST=BODY
NK=lambda z:.6*sm((z-1.455)/.055)     # share of the neck
def weight(P):
    """the one rule by which every layer of the chest follows the bones"""
    x,z=np.abs(P[:,0]),P[:,2];W=S.torsow(P);sh=.45*sm((x-.09)/.10)*sm((z-1.27)/.13);W={k:v*(1-sh) for k,v in W.items()};W['LeftShoulder']=sh*(P[:,0]>0);W['RightShoulder']=sh*(P[:,0]<0);n=NK(z)*(1-sm((x-.11)/.06));W={k:v*(1-n) for k,v in W.items()};W['Neck']=n;return W
T=K.Torso(BODY,.004,weight);PIC=K.Drawing(T,433,57,1.849,.001795,24)
def torso_y(x,z,front):
    q=np.array(BODY);w,f,b=(np.interp(z,q[:,0],q[:,i]) for i in(1,2,3));k=np.clip(1-np.abs(np.asarray(x)/w)**2.5,0,1)**(1/2.5);return .004-f*k if front else .004+b*k
# distances from the body surface, inner and outer face of every layer (metres)
SKIN=(-.017,-.013);SHIRT=(-.010,-.006);JACK=(-.003,.003);LAP=.0065;HOLE=(.009,.073,1.337,.138)     # arm hole: middle y, half depth, middle z, half height
tuck=lambda P:-.024*sm((.990-P[:,2])/.035)
def neckline(x0,zs,hs):
    def g(uv): P=T.at(uv[:,0],uv[:,1]);return np.where(P[:,1]<.004,np.abs(P[:,0]-x0)-np.interp(P[:,2],zs,hs),.05)
    return g
def hole(uv): P=T.at(uv[:,0],uv[:,1]);y,a,z,b=HOLE;return np.where(np.abs(P[:,0])>.13,(np.hypot((P[:,1]-y)/a,(P[:,2]-z)/b)-1)*.1,.1)
def hem(uv): P=T.at(uv[:,0],uv[:,1]);return P[:,2]-np.where(P[:,1]<.004,np.interp(np.abs(P[:,0]+.025),[0,.076,.205,.26],[.995,.930,.966,.968]),.968)
top=lambda z:(lambda uv:z-uv[:,1])
def underwear():
    ring_=np.linspace(0,2*np.pi,28,endpoint=False)
    uv,F=K.grid(np.repeat(ring_[None],7,0),[1.26,1.34,1.41,1.455,1.485,1.503,1.517],True);uv,F=K.cut(uv,F,lambda q:.150-np.abs(T.at(q[:,0],q[:,1])[:,0]));K.shell(T,'chest',uv,F,SKIN[1],SKIN[0],C['skin'])
    n=40;ring_=np.linspace(0,2*np.pi,n,endpoint=False);uv,F=K.grid(np.repeat(ring_[None],15,0),[.930,.948,.968,.99,1.04,1.10,1.17,1.24,1.30,1.35,1.395,1.43,1.46,1.485,1.505],True)
    uv,F=K.cut(uv,F,neckline(-.003,[1.30,1.388,1.43,1.46,1.50],[-.08,0,.034,.060,.095]));uv,F=K.cut(uv,F,top(1.500));K.shell(T,'shirt',uv,F,lambda P,q:SHIRT[1]+tuck(P),lambda P,q:SHIRT[0]+tuck(P),C['shirt'])
def vest():
    zs=np.array([.915,.955,.99,1.02,1.06,1.11,1.16,1.21,1.255,1.30,1.345,1.39,1.425,1.455,1.478,1.49,1.503]);n=46;us=[]
    for z in zs: a,b=float(T.u_of_x(-.030,z)),2*np.pi+float(T.u_of_x(.012,z));t=np.linspace(0,1,n);us.append(a+(b-a)*t)
    uv,F=K.grid(us,zs)
    def vneck(q):     # each front panel is cut on its own, the upper one with the drawn slanting corner
        P=T.at(q[:,0],q[:,1]);z=P[:,2];h=np.interp(z,[1.271,1.305,1.345,1.395,1.438,1.47,1.50],[.001,.030,.058,.082,.099,.109,.114]);L=q[:,0]<np.pi;h=np.where(z<1.271,np.where(L,(z-1.271)*1.75,(z-1.271)*1.2),h);g=np.where(L,P[:,0],-P[:,0])-h;return np.where(P[:,1]<.004,np.where(z<1.24,.05,g),.05)
    for g in(vneck,lambda q:np.where(np.cos(q[:,0])<.3,1.487,1.496)-q[:,1],hem,hole): uv,F=K.cut(uv,F,g)
    lift=lambda P,q:.013*sm((1.03-P[:,2])/.06)+LAP*(q[:,0]<1.)*sm((.036-P[:,0])/.022)
    K.shell(T,'vest',uv,F,lambda P,q:JACK[1]+lift(P,q),lambda P,q:JACK[0]+lift(P,q),C['jacket'],colin=C['jacketB'])
    for q in((391,400),(388,438),(386,475),(385,512)): K.disc(T,'button',PIC(*q),.0095,.011+(.004 if q[1]>500 else 0),.006,C['goldB'],8)
    for L,R in(([(452,493),(483,488.5),(513,484)],[(453,505),(484,499.5),(514,494)]),([(300,478),(315,483),(330,489)],[(299,490),(314,494.5),(329,500)])): K.plate(T,'pocket',PIC.many(L),PIC.many(R),.0042,.0030,[C['jacket']])
def flat(name,c,r,h,col,k=10,n=None,W=None,obj='pilot',ry_=1.):
    """a round thing lying on the chest"""
    c=np.asarray(c,float);n=nrm(np.array([c[0]*2.2,-1,(c[2]-1.2)*.5]) if n is None else n);u=nrm(np.cross(Z,n));v=np.cross(n,u);R=[ring(c+n*q,u,v,r*f,r*f,r*f*ry_,r*f*ry_,k,2) for q,f in((-.004,1.),(h*.7,1.),(h,.86))];V,F_=loft(R);return part(obj,name,V,F_,col,S.torsow(V) if W is None else W,S=rowedges(1,k))
DK=dict(blue='#2f4c82',red='#932a22',yellow='#bd9230')
def medals():
    BASE=.0042     # everything pinned on stands clear of the vest
    def tail(a,b,c,d,cols): K.plate(T,'tail',PIC.many([a,((a[0]+c[0])/2,(a[1]+c[1])/2),c]),PIC.many([b,((b[0]+d[0])/2,(b[1]+d[1])/2),d]),BASE,.0025,[C[k] for k in cols],notch=.011)
    for c,r,a,tails,cols in(((332,333),.039,'blue',(((318,352),(327,352),(305,391),(317,398)),((329,352),(339,352),(327,399),(341,398))),('blue',)*2),
                            ((502,338),.045,'red',(((488,358),(499,360),(475,402),(493,406)),((503,360),(514,358),(508,405),(525,400))),('red','yellow','red')),
                            ((458,428),.036,'yellow',(((446,444),(457,446),(440,477),(452,481)),((459,446),(468,444),(464,481),(477,477))),('yellow',)*2)):
        for t in tails: tail(*t,cols)
        q=PIC(*c);K.disc(T,'rosette',q,r,BASE+.0045,.011,None,32,rows=((0,.96),(.35,1.),(.8,.60),(.8,.5)),colors=lambda m,k,a=a:[DK[a] if i<2*k and (i%k)//1%2 else C[a] for i in range(m)],wave=.07);K.disc(T,'boss',q,r*.56,BASE+.0155,.006,C['gold'],14)
    for x0,x1,y0,y1,y2,bar,mc,mr,cols,ws in((447,471,344,362,373,1,(456,387),.0205,('blue','white','red','white','blue'),(3,1.2,5,1.2,3)),(346,360,364,373,380,1,(352,388),.0120,('red','yellow','red'),(3,1.6,3)),(332,354,415,434,445,1,(340,459),.0180,('blue','yellow','blue'),(1,1.2,1)),(489,510,411,428,438,0,(499,451),.0190,('red','white','red','white','red'),(3,1,3.4,1,3))):
        xm=mc[0];K.plate(T,'ribbon',PIC.many([(x0,y0),(x0,y1),(xm-3,y2)]),PIC.many([(x1,y0),(x1,y1),(xm+3,y2)]),BASE,.0025,[C[k] for k in cols],ws=ws)
        if bar: K.plate(T,'bar',PIC.many([(x0-1,y0-2),(x1+1,y0-2)]),PIC.many([(x0-1,y0+2.5),(x1+1,y0+2.5)]),BASE+.0032,.004,[C['gold']])
        K.disc(T,'medal',PIC(*mc),mr,BASE,.006,C['gold'],14);K.disc(T,'link',PIC(xm,(y2+mc[1]-mr/PIC.k)/2),.0052,BASE,.005,C['goldB'],6)
    K.disc(T,'badge',PIC(522,299),.0175,BASE,.006,C['goldB'],12);K.disc(T,'pin',PIC(354,303),.0095,BASE,.004,C['goldB'],6);K.disc(T,'pin',PIC(356,312),.0060,BASE,.004,C['goldB'],5);K.disc(T,'flower',PIC(468,327),.0085,BASE,.004,'#b9bd72',10,wave=.3)
    K.plate(T,'placket',[(float(T.u_of_x(x,z)),z) for x,z in((-.016,1.25),(-.013,1.30),(-.010,1.372))],[(float(T.u_of_x(x,z)),z) for x,z in((.010,1.25),(.013,1.30),(.012,1.372))],-.0055,.0014,[C['shirt']])
    K.disc(T,'button',PIC(403,347,-.004),.0065,-.0036,.0022,C['shirtB'],8)
def arms():
    for s,x in(('Left',1),('Right',-1)):
        a,b,c=J[s+'UpperArm'],J[s+'LowerArm'],J[s+'Hand'];L1=np.linalg.norm(b-a);d1,d2=nrm(b-a),nrm(c-b)
        def tube(name,rows,n,col,sharp=()):
            R=[]
            for q,r,k2 in rows:
                k=sm((q-L1+.035)/.07);p=a+d1*min(q,L1)+d2*max(q-L1,0);d=nrm(d1*(1-k)+d2*k);out=nrm(np.cross(d,Y)*x*-1);out=out if out[2]>0 else -out;fr=np.cross(d,out);fr=fr if fr[1]<0 else -fr;R.append(ring(p,-fr,-out,r*k2,r*k2,r,r,n,2.1))
            V,F_=loft(R);st=np.repeat([q[0] for q in rows],n);k=sm((st-L1+.055)/.11);sh=.4*sm((.02-st)/.09);part('pilot',name+s,V,F_,col,{s+'Shoulder':(1-k)*sh,s+'UpperArm':(1-k)*(1-sh),s+'LowerArm':k},S=[e for i in sharp for e in rowedges(i,n)])
        # the sleeve is sewn under the edge of the arm hole and stays there; from there on it follows the arm
        n=18;t=np.arange(n)*2*np.pi/n;R=[];Wt=[]
        def edge(sc,off):
            y=HOLE[0]+HOLE[1]*sc*np.sin(t);z=HOLE[2]+HOLE[3]*sc*np.cos(t);f=np.interp(z,T.t[:,0],T.t[:,2]);q=np.interp(z,T.t[:,0],T.t[:,3]);r=(T.cy-y)/np.where(y<T.cy,f,q);u=x*np.arccos(np.clip(np.sign(r)*np.abs(r)**(T.ex/2),-1,1));P=T.on(u,z,np.broadcast_to(off,n));w=weight(T.at(u,z));return P,w
        def bone(q): k=sm((q-L1+.055)/.11);return {s+'UpperArm':np.full(n,1-k),s+'LowerArm':np.full(n,k)}
        def cross_(q,r,sh=0.):
            k=sm((q-L1+.035)/.07);p=a+d1*min(q,L1)+d2*max(q-L1,0);d=nrm(d1*(1-k)+d2*k);out=nrm(np.cross(d,Y)*x*-1);out=out if out[2]>0 else -out;fr=np.cross(d,out);fr=fr if fr[1]<0 else -fr;return p+out*sh+np.outer(np.cos(t)*r,out)-np.outer(np.sin(t)*r*.96,fr)
        up=(1+np.cos(t))/2
        for sc,off,k in((1.10,-.0085,0),(.985,-.0080,0),(.90,.000+.006*up,.04),(.82,.009+.017*up,.22)):
            P,w=edge(sc,off);R.append(P);b_=bone(0);Wt.append({**{m:v*(1-k) for m,v in w.items()},s+'UpperArm':w.get(s+'UpperArm',0)+k*b_[s+'UpperArm']})
        m0=R[-1];c1=cross_(.125,.100,.006);R.append(m0*.45+c1*.55+np.outer(up,[x*.012,0,.016]));Wt.append((lambda w:{**{m:v*.25 for m,v in w.items()},s+'UpperArm':.75*np.ones(n)})(edge(.84,0)[1]))
        rows=[(.125,.100),(.165,.097),(.200,.100),(.222,.104),(.236,.099),(.246,.093),(.252,.101),(.275,.105),(.300,.102),(.308,.091),(.303,.074)]
        for q,r in rows: R.append(cross_(q,r,.006*(q<.2)));Wt.append(bone(q))
        V,F_=loft(np.array(R));names={m for w in Wt for m in w};part('pilot','sleeve'+s,V,F_,C['shirt'],{m:np.concatenate([np.broadcast_to(w.get(m,0.),n) for w in Wt]) for m in names},S=[e for i in(10,13) for e in rowedges(i,n)])
        tube('forearm',[(.299,.058,1),(.3015,.066,1),(.312,.068,1),(.345,.065,1),(.400,.055,1),(.455,.045,1),(.505,.040,.86),(.545,.040,.80)],12,C['skin'])
def hands():
    for p in grab(S.hands):
        s='Left' if any(k.startswith('Left') for k in p['W']) else 'Right';p['V']=J[s+'Hand']+(p['V']-TJ[s+'Hand'])*1.24;p['C']=[C['skin']]*len(p['F'])
def legs():
    # Tam's trousers with their folds, stretched to his measures. inner, outer, depth of each height
    tz=[.318,.342,.400,.475,.545,.690,.785,.860,.945];bz=[.292,.318,.395,.500,.575,.690,.760,.850,.947]
    ta=np.array([.066,.046,.042,.043,.035,.015,.002,0,0]);tb=np.array([.166,.184,.179,.167,.166,.175,.169,.152,.116]);ba=np.array([.078,.046,.040,.044,.032,.014,.002,0,0]);bb=np.array([.215,.248,.246,.234,.238,.248,.246,.236,.210]);ky=[1.42,1.45,1.42,1.40,1.42,1.45,1.48,1.50,1.60]
    for p in grab(S.legs):
        if p['name']=='welt': p['drop']=1;continue
        V=p['V'];x=1 if p['name'].endswith('Left') else -1;z=V[:,2];i=lambda t:np.interp(z,tz,t);u=(V[:,0]*x-i(ta))/(i(tb)-i(ta));V=np.stack([x*(i(ba)+u*(i(bb)-i(ba))),.002+(V[:,1]-.002)*i(ky),np.interp(z,tz,bz)],1);p['V']=V;s='Left' if x>0 else 'Right'
        z=V[:,2];g=np.interp(z,[.79,.845,.875,.958],[1.4,1.03,.97,.93]);r=((np.abs(V[:,0])/.222)**2.5+(np.abs(V[:,1]-.004)/np.where(V[:,1]<.004,.166,.150))**2.5)**.4;q=np.minimum(1,g/np.maximum(r,1e-6))[:,None];V[:,:2]=[0,.004]+(V[:,:2]-[0,.004])*q     # the waist of the trousers stays inside the belt
        k=sm((.500+.055-z)/.11);h=sm((z-.775)/.10);p['W']={'Hips':h,s+'UpperLeg':(1-h)*(1-k),s+'LowerLeg':(1-h)*k}
def boots():
    for p in grab(S.boots):
        s='Left' if any(k.startswith('Left') for k in p['W']) else 'Right';x=1 if s=='Left' else -1
        if p['name'] in('strap','buckle') and p['V'][:,2].mean()>.2: p['drop']=1;continue
        V=p['V'];c=TJ[s+'Foot'];t=J[s+'Foot'];V=np.stack([t[0]+(V[:,0]-c[0])*(1.22+.12*sm((V[:,2]-.14)/.06)),t[1]+(V[:,1]-c[1])*(1.13+.12*sm((V[:,2]-.14)/.06)),V[:,2]*1.0],1);p['V']=V
        if p['name'].startswith('boot'): p['V'][:,2]*=1.;p['C']=[C['leather']]*len(p['F'])
HIP=K.Torso([(.80,.222,.166,.150),(1.05,.222,.166,.150)],.004,lambda P:{'Hips':np.ones(len(P))})
RISE=lambda u:.018*sm((np.abs((np.asarray(u,float)+np.pi)%(2*np.pi)-np.pi)-.35)/1.2)     # the belt sits a little higher at the sides and behind, as drawn
def belt():
    n=40;r=np.linspace(0,2*np.pi,n,endpoint=False);uv,F=K.grid(np.repeat(r[None],3,0),[.889,.921,.953],True);uv[:,1]+=RISE(uv[:,0]);K.shell(HIP,'belt',uv,F,.008,0.,C['belt'])
    for x,fr in((-.128,1),(.062,1),(.140,1),(-.12,0),(.12,0)): u=[(HIP.u_of_x(x+d,.92,bool(fr)),z+float(RISE(HIP.u_of_x(x,.92,bool(fr))))) for z in(.957,.921,.883) for d in(-.0095,.0095)];K.plate(HIP,'loop',u[::2],u[1::2],.0085,.0025,[C['trouser']])
    c=HIP.on(HIP.u_of_x(-.017,.92),.920,.0125);S.buckle(c,(0,-1,0),Z,.090,.074,{'Hips':1.},col='brass',t=.006)
    u=[(HIP.u_of_x(x,.92),z) for x in(-.060,-.026) for z in(.917,.924)];K.plate(HIP,'prong',u[::2],u[1::2],.0095,.005,[C['brass']])
def neck():
    """open collar over the vest, the neckerchief under it"""
    zs=T.t[::-1,0]
    def height(x,y):     # where the body surface is under a point
        r=(np.abs(x/T.t[:,1])**T.ex+np.abs((y-T.cy)/np.where(y<T.cy,T.t[:,2],T.t[:,3]))**T.ex);return T.t[np.nonzero(r<=1)[0][-1],0] if (r<=1).any() else T.t[0,0]
    fold=[(.064,-.119,1.476),(.082,-.098,1.497),(.104,-.057,1.519),(.118,-.012,1.537),(.114,.034,1.552),(.086,.076,1.560),(.046,.101,1.565),(0,.108,1.567)]
    edge=[(float(T.u_of_x(.150,1.412)),1.412),(.78,1.446),(1.05,1.474),(1.40,1.492),(1.75,1.490),(2.2,1.482),(2.7,1.476),(np.pi,1.474)]
    st=[(f,e,1) for f,e in zip(fold,edge)]+[(f,e,-1) for f,e in zip(fold[-2::-1],edge[-2::-1])];lo,hi=.0145,.0185;R=[]
    for (x,y,z),(u,ze),sg in st:
        lo=float(np.interp(u,[.70,1.5],[.0150,.0100]));hi=lo+.004
        f=np.array([x*sg,y,z]);e0,e1=T.on(u*sg,ze,lo),T.on(u*sg,ze,hi);r=nrm(np.array([f[0],f[1]-.004,0]));b=np.array([f[0],f[1],0])-r*.002;b[2]=z-.006 if z<1.50 else min(height(b[0],b[1])+.011,z-.006);q=(f+e1)/2+r*.004+Z*.008;mz=(z+ze)/2;q=T.on(float(T.u_of_x((x+T.at(u,ze)[0])/2,mz))*sg,mz,.026) if z<1.50 else q;q=q if height(q[0],q[1])<q[2]-.010 else np.append(q[:2],height(q[0],q[1])+.017);qi=q-r*.003-Z*.003
        R.append([b,f-r*.002,f+r*.002+Z*.002,q,e1,e0,qi,f+r*.0015-Z*.004,b+r*.004])
    R=np.array(R);V,F_=loft(R);k=R.shape[1];m=len(R);w=weight(np.concatenate([T.at(u*sg,np.full(k,ze)) for _,(u,ze),sg in st]));nk=np.tile([.6,.6,.6,.3,0,0,.3,.6,.6],m)*np.repeat([sm((f[2]-1.455)/.055) for f,_,_ in st],k);nk=np.maximum(nk,w['Neck']);w={a:v*(1-nk)/np.maximum(1-w['Neck'],1e-9) for a,v in w.items() if a!='Neck'};w['Neck']=nk
    part('pilot','collar',V,F_,C['shirt'],w,S=[(i*k+j,(i+1)*k+j) for i in range(m-1) for j in(4,5)]+[(a_,b_) for r_ in(0,m-1) for a_,b_ in[(r_*k+j,r_*k+(j+1)%k) for j in range(k)]])
    # neckerchief: two halves of the band run up under the collar, knot, two ends
    c=np.array([(.010,1.408),(.034,1.419),(.064,1.431),(.098,1.449),(.124,1.468)]);h=np.array([.011,.014,.016,.0155,.013]);tn=nrm(np.gradient(c,axis=0));nn=np.stack([-tn[:,1],tn[:,0]],1)
    for sg in(1,-1):
        A,B_=c+nn*h[:,None],c-nn*h[:,None];f=lambda q:[(float(T.u_of_x(a*sg,z)),z) for a,z in q];K.plate(T,'band',f(A),f(B_),[.003,.002,.0015,.0045,.0050],[.007,.007,.0065,.0045,.0040],[C['red'],C['redB'],C['red']],bulge=.0008)
    ko=T.on(float(T.u_of_x(.006,1.406)),1.406,.0185);R=[ring(ko+Z*q+X*q*.10,X,Y,r,r,r*.80,r*.80,12,2.4) for q,r in((-.029,.012),(-.021,.021),(-.004,.0245),(.013,.0225),(.025,.013))];V,F_=loft(R);w=lambda n:{k:np.full(n,v[0]) for k,v in weight(T.at(0.,1.406)[None]).items()};part('pilot','knot',V,F_,C['red'],w(len(V)))
    v=np.linspace(-1,1,7);a_=v*1.25;q=np.stack([ko[0]+np.sin(a_)*.0255,ko[1]-np.cos(a_)*.0205,ko[2]+.004+.012*v],1);ribbon('wrap',q,np.stack([np.sin(a_),-np.cos(a_),0*v],1),[.020,.026,.029,.030,.029,.025,.018],.006,C['red'],lambda V:w(len(V)))
    for L,R_ in(([(409,311),(409.5,322),(410,336),(413,354),(420,371),(427,388)],[(423,311),(432,322),(439,336),(437,358),(433,374),(429,389)]),([(396,308),(382,321),(370,334),(366,350),(366,364),(367,377)],[(405,314),(401,326),(396,340),(387,354),(378,365),(369,378)])):
        K.plate(T,'end',PIC.many(L,.008),PIC.many(R_,.008),[.013,.011,.008,.006,.0055,.0050],.005,[C['red'],C['redB'],C['red']],bulge=.004,ws=(1.3,.9,1.5))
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
    sk=S.parts[n0];z=sk['V'][:,2];n=sm((1.485-z)/.06);n=np.where(sk['V'][:,1]<-.088,0,n);c=.4*sm((1.455-z)/.05);sk['W']={'Head':1-n,'Neck':n*(1-c),'UpperChest':n*c}
    h=crewhair.Hair(sk['V']-S.HEAD,sk['F'],[(0,46),(18,46),(34,50),(48,57),(60,70),(70,84),(82,84),(98,88),(116,112),(135,128),(180,134)],.016,top=.012,back=.010,dark=H.HAIR2,light='#e8bd64');h.scalp();L=h.lock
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
    S.parts.clear();legs();boots();belt();underwear();vest();medals();arms();hands();neck();watch();head();S.parts[:]=[p for p in S.parts if not p.get('drop')];return S.parts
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
