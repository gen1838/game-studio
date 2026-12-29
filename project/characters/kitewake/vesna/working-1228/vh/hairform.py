"""Tam's hair, traced from tam-turnaround-gemini.png. Pixels of that picture; front view centre 335.9, back 1156, side axis 741 (= y .018); chin at 141.8 (side 140.4)."""
import numpy as np
S_=1.70/587;I=np.interp
def zz(y): return (141.8-np.asarray(y,float))*S_
# the mass without curls: half width in front view, depth to the back and to the front in side view
Zt=zz([136,132,125,118,110,100,90,80,70,60,55,50,45,42,40.5]);Wt=np.array([27,33,38.5,42,43.5,46.5,46.5,45,42.5,38.5,35,27.5,16.5,9,1])*S_
Zb=zz([136,133,127,120,113,105,95,85,72,62,55,48,44,42,40.5]);Bt=np.array([718,713,707.5,702.5,701,699.5,699,700,702,708,713,724,734,740,743])
Bt=.018+(741-Bt)*S_
Zf=zz([120,100,85,75,70,65,60,55,50,45,42,40.5]);Ft=.018-(np.array([770,775,781,786,785,782,777,771,764,755,748,744])-741)*S_
Y0=.022
def width(z): return I(z,Zt,Wt)
def surf(x,z,back):
    """depth of the mass at a place of the front or back view"""
    u=np.clip(np.abs(x)/np.maximum(width(z),1e-4),0,.999);q=np.sqrt(1-u**2);return Y0+(I(z,Zb,Bt)-Y0)*q if back else Y0+(I(z,Zf,Ft)-Y0)*q
CUT=[None]
def body(n=24):
    """the closed body of hair behind the headband, down to the scarf: a ring for every height of the contour. CUT: where it begins (z, y)"""
    lv=np.array([137,133,128,121,112.5,104,95,86,77,68.5,61,55,51,47,44,42,40.9]);R=[];K_=2
    for y in lv:
        z=float(zz(y));w=float(width(z));b=float(I(z,Zb,Bt));f=float(I(z,Zf,Ft));yf=max(float(I(z,*CUT[0])),f*.999) if z<CUT[0][0][-1] else f*.999;c=np.clip((Y0-yf)/(Y0-f) if yf<Y0 else -(yf-Y0)/(b-Y0),-1,.9999)
        t1=np.arccos(-c) if False else np.pi-np.arccos(np.clip(c,-1,1));t=np.linspace(-t1,t1,n);k=np.cos(t);x=w*np.sin(t);d=np.where(k>0,Y0+(b-Y0)*k,Y0+(Y0-f)*k);R.append(np.stack([x,d,np.full(n,z)],1))
    R=np.array(R);m=len(R);V=R.reshape(-1,3);F=[(r*n+c,r*n+(c+1)%n,(r+1)*n+(c+1)%n,(r+1)*n+c) for r in range(m-1) for c in range(n)]+[tuple(range(n))[::-1],tuple((m-1)*n+i for i in range(n))];return V,F,n
def inside(p):
    x,y,z=p.T;w=np.maximum(width(z),1e-4);d=np.where(y>Y0,I(z,Zb,Bt)-Y0,Y0-I(z,Zf,Ft));d=np.maximum(d,1e-4);return ((x/w)**2+((y-Y0)/d)**2<1)&(z<Zt[-1])&(z>Zt[0])&((y>I(z,*CUT[0]))|(z>CUT[0][0][-1]))
FD=(zz([110,100,95,90,85,80,75,70,65,60]),np.array([.096,.103,.114,.122,.127,.128,.125,.118,.108,.097]))      # how far the fringe hangs before the axis, side view less one centimetre
def fringe(x,z): x0=I(z,[.112,.150,.195],[.081,.104,.116]);return -I(z,*FD)*np.sqrt(np.clip(1-(x/x0)**2,0,1))+.004
def spline(p,n):
    p=np.asarray(p,float);q=np.vstack([2*p[0]-p[1],p,2*p[-1]-p[-2]]);o=[]
    for i in range(1,len(q)-2):
        t=np.linspace(0,1,16,endpoint=False)[:,None];a,b,c,d=q[i-1:i+3];o.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t**2+(3*b-a-3*c+d)*t**3))
    o=np.vstack(o+[p[-1:]]);s=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(o[:,:2],axis=0),axis=1))]);s/=s[-1];k=np.linspace(0,1,n);return np.stack([I(k,s,o[:,j]) for j in range(p.shape[1])],1)
