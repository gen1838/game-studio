"""fits the calm picture onto the large one: scale, turn, shift, over the hair and the collar (the same drawing in both)"""
import numpy as np
from PIL import Image
D='/home/user/game-studio/project/kitewake/new-designs/'
a=Image.open(D+'vesna-gemini.png').convert('L');b=Image.open(D+'vesna-caught-gemini.jpg').convert('L')
A=np.asarray(a,float)
# start: bun top / bell / chin in both, large picture px
s0=[(454,58),(480,232),(422,254)];l0=[(1063,146),(1112,1130),(785,1240)]
def solve(P,Q):
    P,Q=np.array(P,float),np.array(Q,float);M=np.zeros((2*len(P),4));M[::2]=np.c_[P[:,0],-P[:,1],np.ones(len(P)),0*P[:,0]];M[1::2]=np.c_[P[:,1],P[:,0],0*P[:,0],np.ones(len(P))];return np.linalg.lstsq(M,Q.ravel(),rcond=None)[0]
v=solve(s0,l0);print('start scale %.3f turn %.2f'%(np.hypot(*v[:2]),np.degrees(np.arctan2(v[1],v[0]))))
x0,y0,x1,y1=350,50,530,250;gx,gy=np.meshgrid(np.arange(x0,x1),np.arange(y0,y1));Bs=np.asarray(b.resize((864,1152),Image.BOX),float)*1.
def warp(v): X=(v[0]*gx-v[1]*gy+v[2])/2-.25;Y=(v[1]*gx+v[0]*gy+v[3])/2-.25;X=np.clip(X,0,862.9);Y=np.clip(Y,0,1150.9);i,j=X.astype(int),Y.astype(int);u,w=X-i,Y-j;return (Bs[j,i]*(1-u)+Bs[j,i+1]*u)*(1-w)+(Bs[j+1,i]*(1-u)+Bs[j+1,i+1]*u)*w
T=A[y0:y1,x0:x1]
def cost(v): d=np.abs(warp(v)-T);return np.minimum(d,60).mean()
st=np.array([.05,.05,20,20.]);best=cost(v);rng=np.random.default_rng(1);cx,cy=440,150
for it in range(6000):
    k=.998**(it/2);s,t=np.hypot(*v[:2]),np.arctan2(v[1],v[0]);c=np.array([v[0]*cx-v[1]*cy+v[2],v[1]*cx+v[0]*cy+v[3]]);s*=1+rng.normal()*.03*k+rng.normal()*1e-4;t+=rng.normal()*.03*k;c=c+rng.normal(size=2)*15*k+rng.normal(size=2)*.05;n=np.array([s*np.cos(t),s*np.sin(t),0,0]);n[2]=c[0]-n[0]*cx+n[1]*cy;n[3]=c[1]-n[1]*cx-n[0]*cy
    q=cost(n)
    if q<best: best,v=q,n
print('scale %.4f turn %.3f deg shift %s cost %.2f'%(np.hypot(*v[:2]),np.degrees(np.arctan2(v[1],v[0])),v[2:].round(1),best));np.save('reg.npy',v)
W,H=1150,1300;ox,oy=380,100      # head crop in the large picture
M=np.linalg.inv(np.array([[v[0],-v[1],v[2]],[v[1],v[0],v[3]],[0,0,1]]));M2=M@np.array([[1,0,ox],[0,1,oy],[0,0,1.]])
c=Image.open(D+'vesna-gemini.png').convert('RGB').transform((W,H),Image.AFFINE,tuple(M2[:2].ravel()),Image.BICUBIC);l=Image.open(D+'vesna-caught-gemini.jpg').convert('RGB').crop((ox,oy,ox+W,oy+H));c.save('calm_head.png');l.save('caught_head.png')
o=Image.new('RGB',(W*3,H));o.paste(c,(0,0));o.paste(l,(W,0));o.paste(Image.blend(c,l,.5),(2*W,0));o.save('reg.png')
