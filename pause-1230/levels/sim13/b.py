import sys; sys.path.insert(0,'/tmp/claude-0/s/599889995537/scratchpad/levels/sim13')
from sim import *
from multiprocessing import Pool
import itertools
def job(a):
    gap,cx,w,cz,h,o,looks=a
    A,B=(0,0),(0,220+gap); C=[A,B]; mid=(220+gap)/2+cz
    x0,x1,z0,z1=cx-w/2,cx+w/2,mid-h/2,mid+h/2
    path=[(x0,z0),(x1,z0),(x1,z1),(x0,z1)]
    if h<40: path=[(x0,mid),(x1,mid)]
    if w<40: path=[(cx,z0),(cx,z1)]
    if o: path=path[::-1]
    p=Pat(path,path[0],yaw(path[0],path[1]),looks=looks)
    for i in range(int(40/DT)): p.step(None,C)
    r=[x>=1 for x in profile(p,A,B,C,120,1.0)]
    f=sum(r)/len(r); safe=[];run=0
    for x in r+[True]:
        if x:
            if run: safe.append(run)
            run=0
        else: run+=1
    lit=[len(list(g)) for k,g in itertools.groupby(r) if k]
    return (f,min(safe or [0]),max(safe or [0]),max(lit or [0]),len(safe),a,show([1. if x else 0. for x in r]))
if __name__=='__main__':
    grid=[(g,cx,w,cz,h,o,l) for g in(200,) for cx in(0,30,60,90) for w in(0,60,120,200) for cz in(-60,0,60) for h in(0,60,120,200,280) for o in(0,1) for l in('ahead','around') if w or h]
    with Pool(3) as P: R=P.map(job,grid,chunksize=8)
    import pickle; pickle.dump(R,open('/tmp/claude-0/s/599889995537/scratchpad/levels/sim13/r.pkl','wb'))
