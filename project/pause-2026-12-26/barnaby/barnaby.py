"""Barnaby, after project/kitewake/new-designs/barnaby-gemini.png. Uses Tam's scripts (../tam) with his own measures.
python3 barnaby.py faces | parts | look"""
import os,sys,pickle,numpy as np
HERE=os.path.dirname(os.path.abspath(__file__))
for q in('tam','tam-game'):
    if os.path.isdir(os.path.join(HERE,'..',q)): sys.path.insert(1,os.path.abspath(os.path.join(HERE,'..',q)));break
sys.path.insert(1,os.path.join(HERE,'..'))
import shape as S,headshape as H,facepaint as F,crewhair
from shape import nrm,sm,ring,loft,part,ribbon,rowedges,chainw,X,Y,Z
C=S.COL;C.update(hair='#dcaa52',skin='#ecb08c',jacket='#365943',jacketB='#3b5f49',trouser='#6d5139',leather='#5f4132',belt='#54362a',shirt='#efe2c8',shirtB='#e8dabd',red='#b93a2f',redB='#a5322a',gold='#d0a144',goldB='#a57f3a',blue='#3d5f9c',yellow='#dcb040',white='#f4eedd',sole='#3f342b',brass='#b8914a')
H.HAIR2='#c58d3a';S.FOLD='#58402d'
TJ={k:v.copy() for k,v in S.J.items()};TH=S.HEAD.copy()
# ---------------------------------------------------------------- his joints
N={'Hips':(0,0,.930),'Spine':(0,.010,1.040),'Chest':(0,.015,1.150),'UpperChest':(0,.012,1.270),'Neck':(0,.014,1.448),'Head':(0,.004,1.498)}
for s,x in(('Left',1),('Right',-1)):
    a=np.array([x*.210,.014,1.398]);m=np.array([1,1,1.]);o=lambda n,f:(TJ[s+n]-TJ[s+f]);el=a+o('LowerArm','UpperArm')*1.17;ha=el+o('Hand','LowerArm')*1.15
    N.update({s+'Shoulder':(x*.045,.012,1.440),s+'UpperArm':a,s+'LowerArm':el,s+'Hand':ha});N.update({s+k:ha+o(k,'Hand')*1.24 for k in('Fingers1','Fingers2','Thumb1','Thumb2')})
    N.update({s+'UpperLeg':(x*.125,.002,.870),s+'LowerLeg':(x*.138,-.006,.500),s+'Foot':(x*.150,.014,.121),s+'Toes':(x*.180,-.117,.040)})
for k in('Satchel','Bell'): S.PAR.pop(k,None);S.J.pop(k,None)
S.J.update({k:np.array(v,float) for k,v in N.items()});S.HEAD[:]=(0,-.020,1.501);J=S.J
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
    n=40;ring_=np.linspace(0,2*np.pi,n,endpoint=False);uv,F=K.grid(np.repeat(ring_[None],16,0),[.930,.948,.968,.99,1.04,1.10,1.17,1.24,1.30,1.35,1.395,1.43,1.46,1.485,1.505,1.5165],True)
    uv,F=K.cut(uv,F,neckline(-.003,[1.30,1.388,1.43,1.46,1.50],[-.08,0,.034,.060,.095]));uv,F=K.cut(uv,F,top(1.501));K.shell(T,'shirt',uv,F,lambda P,q:SHIRT[1]+tuck(P),lambda P,q:SHIRT[0]+tuck(P),C['shirt'])
    p=S.parts[-1];n=len(p['V'])//2;p['C']=[C['trouser'] if p['V'][list(f),2].max()<(.957 if min(f)<n else 1.29) else c for f,c in zip(p['F'],p['C'])]     # below the belt it is inside the trousers: their colour, for the look from behind and below
