"""Tam, all shapes in the rest pose (A pose), metres, facing -Y, Z up, floor at 0. numpy only.
Every part: V points, F faces, C colour of each face, A line alpha of each point, S sharp edges, W bone weights, obj."""
import numpy as np
COL=dict(hair='#cc6a40',skin='#fdd5ba',band='#f3e2c0',scarf='#e77c42',jacket='#3f5f61',trouser='#38352f',leather='#7e5238',glove='#4c3e36',bell='#b0905c',sole='#4a3428',zip='#6f7d78',paper='#f1e9d2',jacketB='#436365',jacketC='#3b5b5d',jacketD='#435f61',rib='#375456',ribB='#3b5456',dark='#5f3d2a')
nrm=lambda v:np.asarray(v,float)/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-9)
sm=lambda x:(lambda y:y*y*(3-2*y))(np.clip(x,0,1))
J={'Hips':(0,0,.87),'Spine':(0,.010,.98),'Chest':(0,.015,1.09),'UpperChest':(0,.012,1.19),'Neck':(0,.012,1.315),'Head':(0,.004,1.375)}
PAR={'Hips':None,'Spine':'Hips','Chest':'Spine','UpperChest':'Chest','Neck':'UpperChest','Head':'Neck','Satchel':'Hips','Bell':'UpperChest'}
for s,x in(('Left',1),('Right',-1)):
    J.update({s+'Shoulder':(x*.03,.012,1.285),s+'UpperArm':(x*.137,.012,1.258),s+'LowerArm':(x*.250,.012,1.062),s+'Hand':(x*.356,-.010,.870),
      s+'Fingers1':(x*.396,-.020,.797),s+'Fingers2':(x*.414,-.025,.763),s+'Thumb1':(x*.366,-.042,.843),s+'Thumb2':(x*.378,-.068,.808),
      s+'UpperLeg':(x*.090,.002,.845),s+'LowerLeg':(x*.103,-.006,.475),s+'Foot':(x*.121,.014,.105),s+'Toes':(x*.146,-.100,.035)})
    PAR.update({s+'Shoulder':'UpperChest',s+'UpperArm':s+'Shoulder',s+'LowerArm':s+'UpperArm',s+'Hand':s+'LowerArm',s+'Fingers1':s+'Hand',s+'Fingers2':s+'Fingers1',s+'Thumb1':s+'Hand',s+'Thumb2':s+'Thumb1',
      s+'UpperLeg':'Hips',s+'LowerLeg':s+'UpperLeg',s+'Foot':s+'LowerLeg',s+'Toes':s+'Foot'})
J.update({'Satchel':(.13,-.02,.95),'Bell':(.002,-.135,1.25)})
J={k:np.array(v,float) for k,v in J.items()}
HEAD=np.array([0,-.006,1.385])      # chin level, head parts are made around it
parts=[]
def part(obj,name,V,F,C,W,A=None,S=None,mat='paint',UV=None,NV=None):
    V=np.asarray(V,float);F=[tuple(int(i) for i in f) for f in F];C=[C]*len(F) if isinstance(C,str) else list(C)
    vol=0
    for f in F:
        for j in range(1,len(f)-1): vol+=V[f[0]]@np.cross(V[f[j]],V[f[j+1]])
    if vol<0: F=[f[::-1] for f in F];UV=[u[::-1] for u in UV] if UV else None
    W={k:np.broadcast_to(np.asarray(v,float),len(V)).copy() for k,v in W.items()};t=sum(W.values());W={k:v/t for k,v in W.items()}
    p=dict(obj=obj,name=name,V=V,F=F,C=C,A=np.ones(len(V)) if A is None else np.asarray(A,float),S={(min(a,b),max(a,b)) for a,b in(S or [])},W=W,mat=mat,UV=UV,NV=NV);parts.append(p);return p
def loft(R,cap=(1,1),closed=False):
    """rings (m,n,3) -> V,F ; face order: row by row"""
    R=np.asarray(R,float);m,n=R.shape[:2];V=R.reshape(-1,3);F=[(i*n+j,i*n+(j+1)%n,((i+1)%m)*n+(j+1)%n,((i+1)%m)*n+j) for i in range(m if closed else m-1) for j in range(n)]
    if not closed:
        if cap[0]:F.append(tuple(range(n))[::-1])
        if cap[1]:F.append(tuple((m-1)*n+j for j in range(n)))
    return V,F
def rowedges(i,n): return [(i*n+j,i*n+(j+1)%n) for j in range(n)]
def ring(c,ax,ay,rx0,rx1,ry0,ry1,n,ex=2.2,ph=0.):
    """superellipse: rx0/rx1 half width on -ax/+ax, ry0/ry1 on -ay/+ay. starts at -ay (front)"""
    t=np.linspace(0,2*np.pi,n,endpoint=False)+ph;s,k=np.sin(t),-np.cos(t);e=2/ex;x=np.sign(s)*np.abs(s)**e;y=np.sign(k)*np.abs(k)**e
    return np.asarray(c)+np.outer(np.where(x<0,x*rx0,x*rx1),ax)+np.outer(np.where(y<0,y*ry0,y*ry1),ay)
X,Y,Z=np.eye(3)
def chainw(z,names,zs,soft):
    """weights along a chain: bone i rules between zs[i] and zs[i+1]"""
    W={};z=np.asarray(z,float);acc=np.ones(len(z))
    for i,b in enumerate(names):
        up=np.zeros(len(z)) if i==len(names)-1 else sm((z-zs[i]+soft[i])/(2*soft[i]));W[b]=acc*(1-up);acc=acc*up
    return W
