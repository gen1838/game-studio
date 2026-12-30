# Ladle's leftovers and Ilka's reef: may be run again
import json,shutil
B='/tmp/claude-0/s/599889995537/scratchpad/env-b/';K=B+'work/kitewake/';P='/home/user/game-studio/project/'
shutil.copy(P+'environment/kitewake/ladle-house/new-look/ladle_house.glb',K+'sky/pieces/new/')
for n in('furnace','bellows','bellows_lung','drum_iron'):shutil.copy(P+f'props/kitewake/new-look/islands/{n}.glb',K+'props/soft/')
f=K+'sky/pieces.json';s=open(f).read();L=s.split('\n');out=[]
for l in L:
    if l.startswith('  "bellows":'):l=l.replace('"drum_clay"','"drum_iron"')
    if l.startswith('  "drum_iron"') or l.startswith('  "harbour_winch_iron"'):continue
    out.append(l)
    if l.startswith('  "drum":'):out.append(l.replace('"drum":','"drum_iron":').replace('soft/drum.glb','soft/drum_iron.glb'))
    if l.startswith('  "harbour_winch":'):out.append(l.replace('"harbour_winch":','"harbour_winch_iron":').replace('"what": "drum"','"what": "drum_iron"'))
s='\n'.join(out);d=json.loads(s);assert d['harbour_winch_iron']['parts'][0]['what']=='drum_iron';open(f,'w').write(s)
f=K+'sky/islands/ladle.json';s=open(f).read()
if '"winch"' not in s:
    i=s.index('"seed"');s=s[:i]+'"winch": "harbour_winch_iron", '+s[i:];json.loads(s);open(f,'w').write(s)
reef=json.load(open(B+'next/two_bells.reef.json'))['new_islands']['reef'];t=open(K+'flights/map.json').read()
if '"reef"' not in t:
    i=t.index('{',t.index('"islands"'))+1
    rocks=',\n'.join('        '+json.dumps(r) for r in reef['rocks'])
    t=t[:i]+'\n    "reef": {\n      "rocks": [\n'+rocks+'\n      ],\n      "note": '+json.dumps(reef['note'],ensure_ascii=False)+'\n    },\n'+t[i:].lstrip('\n');json.loads(t);open(K+'flights/map.json','w').write(t)
n=len(reef['rocks']);c=[sum(r['at'][i] for r in reef['rocks'])/n for i in range(3)]
extra=[];props=[]
for i,r in enumerate(reef['rocks']):
    x,y,z=[round(r['at'][k]-c[k],2) for k in range(3)];low=y-r['size'][1]/2;w=r['size'][0]/2
    extra.append({"kind":"root","at":[x,round(low+4,2),z],"r":w-1.5,"h":34+(i*7)%13,"pow":0.7,"rough":2.0,"bed":9.0,"drift":[(i*5)%9-4,(i*3)%7-3],"soft":3.0})
    if r['size'][1]<150:props.append({"type":"bell","at":[x,z],"from":120,"size":18,"yaw":0.698})
R={"makes":"Nothing. Bare teeth of rock in the cloud; Ilka hung her bells on the low ones","seed":43,"cell":2.4,"triangles":[60000,11000],
"colours":{"rock_a":"#a8adad","rock_b":"#6e7580","crack":"#303347","grass_a":"#6b8c6b","grass_b":"#4d6b5c","wall":"#aa9f91","roof":"#82807b","trim":"#6b5442"},
"band":0.03,"grass_above":900,"bounds":[[-432,-122,-414],[864,30,828]],"extra":extra,"props":props}
json.dump(R,open(K+'sky/islands/reef.json','w'),indent=1)
z=lambda air:{"order":98,"title":"B","about":"b","story":"a1_f1","sea_level":40,"time_of_day":11,"islands":["ladle","reef"],"start":{"position":[2290,320,2739],"yaw":320,"pitch":0,"speed":34},"air":air,"steps":[],"linger":2,"lines":[]}
json.dump(z([]),open(K+'flights/zz_r.json','w'));json.dump(z([{"id":"reef_cloud","kind":"cloud","at":[2001,330,2394],"size":[2000,700,2000]}]),open(K+'flights/zz_rc.json','w'))
q=lambda n,f,t:{"name":n,"island":"reef","from":f,"to":t}
json.dump({"flight":"zz_r","cams":[q('rf_all',[560,160,640],[0,0,0]),q('rf_pair',[400,62,440],[270,48,330]),q('rf_low',[330,-60,420],[205,10,388])]},open(B+'cams_rf.json','w'))
json.dump({"flight":"zz_rc","cams":[q('rf_cloud',[262,62,430],[205,52,388]),q('rf_cloud_far',[400,62,440],[270,48,330])]},open(B+'cams_rc.json','w'))
print('MADE',c)
