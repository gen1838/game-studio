class_name SoftLook
extends Node
## Switches between the old look and the painted one (D45), while the game runs. By art.
## It writes the code of the new shader into the old shader's resource, so that everything that uses it changes at
## once and whatever is made later looks right too. Nodes that only one look has: groups `look_new` and `look_old`.
##   F2: old or new.   F3: thin lines on people or none (new look only).

const SOFT := "res://look/soft/"
const INSTEAD: Dictionary[String, String] = {
	"res://look/land.gdshader": "soft_land", "res://look/anime.gdshader": "soft_piece",
	"res://sky/shaders/piece.gdshader": "soft_piece", "res://sky/shaders/paint.gdshader": "soft_paint",
	"res://sky/shaders/cloth.gdshader": "soft_cloth", "res://sky/shaders/sky.gdshader": "soft_sky",
	"res://sky/shaders/sea.gdshader": "soft_sea", "res://look/effects/steam_plume.gdshader": "soft_steam",
	"res://sky/shaders/grass.gdshader": "soft_plant", "res://look/kite.gdshader": "toon", "res://look/kite_ink.gdshader": "toon_ink", "res://look/kite_line.gdshader": "toon_line",
}
## The ink of the world: not drawn at all in the new look.
const INKS: Array[String] = ["res://look/ink.gdshader", "res://look/ink_line.gdshader", "res://look/land_ink.gdshader"]
## As SkyLight.HOURS, with su, sk, gr: light of sun, sky and ground.
const HOURS: Array[Dictionary] = [
	{"h": 5.6, "sun": [-3.0, -60.0], "e": 0.5, "c": "#ff9a78", "amb": "#5a6da6", "ae": 0.55, "hz": "#8f9db8", "hs": "#f3b48c", "zen": "#2a4272", "mid": "#6f86ab", "lit": "#e3b9a6", "cm": "#8595b6", "cl": "#4c6088", "bo": "#262b40", "k": [120, 0.0007, 80, 0.93], "st": 0.6, "su": [0.95, 0.58, 0.40], "sk": [0.27, 0.33, 0.52], "gr": [0.22, 0.20, 0.24]},
	{"h": 7.5, "sun": [-23.0, -54.0], "e": 1.6, "c": "#ffd294", "amb": "#87a6ed", "ae": 0.5, "hz": "#a9d0da", "hs": "#ffe9c2", "zen": "#2f79bd", "mid": "#70b6d8", "lit": "#fffdf6", "cm": "#b4cfe3", "cl": "#7aa6c9", "bo": "#30343c", "k": [200, 0.00055, 90, 0.92], "st": 0.5, "su": [1.52, 1.35, 1.09], "sk": [0.35, 0.46, 0.65], "gr": [0.40, 0.35, 0.28]},
	{"h": 13.0, "sun": [-46.0, 30.0], "e": 1.45, "c": "#fff0d0", "amb": "#7facff", "ae": 0.48, "hz": "#a6d0de", "hs": "#f6f1da", "zen": "#2f7cc4", "mid": "#79bfe0", "lit": "#fffdf6", "cm": "#c2dbea", "cl": "#84b0d3", "bo": "#30383f", "k": [230, 0.0005, 90, 0.90], "st": 0.35, "su": [1.50, 1.42, 1.23], "sk": [0.35, 0.47, 0.66], "gr": [0.39, 0.36, 0.30]},
	{"h": 17.3, "sun": [-17.0, 58.0], "e": 1.5, "c": "#ffb566", "amb": "#8390e0", "ae": 0.5, "hz": "#d9d3bd", "hs": "#ffd695", "zen": "#5589b2", "mid": "#a9c4c6", "lit": "#ffecc6", "cm": "#cfccc6", "cl": "#8f9fb5", "bo": "#3a2c30", "k": [170, 0.0006, 90, 0.92], "st": 0.7, "su": [1.80, 1.22, 0.68], "sk": [0.35, 0.39, 0.53], "gr": [0.38, 0.29, 0.24]},
	{"h": 19.0, "sun": [-4.0, 70.0], "e": 0.55, "c": "#ff7f58", "amb": "#4c60a0", "ae": 0.5, "hz": "#6f7d94", "hs": "#eea06c", "zen": "#223a64", "mid": "#5c7492", "lit": "#dca88c", "cm": "#73809c", "cl": "#3a4a6c", "bo": "#1a2036", "k": [120, 0.0008, 70, 0.95], "st": 0.6, "su": [1.00, 0.52, 0.30], "sk": [0.23, 0.28, 0.43], "gr": [0.19, 0.16, 0.19]},
	{"h": 23.0, "sun": [-35.0, 20.0], "e": 0.35, "c": "#a8c0ff", "amb": "#33466e", "ae": 0.4, "hz": "#2a3f62", "hs": "#52688f", "zen": "#0b1630", "mid": "#1a2c50", "lit": "#7f97bb", "cm": "#3d5278", "cl": "#1a2849", "bo": "#101626", "k": [120, 0.0008, 70, 0.95], "st": 0.3, "su": [0.20, 0.28, 0.42], "sk": [0.085, 0.125, 0.23], "gr": [0.05, 0.06, 0.09]},
]

