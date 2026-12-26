"""Hair for the crew, one method for all heads. It reads the finished skull, so hair always lies on it.
 h=Hair(skull vertices, faces, hairline=[(th,ph)...], thick=.022)   th: degrees from the front to the left, ph: degrees down from the crown
 h.scalp()                 one closed body of hair that ends on the skin exactly at the hairline
 h.lock([(th,ph),..],w)    a broad soft lock that follows the surface; only its end lifts off
Local space: chin at z=0, moved by HEAD."""
import numpy as np
import shape as S
from shape import nrm,sm,loft,part,COL
def spline(P,n):
    P=np.asarray(P,float);u=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]);u/=u[-1];t=np.linspace(0,1,n);Q=np.empty((n,P.shape[1]));E=np.vstack([2*P[0]-P[1],P,2*P[-1]-P[-2]])
    for i,x in enumerate(t):
        k=min(np.searchsorted(u,x,side='right')-1,len(P)-2);f=(x-u[k])/(u[k+1]-u[k]);a,b,c,d=E[k:k+4];Q[i]=.5*(2*b+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3)
    return Q
class Hair:
    def __init__(s,V,F,hairline,thick=.022,centre=(0,.010,.135),top=0.,back=0.,mirror=True,dark=None,light=None,fat=None,edge=4):
        """fat: function of the directions, metres of extra hair"""
        s.fat=fat;s.edge=edge   # edge: larger = the hair keeps its thickness nearer to the hairline
        s.c=np.array(centre,float);s.T=thick;s.top=top;s.back=back;s.dark=dark or COL['hair'];s.light=light or COL['hair'];s.k=0;s.tri=np.array([(V[f[0]],V[f[i]],V[f[i+1]]) for f in F for i in range(1,len(f)-1)])-s.c
        L=np.array(hairline,float);L=np.vstack([L,(L[-2:0:-1])*[-1,1]+[360,0]]) if mirror else L;L[:,0]%=360;L=L[np.argsort(L[:,0])];s.L=np.vstack([L[-1]-[360,0],L,L[0]+[360,0]])
    def dir(s,th,ph): t,p=np.radians(th),np.radians(ph);return np.stack([np.sin(t)*np.sin(p),-np.cos(t)*np.sin(p),np.cos(p)],-1)
    def skin(s,d):
        """distance from the centre to the skin in the directions d"""
        d=np.atleast_2d(d);A,B,C=s.tri[:,0],s.tri[:,1],s.tri[:,2];e1,e2=B-A,C-A;o=np.zeros(len(d))
        for i,q in enumerate(d):
            h=np.cross(q,e2);a=(e1*h).sum(1);ok=np.abs(a)>1e-14;a=np.where(ok,a,1);u=-(A*h).sum(1)/a;g=np.cross(-A,e1);v=(g@q)/a;t=(e2*g).sum(1)/a;k=ok&(u>-1e-6)&(v>-1e-6)&(u+v<1+1e-6)&(t>0);o[i]=t[k].max() if k.any() else .1
        return o
    def cover(s,d):
        """thickness of the scalp hair"""
        d=np.atleast_2d(d);th=np.degrees(np.arctan2(d[:,0],-d[:,1]))%360;ph=np.degrees(np.arccos(np.clip(d[:,2],-1,1)));f=ph/np.interp(th,s.L[:,0],s.L[:,1]);return .0022+(s.T+s.top*np.clip(d[:,2],0,1)**2+s.back*np.clip(d[:,1],0,1)+(s.fat(d) if s.fat else 0))*np.sqrt(np.clip(1-np.clip(f,0,1)**s.edge,0,1))
    def surf(s,d,o=0.): d=nrm(np.atleast_2d(d));return s.c+d*(s.skin(d)+s.cover(d)+o)[:,None]
    def scalp(s,n=36,m=9):
        th=np.arange(n)*360/n;L=np.interp(th,s.L[:,0],s.L[:,1]);R=[]
        for f in np.linspace(.07,1,m)**.9: R.append(s.surf(s.dir(th,L*f)))
        d=s.dir(th,L*1.0);R.append(s.c+d*(s.skin(d)-.008)[:,None]);d=s.dir(th,L*.9);R.append(s.c+d*(s.skin(d)-.020)[:,None]);V,F=loft(np.array(R));part('head','scalp',V+S.HEAD,F,COL['hair'],{'Head':1.},A=np.zeros(len(V)))
    def lock(s,P,w,h=.008,lift=.016,curl=0.,k=9,root=.6,col=None,tip=.03,on='hair',full=.36,shine=(.18,.62),sink=.006,prof=None):
        """P: places it runs over. w: width. h: thickness. lift: how far the end stands off. curl: turns the end to one side, metres"""
        P=np.array(P,float);D=nrm(spline(s.dir(P[:,0],P[:,1]),k));u=np.linspace(0,1,k);t=nrm(np.gradient(D,axis=0));sd=nrm(np.cross(t,D));wd=w*np.interp(u,[0,.15,full,.62,.80,.92,1],[root,.88,1,.80,.46,.19,tip]) if prof is None else w*np.interp(u,np.linspace(0,1,len(prof)),prof);r=.13;R=[]
        off=lift*u**2.6;hh=h*np.interp(u,[0,.2,.7,1],[.35,1,.9,.15]);bend=curl*u**3
        for i in range(k):
            ring=[]
            for v,z in((-1,.0),(-.42,1),(.42,1),(1,.0),(0,-1)):
                d=nrm(D[i]+sd[i]*(v*wd[i]/2+bend[i])/r);b=(s.skin(d)[0]+(s.cover(d)[0] if on=='hair' else .001));zz=hh[i]*z if z>=0 else -min(sink,.3*hh[i]+sink*(1-u[i]));ring.append(s.c+d*(b+off[i]+zz))
            R.append(ring)
        V,F=loft(np.array(R));c=col or COL['hair'];s.k+=1;C=[]
        for f in F:
            q={i%5 for i in f};u0=np.mean([i//5 for i in f])/(k-1);C.append(c if len(f)!=4 else s.dark if 4 in q or q=={2,3} and u0>.25 else s.light if q=={1,2} and shine and shine[0]<u0<shine[1] and s.k%3==0 else c)
        if np.linalg.det(np.stack([sd[1],D[1],t[1]]))*1.>0: pass
        vol=sum(np.dot(V[f[0]],np.cross(V[f[j]],V[f[j+1]])) for f in F for j in range(1,len(f)-1));cc=V.mean(0);vol=sum(np.dot(V[f[0]]-cc,np.cross(V[f[j]]-cc,V[f[j+1]]-cc)) for f in F for j in range(1,len(f)-1))
        if vol<0: F=[tuple(f[::-1]) for f in F]
        part('head','lock',V+S.HEAD,F,C,{'Head':1.},A=np.zeros(len(V)))