def nrm(v): return v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-12)
def solid(L,R,out,t,tip):
    """a lens between two edge lines, bulging towards `out`; ends in the tip. returns V,F, side of each face (0 light side, 1 dark side, 2 under)"""
    n=len(L);w=np.linalg.norm(R-L,axis=1);h=np.minimum(w*t,.016)[:,None];C=np.stack([L,L*.68+R*.32+out*h,L*.30+R*.70+out*h*.9,R,(L+R)/2-out*h*.55],1);V=np.vstack([C.reshape(-1,3),tip]);F=[];s=[]
    for i in range(n-1):
        for k in range(5): F.append((i*5+k,i*5+(k+1)%5,(i+1)*5+(k+1)%5,(i+1)*5+k));s.append((0,0,1,2,2)[k])
    T=n*5
    for k in range(5): F.append(((n-1)*5+k,(n-1)*5+(k+1)%5,T));s.append((0,0,1,2,2)[k])
    F.append((4,3,2,1,0));s.append(2);return V,F,s
def front(px): p=np.asarray(px,float);return (p[:,0]-335.9)*S_,zz(p[:,1])
def lock(L,R,tip,view='front',lift=.004,n=8,t=.30,side=1):
    """a lock lying on the head between two traced edges"""
    L,R=spline(L,n),spline(R,n);tip=np.array([tip],float);o=[]
    for P in(L,R,tip):
        if view=='front': x,z=front(P);y=np.minimum(fringe(x,z),0*x+9)-lift
        elif view=='back': x=-(P[:,0]-1156)*S_;z=zz(P[:,1]);y=surf(x,z,True)+lift
        elif view=='temple': y=.018+(741-P[:,0])*S_;z=(140.4-P[:,1])*S_;x=side*(.0835*np.sqrt(np.clip(1-(y/.112)**2,.05,1))+lift+.10*np.clip(z-.10,0,.08))
        else: y=.018+(741-P[:,0])*S_;z=(140.4-P[:,1])*S_;d=np.where(y>Y0,I(z,Zb,Bt)-Y0,Y0-I(z,Zf,Ft));x=side*(width(z)*np.sqrt(np.clip(1-((y-Y0)/d)**2,.02,1))+lift)
        o.append(np.stack([x,y,z],1))
    if view=='front':      # near the temple the surface turns away: the lock keeps its width and falls, it does not wrap
        m=(o[0]+o[1])/2;w=np.abs(o[1][:,0]-o[0][:,0])*.45
        for q in o[:2]: q[:,1]=m[:,1]+np.clip(q[:,1]-m[:,1],-w,w)
        o[2][0,1]=np.clip(o[2][0,1],m[-1,1]-.008,m[-1,1]+.006)
    m=(o[0]+o[1])/2;out=nrm(m*[1,1,0]-[0,.02,0]) if view!='back' else nrm(m*[1,1,.25]-[0,.02,.02]);k=np.linspace(0,1,n)[:,None]
    sink=(.016*(1-k/.25).clip(0,1));return solid(o[0]-out*sink,o[1]-out*sink,out,t,o[2])
def curl(c,w,view,dep,n=8,t=.36):
    """a curl of the outline: middle line, root width in pixels, depth along it (metres; for the side view the place across the head)"""
    c=[tuple(1.7*np.array(c[0])-.7*np.array(c[1]))]+list(c[1:]) if view=='front' or 1 else c
    q=spline(np.column_stack([np.asarray(c,float),I(np.linspace(0,1,len(c)),np.linspace(0,1,len(dep)),dep)]),n+1);d=nrm(np.gradient(q[:,:2],axis=0));e=np.stack([-d[:,1],d[:,0]],1);k=np.linspace(0,1,n+1);ww=w*I(k,[0,.16,.30,.48,.66,.83,1],[.40,1.15,1.34,1.04,.72,.42,.06])/2
    def to(P):
        if view=='front': return np.stack([(P[:,0]-335.9)*S_,q[:,2],zz(P[:,1])],1)
        return np.stack([q[:,2],.018+(741-P[:,0])*S_,(140.4-P[:,1])*S_],1)
    A,B=to(q[:,:2]+e*ww[:,None]),to(q[:,:2]-e*ww[:,None]);T=to(q[:,:2])[-1:]
    out=np.tile([0,-1.,0] if view=='front' else [-1. if np.mean(dep)<0 else 1.,0,0],(n,1));return solid(A[:-1],B[:-1],out,t,T)
