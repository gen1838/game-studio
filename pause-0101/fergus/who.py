import sys,fergus as F,toon as TN,numpy as np
from fergus import *
P=build();R,Tr=G.bones(stand())
for p in P:
    c={'cowl':'#ff0000','hood':'#0000ff','collar':'#ff00ff','cloak':'#00ff00','coat':'#ffff00','shirt':'#00ffff'}.get(p['name'])
    if c: p['C']=[c]*len(p['F'])
M=TN.merge(G.moved(P,R,Tr));x,y,h=[float(v) for v in sys.argv[1:4]];TN.view(M,YAW,EL,at3(x,y,0),h*MPP,900,700,face=pict(P),persp=40.).save('_who.png')
