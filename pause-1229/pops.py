import numpy as np,sys
W,H=480,270
for p in sys.argv[1:]:
    a=np.memmap(p,dtype=np.uint8,mode='r'); n=len(a)//(W*H*3); a=a[:n*W*H*3].reshape(n,H,W,3)
    g=lambda i:a[i].astype(np.int16)
    flick=[];pop=[];d=[]
    for i in range(1,n-1):
        x,y,z=g(i-1),g(i),g(i+1)
        ab=np.abs(x-y).sum(2);bc=np.abs(y-z).sum(2);ac=np.abs(x-z).sum(2)
        flick.append(((ab>110)&(bc>110)&(ac<36)).sum())
        b=ab[:270,:480].reshape(27,10,48,10).mean((1,3)); d.append(b)
    d=np.array(d); 
    for i in range(2,len(d)-2):
        o=np.maximum.reduce([d[i-2],d[i-1],d[i+1],d[i+2]])
        j=(d[i]-1.8*o); k=((j>25)).sum()
        if k>=3: pop.append((i+1,int(k),float(j.max())))
    fl=np.array(flick); print(p.split('/')[-2],n,'frames; A-B-A pixels a frame: median',np.median(fl),'max',fl.max(),'at',fl.argmax()+1,'; >300:',[(int(i)+1,int(fl[i])) for i in np.where(fl>300)[0]][:15]); print('  pops',len(pop),pop[:25])