CURLS=[ # front view: her right, then her left
 ([(334,45),(325,42.5),(321.6,37.5),(325.5,31)],7.5,'front',(.004,-.038,-.052,-.036)),([(314,51),(301,56),(295.3,51.5),(298,43)],8,'front',(.030,.052,.052,.034)),([(307,63),(294,64.5),(287.6,70.5),(286.2,78.8)],7,'front',(.02,.03,.035,.03)),
 ([(304,80),(291,87.5),(283,87),(278.2,82)],8.5,'front',(.03,.045,.05,.06)),([(301,90),(289,93.5),(283.8,100.5),(286.7,109)],9,'front',(.05,.03,.02,.02)),([(304,108),(295.5,116),(290.5,118),(285,115.5)],7.5,'front',(.05,.06,.065,.075)),
 ([(305,110),(294.8,120),(299.6,129.5),(295.5,135.6)],8,'front',(.05,.035,.03,.02)),([(309,118),(304.5,124),(304.6,130.6)],6,'front',(.05,.06,.06)),([(313,121),(310,129),(306,133.6)],7,'front',(.05,.05,.045)),
 ([(349,48),(355,45.5),(353.4,39.5),(344.5,35.2)],6.5,'front',(.050,.066,.062,.040)),([(351,52),(361,48.7),(367,50.3),(371.7,54.6)],5.5,'front',(.05,.07,.08,.08)),([(370,70),(379,73.3),(384,71.5),(386.6,67)],7,'front',(.02,.03,.03,.02)),
 ([(370,78),(383,87),(390.5,85.8),(394.5,79.5)],9.5,'front',(.03,.045,.05,.06)),([(373,88),(386,92.5),(392,101),(389.3,110.6)],10,'front',(.05,.03,.02,.02)),([(374,107),(380.5,117.5),(384,119.6),(389,117)],7,'front',(.05,.06,.065,.075)),
 ([(370,110),(378,119),(379,124),(375.8,128.9)],7,'front',(.05,.035,.03,.025)),([(365,114),(369.8,126),(370.4,130.7),(374.2,132.3)],7,'front',(.05,.055,.06,.06)),([(361,118),(367,127.5),(364.8,133.2)],6.5,'front',(.05,.045,.045)),
 # side view: they sweep across the head, so that from behind they are commas and not points
 ([(717,64),(704,68.6),(698.6,66.6),(697,61.5)],8,'side',(-.010,-.020,-.036,-.052)),([(712,80),(698,86.6),(691,84.2),(688.2,79)],9,'side',(.020,.034,.052,.068)),([(710,88),(695.5,94),(691.2,101),(695,109)],10,'side',(-.030,-.046,-.062,-.074)),
 ([(713,108),(704.5,117.5),(700.2,118.8),(696.5,117)],8,'side',(.030,.046,.060,.072)),([(716,112),(707,121),(707.2,124.5),(710,127.8)],7,'side',(-.052,-.060,-.060,-.052)),([(722,115),(719,127),(716,130.8),(712,131.3)],8,'side',(.060,.064,.066,.066)),
 ([(739,114),(738,125),(741,129.4),(745.6,129)],7,'side',(-.066,-.070,-.071,-.070)),([(739,114),(738,125),(741,129.4),(745.6,129)],7,'side',(.066,.070,.071,.070))]