def vest():
    zs=np.array([.915,.955,.99,1.02,1.06,1.11,1.16,1.21,1.255,1.30,1.345,1.39,1.425,1.455,1.478,1.49,1.503]);n=46;us=[]
    for z in zs: a,b=float(T.u_of_x(-.030,z)),2*np.pi+float(T.u_of_x(.012,z));t=np.linspace(0,1,n);us.append(a+(b-a)*t)
    uv,F=K.grid(us,zs)
    def vneck(q):     # each front panel is cut on its own, the upper one with the drawn slanting corner
        P=T.at(q[:,0],q[:,1]);z=P[:,2];h=np.interp(z,[1.271,1.305,1.345,1.395,1.438,1.47,1.50],[.001,.030,.058,.082,.099,.109,.114]);L=q[:,0]<np.pi;h=np.where(z<1.271,np.where(L,(z-1.271)*1.75,(z-1.271)*1.2),h);g=np.where(L,P[:,0],-P[:,0])-h;return np.where(P[:,1]<.004,np.where(z<1.24,.05,g),.05)
    for g in(vneck,lambda q:1.5015-q[:,1],hem,hole): uv,F=K.cut(uv,F,g)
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
        for sc,off,k in((1.10,-.0085,0),(.985,-.0080,0),(.88,-.006+.012*up,.04),(.82,.009+.017*up,.22)):
            P,w=edge(sc,off);R.append(P);b_=bone(0);Wt.append({**{m:v*(1-k) for m,v in w.items()},s+'UpperArm':w.get(s+'UpperArm',0)+k*b_[s+'UpperArm']})
        m0=R[-1];c1=cross_(.125,.093,.010);W4,O4,M4=.45,.008,.4;lo=np.clip(-np.cos(t)*.6-np.sin(t)*.8,0,1);fo=1-(1-W4/.75)*lo;R.append(m0*(1-M4)+c1*M4+np.outer(up,[x*.012,0,.016])+np.outer(lo,[x*O4,0,0]));Wt.append((lambda w,g=.75*fo:{**{m:v*(1-g) for m,v in w.items()},s+'UpperArm':g})(edge(.84,0)[1]))
        rows=[(.125,.093),(.165,.093),(.200,.098),(.222,.104),(.236,.099),(.246,.093),(.252,.101),(.275,.105),(.300,.102),(.308,.091),(.303,.074)]
        for q,r in rows: R.append(cross_(q,r,.010*(q<.15)+.006*(.15<q<.19)));Wt.append(bone(q))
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
def seat():
    """the seat of the trousers: fills the groove between the thighs under the belt, a little behind the cloth of both legs, so that nobody can look up into him"""
    R=[ring((0,.004,z),X,Y,w*1.06,w*1.06,f,b,8,2.6,np.pi/8) for z,w,f,b in((.800,.010,.075,.075),(.850,.036,.144,.134),(.920,.078,.163,.147))];V,F=loft(R);h=sm((V[:,2]-.775)/.10)
    part('pilot','seat',V,F,C['trouser'],{'Hips':h,'LeftUpperLeg':(1-h)/2,'RightUpperLeg':(1-h)/2})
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
    # close to the neck, a narrow fall, long points: measured on the drawing (its shoulder corner, crest and point), the back carried on from there
    fold=[(.064,-.119,1.476),(.082,-.098,1.495),(.102,-.057,1.515),(.110,-.012,1.532),(.105,.034,1.543),(.081,.070,1.550),(.043,.092,1.556),(0,.099,1.559)]
    edge=[(float(T.u_of_x(.172,1.418)),1.418),(.86,1.468),(1.10,1.492),(1.45,1.498),(1.80,1.498),(2.2,1.496),(2.7,1.494),(np.pi,1.493)]
    q_=np.array([[*f,*e] for f,e in zip(fold,edge)]);k_=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(q_[:,:3],axis=0),axis=1))]);w_=q_.copy();w_[2:-1]=.25*q_[1:-2]+.5*q_[2:-1]+.25*q_[3:];m_=np.gradient(w_,k_,axis=0);m_[-1,1:]*=[0,0,0,1,0][:5] if 0 else 1;t_=np.r_[k_[:2],np.linspace(k_[1],k_[-1],11)[1:]];o_=[]
    for t in t_:
        i=min(max(np.searchsorted(k_,t)-1,0),len(k_)-2);h_=k_[i+1]-k_[i];v=(t-k_[i])/h_;o_.append((2*v**3-3*v*v+1)*w_[i]+(v**3-2*v*v+v)*h_*m_[i]+(3*v*v-2*v**3)*w_[i+1]+(v**3-v*v)*h_*m_[i+1])
    fold=[tuple(q[:3]) for q in o_];edge=[(q[3],q[4]) for q in o_];fold[-1]=(0.,*fold[-1][1:]);edge[-1]=(np.pi,edge[-1][1])
    st=[(f,e,1) for f,e in zip(fold,edge)]+[(f,e,-1) for f,e in zip(fold[-2::-1],edge[-2::-1])];lo,hi=.0145,.0185;R=[]
    for (x,y,z),(u,ze),sg in st:
        lo=float(np.interp(u,[.70,.95,1.5],[.0185,.0165,.0100]));hi=lo+.004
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
LINKS=26
def chainline(a,b,L):
    """hangs from a to b, L long"""
    d=np.linalg.norm(b-a);sag=np.sqrt(max(L*L-d*d,1e-6)*3/8*1.05);t=np.linspace(0,1,LINKS)[:,None];return a+(b-a)*t-Z*sag*4*t*(1-t)
