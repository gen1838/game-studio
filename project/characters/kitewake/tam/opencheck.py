"""would the game's ink find every hair part closed? same 0.5 mm grid as anime.gd"""
import look,numpy as np
for p in look.build():
    if p['obj']!='head': continue
    q=np.round(p['V'][:,[0,2,1]]*2000).astype(int);k={};s=[k.setdefault(tuple(a),len(k)) for a in q];e={}
    for f in p['F']:
        for i in range(1,len(f)-1):
            t=[s[f[0]],s[f[i]],s[f[i+1]]]
            if len(set(t))<3: continue
            for a,b in zip(t,t[1:]+t[:1]): e[(min(a,b),max(a,b))]=e.get((min(a,b),max(a,b)),0)+1
    n=sum(v==1 for v in e.values())
    if n: print(p['name'],len(p['F']),'open edges',n)