LOCKS=[ # tone, edges, tip: fringe (front view)
 ('hair',[(313,72),(307,81),(300.5,90),(298.5,97),(300,103),(303.5,107.5)],[(319,72),(316,81),(312.5,88),(308.5,94),(307,99),(307.8,104)],(309,109.5),'front',.002),
 ('hair',[(312,68),(303,78),(297.5,86),(295,93),(295.3,98),(296.5,101)],[(318,68),(313,78),(306,86),(300,93),(298,98),(297.5,101)],(297,102.5),'front',.006),
 ('hair',[(312,68.5),(305,73.5),(300,76.3)],[(317,73),(308,78),(302,79.6)],(295.5,77.3),'front',.010),
 ('hair',[(315,65),(313.3,73),(312.9,80),(314.3,85),(317,88.5)],[(325,62.5),(322,71),(320.6,78),(319.4,84),(319.1,88)],(319.2,91.5),'front',.004),
 ('hair',[(327,60),(322.5,67),(321,73),(321.3,79),(325.5,83.5),(329.8,87),(328.6,91),(330.2,95)],[(339,61),(335.8,67.5),(333.6,73),(334.2,78.5),(337.7,84.5),(334.5,88.5),(332.2,91.5),(332.2,94.8)],(335.2,96.8),'front',.010),
 ('hair',[(336,61),(339.5,64),(341.6,67)],[(343,62),(344.5,65.5),(344.6,68.5)],(344.4,71.4),'front',.003),
 ('hair',[(346,62.5),(349,66.5),(352.2,71),(354,76),(354.8,81),(353.5,85.3)],[(353,63.5),(356,67.5),(358,72),(358.8,78),(357.8,83),(355,87)],(351,87.6),'front',.006),
 ('hair',[(343.6,63),(344,66),(344.4,69)],[(350,63.5),(348.4,66),(346.2,69)],(344.6,71.6),'front',.004),
 ('hair',[(353,65),(357,72),(358.4,79),(361,83.7),(364.5,85.3)],[(358,67),(363,75),(366,80),(368.5,82.3),(370,82.8)],(372,82.5),'front',.003),
 ('deep',[(361.5,82),(364,92),(364.8,100),(363.8,106)],[(370,82),(369.6,92),(368.6,99),(366.4,105)],(362.8,110),'front',-.004),
 # over the band and the bow (back view)
 ('hair',[(1144,62),(1143,74),(1144.5,84),(1147.5,91),(1152,96)],[(1169,62),(1169.5,74),(1168,84),(1165,91),(1160.5,96)],(1156,98.8),'back',.005),
 ('hair',[(1128,64),(1130,76),(1133,84),(1139,91)],[(1150,64),(1147,76),(1146,86),(1147.5,93)],(1149.5,97.5),'back',.002),
 ('hair',[(1163,64),(1166,76),(1166.5,86),(1164.5,93)],[(1185,64),(1182.5,76),(1179,84),(1173,91)],(1162.6,97.5),'back',.002),
 ('hair',[(1118,66),(1117.5,80),(1119,92),(1123,102)],[(1136,66),(1131.5,80),(1127,92),(1127.5,102)],(1131,110.5),'back',.007),
 ('hair',[(1178,66),(1184,80),(1186.5,90),(1187,98)],[(1196,66),(1196,80),(1193.5,92),(1191,101)],(1186.4,110),'back',.007)]
# light ends that hang over the dark lower hair (side view, both sides)
HANG=[([(698.5,82),(700.5,93)],[(709,82),(706.5,94)],(703.5,103)),([(707,82),(709.5,93)],[(718.5,81),(714.5,95)],(711.5,106)),([(716,80),(715.5,93)],[(728,78),(722,95)],(718.5,108)),([(725,82),(721.5,97),(723,106)],[(734,82),(728,97),(727,106)],(728,113.5))]
# before the ear, on her right, where the side view shows it
TEMPLE=[([(747,82),(747,95),(748.6,104),(751,110)],[(765,75),(756.5,90),(752.8,100),(752.6,107)],(755.8,113.2)),([(755,83),(753.5,95),(754.5,103),(757,106.6)],[(770,74),(762.5,90),(757.8,97),(757.4,103)],(761.2,107.6)),([(760,79),(763.6,86),(766,90)],[(776,71),(769.5,82),(768,89)],(767,92.6))]
NAPE=[([(1128,122),(1131,129)],[(1142,122),(1141,130)],(1139,137.5)),([(1139,122),(1144,132)],[(1152,122),(1151,133)],(1149.5,140)),([(1149,122),(1152,135)],[(1164,122),(1162.5,134)],(1159,143)),([(1160,122),(1162,133)],[(1173,122),(1169.5,133)],(1166.3,140)),([(1170,122),(1171,130)],[(1184,122),(1181,130)],(1178.5,138.5))]
# painted strokes on the back: dark arcs, light glints
DARK=[([(1151,53.5),(1157,50.8),(1163,52.3),(1169,57.8)],2.0),([(1134,61),(1139,56.5),(1146,55)],1.4),([(1146.8,58),(1142.6,66),(1143.8,73),(1147.5,78.8)],1.3),([(1171,68),(1173,76),(1173.5,83)],1.4),([(1148,46),(1146,50),(1145.6,54)],1.6),([(1186,76),(1191,83),(1190.4,91)],1.6)]
LIGHT=[([(1120,68),(1124.5,57)],1.5),([(1124,70),(1129,59)],1.3),([(1131,71),(1136,61.5)],1.4),([(1138,71),(1141,62)],1.1),([(1164,60),(1169.5,72)],1.4),([(1171.5,59.5),(1178.5,70)],1.3),([(1180,56),(1187.5,66.5)],1.7)]
def sliver(c,w,lift=.0014,n=6):
    q=spline(c,n);d=nrm(np.gradient(q,axis=0));e=np.stack([-d[:,1],d[:,0]],1);ww=w/2*np.sin(np.pi*np.linspace(.04,.96,n));o=[]
    for P in(q+e*ww[:,None],q-e*ww[:,None]): x=-(P[:,0]-1156)*S_;z=zz(P[:,1]);o.append(np.stack([x,surf(x,z,True)+lift,z],1))
    m=(o[0]+o[1])/2;out=nrm(m*[1,1,.6]-[0,.02,.08]);C=np.stack([o[0],m+out*.0012,o[1],m-out*.006],1);V=C.reshape(-1,3);F=[(i*4+k,i*4+(k+1)%4,(i+1)*4+(k+1)%4,(i+1)*4+k) for i in range(n-1) for k in range(4)]+[(3,2,1,0),((n-1)*4,(n-1)*4+1,(n-1)*4+2,(n-1)*4+3)];return V,F

