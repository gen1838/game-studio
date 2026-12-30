import json,os,shutil,glob
B='/tmp/claude-0/s/599889995537/scratchpad/env-b/';K=B+'work/kitewake/';O=B+'save2/kitewake/';R='/home/user/game-studio/project/'
for f in glob.glob(R+'environment/kitewake/longbreath-house/new-look/*.glb'):shutil.copy(f,K+'sky/pieces/new/')
for f in glob.glob(R+'props/kitewake/new-look/islands/longbreath_*.glb'):shutil.copy(f,K+'props/soft/')
for i in('long_breath','sun_rock_long_breath'):shutil.copy(O+f'sky/islands/{i}.json',K+'sky/islands/')
old=json.load(open(O+'sky/pieces.json'));doors=json.load(open(B+'doors2.json'));add={}
for k,v in old.items():
    if not k.startswith('longbreath'):continue
    v=dict(v);h='new' in v;v['file']=v.pop('new') if h else v['file'].replace('props/','props/soft/')
    e={'file':v.pop('file'),'kinds':True}
    if k in doors:e={'door':doors[k],**e}
    e.update(v)
    if k in('longbreath_low','longbreath_store','longbreath_tall'):e['reach']=40
    if '_row_' in k:e['reach']=25
    add[k]=e
s=open(K+'sky/pieces.json').read()
if 'longbreath_house' not in s:
    i=s.index('  "shrug_house"');s=s[:i]+''.join('  "%s": %s,\n'%(k,json.dumps(v)) for k,v in add.items())+s[i:];json.loads(s);open(K+'sky/pieces.json','w').write(s)
m=json.load(open(O+'flights/map.json'))['islands'];t=open(K+'flights/map.json').read()
if '"long_breath"' not in t:
    i=t.index('{',t.index('"islands"'))+1
    t=t[:i]+'\n'+''.join('    "%s": %s,\n'%(k,json.dumps(m[k],ensure_ascii=False)) for k in('long_breath','sun_rock_long_breath'))+t[i:].lstrip('\n');json.loads(t);open(K+'flights/map.json','w').write(t)
f=K+'sky/islands/long_breath.json';d=json.load(open(f));E='#a08c7a'
for x in d['machines']:
    if x['type']=='street':x['type']='lane';x['colour']=E;x['earth']=E
    if x['type']=='main_house':x['earth']=[E]+x['earth'][1:5]+[.07];x['lift']=.1
for x in d['props']:
    if x['type']=='washing':x['colours']=['#f3ead0','#8fae84','#6f8fb0']
json.dump(d,open(f,'w'),indent=1,ensure_ascii=False)
f=K+'sky/place_things.gd';s=open(f).read()
if 'func _lane_houses' not in s:
    a='''		_worn(m, Transform3D(Basis.IDENTITY, (end[2] + end[3]) * 0.5), half * 1.3, half * 1.3, earth)
''';assert s.count(a)==1
    s=s.replace(a,a+'''	_lane_houses(m, p, curve, half)


## Houses along a lane whose doors look onto it: "houses" is [metres along, side, kind] each, where side -1 is left and
## 1 right as one walks from the first point. "leave": [[x, z], ...] places where none stands.
static func _lane_houses(m: IslandMaker, p: Dictionary, curve: Curve2D, half: float) -> void:
	var kit := m._kit
	for house: Array in p.get("houses", []):
		var on := curve.sample_baked(house[0], true)
		var way := (curve.sample_baked(house[0] + 2.0, true) - curve.sample_baked(house[0] - 2.0, true)).normalized()
		var off := Vector2(-way.y, way.x) * float(house[1])
		var flat := on + off * (half + 5.6)
		var at := Vector3(flat.x, m.rock.ground(flat.x, flat.y, 20.0), flat.y)
		var yaw := atan2(-off.x, -off.y)
		if not m._stands(at, yaw, 1.2, 1.1):
			push_warning("lane: no level ground for a house at %s" % at)
			continue
		var kind: String = "house_tall" if house[2] == "tall" else "house_small"
		var own: Array = m._style.get("houses", {}).get(kind, [])
		if not own.is_empty():
			m._turns[kind] = m._turns.get(kind, -1) + 1
			kind = own[m._turns[kind] % own.size()]
		var stands := _at_its_door(m, kind, kit.at(at, yaw + kit.r.randf_range(-0.08, 0.08), 1.05))
		kit.houses.append(stands.origin)
		var dice: int = kit.r.state # what one house is given moves no other
		if not p.get("leave", []).any(func(one: Array) -> bool: return Vector2(at.x, at.z).distance_to(RockShape.v2(one)) < 1.5):
			m.piece(kind, stands, fposmod(at.x * 0.618 + at.z * 0.377, 1.0) < float(p.get("steam", 0.4)))
			m._beside(kind, stands)
			_doorstep(m, kind, stands, p.get("earth", ""))
		kit.r.state = dice
''')
    s=s.replace('## into the grass. {"colour", "wide": m, "through": [[x, z], ...]}.','## into the grass. {"colour", "wide": m, "through": [[x, z], ...], "houses"}.')
open(f,'w').write(s)
z={"order":99,"title":"B","about":"b","story":"a1_f1","sea_level":40,"time_of_day":10,"islands":["long_breath","sun_rock_long_breath"],"start":{"position":[118,260,3500],"yaw":180,"pitch":0,"speed":32},"air":[],"steps":[],"linger":2,"lines":[]}
json.dump(z,open(K+'flights/zz_c.json','w'))
c=lambda n,f,t,**k:dict(name=n,island='long_breath',**{'from':f,'to':t},**k)
json.dump({"flight":"zz_c","cams":[c('lb_near',[120,22,75],[40,12,5]),c('lb_street',[66,0,-3],[44,2.5,-24],eye=1.7),c('lb_door',[74,0,26],[58,3,18],eye=1.7),c('lb_300',[300,60,60],[0,50,0]),c('lb_300_west',[-290,60,-80],[0,50,0]),c('lb_way_in',[190,30,25],[60,4,5]),c('lb_village',[106,13,34],[62,3,8]),c('lb_rim',[-125,22,50],[-60,2,-10])]},open(B+'cams_lb.json','w'))
