"""Calm portraits cut from the approved pictures: 640 x 800, background made transparent. python3 portraits.py writes <name>.png here"""
import numpy as np
from PIL import Image,ImageDraw,ImageFilter
D='/home/user/game-studio/project/kitewake/new-designs/'
#        left, top, width of the 4:5 frame
BOX=dict(barnaby=(222,44,420),vesna=(262,40,340),fergus=(196,74,410),pasco=(228,42,400),jory=(240,48,380),maud=(262,66,330),ilka=(232,42,390),tam=(352,20,232))
def label(m):
    """connected areas, by runs in each row"""
    up=[0];lab=np.zeros(m.shape,int);old=[]
    def root(i):
        while up[i]!=i: up[i]=up[up[i]];i=up[i]
        return i
    for y in range(m.shape[0]):
        d=np.flatnonzero(np.diff(np.concatenate([[0],m[y].astype(np.int8),[0]]))).reshape(-1,2);new=[]
        for p,q in d:
            k=[l for s0,e0,l in old if s0<q and e0>p]
            if k:
                l=root(k[0])
                for j in k[1:]: up[root(j)]=l
            else: l=len(up);up.append(l)
            lab[y,p:q]=l;new.append((p,q,l))
        old=new
    u,i=np.unique(np.array([root(j) for j in range(len(up))])[lab],return_inverse=True);i=i.reshape(m.shape);i=i if u[0]==0 else i+1
    return i,int(i.max())
def cut(n):
    im=Image.open(D+(n+'-gemini.png' if n!='tam' else 'tam-final-gemini.png')).convert('RGB');W,H=im.size;a=np.asarray(im).astype(float)
    bgx=np.asarray(im.resize((W,H)).filter(ImageFilter.GaussianBlur(1))).astype(float);bg=np.median(a[:12].reshape(-1,3),0)
    near=(np.abs(bgx-bg).max(2)<13);lab,num=label(near);rim=set(np.concatenate([lab[0],lab[-1],lab[:,0],lab[:,-1]]))-{0};A=np.isin(lab,list(rim));holes=[];size=np.bincount(lab.ravel())
    for l in range(1,num+1):      # background enclosed by arms and the like
        if l in rim or size[l]<5: continue
        r=lab==l;c=np.abs(a[r].mean(0)-bg).max();ys,xs=np.nonzero(r);take=(c<4.5 and size[l]>=90 or any(x0<=xs.mean()<=x1 and y0<=ys.mean()<=y1 for x0,y0,x1,y1 in OPEN.get(n,()))) and not any(x0<=xs.mean()<=x1 and y0<=ys.mean()<=y1 for x0,y0,x1,y1 in KEEP.get(n,()))
        holes.append((int(size[l]),round(float(c),1),int(xs.mean()),int(ys.mean()),bool(take)))
        if take: A=A|r
    far=np.abs(a-bg).max(2)<30
    for x0,y0,x1,y1 in OPEN.get(n,()): A[y0:y1,x0:x1]|=far[y0:y1,x0:x1]
    for _ in range(3): A=A|(far&(np.asarray(Image.fromarray((A*255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3)))>0))
    B=np.asarray(Image.fromarray((A*255).astype(np.uint8)).filter(ImageFilter.MaxFilter(5)))>0;edge=B&~A;al=np.ones((H,W));al[A]=0
    al[edge]=np.clip((bg.mean()-a[edge].mean(1))/150,0,1);C=a.copy();e=edge&(al>.02);C[e]=(a[e]-(1-al[e])[:,None]*bg)/al[e][:,None];C[A|(edge&(al<=.02))]=(50,35,35);C=np.clip(C,0,255)
    o=np.dstack([C*al[...,None],al*255]);x,y,w=BOX[n];h=w*1.25;L=[Image.fromarray(o[...,i].astype(np.float32),'F').crop((x,y,x+w,int(y+h))).resize((640,800),Image.LANCZOS) for i in range(4)];o=np.dstack([np.asarray(l) for l in L]);aa=np.clip(o[...,3:]/255,0,1);rgb=np.where(aa>.01,o[...,:3]/np.maximum(aa,.01),40)
    print(n,[h for h in holes if h[4]]);i=Image.fromarray(np.clip(np.dstack([rgb,aa*255]),0,255).astype(np.uint8),'RGBA');c=i.convert('RGB').filter(ImageFilter.UnsharpMask(2.2,90 if n=='tam' else 55,2));c.putalpha(i.getchannel('A'));return c
KEEP={};OPEN=dict(vesna=[(405,40,480,130)],tam=[(500,240,550,320),(385,95,425,125),(495,85,545,125)],jory=[(500,225,560,262),(270,225,310,300)])
if __name__=='__main__':
    s=Image.new('RGB',(2560,2000),(120,170,165));import warnings;warnings.simplefilter('ignore')
    for i,n in enumerate(BOX): p=cut(n);p.save(n+'.png',optimize=True);s.paste(p,(i%4*640,i//4*1000),p)
    s.save('_all.png')
