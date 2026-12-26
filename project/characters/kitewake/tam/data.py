"""Writes every part, posed and not posed, for build.py (Blender has no Pillow)."""
import numpy as np,pickle,look,toon as T,shape as S,posing as G
P=look.build();o=dict(parts=[],J=S.J,PAR=S.PAR,ORD=G.ORD,poses={},scarf0=S.SCARF0,bell0=S.BELL0,far=None)
for p in P: o['parts'].append({k:p.get(k) for k in('obj','name','V','F','C','A','S','W','UV','NV','nface','B')})
for n in('stand','hang','afraid'): R,Tr=G.bones(getattr(G,n)());o['poses'][n]=(R,Tr)
# the scarf in the wind, for looking only: to her left, and back
import numpy as np
R,Tr=G.bones(G.stand());at=G.skin(dict(V=S.SCARF0[None],W={'UpperChest':np.ones(1)}),R,Tr)[0];s0=[p for p in P if p['obj']=='scarf'][0];o['waves']=[]
for d in((.93,.38,0),(.60,.80,0)):
    t=np.linspace(0,1,120);d=S.nrm(np.array(d,float));r=np.cross([0,0,1.],d);z=-.27*np.sin(np.pi*np.clip(t/.62,0,1))**2+.05*np.sin(np.pi*np.clip((t-.5)/.45,0,1))-.16*S.sm((t-.82)/.18);o['waves'].append(G.wave(s0,at,np.outer(t*2.15,d)+np.outer(z,[0,0,1.])+np.outer(.12*np.sin(t*7),r))['V'])
R,Tr=G.bones(({},{},np.zeros(3)));o['poses']['rest']=(R,Tr);at=S.SCARF0;t=np.linspace(0,1,120)
o['trail']=[G.wave(s0,at,np.outer(t*1.9,S.nrm(np.array(d,float)))+np.outer(-.62*S.sm(t*1.3)-.0*t,[0,0,1.])+np.outer(.05*np.sin(t*7),[1,0,0]))['V'] for d in((-.45,.90,0),(-.86,.50,0))]
pickle.dump(o,open('parts.pkl','wb'));print('tris',T.tris(P))
