import sys,glob,numpy as np
from PIL import Image,ImageFilter
W='/tmp/claude-0/s/599889995537/scratchpad/effects-artist/out/soft/'
M=np.array([[.4124,.3576,.1805],[.2126,.7152,.0722],[.0193,.1192,.9505]])
def lab(im):
    a=np.asarray(im).astype(float)/255; a=np.where(a>.04045,((a+.055)/1.055)**2.4,a/12.92)
    x=a@M.T/np.array([.9505,1,1.089]); f=np.where(x>.008856,np.cbrt(x),7.787*x+16/116)
    return np.stack([116*f[...,1]-16,500*(f[...,0]-f[...,1]),200*(f[...,1]-f[...,2])],-1)
print('picture | light = lightness alone, sum/1000 over 5 | glance: %% of picture with dE>8, sum/1000, golden share | sharp: darker(dL) lighter(dL)')
for f in sorted(glob.glob(W+(sys.argv[1] if len(sys.argv)>1 else '*')+'_on.png')):
    on=Image.open(f).convert('RGB'); off=Image.open(f[:-7]+'_off.png').convert('RGB')
    g=ImageFilter.GaussianBlur(2.0*on.height/1080)
    A,B=lab(on.filter(g)),lab(off.filter(g)); d=A-B; e=np.sqrt((d**2).sum(-1)); s=e>8
    gold=((d[...,2]>6)&s).sum()/max(s.sum(),1)
    dl=abs(d[...,0]); print('light %5.0f '%(dl[dl>5].sum()/1000*(540/on.height)**2*2.25/2.25),end='')
    a,b=lab(on),lab(off); D=a-b; E=np.sqrt((D**2).sum(-1)); q=E>10; L=D[...,0]
    print('%-26s %5.2f%% %6.1f gold %3.0f%% p95 %3.0f | dark %3.0f%% (%.0f) light %3.0f%% (%.0f)'%(f.split('/')[-1][:-7],100*s.mean(),e[s].sum()/1000,100*gold,np.percentile(e[s],95) if s.any() else 0,100*((L<-12)&q).sum()/max(q.sum(),1),L[(L<-12)&q].mean() if ((L<-12)&q).any() else 0,100*((L>12)&q).sum()/max(q.sum(),1),L[(L>12)&q].mean() if ((L>12)&q).any() else 0))
