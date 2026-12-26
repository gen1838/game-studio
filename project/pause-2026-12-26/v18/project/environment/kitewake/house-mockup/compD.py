# puts the three passes of look D together: two light steps plus a deep step, blue-violet shadows, quiet lines. usage: compD.py in.npz out.png
import sys; import numpy as np; from PIL import Image
z=np.load(sys.argv[1]); A,L,La,S,D=z['A'],z['L'],z['La'],z['S'],float(z['D'])
a=np.clip(A[...,3:],0,1); al=np.maximum(a,1e-4); c=A[...,:3]/al; sun=S[...,0]/al[...,0]; sky=S[...,2]/al[...,0]
ss=lambda x,lo,hi:(lambda t:t*t*(3-2*t))(np.clip((x-lo)/(hi-lo),0,1))
lit=ss(sun,.13,.21)[...,None]; high=ss(sun,.62,.74)[...,None]; deep=ss(sky,.36,.24)[...,None]
half=c*np.array([1.00,.965,.93]); hi=c*np.array([1.07,1.04,.985])+.012; light=half*.93*(1-high)+hi*high
sh=c*np.array([.50,.555,.86])+np.array([.008,.012,.045]); dp=c*np.array([.30,.33,.60])+np.array([.006,.008,.035]); shade=sh*(1-deep*.85)+dp*deep*.85
col=shade*(1-lit)+light*lit
# lines at double size: outline, group borders with a depth step, large depth steps
g=np.where(La>.5,np.round(L[...,0]),0); d=np.where(La>.5,L[...,1],D*3); n=L[...,2]; H,W=g.shape; E=np.zeros((H,W),np.float32); soft=np.isin(g,(12,19,20))
for dy,dx in ((0,1),(1,0),(1,1),(1,-1),(0,2),(2,0)):
    def sh_(q): return np.roll(q,(-dy,-dx),(0,1))
    g2,d2,s2=sh_(g),sh_(d),sh_(soft); dd=np.abs(d-d2)/D; near=np.minimum(d,d2)
    e=np.where((g!=g2)&(dd>.0035),.9,0)*np.where(soft&s2,.4,1.); e=np.maximum(e,np.where((g!=g2)&(g*g2==0),1.,0)*np.where(soft|s2,.65,1)); e=np.maximum(e,np.where((g==g2)&(dd>.012)&~soft,.8,0)); e=np.maximum(e,np.where((g==g2)&(np.abs(n-sh_(n))>.95)&np.isin(g,(3,5,8,9,10,4)),.42,0))
    e=np.maximum(e,np.where((g!=g2)&np.isin(g,(8,11,15))&~soft&~s2,.45,0)); E=np.maximum(E,e)
h,w=A.shape[:2]; E=E[:h*2,:w*2].reshape(h,2,w,2).mean((1,3))[...,None]*.78
ink=c*np.array([.16,.13,.24])+np.array([.018,.012,.045]); a=np.maximum(a,E*(a>0)); col=col*(1-E)+ink*E
srgb=np.where(col<=.0031308,col*12.92,1.055*np.clip(col,1e-6,None)**(1/2.4)-.055); srgb=np.clip(srgb,0,1)*255
o=srgb*a+np.array([0xD9,0xD9,0xD7])*(1-a); Image.fromarray(np.uint8(np.clip(o+.5,0,255))).save(sys.argv[2])
