import sys,collections,os
D='/tmp/claude-0/s/599889995537/scratchpad/look/soft/out/'
r=collections.defaultdict(dict)
for t in ['o2','n2','n3']:
    f=D+f'far{t}.txt'
    if not os.path.exists(f): continue
    g=collections.defaultdict(list)
    for l in open(f):
        w=l.split(); g[(w[0],int(w[1]),w[3])].append((float(w[6]),float(w[7]),int(w[2])))
    for k,v in g.items(): r[k][t]=(len(v),min(x[0] for x in v),sum(x[0] for x in v)/len(v),sum(x[1] for x in v)/len(v))
for k in sorted(r): print(k,{t:'n%d min %.2f mean %.2f sum %.0f'%v for t,v in r[k].items()})