TORSO=dict(names=['Hips','Spine','Chest','UpperChest'],zs=[.965,1.075,1.175],soft=[.045,.05,.05])
def torsow(V): return chainw(V[:,2],**TORSO)
# ---------------------------------------------------------------- jacket
#        z    half width, front, back: measured in the turnaround
JACKET=[(.900,.137,.116,.092),(.907,.145,.125,.099),(.948,.147,.128,.101),(.956,.150,.136,.106),(.984,.151,.141,.109),(1.022,.139,.136,.108),(1.058,.126,.130,.106),(1.092,.121,.130,.106),(1.124,.131,.136,.108),
      (1.158,.139,.141,.110),(1.190,.139,.138,.112),(1.222,.139,.126,.112),(1.250,.133,.110,.108),(1.277,.116,.092,.098),(1.302,.090,.074,.084),(1.320,.068,.060,.066),(1.328,.048,.045,.048)]
def torso_y(x,z,front):
    """where the jacket's surface is"""
    q=np.array(JACKET);w,f,b=(np.interp(z,q[:,0],q[:,i]) for i in(1,2,3));k=np.clip(1-np.abs(np.asarray(x)/w)**2.5,0,1)**(1/2.5);return .004-f*k if front else .004+b*k
def jacket():
    n=36
    rows=JACKET
    R=np.stack([ring((0,.004,z),X,Y,w,w,f,b,n,2.5) for z,w,f,b in rows]);m=len(rows);V,F0=loft(R)
    F=[];C=[];j0,b1=COL['jacket'],COL['jacketB']
    def quilt(i,j):
        a=(j+.5)/n*360;front=a<90 or a>270;d=min(a,360-a)           # degrees from the front middle
        z=(rows[i][0]+rows[i+1][0])/2
        if front: return z>1.170+.035*np.clip((40-d)/40,0,1)**.7 and i<m-2
        return z>1.195 and i<m-2
    for i in range(m-1):
        for j in range(n):
            a,b,c,d=F0[i*n+j]
            if quilt(i,j):   # lines run along the diagonals between odd points: diamonds
                if (i+j)%2: tr=[((a,b,c),(i,j+1)),((a,c,d),(i+1,j))]
                else: tr=[((a,b,d),(i,j)),((b,c,d),(i+1,j+1))]
                for t,(ci,cj) in tr: F.append(t);C.append(COL['jacketC'] if (cj%n)%2 else b1)
            else:
                F.append((a,b,c,d))
                if i in(0,1): C.append(COL['rib'] if j%2 else COL['ribB'])
                else: C.append(j0 if (sum(j>=e for e in(4,9,14,18,22,27,32))%2) else COL['jacketD'])     # a line where the colour steps: back seam, side seams
    F+=F0[-2:];C+=[COL['rib'],j0];S=rowedges(2,n)+rowedges(1,n)
    A=np.ones(len(V));part('pilot','jacket',V,F,C,torsow(V),A,S)
    # zip and collar
    pr=[((0,.004-f-.001,z)) for z,w,f,b in rows[1:-3]];
    for x in(-1,1):   # slanted front pockets
        q=[(x*(.062+.026*t),1.052-.070*t) for t in(0,.5,1)];ribbon('pocket',[(a,float(torso_y(a,z,True))+.0005,z) for a,z in q],[(x*.45,-1,0)]*3,.012,.0035,COL['jacket'])
    ribbon('zip',pr,[(0,-1,.0)]*len(pr),.011,.006,COL['zip'])
    n=20;R=[]
    for z,r,k in((1.300,.060,.004),(1.330,.062,.006),(1.362,.066,.004),(1.366,.063,-.002),(1.362,.058,-.004),(1.325,.052,0),(1.298,.050,0)): R.append(ring((0,.008+k,z),X,Y,r,r,r*.98,r*1.02,n,2))
    V,F=loft(R,closed=True)
    V[:,2]-=.020*np.exp(-(V[:,0]/.03)**2)*(V[:,1]<0)
    0 and part('pilot','collar',V,F,COL['jacketB'],{'UpperChest':.6,'Neck':.4},S=rowedges(3,n))
def frames(p,up):
    p=np.asarray(p,float);t=nrm(np.gradient(p,axis=0));u=np.asarray(up,float);u=np.broadcast_to(u,p.shape);u=nrm(u-t*(u*t).sum(1,keepdims=True));return t,u,np.cross(t,u)
def ribbon(name,p,nn,w,t,col,W=None,obj='pilot',closed=False,prof=None,sharp=True):
    """closed strap with a rectangular section, bevelled outside"""
    p=np.asarray(p,float);T=np.roll(p,-1,0)-np.roll(p,1,0) if closed else np.gradient(p,axis=0);T=nrm(T);nn=np.asarray(nn,float);nn=nrm(nn-T*(nn*T).sum(1,keepdims=True));b=np.cross(T,nn);w=np.broadcast_to(w,len(p));t=np.broadcast_to(t,len(p))
    pr=[(-1,-.3),(-1,1),(1,1),(1,-.3)];R=np.stack([p+b*(x*w/2)[:,None]+nn*(y*t)[:,None] for x,y in pr],1);V,F=loft(R,closed=closed);k=len(pr);m=len(p)
    S=[(i*k+j,((i+1)%m)*k+j) for i in range(m if closed else m-1) for j in(1,2)] if sharp else []
    if not closed:S+=rowedges(0,k)+rowedges(m-1,k)
    return part(obj,name,V,F,col,torsow(V) if W is None else (W(V) if callable(W) else W),S=S)
