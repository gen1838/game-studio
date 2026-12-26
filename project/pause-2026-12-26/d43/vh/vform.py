"""Vesna's head: measures, the camera of the drawings, and the way from a place in the picture to the place on her head. Metres, chin at z=0, front -Y.
Picture places: the piece 1150 x 1300 from (380,100) of vesna-caught-gemini.jpg; vesna-gemini.png lies on it at 5.6396 times its size (reg.py)."""
import os,numpy as np,headform as HF
HERE=os.path.dirname(os.path.abspath(__file__))
I=np.interp;sm=HF.sm;nrm=lambda v:np.asarray(v,float)/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-9)
u0,v0,a_,r_,p_,s_=525.4,1127.2,np.radians(23.66),np.radians(-2.56),np.radians(-2.41),3316.      # fit.py
ca,sa=np.cos(a_),np.sin(a_);_h=np.array([ca,sa,0]);_d=np.array([-sa,ca,0]);_z=np.array([0,0,np.cos(p_)])-_d*np.sin(p_)
ROWU=s_*(_h*np.cos(r_)+_z*np.sin(r_));ROWV=-s_*(_z*np.cos(r_)-_h*np.sin(r_));VIEW=np.cross(ROWU,ROWV);VIEW/=np.linalg.norm(VIEW);VIEW=VIEW if VIEW[1]>0 else -VIEW
def pic(X): X=np.asarray(X,float);return np.stack([u0+X@ROWU,v0+X@ROWV],-1)
def ray(q): q=np.asarray(q,float)-[u0,v0];return q@np.linalg.pinv(np.stack([ROWU,ROWV])).T
B=dict(HF.TAM);ZT=[-.10,-.03,0,.012,.0245,.0325,.0397,.0440,.0480,.058,.0665,.082,.090,.105,.1192,.131,.142,.178,.246,.30];ZB=[-.10,-.03,0,.013,.0265,.0350,.0435,.0480,.0530,.066,.0765,.0935,.1080,.1165,.1320,.1390,.1500,.190,.266,.33]
zm=lambda z:I(z,ZT,ZB);xm=lambda x:I(x,[0,.0255,.067,.081],[0,.0244,.0680,.0850])
B['cols']=list(xm(np.array(B['cols'])))
for k in('yc','front','back','ex','nose','nosew'): B[k]=(list(zm(np.array(B[k][0]))),list(B[k][1]))
B['width']=([0,.0006,.003,.007,.012,.018,.025,.035,.047,.060,.075,.095,.12,.145,.17,.195,.22,.24,.255,.262,.266],[.0095,.0125,.0175,.0240,.0310,.0385,.0460,.0550,.0640,.0710,.0760,.0800,.0830,.0850,.0865,.0865,.083,.074,.058,.044,.028])
B['front']=(B['front'][0],[v*k for v,k in zip(B['front'][1],np.linspace(1.03,.97,len(B['front'][1])))])
_g=np.array([0,.0015,.004,.008,.012,.018,.0265,.036,.047,.058,.07,.085,.10,.12,.14,.17,.20,.266]);_y=I(_g,*B['yc']);_k=np.array([-.006,-.008,-.0115,-.0155,-.0185,-.0225,-.0255,-.0275,-.0285,-.0270,-.0225,-.016,-.0105,-.004,0,0,0,0]);B['yc']=(list(_g),list(_y+_k));B['back']=(list(_g),list(I(_g,*B['back'])-_k))     # the near jaw line: the widest place lies further forward
B['nose']=(B['nose'][0],[v*1.16 for v in B['nose'][1]]);B['nosew']=(B['nosew'][0],[v*.92 for v in B['nosew'][1]])
x=[0,.0175,.0244,.0290,.0362,.0458,.0540,.0617,.0680,.077,.085];B['up']=(x,[.128,.126,.1168,.1215,.1268,.1310,.1322,.1315,.1255,.127,.128]);B['low']=(x,[.110,.112,.1160,.1118,.1088,.1080,.1081,.1096,.1165,.114,.112])
B['corner']=(.0244,.0680);B['eye']=(list(xm(np.array(HF.TAM['eye'][0]))),HF.TAM['eye'][1]);B['brow']=(list(xm(np.array(HF.TAM['brow'][0]))),[.139,.1395,.1445,.1500,.1515,.1500,.149])
B['zlow']=list(zm(np.array(B['zlow'])));B['zhigh']=[.170,.192,.214,.236,.254];B['top']=.268;B['lashx']=list(xm(np.array(B['lashx'])))
B['jawz']=(list(xm(np.array(HF.TAM['jawz'][0]))),[0,.0004,.0016,.0046,.0095,.0165,.0235,.0305,.0365,.0410,.0465,.0540,.0600]);B['smile']=0.
B['neck']=[(-.115,.050),(-.080,.046),(-.035,.0425),(.004,.0420)];B['nape']=.0;_b=np.array([0,.02,.035,.05,.065,.085,.105]);_q=np.array([.046,.046,.047,.050,.057,.070,.083]);_t=np.array(B['back'][0]);B['back']=(list(_t),[v if z>.106 else float(I(z,_b,_q)-I(z,*B['yc'])) for z,v in zip(*B['back'])])     # the nape goes over into the neck
B['bumps']=[(.044,.120,.026,.018,-.0028),(.029,.121,.011,.017,-.0045),(.044,.150,.030,.010,.0010),(.052,.088,.018,.014,.0012),(0,.0480,.013,.0050,.0048),(0,.0375,.0135,.0045,.0036),(0,.0435,.013,.0028,-.0012),(0,.0120,.022,.009,.0008)]
B['earc']=(.0815,.003,.0985);B['flare']=.12;B['earw']=.0215;B['earh']=.0305;B['eara']=.58
class Form(HF.Head):
    def build(s):
        import inspect
        src=inspect.getsource(HF.Head.build).replace('.0905','.1080');src='\n'.join(l[4:] for l in src.split('\n'));d=dict(HF.__dict__);exec(src,d);return d['build'](s)
