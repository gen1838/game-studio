import numpy as np,bhead as H,bform as B
L=H.head()
for k,p in enumerate(L):
    if p['name']!='lock' or len(p['V'])<40: continue
    V=p['V'];E=np.array(sorted({tuple(sorted((f[i],f[(i+1)%len(f)]))) for f in p['F'] for i in range(len(f))}));d=V@B.VIEW;dd=np.abs(d[E[:,0]]-d[E[:,1]]);pl=np.linalg.norm(V[E[:,0]]-V[E[:,1]],axis=1);s=np.sqrt(np.maximum(pl**2-dd**2,1e-12));i=np.argsort(-dd)[:3]
    if dd.max()>.025: print(k,len(V),'depth range mm',round(1000*np.ptp(d)),'steps mm',(dd[i]*1000).round(),'side',(s[i]*1000).round(1),'at',V[E[i,0]].round(3).tolist())
sk=[p for p in L if p['name']=='skull'][0];ms=[p for p in L if p['name']=='mass'];print([p['name'] for p in L][:6],len(ms))
V=sk['V'];hi=V[:,2]>.24;import hairform
th=np.arctan2(V[hi,0],-V[hi,1]);P,N=B.hairat(th,V[hi][:,2]);gap=((P-V[hi])*N).sum(1)-(H.tuckin(np.degrees(th),V[hi][:,2])+.004);a=np.abs(np.degrees(th))>60;j=np.argsort(gap[a])[:12]
for q in j: print('skull inside mass by mm',(gap[a][q]*1000).round(1),'deg',np.degrees(th[a][q]).round(),'z',V[hi][a][q][2].round(3))