def sleeves():
    n=16;PJ=[2,3,4,5];patch=lambda j:j in PJ    # columns at the back of the arm
    rows=[(-.050,.034),(-.032,.050),(-.008,.0585),(.020,.058),(.048,.057),(.076,.0555),(.104,.053),(.132,.051),(.162,.050),(.188,.050),(.212,.049),(.236,.049),(.264,.050),(.296,.0515),(.330,.053),(.368,.053),(.388,.047),(.394,.0415),(.430,.041),(.438,.034)]
    for s,x in(('Left',1),('Right',-1)):
        a,b,c=J[s+'UpperArm'],J[s+'LowerArm'],J[s+'Hand'];L1=np.linalg.norm(b-a);d1,d2=nrm(b-a),nrm(c-b);R=[];ss=[]
        for q,r in rows:
            k=sm((q-L1+.03)/.06);p=a+d1*min(q,L1)+d2*max(q-L1,0);d=nrm(d1*(1-k)+d2*k);out=nrm(np.cross(d,Y)*x*-1);out=out if out[2]>0 else -out;fr=np.cross(d,out);fr=fr if fr[1]<0 else -fr   # out: upper/outer side, fr: front
            sag=.004*sm((q-.05)/.1);R.append(ring(p-out*sag*0,fr*-1*x if False else -fr,-out,r*.94,r*.94,r*1.02,r*1.0,n,2.1));ss.append(q)
        R=np.array(R);V,F0=loft(R);F=[];C=[];m=len(rows)
        for i in range(m-1):
            for j in range(n):
                q=F0[i*n+j];z=(ss[i]+ss[i+1])/2;ang=min((j+.5)/n*360,360-(j+.5)/n*360)
                if .0<z<.110 and ang<150 and i>=2:
                    a_,b_,c_,d_=q
                    if (i+j)%2: tr=[((a_,b_,c_),j+1),((a_,c_,d_),j)]
                    else: tr=[((a_,b_,d_),j),((b_,c_,d_),j+1)]
                    for t,cj in tr:F.append(t);C.append(COL['jacketC'] if (cj%n)%2 else COL['jacketB'])
                elif 8<=i<=12 and patch(j):
                    a_,b_,c_,d_=q;J0,J1=COL['jacketB'],COL['jacket'];corner=(i in(8,12),j in(PJ[0],PJ[-1]))
                    if all(corner):   # cut corners: (outside, inside)
                        o,n_={(8,PJ[0]):((a_,b_,d_),(b_,c_,d_)),(12,PJ[0]):((a_,c_,d_),(a_,b_,c_)),(8,PJ[-1]):((a_,b_,c_),(a_,c_,d_)),(12,PJ[-1]):((b_,c_,d_),(a_,b_,d_))}[(i,j)];F+=[o,n_];C+=[J1,J0]
                    else: F.append(q);C.append(J0)
                else: F.append(q);C.append((COL['rib'] if j%2 else COL['ribB']) if i>=m-3 else COL['jacket'])
        F+=F0[-2:];C+=[COL['jacket'],COL['rib']];st=np.repeat(ss,n)
        k=sm((st-L1+.045)/.09);sh=.35*sm((.03-st)/.07);W={s+'Shoulder':(1-k)*sh,s+'UpperArm':(1-k)*(1-sh),s+'LowerArm':k}
        part('pilot','sleeve'+s,V,F,C,W,S=rowedges(17,n)+rowedges(18,n))
