"""lays a drawing over a model picture: scale and place where the dark hair and the edges agree best"""
import numpy as np
from PIL import Image
def feat(im): a=np.asarray(im.convert('L')).astype(float);g=np.hypot(*np.gradient(a));return a-a.mean(),g-g.mean()
def fit(draw,model,scales,q=8):
    m=model.resize((model.width//q,model.height//q),1);best=(-9,)
    ma,mg=feat(m)
    for s in scales:
        d=draw.resize((int(draw.width*s/q),int(draw.height*s/q)),1);A,G=feat(d);h,w=ma.shape;H=h+A.shape[0];Wd=w+A.shape[1]
        c=0
        for x,y in((ma,A),(mg,G)): c=c+np.fft.irfft2(np.fft.rfft2(x,(H,Wd))*np.conj(np.fft.rfft2(y,(H,Wd))),(H,Wd))/np.sqrt((x**2).sum()*(y**2).sum())
        i=np.unravel_index(c.argmax(),c.shape);dy=i[0]-(H if i[0]>h else 0);dx=i[1]-(Wd if i[1]>w else 0)
        if c.max()>best[0]: best=(c.max(),s,dx*q,dy*q)
    return best
if __name__=='__main__':
    N='/home/user/game-studio/project/kitewake/new-designs/vesna-gemini.png'
    a=Image.open('vh/calm_head.png').convert('RGB');b=Image.open('sf/keep/n_head.png').convert('RGB');r=fit(a,b,np.arange(.6,1.2,.02));r=fit(a,b,np.arange(r[1]-.02,r[1]+.021,.004),4);print('head',r)
    c=Image.open(N).convert('RGB');d=Image.open('sf/keep/n_draw.png').convert('RGB');R=fit(c,d,np.arange(.9,1.6,.02));R=fit(c,d,np.arange(R[1]-.02,R[1]+.021,.004),4);print('body',R)
    import json;json.dump(dict(head=[float(x) for x in r],body=[float(x) for x in R]),open('fit.json','w'))
