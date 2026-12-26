import os
K='/home/user/game-studio/kitewake/look/'; O='/tmp/claude-0/s/599889995537/scratchpad/look/barn/look/'
def do(p,pairs):
    s=open(K+p).read()
    for a,b in pairs:
        assert s.count(a)==1,(p,s.count(a),a); s=s.replace(a,b)
    open(O+p,'w').write(s)
do('kite_mesh.gd',[
('[-0.11, -0.36, 0.02, -0.71, 0.59, 0.89]]}','[-0.11, -0.36, 0.02, -0.71, 0.59, 0.89]],\n	"barnaby_pilot": [[-0.10, -0.39, 0.07, -0.71, 0.80, 0.985], [-0.11, -0.40, 0.01, -0.74, 0.68, 0.95]]}'),
('## `far`: with that pilot\'s `far_` parts, who then has no ink.\nstatic func of(path: String, pilot_path := "", far := false) -> KiteMesh:\n	var key := path + pilot_path + ("far" if far else "")',
 '## `far`: with that pilot\'s `far_` parts, who then has no ink. `tint`: over the kite\'s own colours, not the pilot\'s.\nstatic func of(path: String, pilot_path := "", far := false, tint := Color.WHITE) -> KiteMesh:\n	var key := path + pilot_path + ("far" if far else "") + tint.to_html()'),
('KiteMesh.new(root, pilot, far, pilot_path.get_file().get_basename())','KiteMesh.new(root, pilot, far, pilot_path.get_file().get_basename(), tint)'),
('far := false, pilot_name := "") -> void:\n	_root = root\n','far := false, pilot_name := "", tint := Color.WHITE) -> void:\n	_root = root\n	_tint = tint\n'),
('	if pilot != null:\n		_seat(','	_tint = Color.WHITE\n	if pilot != null:\n		_seat('),
('var _grip := Vector3.INF\n','var _grip := Vector3.INF\nvar _tint := Color.WHITE\n'),
('			tones.append(tone)\n','			tones.append(tone * _tint)\n'),
])
do('kite_model.gd',[
('const FAR := 60.0\n','## Over the grey one\'s colours: everybody but Tam.\nconst STAND_IN_TINT := Color(0.55, 0.66, 0.82)\nconst FAR := 60.0\n'),
('	kite = KiteMesh.of(STAND_IN if stand_in else path, pilot_path if ResourceLoader.exists(pilot_path) else "")\n',
 '	var manned := ResourceLoader.exists(pilot_path) # by a pilot with a file of his own, who keeps his colours\n	var tint := STAND_IN_TINT if stand_in and manned else Color.WHITE\n	kite = KiteMesh.of(STAND_IN if stand_in else path, pilot_path if manned else "", false, tint)\n'),
('		far = KiteMesh.of(STAND_IN if stand_in else path, pilot_path, true)','		far = KiteMesh.of(STAND_IN if stand_in else path, pilot_path, true, tint)'),
('	if stand_in and person_id != "tam":','	if stand_in and not manned and person_id != "tam":'),
('&"tint", Color(0.55, 0.66, 0.82))','&"tint", STAND_IN_TINT)'),
])
