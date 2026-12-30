import json,re
B='/tmp/claude-0/s/599889995537/scratchpad/env-b/work/kitewake/'
G='/home/user/game-studio/'
def sub(f,a,b):
    s=open(B+f).read()
    if b in s: return
    assert s.count(a)==1,(f,a,s.count(a)); open(B+f,'w').write(s.replace(a,b))
# bare earth that keeps its colour, on red stone as on snow
sub('sky/place_things.gd','if bag != null and m._style.has("snow"):','if bag != null and (m._style.has("snow") or m._style.has("clay_earth")):')
sub('sky/place_things.gd','## Corners of earth, snow and the stones in them, from `from` on: on an island in snow no moss grows there.','## Corners of earth, snow and the stones in them, from `from` on: on an island in snow, or with "clay_earth", no moss grows there.')
sub('sky/island_maker.gd','	var in_snow := _style.has("snow") # there it has no line: it runs out into the snow','	var in_snow := _style.has("snow") or _style.has("clay_earth") # there it has no line: it runs out into the snow, or the grass')
# doors: the foot of each ladder
s=open(B+'sky/pieces.json').read()
for k,d in {'goat_house':[4.75,3.0,.45,1.5708],'goat_low':[-.75,4.0,.55,0],'goat_tall':[-.75,3.75,.55,0],'goat_store':[-1.2,3.8,.9,0]}.items():
    s=re.sub(r'"%s": \{("door": \[\[[^\]]*\]\], )?'%k,'"%s": {"door": [%s], '%(k,json.dumps(d)),s,count=1)
json.loads(s);open(B+'sky/pieces.json','w').write(s)
# map
fl=json.load(open(G+'project/levels/flight-18/kitewake/flights/unfinished/please_bank_left.json'))['new_islands']
tl=json.load(open(G+'kitewake/flights/unfinished/the_toll.json'))['new_islands']
new={'goat_island':fl['goat_island']}
new['goat_island']['note']="Mind the Goat: two horns and a saddle, and south of them a low shoulder with Runa's deck. The harbour's deck hangs on the side that looks towards Halfloaf."
for i in range(1,6):
    k='five_rocks_%d'%i; new[k]=fl[k]; new[k]['note']="Rock %d of five on the way west from Mind the Goat: the hard cores of its own red beds. It hides a kite that flies at 180 to 270. %d limewashed ring%s: the wool pilots count them in haze."%(i,i,'' if i==1 else 's')
new['closed_rock']={"centre":[-150,195,3060],"radius":44,"depth":70,"hills":[{"at":[-150,195,3060],"foot":42,"top":30,"height":85}],"note":"A red pillar in the closed lane, of the same kind as the five rocks; its one ring has nearly washed off. Flight 17 only: it stands where toll_2 is in flight 15."}
for k in('toll_1','toll_2'): new[k]=tl[k]
new['toll_1']['centre']=[400,190,2850]; new['toll_2']['centre']=[-150,190,2850]
p=B+'flights/map.json';s=open(p).read()
for k in new: s=re.sub(r'    "%s": \{.*\},\n'%k,'',s)
i=s.rindex('    "halfloaf": {')
s=s[:i]+''.join('    "%s": %s,\n'%(k,json.dumps(v)) for k,v in new.items())+s[i:]
json.loads(s);open(p,'w').write(s)
# recipes
red={"rock_a":"#b95d3f","rock_b":"#7d3c31","crack":"#38202b","grass_a":"#93a850","grass_b":"#6d8440","wall":"#ffffff","roof":"#a89886","trim":"#7d6248","rim":"#b5aa9b"}
def put(k,d): open(B+'sky/islands/%s.json'%k,'w').write(json.dumps(d,indent=1).replace('\n    ',' '))
g=json.load(open('/tmp/claude-0/s/599889995537/scratchpad/env_newlook/wip/goat_island.json'))
del g['two_states']
earth='#bd8263'
g.update(clay_earth=True,deck_wear={"boards":"#8f7862","lies":"#c08a6c","reach":2.2,"spots":"#6d5646","many":0.3},decks={"runa":"planks"})
g['hills']={"0":{"drift":[-16,-42],"r1":9},"1":{"drift":[-18,30],"r1":10,"levels":[0,14,29,44,60,76,93,110,126]},"2":{"r":40,"r1":17,"h":34,"levels":[0,17],"pow":0.9,"wild_side":-1.57}}
g['extra']=[{"kind":"shelf","at":[-10,0,118],"r":49,"h":10,"wobble":4,"soft":3,"blocks":[0.052,1.0,1.2,0.5]},
 {"kind":"root","at":[-10,-5,114],"r":44,"h":78,"pow":0.7,"drift":[0,-46],"rough":0,"soft":4,"blocks":[0.052,2.4,2.8,1.0]}]
