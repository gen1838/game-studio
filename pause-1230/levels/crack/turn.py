import json,math,sys
p='/tmp/claude-0/s/599889995537/scratchpad/levels/crack/gorge.json'
L=json.load(open(p)); d=float(sys.argv[1]); a=math.radians(24); n=20-0  # near edge stays, far edge moves
c=(-125+math.sin(a)*(d-40)/2, -139-math.cos(a)*(d-40)/2)
L['void'][-1].update(at=[round(c[0],1),170,round(c[1],1)],size=[36,26,d]); L['last_cut'][0].update(at=[round(c[0],1),198,round(c[1],1)],size=[36,40,d])
L['cut'][1]={"at":[-245,215,-5],"size":[58,64,36],"yaw":0}
json.dump(L,open(p,'w'),indent=0)
