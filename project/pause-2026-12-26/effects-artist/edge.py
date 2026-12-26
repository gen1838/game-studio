from PIL import Image
import numpy as np
W='/tmp/claude-0/s/599889995537/scratchpad/effects-artist/'
def lum(a):
    c=a/255.0; c=np.where(c<=0.03928,c/12.92,((c+0.055)/1.055)**2.4); return c@np.array([0.2126,0.7152,0.0722])
def load(n): return np.asarray(Image.open(W+'out/edge/'+n+'.png').convert('RGB')).astype(float)
spots={}
for l in open(W+'edge.txt'):
    if l.startswith('FILM'):
        p=l.split(); spots.setdefault((p[1],p[2]),[]).append((int(p[3]),int(p[4]),int(p[5]),' '.join(p[6:])))
import sys
mode={}
for (v,s),ps in spots.items():
    k=load(f'{v}_{s}_22.50_on').shape[1]
    for h in ('05.60','06.50','18.45','19.20','22.50'):
        try: none=load(f'{v}_{s}_{h}_none')
        except FileNotFoundError: continue
        for m in ('off','on'):
            try: im=load(f'{v}_{s}_{h}_{m}')
            except FileNotFoundError: continue
            row=[]
            for far,x,y,_ in ps:
                x=int(x*SC) if (SC:=k/ (1280 if max(q[1] for q in ps)<=1280 and k==1920 and mode.get('u',True) else k)) else x; y=int(y*SC)
                a=im[y-40:y+40,x-60:x+60]; b=none[y-40:y+40,x-60:x+60]
                mask=np.abs(a-b).max(2)>10
                la,lb=lum(a),lum(b); bg=np.median(lb)
                r=(np.maximum(la,bg)+.05)/(np.minimum(la,bg)+.05); r=np.sort(r[mask])[::-1][:60]
                c=np.sort(((np.maximum(lb,bg)+.05)/(np.minimum(lb,bg)+.05)).ravel())[::-1][:60]
                row.append('%5.1f (bg itself %.1f, %d px)'%(r.mean() if len(r) else 0,c.mean(),mask.sum()))
            print(v,s,h,m,' | '.join(row))
