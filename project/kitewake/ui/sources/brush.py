"""Our own brush. Each stroke is a bundle of hairs that touch, drag and run dry over rough paper; a broad stroke is several passes.
Result: R tone (dark to light), G when the paint gets there (0 to 1), A paint. The game gives it its colour."""
import numpy as np
def gf(a,sig,mode=None):
    f=np.fft.rfft2(a.astype(np.float32)); y=np.fft.fftfreq(a.shape[0])[:,None]; x=np.fft.rfftfreq(a.shape[1])[None]
    return np.fft.irfft2(f*np.exp(-2*np.pi**2*((sig[0]*y)**2+(sig[1]*x)**2)),s=a.shape).astype(np.float32)
def map_coordinates(a,at,order=1,mode=None):
    if a.ndim==1:
        c=np.clip(at[0],0,a.size-1.001); i=c.astype(int); f=c-i; return a[i]*(1-f)+a[np.minimum(i+1,a.size-1)]*f
    y=np.clip(at[0],0,a.shape[0]-1.001); x=np.clip(at[1],0,a.shape[1]-1.001); i=y.astype(int); j=x.astype(int); f=(y-i).astype(np.float32); g=(x-j).astype(np.float32)
    i1=np.minimum(i+1,a.shape[0]-1); j1=np.minimum(j+1,a.shape[1]-1)
    return (a[i,j]*(1-g)+a[i,j1]*g)*(1-f)+(a[i1,j]*(1-g)+a[i1,j1]*g)*f
from PIL import Image
def noise(rng,shape,su,sv):
    su=min(su,shape[1]/5) if shape[1]>1 else 0; sv=min(sv,shape[0]/5) if shape[0]>1 else 0
    n=gf(rng.standard_normal(shape),(sv,su)); n-=n.mean(); return n/n.std()