# ---------------------------------------------------------------- traced bodies (hairtrace.py, hairmesh.py)
def bow_(d,R,T): return T*np.sqrt(np.clip(1-(1-np.clip(d/R,0,1))**2,0,1))
def weld(A,B):
    """two skins with the same edge line -> one closed solid. returns V, F, number of faces of the first"""
    V=np.vstack(A[0:1]);F=[tuple(t) for t in A[1]];n=len(V);key={tuple(np.round(p,3)):i for i,p in enumerate(A[2]) if A[3][i]==0};idx=[];new=[]
    for i,p in enumerate(B[2]):
        if B[3][i]==0:
            k=key.get(tuple(np.round(p,3)))
            if k is None: k=min(key.items(),key=lambda q:(q[0][0]-p[0])**2+(q[0][1]-p[1])**2)[1]
            idx.append(k)
        else: idx.append(n+len(new));new.append(B[0][i])
    if new: V=np.vstack([V,np.array(new)])
    m=len(F);F+=[(idx[t[0]],idx[t[2]],idx[t[1]]) for t in B[1]];return V,F,m
def body3(o,rim):
    """the hair behind the band: the drawn front outline, as deep as the side view shows"""
    R=np.array([((p[0]-335.9)*S_,float(zz(p[1])),s) for p,s in rim]);cy=lambda z:I(z,*CUT[0])
    def put(m,back):
        x=(m['p'][:,0]-335.9)*S_;z=zz(m['p'][:,1]);d=m['d']*S_;dd=np.maximum(d,np.where((z<.10)&(d>.004),(width(z)-np.abs(x))*.9*np.clip(d/.012,0,1),0));q=np.sqrt(np.clip(1-(np.abs(x)/np.maximum(width(z),1e-3))**2,0,1));D=(I(z,Zb,Bt)-Y0-BOWBED*np.exp(-(x/.060)**4)*I(z,[-.01,.03,.14,.175],[.5,1,1,0]) if back else Y0-I(z,Zf,Ft))*q
        h=np.sqrt(np.minimum(np.maximum(D,0),np.sqrt(.17*dd))**2+bow_(d,.022,.016)**2);w=1/((x[:,None]-R[:,0])**2+(z[:,None]-R[:,1])**2+1e-5)**1.5;s=(w*R[:,2]).sum(1)/w.sum(1);ov=np.maximum(np.abs(x)-width(z)*.97,0)*I(z,[.03,.055],[0,1]);fw=(x<0)&(z>.232);yc=np.maximum(Y0+s*(1-q)**1.2,cy(z)+.006)+np.where(fw,-.042*(1-np.exp(-ov/.028)),(cp:=I(z,[.17,.22],[.046,.010]))*(1-np.exp(-1.7*ov/cp)))
        return np.stack([x,yc+h if back else np.where(fw,yc-h,np.maximum(yc-h,cy(z))),z],1)
    b,f=o['body'],o['bodyfront'];V,F,m=weld((put(b,1),b['f'],b['p'],b['d']),(put(f,0),f['f'],f['p'],f['d']));k=[('dark' if i==0 else 'line' if 1<=i<=b['nd'] else 'light' if i>b['nd'] else 'hair') for i in b['k']];zf=V[[t[0] for t in F[m:]]][:,2];return V,F,k+['dark' if i>=0 else 'hair' for i in f['k']]