# ---------------------------------------------------------------- trousers and boots
FOLD='#2c2722'   # trouser colour in the shade tone of the look: fold shapes painted flat, asked for by the coordinator
def legs():
    n=20
    #      z    inner  outer  front  back
    rows=[(.945,0,.116,.092,.080),(.90,0,.134,.106,.090),(.86,0,.152,.112,.112),(.82,0,.163,.112,.116),(.785,.002,.169,.114,.110),(.75,.008,.175,.115,.098),(.69,.015,.175,.114,.084),(.62,.027,.170,.104,.074),(.575,.032,.167,.099,.070),(.545,.035,.166,.096,.068),(.522,.037,.165,.093,.067),(.500,.040,.165,.088,.069),(.474,.043,.167,.081,.074),(.448,.044,.171,.076,.081),(.424,.043,.176,.073,.087),(.402,.042,.179,.072,.089),(.380,.045,.177,.071,.085),(.360,.046,.180,.071,.083),(.342,.046,.184,.070,.082),(.328,.054,.180,.062,.070),(.318,.066,.166,.052,.056)]
    # painted folds: row, first column, how many columns, both ends pointed. Columns run from the front to her left
    def cols(x,c): return c%n if x>0 else (-c)%n
    # as in the approved picture: a wedge from each side at the knee, three slanting ones over the boot. The middle is two rows high
    folds=((9,16,4),(10,2,5),(13,17,5),(15,1,5),(16,13,4),(9,9,4),(13,8,4))
    for s,x in(('Left',1),('Right',-1)):
        R=[]
        for i,(z,a,b,f,bk) in enumerate(rows):
            c=np.array([x*(a+b)/2,.002,z]);h=(b-a)/2;R.append(ring(c,X,Y,h,h,f,bk,n,2.6 if z>.8 else 2.2))
        R=np.array(R);t=np.linspace(0,2*np.pi,n,endpoint=False)
        for i,(z,*_) in enumerate(rows):
            c=R[i].mean(0);g=.030*np.exp(-((z-.385)/.05)**2)+.022*np.exp(-((z-.52)/.04)**2);R[i]=c+(R[i]-c)*(1+g*np.sin(2*t*x+z*48+(x>0)*1.3))[:,None]
            R[i][:,2]+=(np.exp(-((z-.40)/.055)**2)+np.exp(-((z-.52)/.035)**2))*.024*np.sin(2*t*x+(x>0)*1.1+z*20)
        V,F=loft(R);C=[COL['trouser']]*len(F);A=np.ones(len(V))
        for r,c0,m in folds:
            for k in range(m):
                c=cols(x,c0+k+(x<0));fi=r*n+c;f=F[fi]
                if f is None: continue
                first=(k==0)==(x>0) if k in(0,m-1) else None
                if first is None: C[fi]=FOLD;A[list(f)]=0
                else:   # pointed end: half the face
                    a_,b_,c_,d_=f       # a,b upper row, d,c lower row; b,c on the side of the higher column
                    dark,light=((b_,c_,a_),(a_,c_,d_)) if first else ((a_,b_,d_),(b_,c_,d_))
                    F[fi]=None;F+=[dark,light];C+=[FOLD,COL['trouser']];A[list(dark)]=0
            for k in range(1,m-1):
                c=cols(x,c0+k+(x<0));fi=(r+1)*n+c;f=F[fi]
                if f is None: continue
                if m==3 or 1<k<m-2: C[fi]=FOLD;A[list(f)]=0
                else:
                    a_,b_,c_,d_=f;dark,light=((a_,b_,c_),(a_,c_,d_)) if (k==1)==(x>0) else ((a_,b_,d_),(b_,c_,d_));F[fi]=None;F+=[dark,light];C+=[FOLD,COL['trouser']];A[list(dark)]=0
        C=[c for c,f in zip(C,F) if f is not None];F=[f for f in F if f is not None]
        z=V[:,2];k=sm((.475+.05-z)/.10);W={'Hips':sm((z-.80)/.10)*.9+.1*sm((z-.74)/.05),s+'UpperLeg':0,s+'LowerLeg':0};W[s+'UpperLeg']=(1-W['Hips'])*(1-k);W[s+'LowerLeg']=(1-W['Hips'])*k
        part('pilot','leg'+s,V,F,C,W,A)
        # welt of the back pocket
        p=np.array([[x*q,0,.866-.004*abs(q-.07)/.03] for q in(.042,.070,.098)]);w_,b_=.156,.115;p[:,1]=.002+b_*(1-np.abs(np.abs(p[:,0])-.078)**2.6/.078**2.6)**(1/2.6)+.0005;ribbon('welt',p,[(0,1,.05)]*3,.011,.0035,COL['trouser'],{'Hips':1.})