def ss(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
class Sheet:
    def __init__(s,w,h,seed,scale=2):
        s.k=scale; s.w,s.h=w*scale,h*scale; s.rng=np.random.default_rng(seed)
        s.a=np.zeros((s.h,s.w),np.float32); s.tone=np.full((s.h,s.w),.45,np.float32); s.t=np.ones((s.h,s.w),np.float32)
        r=s.rng; g=.50*noise(r,(s.h,s.w),5.5,1.7)+.32*noise(r,(s.h,s.w),2.2,1.5)+.36*noise(r,(s.h,s.w),16,4)   # tooth of the paper
        s.grain=g
    def curve(s,pts,wide,**o):
        s.stroke(pts[0],pts[-1],wide,pts=pts,**o)
    def stroke(s,p0,p1,wide,start=0.,end=1.,load=2.6,dry=2.8,rough=1.,bend=0.,taper=0.,lift=.55,tone=0.,pts=None):
        """p0 to p1 in units of the finished picture, `wide` its width; start, end: when it is painted."""
        r,k=s.rng,s.k; p0,p1=np.array(p0,float)*k,np.array(p1,float)*k; wide*=k
        d=p1-p0; L=np.hypot(*d); e=d/L; n=np.array([-e[1],e[0]])
        pad=wide*.75+40*k
        cs=np.array([p0-e*pad-n*pad,p0-e*pad+n*pad,p1+e*pad-n*pad,p1+e*pad+n*pad])
        x0,y0=np.maximum(cs.min(0).astype(int),0); x1,y1=np.minimum(cs.max(0).astype(int)+1,[s.w,s.h])
        if x1<=x0 or y1<=y0: return
        Y,X=np.mgrid[y0:y1,x0:x1].astype(np.float32)
        u=((X-p0[0])*e[0]+(Y-p0[1])*e[1]); v=((X-p0[0])*n[0]+(Y-p0[1])*n[1])
        q=np.clip(u/L,0,1); v=v-bend*k*4*q*(1-q)
        if pts is not None:                                              # a bent way: smooth line through the points, nearest spot on it
            P=np.array(pts,float)*k; m=len(P); Q=[]
            for i in range(m-1):
                a,b,c,d_=P[max(i-1,0)],P[i],P[i+1],P[min(i+2,m-1)]
                for z in np.linspace(0,1,14,endpoint=False): Q.append(.5*(2*b+(c-a)*z+(2*a-5*b+4*c-d_)*z*z+(3*b-a-3*c+d_)*z**3))
            Q=np.array(Q+[P[-1]]); seg=np.diff(Q,axis=0); ln=np.hypot(*seg.T); run=np.r_[0,np.cumsum(ln)]; L=run[-1]
            x0,y0=np.maximum((Q.min(0)-pad).astype(int),0); x1,y1=np.minimum((Q.max(0)+pad).astype(int)+1,[s.w,s.h]); Y,X=np.mgrid[y0:y1,x0:x1].astype(np.float32)
            best=np.full(X.shape,1e9,np.float32); u=np.zeros_like(best); v=np.zeros_like(best)
            for i,(q0,g_,l_) in enumerate(zip(Q[:-1],seg,ln)):
                ex,ey=g_/l_; du=(X-q0[0])*ex+(Y-q0[1])*ey; dv=-(X-q0[0])*ey+(Y-q0[1])*ex
                lo=-1e9 if i==0 else 0; hi=1e9 if i==len(ln)-1 else l_; cu=np.clip(du,lo,hi); dist=np.hypot(du-cu,dv); w=dist<best
                best[w]=dist[w]; u[w]=run[i]+cu[w]; v[w]=np.where(dv<0,-1,1)[w]*np.hypot(du-cu,dv)[w]
            q=np.clip(u/L,0,1)
        U=int(L+2*pad)+4; V=int(2*pad)+4
        hair=.50*noise(r,(V,U),190*k,.75*k)+.42*noise(r,(V,U),260*k,2.6*k)+.55*noise(r,(V,U),320*k,9*k)
        long_=noise(r,(V,1),1,3.0*k)*.55+noise(r,(V,1),1,12*k)*.8        # where each lock of hair lifts off
        fine=noise(r,(V,1),1,.8*k)*.35
        at=[v+pad,u+pad]
        h=map_coordinates(hair,at,order=1,mode='nearest')
        l=map_coordinates((long_+fine)[:,0],[v+pad],order=1,mode='nearest')
        half=wide*.53*(1-taper*ss(.45,1,q))
        edge=noise(r,(1,U),28*k,1)[0]*.012+noise(r,(1,U),150*k,1)[0]*.035
        ew=map_coordinates(edge,[u+pad],order=1,mode='nearest')
        rim=np.abs(v)/half+ew*min(1,rough*rough)
        far=u/L-l*.055*rough                                            # each lock has its own end
        near=(u+l*3.2*k*rough)
        ink=load+h*.62*rough-dry*np.clip(far,0,None)**3.2
        ink-=np.clip(rim-.80,0,None)*11                                  # the outer hairs bear less
        ink-=ss(lift,1.02,far)*2.3*rough
        ink-=np.where(far>1,(far-1)*60,0); ink-=np.where(near<0,-near/k*.9,0)
        g=s.grain[y0:y1,x0:x1]
        m=ss(-.26,.34,ink-1.0-g*.62)
        wet=ss(.70,.93,rim)*(1-ss(.93,1.02,rim))                         # paint gathers along the edge
        tn=.45+tone+h*.085-wet*.16+ss(1.7,.3,ink)*.13+.05*map_coordinates(noise(r,(V//8+2,U//8+2),14,5),[(v+pad)/8,(u+pad)/8],order=1,mode='nearest')
        A=s.a[y0:y1,x0:x1]; T=s.tone[y0:y1,x0:x1]; C=s.t[y0:y1,x0:x1]
        when=start+(end-start)*np.clip(far*.96+.02,0,1)
        new=m>A*1.0
        C[:]=np.where((A<.12)&(m>.02),when,C); T[:]=T*(1-m*.9)+tn*m*.9; A[:]=1-(1-A)*(1-m)
    def save(s,path,crop=None):
        k=s.k; f=lambda z:z[:s.h//k*k,:s.w//k*k].reshape(s.h//k,k,s.w//k,k).mean((1,3))
        a=f(s.a); w=np.maximum(f(s.a),1e-4); tone=np.where(a>.004,f(s.tone*s.a)/w,.45); t=np.where(a>.004,f(s.t*s.a)/w,1)
        im=np.stack([tone,t,np.zeros_like(a),a],-1); Image.fromarray((np.clip(im,0,1)*255+.5).astype('uint8'),'RGBA').save(path); return im
