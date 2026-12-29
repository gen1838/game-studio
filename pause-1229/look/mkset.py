# makes set/kitewake from HEAD + soft/f: the painted look as the only one
import os,re,shutil,subprocess
L='/tmp/claude-0/s/599889995537/scratchpad/look/'; S=L+'set/kitewake/'; F=L+'soft/f/'
BASE='211e89f' # soft/f was made over this commit
G=['git','-C','/home/user/game-studio']
for q in subprocess.run(G+['diff','--name-only',BASE,'HEAD','--','kitewake'],capture_output=True,text=True,check=True).stdout.split():
    mine=F+q[9:]
    if os.path.exists(mine) and subprocess.run(G+['show','HEAD:'+q],capture_output=True).stdout!=open(mine,'rb').read(): raise SystemExit('CLASH '+q)
shutil.rmtree(L+'set',ignore_errors=True); os.makedirs(L+'set')
subprocess.run(f'git -C /home/user/game-studio archive HEAD kitewake | tar x -C {L}set && cp -r {F}* {S}',shell=True,check=True)
def rd(p): return open(S+p).read()
def wr(p,s): open(S+p,'w').write(s)
def sub(s,a,b,n=1):
    assert a in s,a[:90]; return s.replace(a,b,n)
look=rd('look/soft/soft_look.gd')
inst=dict(re.findall(r'"res://([^"]+)": "(\w+)"',look[look.index('const INSTEAD'):look.index('## The ink of the world')]))
for old,new in inst.items():
    s=rd(f'look/soft/{new}.gdshader')
    s=re.sub(r'(?m)^// Stands in for [^\n]*\n','',s,count=1) if re.search(r'(?m)^// Stands in for ',s) else re.sub(r' ?Stands in for \S+( and takes the same settings( and COLOR)?)?[.:;]?','',s,count=1)
    wr(old,s)
for new in set(inst.values()): os.remove(S+f'look/soft/{new}.gdshader')
# the hours
hours=look[look.index('const HOURS'):look.index(']\n\nstatic var on')+2]
p='sky/light.gd'; s=rd(p)
a=s.index('const HOURS'); b=s.index(']\nconst COLOURS',a)+2; s=s[:a]+hours+s[b:]
s=sub(s,'## k: where haze starts (m)','## su, sk, gr: light of sun, sky and ground for look/soft/soft.gdshaderinc.\n## k: where haze starts (m)')
a=s.index('## The table in use.'); b=s.index('static var _paints',a); s=s[:a]+s[b:]
s=re.sub(r'\bhours\b(?=[\[\.\)])','HOURS',s); s=s.replace('in hours:','in HOURS:')
s=sub(s,'var _asked: Array = [9.0, 0.0]\n',''); s=re.sub(r'\t_asked = .*\n','',s)
a=s.index('## The same hour once more'); b=s.index('func set_sea',a); s=s[:a]+s[b:]
s=sub(s,'	var painted := _hour.has("su")\n',''); s=sub(s,' if painted else 0.0)',')')
a=s.index('	var haze := (_hour["hz"] as Color).darkened'); b=s.index('		haze = (_hour',a); s=s[:a]+'	# White and lit through, not the blue of the distance.\n	var haze := '+s[b+len('		haze = '):]
s=sub(s,'shadow_bias = 0.06','shadow_bias = 0.10 # soft edges need more room above the ground, or it is striped by its own shadow'); s=sub(s,'shadow_normal_bias = 1.6','shadow_normal_bias = 3.0'); s=sub(s,'shadow_blur = 1.3','shadow_blur = 2.0')
if '	if _hour.has("su"):\n' in s:
    a=s.index('	if _hour.has("su"):\n'); b=s.index('	_look.ambient_light_color',a); blk=s[a:b].split('\n')[1:]; s=s[:a]+'\n'.join(x[1:] if x.startswith('\t\t') else x for x in blk)+s[b:]
wr(p,s)
# near and far
p='sky/near_far.gd'; s=rd(p)
a=s.index('## The same for all things at once'); b=s.index('var _eye',a); s=s[:a]+s[b:]
s=sub(s,'const FAR := 150.0\n','const FAR := 150.0\n## No near model is shown beyond this: its shapes and those of the far one differ little from here on.\nconst MOST := 55.0\n')
s=s.replace('minf(until, most)','minf(until, MOST)').replace(' and _most == most','').replace('	_most = most\n','').replace(' with ink or',' or').replace(' and its ink.','.')
wr(p,s)
# the island: one look
p='sky/island.gd'; s=rd(p)
s=sub(s,'''	_either(_add(baked.near_rock, paint, 0.0, FAR), soft.near_rock if soft != null else null)
	var far := _add(baked.far_rock, paint, FAR, 0.0)
	_either(far, soft.far_rock if soft != null else null)
''','''	_add(soft.near_rock if soft != null else baked.near_rock, paint, 0.0, FAR)
	var far := _add(soft.far_rock if soft != null and soft.far_rock != null else baked.far_rock, paint, FAR, 0.0)
''')
s=sub(s,'''		_either(_add(baked.things, SkyLight.paint("paint"), 0.0, THINGS_FAR), soft.things if soft != null else null)
	if baked.plants != null:''','''		_add_soft(baked.things, soft.things if soft != null else null, "paint")
	if baked.plants != null and soft == null:''')