def boots():
    n=16
    for s,x in(('Left',1),('Right',-1)):
        a=J[s+'Foot'];fd=nrm(np.array([x*.20,-1,0]));sd=np.array([-fd[1],fd[0],0])*1.
        #  forward, height, tilt, half width, front, back
        q=[(0,.330,0,.054,.055,.055),(0,.322,0,.058,.059,.059),(0,.27,0,.056,.057,.060),(0,.215,2,.052,.053,.058),(0,.165,4,.047,.050,.053),(.002,.130,10,.046,.053,.052),(.008,.104,25,.045,.058,.060),(.022,.085,48,.046,.060,.085),(.052,.066,72,.048,.051,.062),(.082,.057,84,.052,.047,.046),(.116,.052,90,.054,.042,.042),(.146,.048,90,.052,.037,.038),(.168,.044,92,.042,.029,.034),(.180,.041,94,.022,.015,.024)]
        R=[]
        for f,h,t,w,fr,bk in q:
            t=np.radians(t);d=fd*np.cos(t)+Z*np.sin(t);c=np.array([a[0],a[1],0])+fd*f+Z*h;R.append(ring(c,sd,-d,w,w,fr,bk,n,2.3))
        R=np.array(R);R[...,2]=np.maximum(R[...,2],.018);V,F=loft(R);g=(V-np.array([a[0],a[1],0]))@fd
        k=sm((.135-V[:,2]+.02)/.05)*sm((g+.2)/.1);toe=sm((g-.105)/.05)*(V[:,2]<.12);W={s+'LowerLeg':1-k,s+'Foot':k*(1-toe),s+'Toes':k*toe}
        part('pilot','boot'+s,V,F,[COL['leather'] if (i%n)<n//2 else '#82563c' for i in range(len(F)-2)]+[COL['leather']]*2,W)
        # sole
        n2=22;t=np.linspace(0,2*np.pi,n2,endpoint=False);out=[]
        for u in t:
            c,sn=-np.cos(u),np.sin(u);L=.120 if c>0 else .126;w=.050+.008*np.clip(c,0,1)-.010*np.exp(-((c+.15)/.3)**2);e=.82;out.append(np.array([a[0],a[1],0])+fd*(.076+L*np.sign(c)*abs(c)**e)+sd*(w*np.sign(sn)*abs(sn)**e))
        out=np.array(out);g=(out-np.array([a[0],a[1],0]))@fd;arch=np.exp(-((g-.035)/.030)**4)*.013;lo=out+Z*(arch[:,None]);V,F=loft([lo,out+Z*.026,out*1+Z*.030-(out-out.mean(0))*.06])
        g=(V-np.array([a[0],a[1],0]))@fd;toe=sm((g-.105)/.05);part('pilot','sole'+s,V,F,COL['sole'],{s+'Foot':1-toe,s+'Toes':toe},S=rowedges(0,n2)+rowedges(1,n2))
        # straps
        for z,wd,r,tilt in((.297,.026,(.0590,.0590,.0605),0),(.118,.024,(.0500,.0585,.0590),18)):
            m=16;tt=np.linspace(0,2*np.pi,m,endpoint=False);c=np.array([a[0],a[1],z])+fd*(.004 if tilt else 0);T=np.radians(tilt);d=fd*np.cos(T)+Z*np.sin(T);p=ring(c,sd,-d,r[0],r[0],r[1],r[2],m,2.2)
            nn=p-c;ribbon('strap',p,nn,wd,.009,COL['leather'],W={s+'LowerLeg':1.} if not tilt else {s+'LowerLeg':.35,s+'Foot':.65},closed=True)
            o=sd*x;i=(p@o).argmax();buckle(p[i]+o*.010,o,Z if not tilt else d*0+Z,.030,.036,{s+'LowerLeg':1.} if not tilt else {s+'LowerLeg':.35,s+'Foot':.65})
def buckle(c,n,up,w,h,W,obj='pilot',t=.007,col='bell'):
    n=nrm(n);up=nrm(np.asarray(up,float)-n*(np.asarray(up)@n));s=np.cross(up,n);k=[(-1,-1),(1,-1),(1,1),(-1,1)];a=.62;R=[]
    for (f,o) in((1,0),(1,1),(a,1),(a,0)): R.append([c+s*x*f*w/2+up*y*f*h/2+n*o*t for x,y in k])
    V,F=loft(np.array(R),closed=True);S=[e for i in range(4) for e in rowedges(i,4)]+[(i*4+j,((i+1)%4)*4+j) for i in range(4) for j in range(4)];part(obj,'buckle',V,F,COL[col],W,S=S)
# ---------------------------------------------------------------- hands
def hands():
    for s,x in(('Left',1),('Right',-1)):
        h=J[s+'Hand'];k1=J[s+'Fingers1'];d=nrm(k1-h);pn=nrm(np.cross(d,Y))*1.;pn=pn if pn[2]<0 else -pn;pn=nrm(pn-d*(pn@d));fr=nrm(np.cross(pn,d));fr=fr if fr[1]<0 else -fr   # pn: palm side (down/inwards), fr: thumb side
        n=12;R=[]
        for q,w,t in((-.030,.030,.026),(-.005,.029,.023),(.020,.036,.020),(.050,.043,.020),(.078,.043,.018),(.088,.040,.015)): R.append(ring(h+d*q,fr,pn,w,w,t,t,n,2.6))
        V,F=loft(R);part('pilot','palm'+s,V,F,COL['glove'],{s+'LowerArm':.35*sm((.005-((V-h)@d))/.02),s+'Hand':1-.35*sm((.005-((V-h)@d))/.02)})
        # four fingers: the glove ends after the first joint
        for i,(o,L,r) in enumerate(((.030,.072,.0105),(.010,.080,.0108),(-.0105,.075,.0104),(-.030,.060,.0092))):
            b=h+d*(.080-abs(i-1.2)*.004)+fr*o;C=[];R=[];cut=.030
            rw=[(-.012,1.15),(.012,1.18),(cut,1.16),(cut+.0005,.93),(L*.62,.92),(L*.88,.80),(L,.42)]
            for q,k in rw: R.append(ring(b+d*q,fr,pn,r*k,r*k,r*k,r*k,6,2,.0))
            V,F=loft(R);m=len(rw);C=[COL['glove']]*(3*6)+[COL['skin']]*(3*6)+[COL['glove'],COL['skin']];g=(V-b)@d;j2=np.linalg.norm(J[s+'Fingers2']-J[s+'Fingers1'])
            f1=sm((g-.0+.010)/.016);f2=sm((g-j2+.007)/.014);A=np.ones(len(V));part('pilot','finger',V,F,C,{s+'Hand':1-f1,s+'Fingers1':f1*(1-f2),s+'Fingers2':f1*f2},A)
        a,b,=J[s+'Thumb1'],J[s+'Thumb2'];dt=nrm(b-a);L=np.linalg.norm(b-a);R=[];rw=[(-.022,.0150),(.004,.0158),(.022,.0135),(.0225,.0112),(.045,.0112),(.060,.0090),(.066,.0048)];u=nrm(np.cross(dt,pn))
        for q,r in rw:R.append(ring(a+dt*q,u,np.cross(dt,u),r,r,r,r,7,2))
        V,F=loft(R);g=(V-a)@dt;f1=sm((g+.012)/.02);f2=sm((g-L+.008)/.016);part('pilot','thumb'+s,V,F,[COL['glove']]*14+[COL['skin']]*28+[COL['glove'],COL['skin']],{s+'Hand':1-f1,s+'Thumb1':f1*(1-f2),s+'Thumb2':f1*f2})
# ---------------------------------------------------------------- scarf, bell, satchel
def wrap():
    """three loose rolls round the neck: the lowest one hangs in front"""
    n=16;V,F=loft([ring((0,.006,z),X,Y,r,r,r+f,r,n,2) for z,r,f in((1.300,.080,.0),(1.302,.090,.004),(1.345,.088,.004),(1.375,.080,.002),(1.378,.070,.002))]);V[:,2]-=np.where(V[:,1]<.006,.046*np.clip(-(V[:,1]-.006)/.085,0,1)**1.2,0)*sm((V[:,2]-1.32)/.05);part('pilot','wrapin',V,F,COL['scarf'],{'UpperChest':.6,'Neck':.4})   # so that nothing shows between them
    # the jacket's standing collar, open in front
    g=np.linspace(np.radians(30),np.radians(330),19);C=[]
    for z,r in((1.325,.064),(1.394,.071),(1.394,.066),(1.325,.059)): C.append(np.stack([r*np.sin(g),.008-r*1.0*np.cos(g),z-.024*np.clip(np.cos(g),0,1)],1))
    V,F=loft(np.stack(C,1));part('pilot','collar',V,F,'#27474a',{'UpperChest':.5,'Neck':.5})
    n=40;m=14;SH='#bf5c30';fold=lambda a,c,h:np.clip(1-(np.angle(np.exp(1j*(a-c)))/h)**2,0,1)
    # roll: middle height, half widths side/front/back, half height, thickness, drop in front, lean; its folds: where, how long, height on the roll, slope, width
    for k,(z,rx,rf,rb,hz,th,drop,tilt,fo) in enumerate(((1.378,.082,.080,.072,.026,.016,.040,.10,((.5,1.2,.1,.35,.5),(2.7,.9,-.3,-.4,.45),(-1.6,.9,.2,.4,.4))),(1.352,.096,.082,.084,.027,.021,.040,.25,((-.55,1.1,.15,-.4,.5),(1.5,1.0,-.1,.45,.45),(3.3,.9,.2,.4,.45))),(1.324,.102,.082,.090,.028,.023,.044,.45,((.25,1.3,.2,.3,.5),(-1.7,1.0,.1,-.4,.45),(2.5,1.0,-.1,-.35,.5))))):
        t=np.linspace(0,2*np.pi,n,endpoint=False);R=[];WF=[]
        for a in t:
            s,c=np.sin(a),-np.cos(a);f=np.clip(-c,0,1);o=np.array([s*rx,c*(rf if c<0 else rb),0]);o=o*(1+.030*np.sin(2*a+k*2)+.014*np.sin(5*a+k));cc=np.array([0,.010,z-drop*f**1.9+.004*(1-f)*(k==0)+.006*np.sin(3*a+k*2)])+o;u=nrm(o)
            # the places round the roll: two of them follow the fold, which opens and closes
            g=[(fold(a,A,H),q0+sl*np.angle(np.exp(1j*(a-A))),W_) for A,H,q0,sl,W_ in fo];j=int(np.argmax([x[0] for x in g]));w_,q0,W_=g[j];fw=W_*w_**.8;q0=q0*sm(w_*3);WF.append(fw)
            q=np.concatenate([[q0-fw/2,q0,q0+fw/2],q0+fw/2+(2*np.pi-fw)*np.arange(1,m-2)/(m-2)]);tw=tilt*f+.25*np.sin(2*a+k);h=hz*(1+.10*np.sin(3*a+1+k));w=th*(1+.10*np.sin(4*a+k*3))
            dent=np.zeros(m);dent[1]=.0085*w_;x=np.cos(q)*w*(1+.06*np.cos(3*q+2*a))-dent;y=np.sin(q)*h;R.append(cc+np.outer(x*np.cos(tw)+y*np.sin(tw)*.55,u)+np.outer(y*np.cos(tw)-x*np.sin(tw)*.4,Z))
        V,F=loft(R,closed=True);cs=[SH if i%m==0 and WF[i//m]+WF[(i//m+1)%n]>.06 else COL['scarf'] for i in range(len(F))];A=np.ones(len(V))
        for i in range(n):
            for j in(0,1,2): A[i*m+j]=0
        part('pilot','wrap%d'%k,V,F,cs,{'UpperChest':(.45,.65,.8)[k],'Neck':(.55,.35,.2)[k]},A)
SCARF0=np.array([-.082,.098,1.322])
def tail(cuts=40,L=1.42):
    """dead straight along y. Rolled cloth: narrow at the knot, two lengthwise folds that open and close, one full twist, waving edges, a forked end. Its under side is darker"""
    m=11;N=2*m-2;R=[];SH='#c05c30';UN='#cd6936';S0=np.interp(np.linspace(0,1,cuts+1),[0,.16,.62,1],[0,.12,.44,1]);O=[]
    for i,s in enumerate(S0):
        o1=np.clip(1-((s-.10)/.16)**2,0,1)**.6+np.clip(1-((s-.66)/.17)**2,0,1)**.6;o2=np.clip(1-((s-.22)/.13)**2,0,1)**.6+np.clip(1-((s-.86)/.17)**2,0,1)**.6;O.append((o1,o2))
        f1=-.36+.10*np.sin(s*7);f2=.38+.10*np.sin(s*6+2);w1,w2=.012+.13*o1,.012+.13*o2;a0=np.array([-1,-.80,f1-w1,f1,f1+w1,(f1+f2)/2,f2-w2,f2,f2+w2,.80,1])
        w=.050+.110*sm(s/.20)+.030*sm((s-.15)/.85);y=s*L+(.105*np.abs(a0)+.02*a0 if i==cuts else .040*np.abs(a0) if i==cuts-1 else 0*a0)
        h=(.014*(1-sm(s/.4))+.006)*np.cos(a0*np.pi*1.2+.6*np.sin(s*5))+.016*sm(s/.3)*np.sin(s*15+a0*1.2)*np.abs(a0)**1.5;h[3]-=.011*o1;h[7]-=.011*o2
        tw=2*np.pi*sm((s-.12)/.34)+.30*np.sin(s*12+.4)*sm(s/.12);sq=1-.30*np.exp(-((s-.29)/.10)**2);t=.0050+.004*(1-sm(s/.2));e=t*np.sqrt(np.clip(1-a0**2*.9,0,1));x=a0*w/2*sq
        q=np.vstack([np.stack([x,h+e],1),np.stack([x,h-e],1)[::-1][1:-1]]);ys=np.concatenate([y,y[::-1][1:-1]]);c,k=np.cos(tw),np.sin(tw);R.append(SCARF0+np.stack([q[:,0]*c-q[:,1]*k,ys,q[:,0]*k+q[:,1]*c],1))
    V,F=loft(R);C=[COL['scarf']]*len(F)
    for i,f in enumerate(F):
        if len(f)==4 and i<cuts*N:
            r,j=divmod(i,N);C[i]=UN if j>=m-1 else SH if (j==2 and O[r][0]+O[r+1][0]>.2) or (j==6 and O[r][1]+O[r+1][1]>.2) else COL['scarf']
    A=np.ones(len(V))
    for i in range(cuts+1):
        for j in range(1,m-1): A[i*N+j]=0
    part('scarf','scarf',V,F,C,{'UpperChest':1.},A,S=[(i*N+j,(i+1)*N+j) for i in range(cuts) for j in(0,m-1)]+rowedges(cuts,N))
BELL0=np.array([.002,-.152,1.232])
def bell():
    c=BELL0;r=.024;n=14;R=[ring(c+Z*z,X,Y,w,w,w,w,n,2) for z,w in((-.052,.007),(-.050,.015),(-.040,.0225),(-.0285,.0245),(-.0275,.0268),(-.0225,.0268),(-.0215,.0245),(-.010,.0215),(-.001,.013),(.003,.005),(.012,.0055),(.014,.002))]
    V,F=loft(R);part('bell','bell',V,F,COL['bell'],{'Bell':1.},S=rowedges(4,n)+rowedges(5,n))
    # slot
    V,F=loft([ring(c+Z*-.050+np.array([0,-.0,0])+Y*y,X,Z,.0045,.0045,.0045,.0045,6,2) for y in(-.021,.021)]);part('bell','slot',V,F,'#2e2019',{'Bell':1.})
    for x in(-1,1):
        p=np.array([[x*.055,-.112,1.296],[x*.034,-.132,1.268],[x*.009+.002,-.150,1.242]]);ribbon('cord',p,[(0,-1,.2)]*3,.0075,.007,COL['dark'])
BAG=dict(c=np.array([.190,-.138,.806]),n=nrm(np.array([.50,-.86,.05])),w=.200,h=.215,d=.078)
def harness():
    """leather straps she hangs in: waist, two over the shoulders that cross on the back, one round each thigh"""
    L=COL['leather'];zw=1.035;t=np.linspace(0,2*np.pi,22,endpoint=False);w=np.interp(zw,[r[0] for r in JACKET],[r[1] for r in JACKET]);e=2/2.5
    x=np.sign(np.sin(t))*np.abs(np.sin(t))**e*w;c=-np.cos(t);q=np.array(JACKET);f,b=(np.interp(zw,q[:,0],q[:,k]) for k in(2,3));y=.004+np.sign(c)*np.abs(c)**e*np.where(c<0,f,b);P=np.stack([x,y,np.full(22,zw)],1);nn=P-[0,.004,zw]
    ribbon('harness',P+nrm(nn)*.003,nn,.036,.010,L,closed=True)
    for s,x in(('Left',1),('Right',-1)):
        ty=lambda a,z,f:float(torso_y(a,z,f));Q=[(x*a,ty(a,z,1)-.004,z) for a,z in((.070,1.035),(.074,1.120),(.080,1.200),(.084,1.255))]+[(x*.088,-.066,1.303),(x*.088,-.012,1.328),(x*.084,.046,1.310)]+[(x*a,ty(a,z,0)+.005,z) for a,z in((.066,1.262),(.030,1.205),(-.012,1.140),(-.050,1.075),(-.070,1.035))]
        Q=np.array(Q);d=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(Q,axis=0),axis=1))]);u=np.linspace(0,d[-1],17);Q=np.stack([np.interp(u,d,Q[:,k]) for k in range(3)],1);Q[1:-1]=.5*Q[1:-1]+.25*(Q[2:]+Q[:-2])
        m=np.stack([Q[:,0]*.25,Q[:,1]-.004,np.where(Q[:,2]>1.25,(Q[:,2]-1.21)*1.6,0)],1);ribbon('harness',Q+nrm(m)*.004,m,.032,.010,L)
        # thigh: a little outside the trousers
        zt=.742;n=14;t=np.linspace(0,2*np.pi,n,endpoint=False);cx=x*.0915;P=np.stack([cx+np.sin(t)*.090,-.006-np.cos(t)*.112,zt+x*np.sin(t)*.022],1);nn=np.stack([np.sin(t),-np.cos(t),0*t],1)
        ribbon('harness',P,nn,.034,.009,L,lambda V:{s+'UpperLeg':np.ones(len(V))},closed=True)
        buckle(np.array([cx+x*.045,.100,zt+.010]),(x*.42,1,0),(0,0,1),.040,.036,{s+'UpperLeg':1.},t=.012)
