import pickle,sys,toon as TN,numpy as np
import fergus as F
from PIL import Image
D=pickle.load(open('_glb.pkl','rb'));o=Image.new('RGB',(2400,1500));f=F.pict([])
for r,far in enumerate((0,1)):
    P=[]
    for q in D:
        if q['name'].startswith('far')!=bool(far): continue
        i=sorted(range(len(q['F'])),key=lambda k:not q['mat'][k]);P.append(dict(name=q['name'],V=q['V'],F=[q['F'][k] for k in i],C=[q['C'][k] for k in i],nface=sum(q['mat']),UV=[q['UV'][k] for k in i] if q['UV'] else None))
    M=TN.merge(P);V=M['V'];c=(V.max(0)+V.min(0))/2
    for k,(a,e) in enumerate(((-35,12),(180,25),(20,5))): o.paste(TN.view(M,a,e,c,1.6,800,750,face=f),(800*k,750*r))
o.save('_far.png')