a=s.index('		if soft != null: # a node of its own'); b=s.index('	if baked.cloth != null:',a); s=s[:a]+s[b:]
s=sub(s,'		_either(_add(baked.cloth, SkyLight.paint("cloth"), 0.0, THINGS_FAR), soft.cloth if soft != null else null)','		_add_soft(baked.cloth, soft.cloth if soft != null else null, "cloth")')
s=sub(s,'		grass.add_to_group(&"look_new")\n		grass.visible = false\n','')
a=s.index('	var today := self as Node3D'); b=s.index('	for called: String in pieces: # what moves',a); s=s[:a]+s[b:]
a=s.index('	for called: String in pieces: # what moves'); b=s.index('	if baked.brow.is_empty()',a)
s=s[:a]+'''	for grown: String in pieces.keys().filter(SkyPieces.grown): # they are in the island's own mesh or in its grass
		pieces.erase(grown)
	_show_pieces(pieces, skin, alive, steam, self, brow)
	for called: String in pieces:
		if not SkyPieces.keeps_still(called):
			for node in SkyPieces.show(called, pieces[called], skin, alive, steam):
				node.layers = SkyLight.LAND_LAYER
				add_child(node, true)
'''+s[b:]
s=s.replace('		if called not in joined and (SkyPieces.keeps_still(called) or SkyPieces.grown(called)):','		if called not in joined and SkyPieces.keeps_still(called):').replace('				(swap.near if SkyPieces.keeps_still(called) else into).add_child(node, true)','				swap.near.add_child(node, true)')
a=s.index('## What only one of the two looks has'); b=s.index('## What this island has besides for the new look',a); s=s[:a]+s[b:]
s=sub(s,'## What this island has besides for the new look, or null.','## The rounder shapes of this island, or null while it still has the old ones.')
a=s.index("## `old` in today's look"); b=s.index("## The mirror's small picture",a)
s=s[:a]+'''## `soft`: the rounder shape, which says in UV.x what it is made of; without one the old shape.
func _add_soft(old: ArrayMesh, soft: ArrayMesh, paint: String) -> void:
	_add(old if soft == null else soft, SkyLight.paint(paint) if soft == null or paint != "paint" else SkyPieces.kinds(), 0.0, THINGS_FAR)


'''+s[b:]
wr(p,s)
p='sky/pieces.gd'; s=rd(p); s=s.replace('_kinds()','kinds()').replace('static func kinds()','static func kinds()'); 
a=s.index('		var ink := []\n		if not part["far"] and not fresh:'); b=s.index('		_looks[key] = {"mesh"',a); s=s[:a]+s[b:]; s=sub(s,'{"mesh": mesh, "ink": ink}','{"mesh": mesh}')
a=s.index('			for ink: Array in look["ink"]:'); b=s.index('		if model.any(',a); s=s[:a]+s[b:]
s=sub(s,'''			var node: MultiMeshInstance3D = null # a grown thing's body is baked with the island: here is only its ink
			if not grown(called):
				node = _crowd(called, look["mesh"], places, part["at"], tones)
				swap.parts.append([node, node.multimesh, part["at"], part["far"]])
				shown.append(node)
''','''			var node := _crowd(called, look["mesh"], places, part["at"], tones)
			swap.parts.append([node, node.multimesh, part["at"], part["far"]])
			shown.append(node)
''')
s=re.sub(r'				for line: Array in look\["ink"\]:\n.*\n','',s)
s=sub(s,'		var ink := which.get_slice("|", 1) in ["Outline", "Lines"]\n',''); s=re.sub(r'		if ink:\n			node.cast_shadow.*\n','',s); s=s.replace('near if ink or where.ends_with(" near")','near if where.ends_with(" near")')
wr(p,s)
p='sky/pieces.gd'; s=rd(p)
a=s.index("## True while an island's things for the new look"); b=s.index('static var _list',a); s=s[:a]+s[b:]
s=sub(s,'(FRESH_FAR if fresh else SkyNearFar.FAR)','SkyNearFar.MOST')
s=sub(s,'if fresh and about(called).has("new") and about(called).get("solid", false):','if about(called).get("kinds", false) and about(called).get("solid", false):')
s=sub(s,'	if fresh:\n		key += " fresh"\n','')
a=s.index('	if fresh and about(called).has("new"):'); b=s.index('	if not _models.has(called):',a); s=s[:a]+s[b:]
s=sub(s,'		_models[called] = _read_model(about(called).get("file", ""))\n','		_models[called] = _read_model(about(called).get("file", ""))\n		if about(called).get("kinds", false): # its materials say what they are made of\n			for part: Dictionary in _models[called]:\n				part["kinds"] = true\n')
s=sub(s,'	var glows: bool = paint.get_shader_parameter("glow") != null\n','')
s=sub(s,'	if paint.has_meta(&"kinds") and paint.get_shader_parameter("picture") == null:','	var glows: bool = paint.get_shader_parameter("glow") != null\n	if paint.has_meta(&"kinds") and not glows and paint.get_shader_parameter("picture") == null:')
assert 'fresh' not in s, [l for l in s.split('\n') if 'fresh' in l]
wr(p,s)
# the list: "new" is now simply the file
p='sky/pieces.json'; s=rd(p)
s,n=re.subn(r'"file": "[^"]*",(\s*)"new": ("[^"]*")',r'"file": \2,\1"kinds": true',s); assert '"new"' not in s; print(n,'pieces with new shapes')
import json; json.loads(s); wr(p,s)
p='look/anime.gd'; s=rd(p)
a=s.index("## Adds the ink to a node"); b=s.index("## What to give `wave`",a)
s=s[:a]+"""## Outlined a thing in the old ink look. The world has no lines now (D45): does nothing, and goes once
## flights/loads.gd and props/make/view.gd no longer call it.
static func dress(_node: GeometryInstance3D) -> void:
	pass


"""+s[b:]
a=s.index("## [outline, inner lines] of a painted mesh"); b=s.index("## Finds what to ink in one list",a); s=s[:a]+s[b:]
a=s.index("const INK_UNTIL"); b=s.index("## Bent more than 20",a); s=s[:a]+s[b:]
s=sub(s,"## Clean TV anime for any model: two flat tones, an outline and inner lines, made when the model is loaded.","## Gives any model the paint of this game when it is loaded, and finds the lines of a pilot and of a kite's edge.")
s=sub(s,'the two tones\n','painted, without lines\n'); s=re.sub(r"##   AnimeLook.dress\(node\).*\n","",s); s=sub(s,"## Things farther away than that should show their `far_` object without `dress`.\n","")
s=sub(s,"For look/soft/soft_piece.gdshader: what","For sky/shaders/piece.gdshader: what") if 0 else re.sub(r" The old look has no use for it\.","",s).replace("look/soft/soft_piece.gdshader","look/anime.gdshader")
wr(p,s)
for dead in ["look/ink.gdshader","look/ink_line.gdshader","look/land_ink.gdshader"]:
    for x in (dead,dead+".uid"):
        if os.path.exists(S+x): os.remove(S+x)
