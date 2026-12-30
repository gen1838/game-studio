import json,sys,numpy as np
L=json.load(open(sys.argv[1]))
at=np.array(L['from'],float);h=np.radians(L['heading']);m=0;P=[]
for seg in L['way']:
    k=round(seg[0]);t=np.radians(seg[1] if len(seg)>1 else 0)/k
    for _ in range(k):
        h+=t/2;at=at+[np.sin(h),-np.cos(h)];h+=t/2;m+=1
        if m%10==0:P.append((m,*at.round().astype(int),int(np.degrees(h)),int(np.hypot(at[0]+135,at[1]))))
print(P)
