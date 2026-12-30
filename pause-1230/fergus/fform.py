"""Fergus's head: measures, the camera of the drawings, and the way from a place in the picture to the place on his head. Metres, chin at z=0, front -Y.
Picture places: the piece 1500 x 1800 from (220,200) of fergus-sorry-gemini.jpg; fergus-gemini.png lies on it at 5.4635 times its size (reg.py)."""
import os,numpy as np,headform as HF
HERE=os.path.dirname(os.path.abspath(__file__))
I=np.interp;sm=HF.sm;nrm=lambda v:np.asarray(v,float)/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-9)
_c=np.load(os.path.join(HERE,'cam.npy'));u0,v0,a_,r_,p_,s_=_c[0],_c[1],_c[2],_c[3],_c[4],_c[5]*1e3      # fit.py
ca,sa=np.cos(a_),np.sin(a_);_h=np.array([ca,sa,0]);_d=np.array([-sa,ca,0]);_z=np.array([0,0,np.cos(p_)])-_d*np.sin(p_)
ROWU=s_*(_h*np.cos(r_)+_z*np.sin(r_));ROWV=-s_*(_z*np.cos(r_)-_h*np.sin(r_));VIEW=np.cross(ROWU,ROWV);VIEW/=np.linalg.norm(VIEW);VIEW=VIEW if VIEW[1]>0 else -VIEW
def pic(X): X=np.asarray(X,float);return np.stack([u0+X@ROWU,v0+X@ROWV],-1)
def ray(q): q=np.asarray(q,float)-[u0,v0];return q@np.linalg.pinv(np.stack([ROWU,ROWV])).T
B=dict(HF.TAM);ZT=[-.10,-.03,0,.012,.0245,.0325,.0397,.0440,.0480,.058,.0665,.082,.090,.105,.1192,.131,.142,.178,.246,.30];ZB=[-.10,-.03,0,.014,.0275,.0345,.0420,.0475,.0540,.0620,.0745,.0960,.1150,.1335,.1430,.1510,.1620,.205,.283,.345]
zm=lambda z:I(z,ZT,ZB);xm=lambda x:I(x,[0,.0255,.067,.081],[0,.0265,.0705,.0850])
B['cols']=list(xm(np.array(B['cols'])))
for k in('yc','front','back','ex','nose','nosew'): B[k]=(list(zm(np.array(B[k][0]))),list(B[k][1]))
# a long, lean man's face: hollow cheeks under wide cheekbones, a broad jaw
B['width']=([0,.0006,.003,.007,.012,.018,.025,.035,.047,.062,.080,.100,.125,.145,.170,.195,.22,.245,.262,.275,.283],[.0130,.0180,.0240,.0310,.0385,.0450,.0510,.0570,.0620,.0665,.0720,.0785,.0830,.0850,.0865,.0865,.0845,.0765,.064,.046,.028])
B['nose']=(list(zm(np.array([.0485,.0533,.0575,.0605,.0649,.0690,.0715,.0765,.0822,.088,.095,.110,.125]))),[.002,.0090,.0150,.0205,.0255,.0290,.0290,.0250,.0205,.0165,.0125,.0060,0]);B['nosew']=(B['nosew'][0],[v*1.28 for v in B['nosew'][1]])      # a strong nose with a high bridge
x=[0,.0175,.0265,.0310,.0380,.0475,.0560,.0635,.0705,.078,.085]
B['up']=(x,[.146,.144,.1345,.1390,.1430,.1455,.1455,.1430,.1375,.140,.141]);B['low']=(x,[.128,.130,.1337,.1310,.1290,.1285,.1290,.1310,.1367,.133,.131])
B['corner']=(.0265,.0705);B['eye']=(list(xm(np.array(HF.TAM['eye'][0]))),HF.TAM['eye'][1]);B['brow']=(list(xm(np.array(HF.TAM['brow'][0]))),[.158,.159,.164,.169,.170,.168,.166])
B['zlow']=[.0640,.0760,.0900,.1080];B['zhigh']=[.186,.206,.228,.250,.268];B['top']=.285;B['lashx']=list(xm(np.array(B['lashx'])))
B['jawz']=(list(xm(np.array(HF.TAM['jawz'][0]))),[0,.0004,.0014,.0036,.0075,.0135,.0200,.0275,.0345,.0410,.0480,.0570,.0640]);B['smile']=0.
B['neck']=[(-.120,.056),(-.085,.054),(-.035,.0515),(.004,.0500)];B['nape']=.0;B['back']=(list(B['back'][0]),[v*1.02 for v in B['back'][1]])
B['bumps']=[(.076,.156,.018,.011,.0060),(.047,.138,.026,.018,-.0045),(.029,.140,.011,.017,-.0050),(.044,.166,.030,.011,.0038),(.057,.104,.019,.014,.0030),(.050,.066,.018,.020,-.0055),(0,.0465,.017,.0050,.0030),(0,.0365,.0155,.0045,.0020),(0,.0300,.016,.0040,-.0012),(0,.0140,.022,.011,.0020)]
B['earc']=(.0880,.010,.1080);B['flare']=.16;B['earw']=.0245;B['earh']=.0380;B['eara']=.62
class Form(HF.Head):
    def build(s):
        import inspect
        src=inspect.getsource(HF.Head.build).replace('.0905','.1270');src='\n'.join(l[4:] for l in src.split('\n'));d=dict(HF.__dict__);exec(src,d);return d['build'](s)