def chaintube(c):
    R=[];t=nrm(np.gradient(c,axis=0))
    for i in range(LINKS):
        s_=nrm(np.cross(t[i],[.3,1,.2]));n=np.cross(s_,t[i]);r=(.0052,.0032)[i%2];s_,n=(s_,n) if i%4<2 else (n,s_);R.append(np.stack([c[i]+s_*r,c[i]+n*r*.8,c[i]-s_*r,c[i]-n*r*.8]))
    R=np.array(R);V,F_=loft(R);return V,F_
def chain():
    """from the bottom of the watch to the blue rosette. It hangs by its weight: every pose has its own line (p['posed']); on the bones it is the standing one"""
    w=next(p for p in S.parts if p['name']=='watch');r=next(p for p in S.parts if p['name']=='rosette');q=PIC(323,349);end=T.on(q[0],q[1],.0185)[None];we=T.weight(T.at(q[0],q[1])[None]);posed={}
    for n,f in(('stand',stand),('hang',hang),('lost',lost),('rest',None)):
        Rb,Tb=G.bones(f() if f else ({},{},np.zeros(3)));mv=lambda V,W:sum(np.asarray(k)[:,None]*(V@Rb[b].T+Tb[b]) for b,k in W.items());v=mv(w['V'],w['W']);b=mv(end,we)[0];c=v.mean(0);low=v[np.argmin(v[:,2])];a=np.array([c[0],c[1],low[2]+.003]);d=np.linalg.norm(b-a);posed[n]=chaintube(chainline(a,b,max(.285,d*1.06)))
    V,F_=posed['stand'];k=sm(np.repeat(np.linspace(0,1,LINKS),4));H_='RightHand';W={H_:1-k};
    for b,x in we.items(): W[b]=W.get(b,0)+k*x[0]
    Rb,Tb=G.bones(stand());B0=np.zeros_like(V)
    for i in range(len(V)): M=sum(W[b][i]*Rb[b] for b in W);t=sum(W[b][i]*Tb[b] for b in W);B0[i]=np.linalg.solve(M,V[i]-t)
    p=part('pilot','watchchain',B0,F_,[C['goldB'] if (i//4)%2 else C['gold'] for i in range(len(F_))],W,A=np.zeros(len(V)));p['posed']={n:v for n,(v,_) in posed.items()}
# ---------------------------------------------------------------- head
def head():
    """measured and traced from the approved drawings: bform.py (form), bface.py (pictures), btrace.py + bmesh.py + bhead.py (hair)"""
    import bhead as BH
    BH.add(part,S.HEAD)
def build():
    S.parts.clear();legs();seat();boots();belt();underwear();vest();medals();arms();hands();neck();watch();chain();head();S.parts[:]=[p for p in S.parts if not p.get('drop')]
    if not THIN: return S.parts
    import thin,pickle,os;thin.gone.clear()      # 30,000 triangles: what is saved lies under the clothes and the hair, see thin.py
    U=pickle.load(open(os.path.join(os.path.dirname(os.path.abspath(thin.__file__)),'unseen.pkl'),'rb'))
    nth={}
    for i,p in enumerate(S.parts):
        n=p['name'];k=(n,nth.get(n,0));nth[n]=k[1]+1;u=U.get(k)
        if u is None: continue
        hair=n in('lock','mass','burn');S.parts[i],g=(thin.thin if n=='skull' else thin.thinbody)(p,u,max(0,HAIRCUT-thin.gone.get('hair',0)) if hair else 2000);n='hair' if hair else n;thin.gone[n]=thin.gone.get(n,0)+g
    return S.parts
THIN=True;HAIRCUT=480
def faces():
    import bface
    bface.main()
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
GRIP,DROP=.325,(.345,-.105)     # half the distance between the hands; his shoulders: behind the wrists, above them
def hang():
    """lies almost level under the kite as Tam does: arms forward to the bar, head up, legs behind"""
    D={'Hips':rx(80),'Spine':rx(-6),'Chest':rx(-8),'UpperChest':rx(-7),'Neck':rx(-20),'Head':rx(-24),'LeftShoulder':rz(6)@ry(-6),'RightShoulder':rz(-6)@ry(6)};A={};root=np.zeros(3)
    R,Tr=G.fk(D,A,root);h=R['Hips']@J['Hips']+Tr['Hips']
    for s,x in(('Left',1),('Right',-1)):
        sh=R[s+'UpperArm']@J[s+'UpperArm']+Tr[s+'UpperArm'];limb(D,A,root,s+'UpperArm',s+'LowerArm',s+'Hand',(x*(GRIP+.006),sh[1]-DROP[0],sh[2]+DROP[1]),(x*1.,.25,-.55));hand(A,s,(x*-.05,-1,.10),(0,-.10,-1));curl(D,s,72,78,30,30)
        limb(D,A,root,s+'UpperLeg',s+'LowerLeg',s+'Foot',(x*(.155+.02*(x>0)),h[1]+(.735 if x<0 else .705),h[2]+(.022 if x<0 else .070)),(x*.22,-.1,-1));A[s+'Foot']=A[s+'LowerLeg']@rx(40);A[s+'Toes']=A[s+'Foot']@rx(6)
    return D,A,root
def farparts():
    """which parts the version for far away is made of, how many triangles each may keep, and which faces of the big layers are ever seen in flight. The locks stay closed, so that the ink finds their outline"""
    import toon as T
    P=[p for p in build() if p['name'] not in('lines','glint','button','pocket','link','pin','flower','placket','prong','loop','chain','hands','dial')]
    want=dict(legLeft=136,legRight=136,seat=20,bootLeft=66,bootRight=66,soleLeft=28,soleRight=28,strap=44,buckle=8,belt=84,chest=50,shirt=80,vest=250,sleeveLeft=120,sleeveRight=120,forearmLeft=44,forearmRight=44,palmLeft=32,palmRight=32,finger=24,thumbLeft=20,thumbRight=20,collar=160,band=20,knot=24,wrap=12,end=24,tail=8,rosette=18,boss=10,ribbon=8,bar=6,medal=10,badge=10,watch=14,watchchain=40,skull=290,ear=22,mass=150,lock=18,burn=54)
    def swung(a,b):
        D,A,r=hang()
        for s,x in(('Left',a),('Right',b)):
            for k in('UpperLeg','LowerLeg','Foot','Toes'):
                if s+k in A: A[s+k]=rx(x)@A[s+k]
        return D,A,r
    seen=[np.zeros(sum(len(f)-2 for f in p['F']),int) for p in P];own=np.concatenate([np.full(len(q),i) for i,q in enumerate(seen)]);n0=np.cumsum([0]+[len(q) for q in seen])
    for ps in(hang(),swung(-14,14),swung(14,-14)):
        M=T.merge(G.moved(P,*G.bones(ps)));V=M['V'];m=(V.min(0)+V.max(0))/2
        for az in range(0,360,30):
            for el in(-65,-35,-10,15,45,70):
                a,e=np.radians([az,el]);f=np.array([-np.sin(a)*np.cos(e),np.cos(a)*np.cos(e),-np.sin(e)]);r=np.array([np.cos(a),np.sin(a),0]);u=np.cross(r,f);ib=T.raster(np.stack([400+(V-m)@r*430,400-(V-m)@u*430,(V-m)@f],1),M['T'],800,800)[0];t=np.unique(ib[ib>=0])
                for i in np.unique(own[t]): seen[i][t[own[t]==i]-n0[i]]+=1
    out=[];v=[p for p in P if p['name']=='vest'][0]['C'];vestc=max(v,key=v.count) if isinstance(v,list) else v[0]
    for p,q in zip(P,seen):
        if not q.any() or (p['name']=='lock' and (q>2).sum()<4): continue
        cut=None
        if p['name'] in('chest','shirt','vest'):
            k=0;cut=[]
            for f in p['F']: cut.append(bool(q[k:k+len(f)-2].any()));k+=len(f)-2
            if p['name']!='chest':      # only the outer side of the cloth: a clean tube, whose outline and borders the ink finds
                cut=[]
                for f in p['F']:
                    a,b,c=p['V'][list(f[:3])];m=p['V'][list(f)].mean(0);cut.append(bool(np.cross(b-a,c-a)@(m-[0,.004,min(m[2],1.22)])>0))
        # what lies under another layer is drawn in a little: simple layers are coarse and would come through each other
        if p['name'] in('chest','shirt'):
            c=np.array([0,.004,0]);d=(p['V']-c)*[1,1,0];k=1-sm((p['V'][:,2]-1.18)/.06)*(p['V'][:,1]<0);p=dict(p,V=p['V']-d/np.linalg.norm(d,axis=1)[:,None]*(.012 if p['name']=='shirt' else .010)*k[:,None])
        if p['name']=='mass': c=(p['V'].min(0)+p['V'].max(0))/2;c[2]=p['V'][:,2].min();p=dict(p,V=c+(p['V']-c)*.996)
        A=np.zeros(len(p['V']))
        if p['name']=='vest':
            from collections import Counter
            e=Counter(tuple(sorted((f[i],f[i-1]))) for f,c in zip(p['F'],cut) if c for i in range(len(f)))
            for k,n in e.items():
                if n==1: A[list(k)]=1
        p=dict(p,A=A,C=[C['trouser']]*len(p['F']) if p['name'].startswith('leg') else [C['trouser'] if p['V'][list(f),2].mean()<.975 else vestc if p['V'][list(f),2].mean()<1.12 else c for f,c in zip(p['F'],p['C'])] if p['name']=='shirt' else p['C']);out.append((p,int(7+.075*sum(len(f)-2 for f in p['F'])) if p['name']=='lock' else want[p['name']],cut))      # no inner lines: the outline is enough so far away
    return out
def parts():
    pick=lambda P:[{k:p.get(k) for k in('obj','name','V','F','C','A','S','W','UV','NV','nface','posed')} for p in P];P=build();o=dict(name='barnaby',far=[(pick([p])[0],n,c) for p,n,c in farparts()],parts=pick(P),J=J,PAR=S.PAR,ORD=G.ORD,poses={n:G.bones(f()) for n,f in(('stand',stand),('hang',hang),('lost',lost))},objects=['pilot','head'],face=HERE+'/barnaby_face_calm.png');o['poses']['rest']=G.bones(({},{},np.zeros(3)));pickle.dump(o,open(HERE+'/parts.pkl','wb'))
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
    f=Image.open(HERE+'/barnaby_face_calm.png');o=Image.new('RGB',(2300,1000));x=0
    for pose,az in((stand,0),(stand,38),(stand,180),(hang,150)):
        R,Tr=G.bones(pose());M=T.merge(G.moved(P,R,Tr));m=M['V'].mean(0)*[1,1,0]+[0,0,.95 if pose is stand else 1.0];o.paste(T.view(M,az,3,m,2.0,575,1000,face=f),(x,0));x+=575
    o.save(HERE+'/_look.png')
if __name__=='__main__': {'faces':faces,'parts':parts,'look':look}[sys.argv[1]]()
