"""A head from measured contours. Metres; chin at z=0, front is -Y, +X is the person's left.
Width (front contour), centre profile (side contour) and a section for every height; the grid's rows follow lids, brow and mouth."""
import numpy as np
I=np.interp
def sm(t): t=np.clip(t,0,1);return t*t*(3-2*t)
def loftclosed(R):
    m,n=R.shape[:2];return [(r*n+c,r*n+(c+1)%n,(r+1)*n+(c+1)%n,(r+1)*n+c) for r in range(m-1) for c in range(n)]
class Head:
    def __init__(s,**k):
        s.__dict__.update(k);s.raw=dict(k);g=np.linspace(-.02,.27,2901);q=np.exp(-.5*(np.arange(-150,151)*1e-4/.0055)**2);q/=q.sum()
        for n in('width','front','yc','back','ex','nose','nosew'):      # tables become smooth curves; at the chin's edge the width keeps its exact form
            y=I(g,*k[n]);v=np.convolve(np.pad(y,150,'edge'),q,'valid')
            if n in('width','yc','front'): m=sm((g-.006)/.014);v=y*(1-m)+v*m
            if n in('nose',): m=sm((np.abs(g-.0665)-.004)/.008);v=v*(1.04-.04*m)
            if n in('width','front','back'): m=sm((g-.225)/.012);v=v*(1-m)+y*m
            s.__dict__[n]=(g,v)
    def sec(s,z,u,back=False):
        """depth y at height z, u = |x|/half width"""
        yc=I(z,*s.yc);d=I(z,*s.back) if back else yc+I(z,*s.front);e=I(z,*s.ex);q=(1-np.clip(u,0,1)**e)**(1/e);return yc+d*q if back else yc-d*q
    def lids(s,x):
        U=I(x,*s.up);L=I(x,*s.low);return L,U
    def feature(s,x,z):
        """how far the front stands out, metres"""
        a=np.abs(x);w=I(z,*s.nosew);u=np.sqrt((a/w)**2+.015)-.1;o=I(z,*s.nose)*np.clip(1-u,0,1)**s.nosep
        g=lambda cx,cz,sx,sz:np.exp(-((a-cx)/sx)**2-((z-cz)/sz)**2)
        for cx,cz,sx,sz,h in s.bumps: o=o+h*g(cx,cz,sx,sz)
        return o
    def Y(s,x,z):
        """the front of the face: depth at (x,z), without the eye openings"""
        u=np.abs(x)/np.maximum(I(z,*s.width),1e-6);return s.sec(z,u)-s.feature(x,z)*sm((1-u)/.25)
    def normal(s,x,z,back=False):
        """from the surface, not from the triangles: thin rows would draw bands"""
        w=np.maximum(I(z,*s.width),1e-6);u=np.clip(np.abs(x)/w,0,.985);h=8e-4;f=(lambda a,b:s.sec(b,np.abs(a)/np.maximum(I(b,*s.width),1e-6),True)) if back else s.Y;x_=u*w;k=np.minimum(h,w*.012)
        yx=(f(x_+k,z)-f(x_-k,z))/(2*k);z0,z1=np.maximum(z-h,1e-4),z+h;r=u*I(z0,*s.width),u*I(z1,*s.width);yz=(f(r[1],z1)-f(r[0],z0))/(z1-z0)-yx*(r[1]-r[0])/(z1-z0);g=-1 if back else 1
        n=np.stack([g*yx,-g*np.ones_like(yx),g*yz],-1);return n/np.linalg.norm(n,axis=-1,keepdims=True)
    def build(s):
        X=np.array(s.cols);nc=len(X);ph=np.radians(s.backdeg);W=lambda z:I(z,*s.width);s.NR=[]
        L,U=s.lids(X);B=I(X,*s.brow);zs=[np.full(nc,z) for z in s.zlow]
        zs+=[np.minimum(L-.0055,.0905),L,L+.0004,L+.28*(U-L),L+.52*(U-L),L+.77*(U-L),U-.0004,U,U+.0055,B-.0035,B+.0035]+[np.full(nc,z) for z in s.zhigh];zs=np.array(zs)
        for i in range(1,len(zs)): zs[i]=np.maximum(zs[i],zs[i-1]+.0004)
        nl=len(s.zlow);io=(X>s.corner[0]+.001)&(X<s.corner[1]-.001);s.open=[]
        xt=X/X[-1]
        def ring(xf,zf,back_z,inset=None,mix=None,nar=1.):
            u=xf/np.maximum(W(zf),1e-6);y=s.sec(zf,u)-s.feature(xf,zf)*sm((1-u)/.25)
            if inset is not None: y=y+inset
            if mix is not None: q=sm((xt-.70)/.25);y=y*(1-q)+mix*q
            zb=back_z;xb=W(zb)*np.cos(ph)*nar;yb=np.array([s.sec(z,x/W(z)/nar,True) for z,x in zip(np.broadcast_to(zb,ph.shape),xb)])
            hf=np.stack([xf,y,zf],1);hb=np.stack([xb,yb,np.broadcast_to(zb,ph.shape)],1);full=np.vstack([hf,hb]);nf=s.normal(xf,zf);nf[0,0]=0;nb=s.normal(xb/nar,np.broadcast_to(zb,ph.shape)+0.,True);nb[-1,0]=0;nn=np.vstack([nf,nb]);nn/=np.linalg.norm(nn,axis=1,keepdims=True);s.NR.append(np.vstack([nn,nn[1:-1][::-1]*[-1,1,1]]));right=full[1:-1][::-1]*[-1,1,1];return np.vstack([full,right])
        # jaw edge and the rows down to it
        ze=I(X,*s.jawz);xe=W(ze)*I(X,*s.jawu);top=zs[0];xt0=xt*W(top);low=[];y0=s.sec(top,xt)-s.feature(xt0,top)*sm((1-xt)/.25);y1=s.sec(ze,xe/W(ze))
        for t in s.trow[::-1]:
            z=top*(1-t)+ze*t;x=xt0*(1-t)+xe*t;z=z+s.smile*np.clip(x/.024,0,1.2)**2*np.exp(-((t-s.tmouth)/.10)**2)*np.exp(-(x/.034)**4);u_=np.minimum(x/np.maximum(W(z),1e-6),1);q=sm((xt-.30)/.45);x=W(z)*(u_*(1-q)+(xt*(1-t)+t*xe/W(ze))*q);zb=top[-1]*(1-t)+ze[-1]*t;low.append(ring(x,z,np.linspace(zb,zb-.010*t,len(ph)),nar=1-s.nape*t**2))
        n=len(low[0])
        # under the jaw, neck: rings in the direction of the jaw's points
        e=low[0];d=e[:,:2]-[0,.006];an=np.arctan2(d[:,0],-d[:,1]);an[0]=0;an[nc+len(ph)-1]=np.pi;neck=[]
        for z,r in s.neck: neck.append(np.stack([r*np.sin(an),.006-np.where(np.cos(an)>0,.92,1.05)*r*np.cos(an),np.full(n,z)],1))
        q=neck[-1].copy();q[:,2]=np.where(np.cos(an)>0,.0215+.0135*(1-np.cos(an)),.035);neck[-1]=q;in_=e*.62+q*.38;in_[:,2]=e[:,2]*.62+q[:,2]*.38-np.where(np.cos(an)>0,.0022*np.cos(an),0);R=neck+[in_]+low;s.ntop=len(R)      # the floor of the mouth climbs from the chin to the throat
        for i,z in enumerate(zs):
            k=i-nl;ins=None
            if 2<=k<=6: ys=s.sec(z,xt)-s.feature(xt*W(z),z)*sm((1-xt)/.25);ins=np.where(io,np.maximum(I(X,*s.eye)+(0. if k in(2,6) else -.0010 if k in(3,5) else -.0014)-ys,.0022),0.)
            R.append(ring(xt*W(z),z,z[-1],ins))
        R=np.array(R);s.R=R;nk=len(neck)+1;s.nring=n;s.nc=nc;s.klid=s.ntop+nl
        V=R.reshape(-1,3);F=loftclosed(R);t=len(V);V=np.vstack([V,[0,.004,s.top]]);m=len(R);F+=[((m-1)*n+c,(m-1)*n+(c+1)%n,t) for c in range(n)]+[tuple(range(n))[::-1]]
        s.V,s.F=V,F
        T=np.array([(f[0],f[i],f[i+1]) for f in F for i in range(1,len(f)-1)]);q=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]);N=np.zeros_like(V)
        for k in range(3): np.add.at(N,T[:,k],q)
        N/=np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-12);N*=np.sign(N[-1,2]);N[nk*n:-1]=np.vstack(s.NR);s.N=N
        # blink: how far each point moves when the lids are shut. The upper lid slides down before the eyeball
        B=np.zeros_like(V);r0=nk+len(low)+nl
        for c in range(nc):
            if not io[c]: continue
            for row,to in((r0+7,L[c]+.0010),(r0+8,L[c]+.55*(U[c]-L[c])+.002)):
                for cc,sg in((c,1),(n-c,-1)): v=V[row*n+cc];B[row*n+cc]=[0,float(s.Y(np.array(X[c]),to))-.0012-v[1],to-v[2]]
        s.B=B;s.rU=r0+7;s.rL=r0+1;return V,F