def sheet(a,b,base,out,lift,T,light):
    """a traced piece before the band. base(P): its place on the head, out: which way is outside"""
    A=base(a['p'],lift);B=base(b['p'],lift);n=lambda P:out(P);A=A+n(A)*(bow_(a['d']*S_,.013,1.)*T)[:,None];B=B-n(B)*bow_(b['d']*S_,.013,.0035)[:,None];V,F,m=weld((A,a['f'],a['p'],a['d']),(B,b['f'],b['p'],b['d']));return V,F,[('light' if light[i] else 'line') if i>=0 else 'hair' for i in a['k']]+['dark']*(len(F)-m)
def strand(p,w,n=13,m=8,flat=.62,out=None):
    """a round lock of hair: middle line in space, its width along the way; swells, bends and ends in a point"""
    p=np.asarray(p,float);c0=p[0]+.9*(p[0]-p[1]);p=np.vstack([c0+(np.array([0,.02,.15])-c0)*.42,p]);w=[w[0]*.55,*w];q=[];P=np.vstack([2*p[0]-p[1],p,2*p[-1]-p[-2]])
    for i in range(1,len(P)-2):
        u=np.linspace(0,1,12,endpoint=False)[:,None];a,b,c,d=P[i-1:i+3];q.append(.5*(2*b+(c-a)*u+(2*a-5*b+4*c-d)*u**2+(3*b-a-3*c+d)*u**3))
    q=np.vstack(q+[p[-1:]]);L=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(q,axis=0),axis=1))]);k=np.linspace(0,1,n+1);W=I(k*L[-1],L,spline(np.column_stack([np.linspace(0,1,len(w)),np.zeros(len(w)),w]),len(q))[:,2]) if 0 else np.interp(k*(len(w)-1),range(len(w)),w)
    W=np.convolve(np.pad(W,1,'edge'),[.25,.5,.25],'valid');c=np.stack([I(k*L[-1],L,q[:,j]) for j in range(3)],1);T=nrm(np.gradient(c,axis=0));o=np.asarray(out if out is not None else c-np.array([0,Y0,.13]),float);o=np.broadcast_to(o,c.shape);o=nrm(o-T*(o*T).sum(1,keepdims=True));s=np.cross(T,o);an=np.linspace(0,2*np.pi,m,endpoint=False)
    R=np.array([c[i]+np.outer(np.cos(an),s[i])*W[i]/2+np.outer(np.sin(an),o[i])*W[i]*flat/2 for i in range(n)]);V=np.vstack([R.reshape(-1,3),c[-1:]]);F=[(i*m+j,i*m+(j+1)%m,(i+1)*m+(j+1)%m,(i+1)*m+j) for i in range(n-1) for j in range(m)]+[((n-1)*m+j,(n-1)*m+(j+1)%m,n*m) for j in range(m)]+[tuple(range(m))[::-1]];return V,F
fx=lambda p:(p-335.9)*S_
sy=lambda p:.018+(741-p)*S_
FLICKS=[ # place across (front view), place in depth (side view), height, width: pixels
 [(344,746,51.5,5),(338,758,49,8.5),(332,765.5,46,11),(325,767.5,42.5,9.5),(321.3,767,38,6.6),(322.4,763.5,34,4),(325.8,760,31.2,.4)],
 [(349,736,52,6),(354,729,49.5,9.5),(355.8,725.5,45,6.8),(354,726,40.5,5.2),(350,729.4,37.4,3.2),(344.6,733.6,35.3,.3)],
 [(352,725,54,7),(357,717,51.5,9),(362,711.5,52,5),(366,708,56,.3)],
 [(338,716,60,17),(333,708.5,65,12.5),(327,702.5,68,8.2),(321.5,698,66.6,5),(318.5,697,61,.3)],
 [(340,712,75,18),(346,704,82,14),(353,696,85.6,9.4),(360,690.5,84,5.8),(364,688.3,78.8,.3)],
 [(313,714,82,18),(306,704.5,89,14),(300,697,95,9.6),(296,693,102,6),(296,695,109.4,.3)],
 [(348,714,107,16),(355,707,113.5,12),(361,701.5,118,8),(366,698,118.6,5),(369.5,696.4,116.2,.3)],
 [(315,716,108,15),(309.5,709,115,11),(305.6,706,120.5,7),(306,707.6,124.2,4),(308.6,710.6,125.8,.3)]]

