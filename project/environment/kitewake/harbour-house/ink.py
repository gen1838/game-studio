# the game's ink and two-tone shade, imitated in 2D for a comparison picture. ink.py in.npz out.png [approved.png]
import sys; import numpy as np; from PIL import Image, ImageFilter
z=np.load(sys.argv[1]); A,L,S=z['A'],z['L'],z['S']; H,W=S.shape
hexs=lambda h:np.array([int(h[i:i+2],16)/255 for i in (1,3,5)])
lin=np.clip(A[...,:3],0,1); c=np.where(lin<=.0031308,lin*12.92,1.055*np.clip(lin,1e-6,None)**(1/2.4)-.055); mt=np.round(L[...,2]).astype(int); on=A[...,3]>.5
tint=np.ones((6,3)); tint[0]=hexs('#f7f4e8'); tint[1]=hexs('#dfc387'); tint[2]=hexs('#7ea4b8'); shade=np.array([(.86,.885,.93),(.70,.69,.69),(.70,.73,.77),(1,1,1),(.76,.765,.79),(.72,.75,.78)])
c=c*tint[mt]; lit=np.clip((S-.16)/.08,0,1)[...,None]; c=c*lit+c*shade[mt]*(1-lit)
reg=np.where(on,np.round(L[...,0]),0); d=np.where(on,L[...,1],1e3); thick=np.zeros((H,W),bool)
for ax in (0,1):
    r2=np.roll(reg,-1,ax); d2=np.roll(d,-1,ax); thick|=((reg!=r2)&(np.abs(d-d2)>.13))|(np.abs(d-d2)>.40)
# inner lines: the real edges of the model, tested against the depth of the picture
far=np.max([np.roll(np.roll(d,i,0),j,1) for i in (-2,0,2) for j in (-2,0,2)],0); P=z['E']; CI=z['CI']; F=float(z['F']); hom=lambda q:(np.c_[q,np.ones(len(q))]@CI.T)[:,:3]; a_,b_=hom(P[:,:3]),hom(P[:,3:6]); thin=np.zeros((H,W),np.float32)
scr=lambda q:np.c_[q[:,0]/-q[:,2]*F+W/2,H/2-q[:,1]/-q[:,2]*F]; n=np.clip(np.ceil(np.linalg.norm(scr(a_)-scr(b_),axis=1)*1.5),2,4000).astype(int); i=np.repeat(np.arange(len(n)),n); t=np.concatenate([np.linspace(0,1,m) for m in n])[:,None]; q=a_[i]*(1-t)+b_[i]*t; uv=np.floor(scr(q)).astype(int); al=(P[i,6]*(1-t[:,0])+P[i,7]*t[:,0]); ok=(uv[:,0]>=0)&(uv[:,0]<W)&(uv[:,1]>=0)&(uv[:,1]<H); uv,al,q=uv[ok],al[ok],q[ok]
ok=np.linalg.norm(q,axis=1)<far[uv[:,1],uv[:,0]]+.035; np.maximum.at(thin,(uv[ok,1],uv[ok,0]),np.where(al[ok]>.35,1,0)); thin=thin>.5
def grow(m,k): return np.asarray(Image.fromarray(np.uint8(m)*255).filter(ImageFilter.MaxFilter(k)),bool)
thin=grow(thin,3); thick=grow(thick,5); E=np.maximum(thin*.80,thick*.95)[...,None]; ink=np.array([.17,.14,.13]); bg=np.array([222,225,229])/255
c=np.where(on[...,None],c,bg); c=c*(1-E)+(c*.18+ink*.75)*E; o=c.reshape(H//2,2,W//2,2,3).mean((1,3)); im=Image.fromarray(np.uint8(np.clip(o,0,1)*255+.5)); im.save(sys.argv[2])
if len(sys.argv)>3: 
    q=Image.open(sys.argv[3]).convert('RGB').resize(im.size,Image.LANCZOS); p=Image.new('RGB',(im.width*2,im.height)); p.paste(q,(0,0)); p.paste(im,(im.width,0)); p.save(sys.argv[2].replace('.png','-beside.png')); Image.blend(q,im,.5).save(sys.argv[2].replace('.png','-over.png'))
