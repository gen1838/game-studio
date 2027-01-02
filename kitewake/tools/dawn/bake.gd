extends Node
## Makes the picture behind the brush menu (D73, menu A) from the game's own things: the island from sky/baked/, sky, cloud and
## light from sky/, kite and pilot from look/, planks from planks.gd. The menu shows the finished layers, because building this
## while the title opens takes too long. Run it again when Tam, the kite, the island or the light changes:
##   <Godot 4.8> --path kitewake res://tools/dawn/bake.tscn
## It needs a window and a graphics driver, and writes ui/dawn/far.png, near.png and kite.png.

const Planks := preload("res://tools/dawn/planks.gd")
const TAM := "res://tools/dawn/tam_sits.glb"
const KITE := "res://look/models/tam.glb"
const ISLAND := "doorstep"

## Where the camera stands from the island's middle, metres, and which way it looks, degrees.
const EYE := Vector3(62.0, 112.0, 660.0)
const LOOKS := -2.0
## The island is shown smaller than it is, or it would have to stand so far off that its small things are left out.
const SMALL := 0.66
const TURNED := -62.0
## The cloud's height under the island's top.
const CLOUD := -22.0
const HOUR := 6.55
## Height and direction of the sun as seen from the camera, degrees: low, on the left, behind the name.
const SUN := Vector2(-6.0, -26.0)
const LIGHTS := {"hz": "#efcdc2", "hs": "#ffc386", "zen": "#3f79c8", "mid": "#a9bfe8", "lit": "#ffe8be", "cm": "#dcc8d8", "cl": "#a19fca"}
## Where haze starts, how thick it is, how high the low haze reaches, its most.
const HAZE := Vector4(420.0, 0.00030, 60.0, 0.90)
const SUNLIGHT := Vector3(1.75, 1.30, 0.86)
const SKYLIGHT := Vector3(0.54, 0.54, 0.68)
const GROUNDLIGHT := Vector3(0.62, 0.50, 0.47)
## Heaps of cloud: shape, place from the camera (right, up, ahead), size, height. Those round the island's foot first.
const HEAPS := [
	[0, -215, -124, 600, 0.55, 0.62], [1, 30, -130, 520, 0.46, 0.40], [2, -110, -132, 480, 0.42, 0.34], [0, 128, -118, 640, 0.62, 0.62], [2, 30, -128, 800, 0.8, 0.5],
	[1, -470, -100, 900, 1.2, 0.95], [2, 330, -100, 820, 1.05, 0.85], [0, 190, -96, 1150, 1.3, 0.9], [2, -330, -100, 1300, 1.7, 0.95], [1, -60, -96, 1500, 1.6, 0.9],
	[1, 1180, 0, 2700, 3.0, 3.6], [0, 1750, 40, 3000, 4.2, 4.8], [2, 700, -50, 2900, 2.6, 2.1], [1, -2300, -60, 3600, 4.8, 3.0], [0, 2500, 90, 3900, 5.0, 6.0],
]

## The lying kite is a little larger than in flight, and leans on its front edge so that one sees the cloth.
const LARGER := 1.30
const LEANS := 0.20
## The stage, UiDawn.stage(), in these pictures, in points.
const STAGE := Vector2(2048.0, 1152.0)

var _canvas: Array[SubViewport] = []
var _views: Array[SubViewport] = []
var _small: SubViewport = null
var _light: SkyLight = null


func _ready() -> void:
	var whole := Vector2i((UiDawn.WHOLE.size * STAGE).round())
	for i in 2:
		var canvas := SubViewport.new()
		canvas.size = whole
		canvas.disable_3d = true
		canvas.transparent_bg = i == 1
		canvas.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(canvas)
		_canvas.append(canvas)
		var view := SubViewport.new()
		view.size = whole
		view.own_world_3d = true
		view.transparent_bg = i == 1
		view.msaa_3d = Viewport.MSAA_4X
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		canvas.add_child(view)
		_views.append(view)
		var raw := TextureRect.new()
		raw.texture = view.get_texture()
		raw.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		raw.material = ShaderMaterial.new()
		(raw.material as ShaderMaterial).shader = preload("res://tools/dawn/painted.gdshader")
		(raw.material as ShaderMaterial).set_shader_parameter(&"touch", 1.5 if i == 0 else 1.15)
		canvas.add_child(raw)
	_build_world(_views[0])
	_build_front(_views[1])
	for view in _views:
		view.get_camera_3d().set_frustum(Planks.TALL * UiDawn.WHOLE.size.y * 2.0 * 0.05, Vector2(0.0, (Planks.HORIZON - 0.5) * 2.0 * Planks.TALL * 0.05), 0.05, 12000.0)
	_tell_light()
	for i in 3:
		await RenderingServer.frame_post_draw
	var triangles := 0
	for view: SubViewport in _views + ([_small] as Array[SubViewport]):
		triangles += view.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
	var far := _canvas[0].get_texture().get_image()
	far.convert(Image.FORMAT_RGB8)
	var near := _canvas[1].get_texture().get_image()
	var top := roundi((UiDawn.NEAR.position.y - UiDawn.WHOLE.position.y) * STAGE.y)
	for made: Array in [["far", far], ["near", near.get_region(Rect2i(0, top, whole.x, whole.y - top))], ["kite", _small.get_texture().get_image()]]:
		(made[1] as Image).save_png("res://ui/dawn/%s.png" % made[0])
	print("Dawn: %s points, %d triangles" % [whole, triangles])
	get_tree().quit()