S=1.70/587
def prof(px): return -(.018-(np.array(px)-741)*S)      # side drawing: pixel to distance before the axis
def lash(h,sd):
    """the upper lid's dark edge as form: a ledge along the lid that thickens outwards, with flicks. Returns V,F and the blink"""
    x=np.array(h.lashx);U=I(x,*h.up);L=I(x,*h.low);w=np.array(h.lashw);d=np.array(h.lashd)
    def put(z): y=h.Y(x,z);return np.stack([x,y-d,z],1),np.stack([x,y-d*.8,z+w],1),np.stack([x,y+.0035,z+w*.85],1),np.stack([x,y+.0050,z-.0002],1)
    A=np.stack(put(U-.0006),1);shut=np.stack(put(np.maximum(L+.0006-w*.25,.02)),1);io=((x>h.corner[0]+.001)&(x<h.corner[1]-.001))[:,None,None];B=np.where(io,shut-A,0);m=len(x)
    V=[A.reshape(-1,3)];Bl=[B.reshape(-1,3)];F=[(i*4+k,i*4+(k+1)%4,(i+1)*4+(k+1)%4,(i+1)*4+k) for i in range(m-1) for k in range(4)]+[(3,2,1,0),((m-1)*4,(m-1)*4+1,(m-1)*4+2,(m-1)*4+3)];o=m*4
    for i,dx,dz,r in h.flicks:
        c=A[i].mean(0)+[0,-.0012,.0008];t=c+np.array([dx,.0015,dz]);q=np.array([-dz,0,dx])/np.hypot(dx,dz)*r;V.append(np.array([c+q,c-q,c+[0,-.0022,0],t]));Bl.append(np.repeat(B[i].mean(0)[None],4,0));F+=[(o,o+1,o+2),(o,o+2,o+3),(o+2,o+1,o+3),(o+1,o,o+3)];o+=4
    V=np.vstack(V)*[sd,1,1];return V,(F if sd<0 else [f[::-1] for f in F]),np.vstack(Bl)*[sd,1,1]