# the far outline of the face: middle of the ink line
EDGE=np.array([(150,690),(157,740),(163,780),(168,820),(180,840),(185,860),(189,880),(194,900),(200,920),(207,940),(216,960),(228,980),(242,1000),(258,1020),(276,1040),(296,1060),(316,1080),(338,1100),(359,1120),(383,1140)])
W0=np.array(B['width'],float)
_f=os.path.join(HERE,'vwidth.npy')
if os.path.exists(_f): B['width']=tuple(map(list,np.load(_f)))
FACE=Form(**B)
def outline(F):
    z=np.linspace(.0008,.150,240);t=np.linspace(0,1,120)[None];x=t*I(z,*F.width)[:,None];Z=np.repeat(z[:,None],120,1);T=t+0*Z;A=np.concatenate([pic(np.stack([k*x,F.sec(Z,T,b),Z],-1)).reshape(-1,2) for k in(-1,1) for b in(0,1)]);v=np.arange(692,1138,5.);o=[]
    for y in v: k=np.abs(A[:,1]-y)<4;o.append(A[k,0].min() if k.any() else np.nan)
    return v,np.array(o)-I(v,EDGE[:,1],EDGE[:,0]),(v0-v)/s_
def fitwidth(n=16):
    global FACE
    w=W0.copy();zz=np.r_[w[0,:9],np.linspace(.057,.15,14),w[0,14:]];w=np.stack([zz,I(zz,*w)])
    for i in range(n):
        B['width']=tuple(map(list,w));F=Form(**B);v,d,z=outline(F);ok=~np.isnan(d);o=np.argsort(z[ok]);c=I(w[0],z[ok][o]+.002,d[ok][o]);c=np.convolve(np.pad(c,1,'edge'),[.25,.5,.25],'valid');w[1]+=.5*c/s_*(w[0]<.152)*(w[0]>.002);w[1]=np.maximum(w[1],.008)
        k=w[0]>.150;w[1][k]=np.interp(w[0][k],[.150,.17,.195,.22,.24,.255,.262,.266],w[1][w[0]<=.150][-1]*np.array([1,1.,.985,.93,.82,.64,.48,.30]))
    np.save(_f,w);FACE=F;return d
def inhead(P,grow=0.):
    x,y,z=P[...,0],P[...,1],np.maximum(P[...,2],.02);w=I(z,*FACE.width)+grow;u=np.abs(x)/w;return (u<1)&(y>FACE.sec(z,u)-grow)&(y<FACE.sec(z,u,True)+grow)&(P[...,2]<.27)
NEAR=np.array([(660,960),(648,975),(636,990),(623,1005),(609,1020),(592,1035),(575,1050),(555,1065),(534,1080),(511,1095),(488,1110),(460,1125)])     # near jaw line
if __name__=='__main__':
    from PIL import Image,ImageDraw
    d=fitwidth();print('far outline beside the traced one, mm: largest %.1f mean %.1f'%(np.nanmax(abs(d))/s_*1e3,np.nanmean(abs(d))/s_*1e3));print(np.round(np.array(B['width'])*1e3,1))
    V,F=FACE.build();q=pic(V);n=FACE.nring;m=(len(V)-1)//n;R=q[:m*n].reshape(m,n,2);im=Image.open('calm_head.png').convert('RGB');dr=ImageDraw.Draw(im)
    for r in R[4:]:
        dr.line([tuple(p) for p in r[:FACE.nc]],fill=(0,0,255));dr.line([tuple(p) for p in np.vstack([r[:1],r[::-1][:FACE.nc-1]])],fill=(0,0,255))
    for c in list(range(FACE.nc))+list(range(n-FACE.nc+1,n)): dr.line([tuple(p) for p in R[4:,c]],fill=(0,120,255))
    dr.line([tuple(p) for p in R[4]],fill=(255,0,0),width=3)
    for s in(1,-1):
        e,f,t=HF.ear(FACE,s);dr.point([tuple(p) for p in pic(e)],fill=(255,0,0))
    J=R[4];J=J[:FACE.nc];o=np.argsort(J[:,0]);print('near jaw line, mm (+ = too low)',np.round((I(NEAR[:,0],J[o,0],J[o,1])-NEAR[:,1])/s_*1e3,1));im.save('fit.png')