def satchel():
    B=BAG;c,n=B['c'],B['n'];up=nrm(np.array([.10,.05,1.]));up=nrm(up-n*(up@n));sd=nrm(np.cross(up,n));w,h,d=B['w'],B['h'],B['d'];W={'Satchel':1.};lea=COL['leather'];m=20
    # body: rings from back to front
    R=[]
    for e,k in((-.5,.90),(-.42,.99),(0,1.02),(.40,1.0),(.5,.93)):
        q=ring(c+n*e*d,sd,-up,w/2*k,w/2*k,h/2*k,h/2*(1 if e>-.4 else .97)*k,m,5.,ph=np.pi/m);R.append(q)
    V,F=loft(R);part('pilot','bag',V,F,lea,W,S=rowedges(1,m)+rowedges(3,m))
    # flap: a thick bent sheet
    prof=[(-.52,.36),(-.50,.52),(-.20,.585),(.28,.575),(.50,.51),(.555,.32),(.57,.05),(.555,-.12)];nu=9;top=[];bot=[]
    P=np.array(prof)*[d,h];tt=nrm(np.gradient(P,axis=0));no=np.stack([-tt[:,1],tt[:,0]],1);no=no*np.sign((no*(P-[0,0])).sum(1).mean())
    def pt(e,b,u): return c+n*e+up*b+sd*u
    for i in range(len(P)):
        a,b=[],[]
        for j,u in enumerate(np.linspace(-1,1,nu)):
            ww=w/2*1.06*u;q=P[i].copy();end=(i>=len(P)-2);q[1]+=(.020*abs(u)**4 if i==len(P)-1 else 0)
            a.append(pt(*(q+no[i]*.010),ww));b.append(pt(*q,ww*.985))
        top.append(a);bot.append(b)
    R=[t+b[::-1] for t,b in zip(top,bot)];V,F=loft(np.array(R));k=2*nu;S=rowedges(len(P)-1,k)+rowedges(0,k)+[(i*k+j,(i+1)*k+j) for i in range(len(P)-1) for j in(0,nu-1)];part('pilot','flap',V,F,lea,W,S=S)
    for u in(-.50,.50):
        p=[pt(*(P[i]+no[i]*.011),w/2*u) for i in(4,5,6,7)];p.append(pt(P[7][0]-.002,P[7][1]-.026,w/2*u));p.append(pt(.505*d+.004,P[7][1]-.060,w/2*u));ribbon('bagstrap',p,[n]*len(p),.026,.009,lea,W);buckle(pt(P[7][0]+.012,P[7][1]-.012,w/2*u),n,up,.036,.034,W)
    sling(c,n,up,sd,w,h,d);pouch()
