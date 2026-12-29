M=/home/user/game-studio/project/props/kitewake/new-look/models; S=/tmp/claude-0/s/599889995537/scratchpad
F=$(python3 - <<P
import random,math
r=random.Random(2);o=[]
for k,cx,cy,n in(("cream",.95,-2.0,9),("yellow",2.0,-1.7,8),("coral",-.35,-2.4,5)):
    for i in range(n):
        a=2.4*i;q=.42*math.sqrt(i/n);o.append(f"$M/flower_{k}.glb@{cx+math.cos(a)*q*1.3:.2f}@{cy+math.sin(a)*q:.2f}@{r.randrange(360)}@{r.uniform(.8,1.15):.2f}")
print(*o)
P
)
timeout 110 $S/blender/v/bin/python $S/props/nl.py $S/props/shots/nl_a.png 1280 640 24 0,-6.2,1.7 0,0,.35 40 $M/heather.glb@-1.75@-.2@0@1 $M/bush.glb@.8@.4@0@1 $M/heather.glb@-2.9@3@120@1.4 $M/bush.glb@3.0@2.6@70@1.5 $M/heather.glb@.6@4@200@1.2 $F 2>&1 | grep -i "error\|Trace" | grep -v "Draco\|MeshOpt"