# where the headband lies, from both views: middle line (her left half), width; its front edge; its rear edge as seen from the side
BANDC=np.array([(0,-.060,.250),(.032,-.057,.2465),(.060,-.045,.235),(.082,-.020,.213),(.095,.002,.191),(.101,.018,.168),(.1015,.029,.145),(.100,.037,.121),(.094,.043,.100),(.084,.050,.084)]);BANDWD=[.050,.049,.045,.041,.040,.037,.034,.030,.026,.020]
FE=np.array([(0,-.098,.233),(.032,-.086,.231),(.060,-.066,.2215),(.085,-.028,.198),(.097,-.002,.168),(.102,.015,.140),(.103,.026,.110)])
RE=np.array([(.02,.026),(.056,.026),(.079,.034),(.091,.043),(.111,.048),(.146,.042),(.181,.028),(.2097,.012),(.230,-.008),(.250,-.029),(.264,-.060)])
YB=(zz([113,108,103,97,92,88,84,78,73,68,62]),np.array([-.014,-.012,-.008,.000,.004,.002,.000,.000,-.018,-.034,-.060]));YF=(zz([113,108,104,100,96,92,88,83,78,70]),np.array([-.022,-.026,-.031,-.034,-.038,-.046,-.055,-.084,-.101,-.13]))      # how far back the hair before the ear reaches
X0=(zz([114,110,104,98,92,86,80,75,68,60]),np.array([.074,.080,.096,.108,.1125,.112,.108,.106,.106,.104]))      # how far it stands off at the side
def fsurf_y(x,z):
    """the hair before the band, seen from the front: it leaves the band's front edge and falls"""
    a=np.abs(x);x0=I(z,*X0);y=-I(z,*FD)*np.sqrt(np.clip(1-(a/x0)**2,0,1))+.004;t=np.clip((I(a,FE[:,0],FE[:,2])-z)/.038,0,1);t=t*t*(3-2*t);y=I(a,FE[:,0],FE[:,1])*(1-t)+y*t;y=np.where(a>.066,np.maximum(y,I(z,*YF)),y);return np.minimum(y,I(z,*YB)-.004)
def fsurf_x(y,z,far=1.):
    x0=I(z,*X0)*far;x=x0*np.sqrt(np.clip(1-((.004-y)/I(z,*FD))**2,.0,1));t=np.clip((I(y,FE[:,1],FE[:,2])-z)/.038,0,1);t=t*t*(3-2*t);return I(y,FE[:,1],FE[:,0])*(1-t)+x*t

BOWBED=.024      # the bow lies in the hair: the hair is pressed in under it
XMIN=(np.array([-.02,.03,.055,.075,.15,.17,.20]),np.array([.044,.074,.088,.092,.090,.052,.022]))      # how far from the middle the curls of the side outline stand
def backside(y,z,l=0.,wide=1.):
    """the hair behind the band, seen from the side: lies on the mass, dips into it towards band and crown, and stays on it where the bow is. returns x, y"""
    D=I(z,Zb,Bt)-Y0;bow=np.clip(np.minimum((z-.022)/.020,(.172-z)/.022),0,1);u=(y-Y0)/D;um=.78+0*bow;u=np.where(u>um-.06,um-.06+.3*(u-um+.06),u);y=Y0+u*D;c=np.clip(u,0,1)
    x=np.minimum(width(z),I(z,Zt[:4],np.array([14,24,35,42])*S_)+(z>Zt[3]))*np.sqrt(np.clip(1-c*c,0,1));low=np.clip((.075-z)/.03,0,1);o=I(u,[.10,.42,.60,.76,1.],[-.016,.005,.005,-.009,-.012]);o=o*(1-low)+I(u,[.55,.76],[.008,-.012])*low;o-=np.clip((z-.200)/.03,0,1)*.022+bow*np.clip((c-.45)/.25,0,1)*.007
    return np.maximum(x+o,(I(z,*XMIN)*wide+np.maximum(u-1,0)*D*1.1)*0)+l,y
