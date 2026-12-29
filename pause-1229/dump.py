import sys,os,bpy
from collections import defaultdict
D='/home/user/game-studio/project/environment/kitewake/'; isl,mod=sys.argv[1:3]
sys.path[:0]=[D+isl+'-house',D+'harbour-house']+[D+x+'-house' for x in ('shrug','sunday','ladle','goat','halfloaf','longbreath') if x!=isl]
m=__import__(mod); B=m.BUILD
for n,(a,b,o) in B.items():
    for t,f in (('near',a),('far',b)):
        if not f: continue
        h=f(); g=defaultdict(lambda:[0,0,set(),0])
        for s in h.solids: q=g[s['name']]; q[0]+=1; q[1]+=sum(len(x)-2 for x in s['f']); q[2]|=set(s['c']); q[3]=max(q[3],len(s['v']))
        print('==',n,t,'origin',o,len(h.solids)); 
        for k,q in g.items(): print('  %-12s n%4d tri%5d maxv%4d %s'%(k,q[0],q[1],q[3],' '.join(sorted(q[2]))[:230]))