# the far outline of the face, read off both drawings; behind the spectacles and under the beard it is my own reading
EDGE=np.array([(252,400),(230,470),(221,540),(211,600),(205,640),(214,670),(232,700),(246,740),(253,790),(257,840),(262,872),(283,905),(303,935),(318,965),(332,1000),(350,1040),(375,1080),(400,1110),(430,1130)])
_f=os.path.join(HERE,'fwidth.npy')
W0=np.array(B['width'],float)
if os.path.exists(_f): B['width']=tuple(map(list,np.load(_f)))
FACE=Form(**B)
def outline(F):
    z=np.linspace(.0008,.235,320);t=np.linspace(0,1,120)[None];x=t*I(z,*F.width)[:,None];Z=np.repeat(z[:,None],120,1);T=t+0*Z;A=np.concatenate([pic(np.stack([k*x,F.sec(Z,T,b),Z],-1)).reshape(-1,2) for k in(-1,1) for b in(0,1)]);v=np.arange(430,1128,5.);o=[]
    for y in v: k=np.abs(A[:,1]-y)<4;o.append(A[k,0].min() if k.any() else np.nan)
    return v,np.array(o)-I(v,EDGE[:,1],EDGE[:,0]),(v0-v)/s_
def fitwidth(n=16):
    global FACE
    w=W0.copy();zz=np.r_[w[0,:9],np.linspace(.057,.225,22),w[0,17:]];w=np.stack([zz,I(zz,*w)])
    for i in range(n):
        B['width']=tuple(map(list,w));F=Form(**B);v,d,z=outline(F);ok=~np.isnan(d);o=np.argsort(z[ok]);c=I(w[0],z[ok][o]+.002,d[ok][o]);c=np.convolve(np.pad(c,1,'edge'),[.25,.5,.25],'valid');w[1]+=.5*c/s_*(w[0]<.226)*(w[0]>.002);w[1]=np.minimum(np.maximum(w[1],.008),I(w[0],[0,.06,.10,.125,.155,.18,.225],[.2,.080,.0905,.0890,.0975,.0965,.088]))
        k=w[0]>.224;w[1][k]=np.interp(w[0][k],[.224,.245,.262,.275,.283],w[1][w[0]<=.224][-1]*np.array([1,.90,.75,.54,.33]))
    np.save(_f,w);FACE=F;return d
def inhead(P,grow=0.):
    x,y,z=P[...,0],P[...,1],np.maximum(P[...,2],.02);w=I(z,*FACE.width)+grow;u=np.abs(x)/w;return (u<1)&(y>FACE.sec(z,u)-grow)&(y<FACE.sec(z,u,True)+grow)&(P[...,2]<.287)
if __name__=='__main__':
    from PIL import Image,ImageDraw
    d=fitwidth();print('far outline beside the traced one, mm: largest %.1f mean %.1f'%(np.nanmax(abs(d))/s_*1e3,np.nanmean(abs(d))/s_*1e3));print(np.round(np.array(B['width'])*1e3,1))
    V,F=FACE.build();q=pic(V);n=FACE.nring;m=(len(V)-1)//n;R=q[:m*n].reshape(m,n,2);O=[]
    for f in('calm','sorry'):
        im=Image.open(f+'_head.png').convert('RGB');dr=ImageDraw.Draw(im)
        for r in R[4:]:
            dr.line([tuple(p) for p in r[:FACE.nc]],fill=(0,0,255));dr.line([tuple(p) for p in np.vstack([r[:1],r[::-1][:FACE.nc-1]])],fill=(0,0,255))
        for c in list(range(FACE.nc))+list(range(n-FACE.nc+1,n)): dr.line([tuple(p) for p in R[4:,c]],fill=(0,120,255))
        dr.line([tuple(p) for p in R[4]],fill=(255,0,0),width=4)
        for r in(FACE.rL,FACE.rU): dr.line([tuple(p) for p in np.vstack([R[r][::-1][:FACE.nc-1][::-1],R[r][:FACE.nc]])],fill=(0,255,0),width=3)
        for s in(1,-1):
            e,g,t=HF.ear(FACE,s)
            for h in g:
                if len(h)==4: dr.line([tuple(p) for p in pic(e[list(h)])],fill=(255,0,255))
        O.append(im.crop((50,200,1150,1350)))
    o=Image.new('RGB',(2200,1150));o.paste(O[0],(0,0));o.paste(O[1],(1100,0));o.save('fit.png')
