import json,math
roll=["pasco","ada","hob","bea"]+["family_%d"%i for i in range(5,13)]
G=[("doors_b",[72,202,130]),("doors_c",[76,210,340])]
kites=[]
for i,k in enumerate(roll):
    # The first four launch behind the player. The others circle beside his way, four in a line, on a circle of 70 m
    # which touches his way where it goes the same way.
    if i<4: p,b=[78 if i%2==0 else 62,185-i,-206-16*i],"player" if i==0 else roll[i-1]
    else:
        c=G[i//4-1][1]; p,b=[c[0]-72,c[1],c[2]-15*(i%4)],"player" if i%4==0 else roll[i-1]
    e={"id":k,"pilot":"follower","behind":b,"start":{"position":p,"yaw":180,"speed":27}}
    if k=="pasco": e.update(reach=50,light=True)
    elif i<4: e["lamp"]=k
    kites.append(e)
kites.append({"id":"barnaby","from":"barnaby","pilot":"lost","place":[110,318,3330],"start":{"position":[110,318,3390],"yaw":90,"speed":26}})
kites.append({"id":"maud","from":"home","pilot":"follower","behind":"player","light":True,"start":{"position":[118,318,3250],"yaw":180,"speed":28}})
def cp(x,y,z,yaw=180,**k): return dict(position=[x,y,z],yaw=yaw,speed=30,line=True,**k)
gap=[110,300,2950]
d={"order":27,"title":"The Worst Pilot's Pace","about":"Bring everyone to {long_breath}.","story":"a3_f27","harbour":"long_breath","sea_level":120,"time_of_day":8,"crossbow":False,
"islands":["doorstep","doorstep_low","shrug","sunday","long_breath","sun_rock_long_breath"],
"signs":["maud"],"roll":roll,
"start":{"position":[70,186,-190],"yaw":180,"pitch":0,"speed":28},
"air":[
 {"id":"white_1","kind":"cloud","at":[150,330,1500],"size":[2600,700,2000],"note":"From behind Doorstep's harbour to beyond Sunday, higher than any kite can climb."},
 {"id":"white_2","kind":"cloud","at":[150,330,2580],"size":[2600,700,1960],"note":"Ends before Long Breath, in the sun."},
 {"id":"west_wall","kind":"sink","at":[-25,300,2950],"size":[210,360,300],"sink":7,"shows":"wind falling on both sides of the straight stretch","note":"With the east wall and the lid: a way 60 m wide, 300 m long, where nobody can climb. Straight and level loses people, so close up first."},
 {"id":"east_wall","kind":"sink","at":[245,300,2950],"size":[210,360,300],"sink":7},
 {"id":"gap_lid","kind":"sink","at":[110,385,2950],"size":[110,130,300],"sink":5},
 {"id":"harbour_air","kind":"warm","at":[300,3740],"radius":120,"top":360,"seeds":300,"shows":"seeds over the sunlit rock before the harbour"}],
"places":{**{k:v for k,v in G},"way_out":[80,222,640],"in_white":[210,232,820],"by_shrug":[345,250,1130],"by_sunday":[215,280,2010],"straight":[110,300,2700],"through":[110,304,3130],"in_the_middle":[110,318,3330],"sunlight":[118,322,3600],"cloud_ends":[118,305,3330]},
"bells":[
 {"id":"doorstep","place":[0,165,0],"own":6,"until":"white","note":"Maud rings it until the last kite has gone."},
 {"id":"fergus","place":[74,168,2101],"own":5,"after":"white"},
 {"id":"vesna","place":[110,285,2700],"own":5,"after":"wait_sunday"},
 {"id":"long_breath","who":"jory","place":[118,220,4000],"own":4,"after":"wait_barnaby"}],
"kites":kites,
"steps":[
 {"id":"launch","piece":"gather","groups":[{"who":roll[i*4+4:i*4+8],"place":G[i][0]} for i in range(2)],"place":"way_out","goal":"a3_f27_goal"},
 {"id":"white","piece":"goto","place":"in_white","within":90,"hint":"a3_f27_hint","button":"bell","checkpoint":cp(80,216,500)},
 {"id":"shrug","piece":"goto","place":"by_shrug","within":80,"great_bell":[1000,300,1200]},
 {"id":"sunday","piece":"goto","place":"by_sunday","within":130,"checkpoint":cp(330,252,1250)},
 {"id":"wait_sunday","piece":"ringer","place":"by_sunday"},
 {"id":"vesna","piece":"goto","place":"straight","within":110,"checkpoint":cp(215,284,2090)},
 {"id":"wait_vesna","piece":"ringer","place":"straight"},
 {"id":"gap","piece":"goto","place":"through","within":70,"checkpoint":cp(110,300,2700)},
 {"id":"barnaby","piece":"search","kite":"barnaby","hint":"a3_f27_hint","checkpoint":cp(110,306,3120,kites={"barnaby":{"position":[110,318,3390],"yaw":90,"speed":26}})},
 {"id":"somebody_came","piece":"until","when":[{"after":"a3_f27_380","wait":1}]},
 {"id":"wait_barnaby","piece":"ringer","place":"in_the_middle"},
 {"id":"sun","piece":"goto","place":"sunlight","within":160},
 {"id":"home","piece":"all_home","on":"long_breath.harbour","from":"cloud_ends","last":["barnaby","maud"],"checkpoint":cp(118,322,3560,kites={"maud":{"position":[118,318,3250],"yaw":180,"speed":28}})},
 {"id":"counted","piece":"until","when":[{"after":"a3_f27_410"},{"since":12}]}],
"linger":2}
S="a3_f27_"
L=[]
def l(k,when,**kw): L.append({"say":S+str(k),"when":when,**kw})
l(420,{"back":3,"falls":1}); l(430,{"back":3,"after":S+"420"},repeat=10)
l(200,{"at":1}); l(210,{"after":S+"200"}); l(220,{"done":"launch"})
l(230,{"after":S+"220","wait":1}); l(240,{"done":"white"})
l(250,{"step":"shrug","since":2}); 
l(260,{"roll":"dark","done":"launch","missing":1,"not_done":"sun"},repeat=30,most=2)
l(270,{"after":S+"260","fetches":True,"not_done":"sun"}); l(280,{"roll":"lit","after":S+"260","not_done":"sun"},repeat=40,most=2)
l(290,{"near":"by_shrug","within":260}); l(300,{"near":"by_sunday","within":400})
l(310,{"done":"sunday"}); l(320,{"after":S+"310","missing":1,"not_done":"vesna"}); l(330,[{"found_him":4}])
l(340,{"done":"vesna"}); l(350,{"after":S+"340","missing":1,"not_done":"gap"})
l(360,{"near":"in_the_middle","within":380,"step":"barnaby"})
l(370,{"step":"barnaby","rang_twice":3},repeat=15,most=2)
l(380,{"done":"barnaby"}); l(390,{"after":S+"380","wait":3,"missing":1})
l(400,[{"landed":k} for k in roll]); l(410,{"done":"home"})
l(440,[{"kite":"pasco","state":"fading","not_done":"sun"}]+[{"kite":k,"state":"fading","not_done":"sun","flag":{"post_answered":k}} for k in roll[1:4]])
d["lines"]=L
def dump(o,ind=0):
    p='  '*ind
    if ind<2 and isinstance(o,dict): return '{\n'+',\n'.join(p+'  '+json.dumps(k)+': '+dump(v,ind+1) for k,v in o.items())+'\n'+p+'}'
    if ind<2 and isinstance(o,list) and o and isinstance(o[0],dict): return '[\n'+',\n'.join(p+'  '+json.dumps(v,ensure_ascii=False) for v in o)+'\n'+p+']'
    return json.dumps(o,ensure_ascii=False)
open('/tmp/claude-0/s/599889995537/scratchpad/levels/n27/kitewake/flights/worst_pilots_pace.json','w').write(dump(d)+'\n')