static var on := false
static var lines := true
static var _old: Dictionary[String, String] = {}
static var _strokes: ImageTexture = null
## Kept here, or the engine would drop a shader nobody uses yet and read the old one again.
static var _shaders: Dictionary[String, Shader] = {}
static var _hidden: Array[Node3D] = []

var _screen := MeshInstance3D.new()
var _light: SkyLight = null


## Changes the shaders and the light. Call before the sky is made, or have the hour set again after it.
static func turn(new_on: bool, new_lines := lines) -> void:
	on = new_on
	lines = new_lines
	if _strokes == null: # with the smaller copies that the import does not make
		var picture := (load(SOFT + "strokes.png") as Texture2D).get_image()
		picture.generate_mipmaps()
		_strokes = ImageTexture.create_from_image(picture)
	SkyLight.tell(&"soft_strokes", _strokes)
	SkyLight.hours = HOURS if on else SkyLight.HOURS
	for path in INSTEAD:
		var shader: Shader = load(path)
		if not _old.has(path):
			_old[path] = shader.code
			_shaders[path] = shader
		var code: String = (load(SOFT + INSTEAD[path] + ".gdshader") as Shader).code if on else _old[path]
		if not lines:
			code = code.replace("const bool LINES = true;", "const bool LINES = false;")
		if shader.code != code:
			shader.code = code


func _init() -> void:
	name = "SoftLook"
	process_mode = Node.PROCESS_MODE_ALWAYS
	if _old.is_empty() and "--old-look" not in OS.get_cmdline_user_args():
		turn(true)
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
	get_tree().node_added.connect(func(node: Node) -> void: _see.call_deferred(node))
	refresh()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo or key.keycode not in [KEY_F2, KEY_F3]:
		return
	if key.keycode == KEY_F2:
		turn(not on)
	else:
		turn(on, not lines)
	refresh()
	get_viewport().set_input_as_handled()


## Brings everything that is in the scene now into line with `on`.
func refresh() -> void:
	SkyNearFar.most = 55.0 if on else INF
	_screen.visible = on
	for node in _hidden:
		if is_instance_valid(node):
			(node as GeometryInstance3D).layers = node.get_meta(&"soft_layers")
	_hidden.clear()
	for node: Node in get_tree().root.find_children("*", "Node3D", true, false):
		_see(node)
	if _light != null and is_instance_valid(_light) and _light.is_inside_tree():
		_light.again()


func _see(node: Variant) -> void:
	if not is_instance_valid(node) or not (node as Node).is_inside_tree():
		return
	if node is SkyLight:
		_light = node
		# Soft edges of shadow need more room above the ground, or it is striped by its own.
		_light._land_sun.shadow_blur = 2.0 if on else 1.3
		_light._land_sun.shadow_bias = 0.10 if on else 0.06
		_light._land_sun.shadow_normal_bias = 3.0 if on else 1.6
	elif node is WorldEnvironment:
		_shade_corners((node as WorldEnvironment).environment)
	elif node is KiteModel:
		_cast(node)
	if (node as Node).is_in_group(&"look_new"):
		(node as Node3D).visible = on
		var fresh := node as MeshInstance3D
		if fresh != null and fresh.material_override == SkyLight.paint("paint"): # these say what they are made of
			fresh.material_override = SkyLight.paint("paint", "says its kind")
			(fresh.material_override as ShaderMaterial).set_shader_parameter(&"kind", -1)
	elif (node as Node).is_in_group(&"look_old"):
		(node as Node3D).visible = not on
	elif on and node is GeometryInstance3D:
		if _inked(node):
			_hide(node)


func _inked(node: GeometryInstance3D) -> bool:
	var paint := node.material_override as ShaderMaterial
	if paint == null:
		var mesh: Mesh = null
		if node is MeshInstance3D:
			mesh = (node as MeshInstance3D).mesh
		elif node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
			mesh = (node as MultiMeshInstance3D).multimesh.mesh
		if mesh != null and mesh.get_surface_count() > 0:
			paint = mesh.surface_get_material(0) as ShaderMaterial
	return paint != null and paint.shader != null and paint.shader.resource_path in INKS


## By its layers, because others change `visible`.
func _hide(node: Node3D) -> void:
	var all: Array[Node] = node.find_children("*", "GeometryInstance3D", true, false)
	all.append(node)
	for one in all:
		if one is GeometryInstance3D and (one as GeometryInstance3D).layers != 0:
			one.set_meta(&"soft_layers", (one as GeometryInstance3D).layers)
			(one as GeometryInstance3D).layers = 0
			_hidden.append(one)


## Dark corners, by the engine.
func _shade_corners(look: Environment) -> void:
	look.ssao_enabled = on
	look.ssao_radius = 0.6
	look.ssao_intensity = 2.0


## The player's own kite, always near, gets the sun of the land in the new look, so its wing shades the pilot.
func _cast(model: KiteModel) -> void:
	var own := on and model.person == "tam"
	for node: GeometryInstance3D in model.find_children("*", "GeometryInstance3D", true, false):
		if node.layers == SkyLight.LAND_LAYER or own:
			node.layers = SkyLight.LAND_LAYER if own else SkyLight.MAIN_ONLY
		if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
			for i in (node as MeshInstance3D).mesh.get_surface_count():
				var paint := (node as MeshInstance3D).get_surface_override_material(i) as ShaderMaterial
				if paint != null:
					paint.set_shader_parameter(&"shadowed", own)
