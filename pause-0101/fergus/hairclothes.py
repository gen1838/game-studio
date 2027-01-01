"""Does the hair, the loose strands or the earring pass through the clothes where it can be seen? In the three poses and half way between them"""
import numpy as np,vesna as B,cross as X
from vesna import S,G
poses={n:G.bones(f()) for n,f in(('stand',B.stand),('hang',B.hang),('caught',B.caught))};P=[p for p in B.build() if p['name'] not in('lines','glint')];bad=0
for a,b,t in(('stand','hang',0),('stand','hang',.5),('hang','caught',0),('hang','caught',.5),('caught','stand',0),('caught','stand',.5)):
    R,Tr=X.between(poses[a],poses[b],t);Q=G.moved(P,R,Tr);C=[p for p in Q if p['name'] in('collar','coat','inner','strap','trim','sleeveLeft','sleeveRight')]
    for h in('mass','bun','wisp','bell'):
        for c in C:
            pt=[np.zeros((0,3))]
            for p in Q:
                if p['name']!=h or (p['V'].min(0)>c['V'].max(0)).any() or (c['V'].min(0)>p['V'].max(0)).any(): continue
                pt+=[X.hits(p['V'],X.edges(p['F']),c['V'],X.tris(c['F']))[0],X.hits(c['V'],X.edges(c['F']),p['V'],X.tris(p['F']))[0]]
            pt=np.concatenate(pt)
            if len(pt):
                v=pt[X.seen(Q,pt)]
                if len(v): bad+=1;print(sorted({(i,) for i,p in enumerate(Q) if p['name']==h and len(X.hits(p['V'],X.edges(p['F']),c['V'],X.tris(c['F']))[0])}),a,b,t,h,c['name'],len(v),'places about',v.mean(0).round(2),X.tell(v))
print('hair through clothes:',bad)