g['bounds']=[[-70,-100,60],[56,45,182]]
M=[]
for m in g['machines']:
    if m['type']=='main_house': m['earth']=[earth,7.5,7,4.9,3.0]
    if m['type'] in('street',):
        m['type']='lane';m['steam']=0.5;m['earth']=earth
        if not m.get('houses'): m.pop('houses',0);m.pop('steam');m.pop('earth')
    if 'colour' in m and m['colour']=='#c98563': m['colour']=earth
    M.append(m)
M.append({"type":"lane","colour":earth,"wide":2.4,"through":[[42,60],[39,80],[35,102],[33,124],[26,146]]})
M.append({"type":"round_stair","axis":[-10,124],"far":46,"climb":[0,32],"start":0.62,"way":-1,"grade":0.62})
g['machines']=M
P=[]
for m in g['props']:
    if m.get('what')=='house':
        g['machines'].append({"type":"homesteads","kinds":["goat_low","goat_tall","goat_store"],"count":10,"x":[-70,52],"z":[-125,118],"y":[12,96],"face":[260,0],"clear":11,"slope":2.4,"steam":0.5,"earth":earth,"seed":41})
        continue
    P.append(m)
g['props']=P
import math
H=[dict(at=(-10,-65),r=49,r1=9,h=120,off=(-16,-42),lv=[0,14,28,43,58,74,90,106]),dict(at=(-10,65),r=49,r1=10,h=140,off=(-18,30),lv=[0,14,29,44,60,76,93,110,126])]
homes=[]
for n,(h,l,a) in enumerate([(0,1,-.55),(0,2,-.85),(0,3,-.35),(1,2,.42),(1,3,-1.0),(1,4,.3)]): # a nose of rock under each house on the horns
    q=H[h];y=q['lv'][l];R=q['r1']+(q['r']-q['r1'])*(1-q['lv'][l+1]/q['h'])**.95;t=(y/q['h'])**1.5;D=4.5 if h else 11.5 if l==2 else 9.5 # the northern horn has no ledges of its own on this side
    x=q['at'][0]+q['off'][0]*t+math.cos(a)*(R+D);z=q['at'][1]+q['off'][1]*t+math.sin(a)*(R+D)
    g['extra'].append({"kind":"slab","at":[round(x,1),y-4.6,round(z,1)],"size":[7.6,5.0,7.0],"yaw":round(math.degrees(a),1),"wobble":1.2,"soft":3})
    g['extra'].append({"kind":"root","at":[round(x-math.cos(a)*3,1),y-8,round(z-math.sin(a)*3,1)],"r":8.5,"h":13,"pow":0.8,"rough":0,"drift":[round(-math.cos(a)*7,1),round(-math.sin(a)*7,1)],"soft":3})
    homes.append({"type":"homesteads","kinds":[["goat_low","goat_tall","goat_store"][n%3]],"count":1,"x":[round(x-2.5,1),round(x+2.5,1)],"z":[round(z-2.5,1),round(z+2.5,1)],"y":[y-1.2,y+1.6],"face":[260,0],"clear":9,"slope":2.4,"steam":1,"earth":earth,"seed":41+n})
g['machines']=[m for m in g['machines'] if m['type']!='homesteads']
g['machines']+=[{"type":"round_stair","axis":[-12,69],"far":60,"climb":[29,44],"start":0.18,"way":-1,"grade":0.62},{"type":"round_stair","axis":[-13,71],"far":60,"climb":[44,60],"start":-0.7,"way":1,"grade":0.62}]+homes
for m in g['machines']:
    if m['type']=='lane' and m['through'][0]==[82,0]: m.update(houses=[[62,1,"low"],[66,-1,"tall"],[84,1,"low"],[97,-1,"low"]],steam=0.5,earth=earth)
