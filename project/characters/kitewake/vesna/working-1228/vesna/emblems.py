"""traces the goat brooch and the collar wings from the sharp approved picture; points come out in pixels of the calm picture"""
import numpy as np,pickle
from PIL import Image,ImageDraw,ImageFilter
D='/home/user/game-studio/project/kitewake/new-designs/';I=Image.open(D+'vesna-caught-gemini.jpg').convert('RGB')
R=np.load('../vh/reg.npy',allow_pickle=True)
def tocalm(p): return (np.asarray(p,float)-[-1584.4,-178.0])/5.6396
def contour(m):
    """outer edge of a mask, as a loop of pixel corners"""
    H,W=m.shape;m=np.pad(m,1);nx={}
    for y,x in zip(*np.nonzero(m)):
        for dy,dx,a,b in((-1,0,(x,y),(x+1,y)),(0,1,(x+1,y),(x+1,y+1)),(1,0,(x+1,y+1),(x,y+1)),(0,-1,(x,y+1),(x,y))):
            if not m[y+dy,x+dx]: nx.setdefault(a,[]).append(b)
    best=[]
    while nx:
        s=next(iter(nx));L=[s];c=s
        while True:
            n=nx[c].pop();
            if not nx[c]: del nx[c]
            if n==s: break
            L.append(n);c=n
        if len(L)>len(best): best=L
    return np.array(best,float)-1
def simple(P,e):
    def rec(a,b):
        if b<=a+1: return []
        d=P[b]-P[a];q=P[a+1:b]-P[a];h=np.abs(d[0]*q[:,1]-d[1]*q[:,0])/max(np.hypot(*d),1e-9) if np.hypot(*d)>0 else np.hypot(*q.T);i=h.argmax()
        return rec(a,a+1+i)+[a+1+i]+rec(a+1+i,b) if h[i]>e else []
    k=np.hypot(*(P-P[0]).T).argmax();P=np.concatenate([P,P[:1]]);r=[0]+rec(0,k)+[k]+rec(k,len(P)-1);return P[r]
def biggest(m):
    lab=-np.ones(m.shape,int);best=None
    for s in zip(*np.nonzero(m)):
        if lab[s]>=0: continue
        st=[s];lab[s]=1;c=[s]
        while st:
            y,x=st.pop()
            for q in((y+1,x),(y-1,x),(y,x+1),(y,x-1)):
                if 0<=q[0]<m.shape[0] and 0<=q[1]<m.shape[1] and m[q] and lab[q]<0: lab[q]=1;st.append(q);c.append(q)
        if best is None or len(c)>len(best): best=c
    o=np.zeros_like(m);o[tuple(np.array(best).T)]=1;return o
def grow(m,r): return np.asarray(Image.fromarray((m*255).astype('uint8')).filter(ImageFilter.MaxFilter(2*r+1)))>0
def shrink(m,r): return ~grow(~m,r)
out={};pic=Image.new('RGB',(1500,700))
for n,(x0,y0,x1,y1),r,e in(('goat',(835,1590,1030,1825),3,2.0),('wingL',(850,1300,985,1430),3,1.8),('wingR',(690,1300,765,1425),3,1.8)):
    c=I.crop((x0,y0,x1,y1));a=np.asarray(c,float);g=(a[...,0]>a[...,2]+28)&(a[...,0]>95);m=biggest(shrink(grow(g,r),r));P=simple(contour(m),e);out[n]=tocalm(P+[x0,y0]);print(n,len(P),m.mean())
    z=3 if n!='wingR' else 3;q=c.resize((c.width*z,c.height*z));ImageDraw.Draw(q).line([tuple(p*z) for p in np.vstack([P,P[:1]])],fill=(255,0,0),width=2);pic.paste(q,({'goat':0,'wingL':600,'wingR':1050}[n],0))
pickle.dump(out,open('emblems.pkl','wb'));pic.save('../_z.png')