func _camera(into: SubViewport, at: Vector3) -> void:
	var camera := Camera3D.new()
	camera.position = at
	camera.rotation_degrees.y = LOOKS
	camera.cull_mask &= ~World.MIRROR_ONLY
	into.add_child(camera)
	camera.make_current()


func _build_world(view: SubViewport) -> void:
	var map := LaneMap.new({"islands": [ISLAND]})
	var place: Dictionary = map.islands()[ISLAND]
	var middle := IslandMaker.middle(place)
	var eye := middle + EYE
	_light = SkyLight.new()
	view.add_child(_light)
	_light.dress()
	_light.set_sea(middle.y + CLOUD)
	_light.set_hour(HOUR)
	_camera(view, eye)
	_light.follow(eye)
	var island := SkyIsland.new()
	island.name = ISLAND
	island.position = middle
	island.baked = SkyIsland.finished(ISLAND, place).with(SkyIsland.parts_of(ISLAND, place))
	view.add_child(island)
	island.scale = Vector3.ONE * SMALL
	island.rotation_degrees.y = TURNED
	island._show(ISLAND, place, 1.0)
	var turn := Basis(Vector3.UP, deg_to_rad(LOOKS))
	var heaps := Node3D.new()
	view.add_child(heaps)
	for heap: Array in HEAPS:
		var at := eye + turn * Vector3(heap[1], heap[2], -heap[3])
		SkyCloud.put(heaps, heap[0], Transform3D(Basis(Vector3.UP, heap[3] * 0.37).scaled_local(Vector3(heap[4], heap[5], heap[4])), at), true, "dawn")
	var last := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(2.0, 2.0)
	last.mesh = quad
	last.extra_cull_margin = 16000.0
	var paint := ShaderMaterial.new()
	paint.shader = load("res://look/soft/soft_post.gdshader")
	paint.render_priority = -100 # before the heaps of cloud, as in look/soft/soft_look.gd
	last.material_override = paint
	view.add_child(last)


func _build_front(view: SubViewport) -> void:
	var sun := SkyLight.new() # only its suns; everything here is on the land's layer, whose sun throws shadows
	sun.name = "Sun"
	view.add_child(sun)
	sun.set_hour(HOUR)
	var look := (_light._look as Environment).duplicate() as Environment
	look.background_mode = Environment.BG_CLEAR_COLOR
	look.fog_enabled = false
	look.adjustment_enabled = false
	var air := WorldEnvironment.new()
	air.environment = look
	view.add_child(air)
	_camera(view, Vector3.ZERO)
	var all := Node3D.new()
	all.rotation_degrees.y = LOOKS
	view.add_child(all)
	Planks.lay(all)
	var bare: Array[String] = ["bar", "rope", "bell", "crossbow", "grip"]
	var wing := _model(KITE, bare, false, Color(0.97, 0.92, 0.84))
	var tip := Planks.on(0.585, 1.030, Planks.DECK)
	var other := Planks.on(0.990, 0.800, Planks.DECK)
	var span := (other - tip).normalized()
	var lies := Basis(span, Vector3.UP, span.cross(Vector3.UP))
	wing.transform = Transform3D(lies * Basis(Vector3.RIGHT, LEANS) * Basis.from_scale(Vector3(1.0, 0.25, 1.0) * LARGER), (tip + other) * 0.5 + Vector3.UP * 0.16)
	all.add_child(wing)
	var tam := _model(TAM, [], true, Color(1.08, 1.05, 1.03))
	tam.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(201.0)).scaled(Vector3.ONE / KiteMesh.SIZE), Planks.on(0.752, 0.772, Planks.DECK))
	all.add_child(tam)
	# The small kite flies far over all this, before a camera of its own.
	_small = SubViewport.new()
	_small.size = Vector2i(560, 400)
	_small.transparent_bg = true
	_small.msaa_3d = Viewport.MSAA_4X
	_small.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.add_child(_small)
	_small.world_3d = view.world_3d
	var flies := _model(KITE, bare, false, Color(0.97, 0.92, 0.84))
	flies.position = Vector3(0.0, 400.0, 0.0)
	flies.rotation = Vector3(1.30, 0.20, -0.40)
	all.add_child(flies)
	var eye := Camera3D.new()
	eye.fov = 27.0
	eye.position = Vector3(0.0, 399.0, 9.6)
	_small.add_child(eye)
	eye.look_at_from_position(eye.position, Vector3(0.0, 400.0, 0.0))
	eye.make_current()


