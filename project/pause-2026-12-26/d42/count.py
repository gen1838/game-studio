import sys;sys.path.insert(0,'/tmp/claude-0/s/599889995537/scratchpad/barnaby');import barnaby as B,thin,collections,time
n=lambda P:sum(len(f)-2 for p in P for f in p['F'])
B.THIN=False;a=n(B.build());B.THIN=True;t=time.time();P=B.build();print(a,n(P),thin.gone,round(time.time()-t))
bad=collections.Counter()
for p in P:
    if p['name'] in ('skull','shirt','vest','chest','mass','lock','burn'):
        e=collections.Counter((x,y) for f in p['F'] for x,y in zip(f,tuple(f[1:])+(f[0],)));bad[p['name']]+=sum((y,x) not in e for x,y in e)+sum(v>1 for v in e.values())

print('open or doubled edges',dict(bad))
