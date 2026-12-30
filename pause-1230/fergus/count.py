from fergus import *
from collections import Counter
P=build();c=Counter()
for p in P: c[p['name']]+=sum(len(f)-2 for f in p['F'])
print('ALL',sum(c.values()),c.most_common(30))