def pouch():
    """the small bag on her right hip, behind (approved kite picture)"""
    n=nrm(np.array([-.80,.60,.06]));up=nrm(np.array([0,0,1.])-n*n[2]);sd=nrm(np.cross(up,n));c=np.array([-.132,.106,.892]);W={'Hips':.75,'RightUpperLeg':.25};lea=COL['leather'];m=12;w,h,d=.135,.115,.058
    R=[ring(c+n*e*d,sd,-up,w/2*k,w/2*k,h/2*k,h/2*k,m,4.5,ph=np.pi/m) for e,k in((-.5,.92),(-.35,1.),(.35,1.),(.5,.90))];V,F=loft(R);part('pilot','pouch',V,F,lea,W,S=rowedges(1,m)+rowedges(2,m))
    prof=np.array([(-.52,.40),(-.40,.56),(.30,.56),(.56,.42),(.60,.02)])*[d,h];tt=nrm(np.gradient(prof,axis=0));no=np.stack([-tt[:,1],tt[:,0]],1);no=no*np.sign((no*prof).sum(1).mean());R=[]
    for i in range(len(prof)):
        a=[c+n*(prof[i]+no[i]*.007)[0]+up*(prof[i]+no[i]*.007)[1]+sd*w*.53*u for u in(-1,0,1)];b=[c+n*prof[i][0]+up*prof[i][1]+sd*w*.53*u for u in(1,0,-1)];R.append(a+b)
    V,F=loft(np.array(R));part('pilot','pouch',V,F,lea,W,S=rowedges(4,6)+rowedges(0,6))