# art's node
wr('look/soft/soft_look.gd','''class_name SoftLook
extends Node
## What the painted look (D45, D47) needs besides its shaders: the last step over the whole picture, the strokes with
## their smaller copies, and the sun of the land on the player's own kite. An autoload. By art.

const SOFT := "res://look/soft/"

var _strokes: ImageTexture = null
var _screen := MeshInstance3D.new()


func _init() -> void:
	name = "SoftLook"
	add_to_group(&"look_switch") # core/game.gd calls refresh() before a flight is prepared
	process_mode = Node.PROCESS_MODE_ALWAYS
	var picture := (load(SOFT + "strokes.png") as Texture2D).get_image()
	picture.generate_mipmaps() # the import makes none
	_strokes = ImageTexture.create_from_image(picture)
	SkyLight.tell(&"soft_strokes", _strokes)
	var quad := QuadMesh.new()
	quad.size = Vector2(2.0, 2.0)
	_screen.mesh = quad
	_screen.extra_cull_margin = 16000.0
	_screen.layers = SkyLight.MAIN_ONLY
	_screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var paint := ShaderMaterial.new()
	paint.shader = load(SOFT + "soft_post.gdshader")
	paint.render_priority = -100 # before everything see-through
	_screen.material_override = paint


func _ready() -> void:
	add_child(_screen)
	get_tree().node_added.connect(func(node: Node) -> void: if node is KiteModel: _cast.call_deferred(node))


func refresh() -> void:
	for node: Node in get_tree().root.find_children("*", "Node3D", true, false):
		if node is KiteModel:
			_cast(node)


## The player's own kite, always near, gets the sun of the land, so its wing shades the pilot.
func _cast(node: Variant) -> void:
	if not is_instance_valid(node) or (node as KiteModel).person != "tam":
		return
	for part: GeometryInstance3D in (node as KiteModel).find_children("*", "GeometryInstance3D", true, false):
		part.layers = SkyLight.LAND_LAYER
		if part is MeshInstance3D and (part as MeshInstance3D).mesh != null:
			for i in (part as MeshInstance3D).mesh.get_surface_count():
				var paint := (part as MeshInstance3D).get_surface_override_material(i) as ShaderMaterial
				if paint != null:
					paint.set_shader_parameter(&"shadowed", true)
''')
