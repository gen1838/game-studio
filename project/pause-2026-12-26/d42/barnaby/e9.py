s=open('barnaby.py').read()
def rep(a,b,n=1):
    global s
    assert a in s,a[:70]; s=s.replace(a,b,n)
rep("c.append(C['shirt'] if i>=vr and","c.append(C['skin'] if i>=vr+1 and x[1]<0 and abs(x[0])<.062 else C['shirt'] if i>=vr and")
a=s.index("    for P,w,l,c in(");b=s.index("    # strands on the forehead")
s=s[:a]+'''    for P,w,l,c in(([(-60,26),(-50,14),(-20,4)],.042,.066,-.030),([(-24,24),(0,10),(80,8)],.044,.072,.030),([(20,26),(50,18),(84,24)],.042,.066,-.026),([(150,10),(70,20),(84,40)],.040,.058,.024),([(-66,40),(-84,44),(-96,56)],.042,.060,.024),([(-60,54),(-82,62),(-94,76)],.038,.050,.020),([(72,42),(88,52),(98,68)],.042,.058,-.022),([(-130,24),(-112,34),(-100,46)],.040,.054,-.022)): L(P,w,.020,l,curl=c,full=.3)
'''+s[b:]
rep("P=np.stack([np.sin(a)*(.090-","P=np.stack([np.sin(a)*(.096-")
open('barnaby.py','w').write(s)