def sling(c,n,up,sd,w,h,d):
    """one band: right shoulder, over the chest and the back, down to both ends of the bag"""
    e0=c+up*h*.50-sd*w*.47-n*d*.0;e1=c+up*h*.50+sd*w*.47-n*d*.1;fr=e0 if e0[0]<e1[0] else e1;bk=e1 if fr is e0 else e0
    P=[fr-up*.02,fr+up*.03];y=lambda x,z,f:float(torso_y(x,z,f))
    P+=[(x,y(x,z,1)-.003,z) for x,z in((.088,.985),(.062,1.040),(.035,1.095),(.006,1.150),(-.026,1.205),(-.052,1.250))]
    P+=[(-.076,-.070,1.296),(-.082,-.012,1.318),(-.076,.045,1.308)]
    P+=[(x,y(x,z,0)+.003,z) for x,z in((-.050,1.265),(-.020,1.212),(.012,1.158),(.044,1.104),(.076,1.050),(.106,1.000))]
    P+=[(.150,.040,.955),bk+up*.03,bk-up*.02]
    P=np.array(P,float);cc=np.array([0,.0,1.1]);s=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]);t=np.linspace(0,s[-1],44);Q=np.stack([np.interp(t,s,P[:,k]) for k in range(3)],1)
    for _ in range(3):Q[1:-1]=.5*Q[1:-1]+.25*(Q[2:]+Q[:-2])
    # stay outside the jacket
    for q in Q:
        if .95<q[2]<1.27 and abs(q[0])<.115: f=q[1]<0;y_=y(q[0],q[2],f);q[1]=min(q[1],y_-.002) if f else max(q[1],y_+.002)
    nn=nrm(Q-np.stack([Q[:,0]*.15,0*Q[:,0]+.004,np.minimum(Q[:,2],1.21)],1));nn=nrm(nn+np.where(((Q[:,2]<.97))[:,None],n*.5,0))
    def W(V):
        w_=torsow(V);k=sm((.985-V[:,2])/.05);k=np.maximum(k*(V[:,0]>.02),0);o={b:v*(1-k) for b,v in w_.items()};o['Satchel']=k;sh=.0;return o
    ribbon('sling',Q+nn*.004,nn,.034,.011,COL['leather'],W);