## The colours of this one morning: the hour's own, and then pink where the painting is pink.
func _tell_light() -> void:
	_light.set_hour(HOUR)
	for sun: DirectionalLight3D in _views[0].find_children("*", "DirectionalLight3D", true, false) + _views[1].find_children("*", "DirectionalLight3D", true, false):
		sun.rotation_degrees = Vector3(SUN.x, LOOKS + 180.0 - SUN.y, 0.0)
	var towards := Basis.from_euler(Vector3(deg_to_rad(SUN.x), deg_to_rad(LOOKS + 180.0 - SUN.y), 0.0)).z
	_light._tell_all(&"sun_dir", towards)
	for field: String in LIGHTS:
		_light._hour[field] = Color.html(LIGHTS[field])
	for field: String in SkyLight.COLOURS:
		_light._tell_all(SkyLight.COLOURS[field], _light._hour[field])
	_light.set_inside_cloud(0.0, 25.0, 10.0)
	SkyLight.tell(&"haze_k", HAZE)
	_light._dome.set_shader_parameter("disc", 0.0)
	_light._dome.set_shader_parameter("streak", _light._hour["lit"])
	SkyLight.tell(&"soft_sun", SUNLIGHT)
	SkyLight.tell(&"soft_sky", SKYLIGHT)
	SkyLight.tell(&"soft_ground", GROUNDLIGHT)


## A kite or a pilot as look/kite_model.gd paints them, but at rest and without the parts named in `leave`.
static func _model(path: String, leave: Array[String], shaded := true, tint := Color.WHITE) -> Node3D:
	var root := (load(path) as PackedScene).instantiate() as Node3D
	var scarf := 0
	for node: Node in root.find_children("*", "Node3D", true, false):
		if leave.any(func(part: String) -> bool: return String(node.name).begins_with(part)):
			node.free()
		elif String(node.name).begins_with("scarf"): # laid in the wind already; by its name the kite's shader would hang it on a chain
			scarf += 1
			node.name = "pilot_tail_%d" % scarf
	var from := KiteMesh.new(root)
	root.free()
	var links := PackedVector4Array()
	links.resize(48)
	for data in from.chains:
		for i: int in data["count"]:
			var t := float(i) / (int(data["count"]) - 1)
			var at: Vector3 = (data["at"] as Vector3) + (data["direction"] as Vector3) * float(data["length"]) * t
			links[int(data["first"]) + i] = Vector4(at.x + 0.10 * sin(t * 6.0 + float(data["first"])) * t, at.y, at.z, 0.5 * sin(t * 5.0))
	var bones := PackedVector4Array()
	for i in 4:
		bones.append_array([Vector4(1.0, 0.0, 0.0, 0.0), Vector4(0.0, 1.0, 0.0, 0.0), Vector4(0.0, 0.0, 1.0, 0.0)])
	var made := Node3D.new()
	var give := func(mesh: Mesh, surface: int, shader: Shader, picture: Texture2D) -> void:
		var paint := ShaderMaterial.new()
		paint.shader = shader
		for value: Array in [[&"grain", KiteModel._grain_picture()], [&"half_span", from.half_span], [&"size", KiteMesh.SIZE], [&"joints", from.joints],
				[&"bones", bones], [&"chain", links], [&"white", 1.0], [&"shadowed", shaded], [&"tint", tint], [&"until", 300.0], [&"air", Vector4(0.6, 0.0, 0.0, 0.0)]]:
			paint.set_shader_parameter(value[0], value[1])
		if picture != null:
			paint.set_shader_parameter(&"paint", picture)
		var shown := MeshInstance3D.new()
		shown.mesh = mesh
		shown.layers = SkyLight.LAND_LAYER if shaded else 1
		if surface >= 0:
			if not shaded: # its shadow on the planks comes from a copy that is not seen
				var shade := shown.duplicate() as MeshInstance3D
				shade.layers = SkyLight.LAND_LAYER
				shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
				made.add_child(shade)
			made.add_child(shown)
			shown.set_surface_override_material(surface, paint)
		else:
			shown.material_override = paint
			shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			made.add_child(shown)
	var body := ArrayMesh.new()
	for i in from.textures.size():
		give.call(_one_surface(from.mesh, i), 0, preload("res://look/kite.gdshader"), from.textures[i] if from.textures[i] != null else KiteModel._white_picture())
	give.call(from.outline, -1, preload("res://look/kite_ink.gdshader"), null)
	if from.lines != null:
		give.call(from.lines, -1, preload("res://look/kite_line.gdshader"), null)
	return made


static func _one_surface(mesh: ArrayMesh, number: int) -> ArrayMesh:
	if mesh.get_surface_count() == 1:
		return mesh
	var one := ArrayMesh.new()
	one.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh.surface_get_arrays(number), [], {}, mesh.surface_get_format(number) & ((1 << 32) - 1))
	one.custom_aabb = mesh.custom_aabb
	return one
