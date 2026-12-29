# the shader lines in numpy: picture of 6 x 3 m, and the average
import numpy as np; from PIL import Image; import sys
fr=lambda x:x-np.floor(x); mix=lambda a,b,t:a+(b-a)*t; step=lambda e,x:(x>=e)*1.
def ss(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def dice(x,y):
    q=[fr(x*.1031),fr(y*.1031),fr(x*.1031)]; d=q[0]*(q[1]+33.33)+q[1]*(q[2]+33.33)+q[2]*(q[0]+33.33); q=[k+d for k in q]; return fr((q[0]+q[1])*q[2])
rs=np.random.RandomState(1); N=rs.rand(64,64)
for _ in range(3): N=(N+np.roll(N,1,0)+np.roll(N,1,1)+np.roll(N,-1,0)+np.roll(N,-1,1))/5
N=(N-N.mean())/N.std()*.12+.5
def nz(u,v): u=fr(u)*64;v=fr(v)*64;i=u.astype(int);j=v.astype(int);f=u-i;g=v-j;a=lambda p,q:N[q%64,p%64]; return mix(mix(a(i,j),a(i+1,j),f),mix(a(i,j+1),a(i+1,j+1),f),g)
def lay(X,Y,sx,sy,loose,wide,far=True):
    qx=X+(nz(X*.21,Y*.21)-.5)*loose*sy*.7; qy=Y+(nz(X*.21+.4,Y*.21+.4)-.5)*loose*sy*.7
    two=np.floor(qy/(2*sy)); sp=mix(.38,.62,dice(two,two*0+7)); up=fr(qy/(2*sy)); top=step(sp,up); high=2*sy*mix(sp,1-sp,top); y=(up-top*sp)*2*sy; row=two*2+top
    ln=sx*mix(.8,1.25,dice(row,row*0+3)); x=qx/ln+dice(row,row*0+1)*9; n=np.floor(x); J=lambda n:n+(dice(n,row)-.5)*.5; a,b=J(n),J(n+1)
    lo=x<a; hi=x>b; n=n-lo+hi; a,b=J(n),J(n+1); ix,iy=n,row
    thin=dice(ix+17,iy+17)<loose*.45; high=np.where(thin,high*.5,high); upper=step(high,y)*thin; y=y-upper*high; ix=ix+upper*.5; iy=iy+upper*.5
    hx,hy=(b-a)*ln/2,high/2; r=.045; cx=abs((x-a)*ln-hx)-hx+r; cy=abs(y-hy)-hy+r; e=np.hypot(np.maximum(cx,0),np.maximum(cy,0))+np.minimum(np.maximum(cx,cy),0)-r
    j=ss(-.022-wide,-.006+wide*.5,e); t=mix(.91,1.09,dice(ix+41,iy+41)); return mix(t*(1+.05*ss(0,1,(y-hy)/hy)),.70,j)
X,Y=np.meshgrid(np.arange(0,16,.016),np.arange(8,0,-.016))
for s in ((.40,.17,1.),(.58,.34,.35)):
    print(s,[round(lay(X,Y,*s,w).mean(),4) for w in (.004,.02,.04,.07)],flush=True)
w=.01; X,Y=np.meshgrid(np.arange(0,5,w),np.arange(3,0,-w))
Image.fromarray(np.clip(np.hstack([lay(X,Y,*s,w)[:,:,None]*np.array([170,168,162]) for s in ((.40,.17,1.),(.58,.34,.35))]),0,255).astype(np.uint8)).save('sim.png')