def ear(h,s=1):
    """rim, groove, inner ridge, hollow and tragus, as in the large picture. Tone 1 = the drawn shadow colour"""
    c=np.array(h.earc);b=np.array([np.sin(h.eara),np.cos(h.eara),0]);o=np.array([np.cos(h.eara),-np.sin(h.eara),0]);out=np.array(h.earo)*[h.earw,h.earh];n=len(out);t=np.arange(n);q=np.array(h.earrim);R=[]
    #  size, middle (share of the outline's place), depth: rim and groove fade out at the front and the lobe
    for k,mx,mz,d in((.55,0,0,-.016+0*q),(.90,0,0,-.005+0*q),(1.,0,0,.0025+0*q),(.96,0,0,.0045+.0035*q),(.84,0,0,.0045+.0030*q),(.74,-.02,.02,.0045-.0030*q),(.60,-.05,.02,.0042-.0014*q),(.48,-.10,-.02,.0050+.0014*q),(.33,-.16,-.06,.0020-.0040*q),(.15,-.20,-.08,-.0030+0*q)):
        x=out[:,0]*k+mx*h.earw;z=out[:,1]*k+mz*h.earh;R.append(c+b*x[:,None]+np.stack([h.flare*z,h.lean*z,z],1)+o*(d+.25*x)[:,None])
    R=np.array(R)*[s,1,1];m=len(R);V=np.vstack([R.reshape(-1,3),R[-1].mean(0)]);F=loftclosed(R);tone=[int((4<=i//n<=5 and q[i%n]>.45) or i//n>=7) for i in range(len(F))]
    F+=[((m-1)*n+i,(m-1)*n+(i+1)%n,m*n) for i in range(n)]+[tuple(range(n))[::-1]];tone+=[1]*n+[0];return V,(F if s<0 else [f[::-1] for f in F]),tone
TAM=dict(cols=[0,.005,.0105,.0175,.0255,.0290,.034,.0395,.0455,.0515,.0575,.0625,.067,.0735,.0785,.081],backdeg=[18,38,58,75,90],
 width=([0,.0003,.002,.0046,.0104,.0162,.022,.0278,.0336,.0394,.0452,.051,.0568,.0626,.0683,.0741,.0799,.0857,.107,.125,.150,.178,.201,.222,.238,.246],[.0060,.0088,.0138,.0186,.0272,.0375,.0458,.0525,.0582,.0630,.0670,.0697,.0715,.0726,.0735,.0745,.0760,.0778,.081,.083,.086,.0865,.0825,.070,.048,.026]),
 yc=([0,.0046,.0104,.0162,.022,.0278,.0336,.0394,.0452,.051,.06,.075,.11,.14,.17,.2,.246],[-.058,-.055,-.051,-.046,-.041,-.0365,-.035,-.0325,-.0305,-.029,-.027,-.0255,-.024,-.016,-.005,0,.002]),
 front=([0,.0012,.007,.0127,.0243,.036,.0475,.06,.0707,.09,.1083,.12,.14,.16,.178,.201,.222,.238,.246],[.0820,.0846,.0900,.0912,.0946,.0986,.1024,.1046,.1046,.1032,.1030,.1052,.1065,.1070,.1055,.0945,.072,.042,.022]),
 back=([0,.045,.055,.07,.09,.106,.136,.178,.201,.222,.238,.246],[.06,.060,.065,.072,.083,.090,.101,.106,.098,.082,.058,.030]),nape=.24,ex=([0,.012,.030,.3],[2.9,2.6,2.05,2.05]),
 nose=([.0485,.0533,.0575,.0605,.0649,.0690,.0715,.0765,.0822,.088,.095,.110,.125],[.002,.0068,.0112,.0148,.0194,.0224,.0216,.0144,.0082,.0036,.0010,.0008,0]),nosew=([.048,.058,.064,.071,.080,.092,.11],[.012,.0125,.0130,.0125,.0105,.0095,.0095]),nosep=1.15,
 bumps=[(.043,.106,.024,.019,-.0030),(.029,.107,.011,.017,-.0045),(.040,.139,.026,.009,.0012),(.049,.076,.017,.012,.0016),(0,.0440,.013,.0050,.0056),(0,.0325,.0135,.0045,.0038),(0,.0245,.022,.0060,.0014),(0,.0397,.014,.0028,.0026),(0,.0120,.026,.009,.0008)],
 up=([0,.0175,.0255,.030,.036,.044,.0535,.0615,.067,.0745,.081],[.120,.1155,.1072,.1140,.1180,.1192,.1180,.1140,.1045,.110,.114]),low=([0,.0175,.0255,.030,.036,.044,.0535,.0615,.067,.0745,.081],[.099,.101,.1050,.0955,.0916,.0900,.0916,.0962,.1035,.100,.098]),corner=(.0255,.067),eye=([.0255,.031,.0434,.056,.067],[-.0920,-.0882,-.0815,-.0745,-.0610]),
 brow=([0,.0175,.030,.042,.056,.068,.081],[.131,.1315,.1385,.1430,.1425,.1395,.138]),zlow=[.0600,.0655,.0710,.0780],zhigh=[.158,.176,.198,.220,.237],top=.2475,inset=.0042,lashx=[.0250,.0275,.0305,.0350,.0410,.0470,.0530,.0580,.0620,.0650,.0672],lashw=[.0004,.0014,.0026,.0033,.0036,.0036,.0036,.0036,.0034,.0026,.0008],lashd=[.0004,.0008,.0012,.0015,.0017,.0018,.0018,.0018,.0017,.0014,.0005],flicks=[],
 jawz=([0,.005,.0105,.0175,.0255,.034,.044,.0535,.0615,.068,.0745,.079,.081],[0,.0002,.0009,.0032,.0078,.0150,.0215,.0275,.0325,.0365,.0415,.0490,.0550]),jawu=([0,.005,.0105,.0175,.0246,.034,.081],[0,.56,.84,.95,.985,1,1]),trow=[.12,.24,.31,.35,.44,.55,.68,.80,.91,1.],tmouth=.35,smile=.0045,
 neck=[(-.10,.049),(-.075,.047),(-.03,.0425),(.004,.0405)],
 lean=.30,flare=.30,earc=(.0775,.016,.088),earw=.0175,earh=.029,eara=.62,earo=[(0,1.0),(.42,.97),(.78,.80),(1.0,.50),(1.04,.15),(.88,-.22),(.58,-.58),(.26,-.85),(-.08,-1.0),(-.42,-.90),(-.60,-.50),(-.60,0),(-.66,.42),(-.42,.86)],earrim=[1,1,1,1,1,.8,.5,.2,0,0,.15,.3,.6,.9])
