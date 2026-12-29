import sys;sys.path.insert(0,'vesna')
import vesna as B
from collections import defaultdict
import numpy as np
d=defaultdict(list)
for p in B.build(): d[p['obj'],p['name']].append(sum(len(f)-2 for f in p['F']))
print({k:(len(v),sum(v)) for k,v in d.items()})
