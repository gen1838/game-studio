import sys; sys.path.insert(0,'/tmp/claude-0/s/599889995537/scratchpad/levels/sim13')
from sim import *
A,B=(0,220),(-60,640); C=[A,B]
sq=[(210,360),(210,500),(50,500),(50,360)]
def along(path,s):
    L=[math.dist(path[i],path[(i+1)%len(path)]) for i in range(len(path))]; s%=sum(L)
    for i,l in enumerate(L):
        if s<=l:
            a,b=path[i],path[(i+1)%len(path)]; return ((a[0]+(b[0]-a[0])*s/l,a[1]+(b[1]-a[1])*s/l),yaw(a,b))
        s-=l
# calibrate with the game: rushing from cloud_2's checkpoint, 24 starts
game=[0,0,.92,1,.97,.92,.43,.82,1,.95,.63,.45,0,.18,.33,.38,1,1,1,1,.87,.33,.3,0]
mine=[round(cross(Pat(sq,*along(sq,25*n)),(0,200),B,C,v=33),2) for n in range(24)]
print('game',show(game)); print('mine',show(mine),mine)
print('now, every half second for 96 s'); print(show(profile(Pat(sq,*along(sq,450)),A,B,C)))
opts={}
for name,x0,x1,z0,z1 in [('sq50',50,210,360,500),('sq70',70,230,360,500),('sq60long',60,200,330,530),('sq90',90,250,350,510)]:
    ccw=[(x0,z0),(x0,z1),(x1,z1),(x1,z0)]
    for looks in('around','ahead'):
        for path,o in((ccw,'left'),(ccw[::-1],'right')):
            p=Pat(path,*along(path,0),looks=looks); r=profile(p,A,B,C); print('%-9s %-6s %-5s caught %2.0f%%  %s'%(name,looks,o,100*sum(x>=1 for x in r)/len(r),show(r)))