g['props']=[m for m in g['props'] if m.get('what')!='tuft']
g['turf_tufts']=["#a9c464","#98b558"]; g['limewash']=[[-4.5,-1,0.8,0.7]]
put('goat_island',g)
rocky=dict(red); 
for i in range(0,6):
    k='closed_rock' if i==0 else 'five_rocks_%d'%i
    lime=[[36,38.4,0.42,0.4]] if i==0 else [[37+8*(j-(i-1)/2)-1.2,37+8*(j-(i-1)/2)+1.2,0.95,0.4] for j in range(i)]
    put(k,{"makes":"Nothing. A hard core of the red beds that Mind the Goat stands on; the soft rock between has fallen. "+("In the closed lane nobody has limed its ring for years" if i==0 else "Its limewashed rings are counted by the wool pilots: rock %d from the island"%i),
     "seed":50+i,"cell":1.7,"triangles":[34000,7000],"colours":red,"band":0.052,"bare_walls":1.6,"turf":[14,2.5],"damp":20,"own_hills":True,
     "turf_tufts":["#a9c464","#98b558"],"extra":[{"kind":"hill","at":[0,-18,0],"r":43.4,"r1":29.2,"h":105,"pow":1.0,"wobble":0.02,"wild":0.25,"wild_side":[-0.5,1.1,2.6,-2.0,0.4,1.9][i],"soft":4,"levels":[0,15,31+i%3,45+i%2,58+i%3,72+i%2,85+i%3],"blocks":[0.052,0.8,0.9,0.6]}],
     "shelf":None,"root":{"at":[0,-19,0],"h":48,"r":39,"rough":0,"pow":0.5,"drift":[[4,-8],[-9,5],[7,9],[-6,-9],[9,-4],[-8,-7]][i],"blocks":[0.052,1.4,1.8,0.8]},
     "limewash":lime,
     "props":[{"type":"scatter","what":"bush","count":7,"x":[-24,24],"z":[-24,24],"y":[80,88],"slope":2,"size":[0.9,1.8],"colour":["#7d8a48","#93a050"],"clear":4},
      {"type":"hanging","count":14,"y":[-14,-3],"size":[4,9],"colour":["#6d8440","#7f8a4c"]}]})
for n in(1,2):
    ex=[]
    for z,s in((-150,1),(150,-1)):
        a=1 if n==1 else -1
        ex+=[{"kind":"hill","at":[0,-72,z+6*s],"r":39,"r1":26+3*a*s,"h":202,"pow":0.8,"wobble":0.07,"wild":0.3,"wild_side":1.57*s,"drift":[5*a,4*s],"soft":5,"levels":[0,24,47,72,95,120,146,170],"blocks":[0.04,1.6,2.2,0.9]},
             {"kind":"hill","at":[2*a,-72,z-9*s],"r":37,"r1":17,"h":150+18*a*s,"pow":0.7,"wobble":0.07,"wild":0.3,"wild_side":-1.57*s,"soft":5,"levels":[0,28,54,80,104,128],"blocks":[0.04,1.6,2.2,0.9]},
             {"kind":"root","at":[0,-70,z],"r":36,"h":112,"pow":0.55,"rough":0,"drift":[8*a,6*s],"soft":5,"blocks":[0.04,2.0,2.6,1.0]}]
    c=dict(red);c.update(rock_a="#b4664a",rock_b="#7d4439")
    put('toll_%d'%n,{"makes":"Nothing. Two posts of a red ridge whose middle has fallen; the wind goes through, and in their lee the air sinks",
     "seed":60+n,"cell":2.6,"triangles":[60000,11000],"colours":c,"band":0.04,"bare_walls":1.6,"turf":[14,-20],"grass_above":-30,"damp":30,"own_rocks":True,"limewash":[],"turf_tufts":["#a9c464","#98b558"],
     "bounds":[[-46,-186,-200],[46,134,200]],"extra":ex,
     "props":[{"type":"scatter","what":"bush","count":16,"x":[-34,34],"z":[-190,190],"y":[40,132],"slope":2.6,"size":[1.0,2.0],"colour":["#7d8a48","#93a050"],"clear":5}]})
sub('sky/island_maker.gd','	for one: Dictionary in _place["rocks"]:\n		var size := RockShape.v3(one["size"])\n		var rough','	for one: Dictionary in ([] if _style.get("own_rocks", false) else _place["rocks"]): # "own_rocks": its "extra" fills their boxes instead\n		var size := RockShape.v3(one["size"])\n		var rough')
for k,o,isl,start,sea in(('zz_g',95,['goat_island','five_rocks_1','five_rocks_2','five_rocks_3','five_rocks_4','five_rocks_5'],[-480,300,3300],80),('zz_t',94,['goat_island','toll_1','toll_2'],[800,250,2850],40)):
    json.dump({"order":o,"title":"B","about":"b","story":"a1_f1","sea_level":sea,"time_of_day":11,"islands":isl,"start":{"position":start,"yaw":270,"pitch":0,"speed":32},"air":[],"steps":[],"linger":2,"lines":[]},open(B+'flights/%s.json'%k,'w'))
sub('sky/island_maker.gd','	var foot := {"stone": SkyKit.STONE.darkened(0.12), "roof": _kit.wall}.get(kind, SkyKit.STONE) as Color','	var foot := {"stone": SkyKit.STONE.darkened(0.12), "roof": _kit.wall}.get(kind, Color.html(_style["stones"][0]) if _style.has("clay_earth") else SkyKit.STONE) as Color')
print('ok')
