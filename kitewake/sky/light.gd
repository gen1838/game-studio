class_name SkyLight
extends Node3D
## Sun, sky, haze and the cloud sea, for any hour and weather.
## All materials of the world read the same few global values, so one call changes everything at once.

## One row for each key hour; in between they blend. sun: height and direction in degrees. e, c: strength and
## colour of the sun. amb, ae: light from all sides. hz, hs: haze, and haze towards the sun. zen, mid: sky.
## lit, cm, cl: bright, middle and dark cloud. bo: light thrown back from below. st: thin high cloud.
## su, sk, gr: light of sun, sky and ground for look/soft/soft.gdshaderinc.
## k: where haze starts (m), its thickness per m, how high the low haze reaches (m), its most.
const HOURS: Array[Dictionary] = [
	{"h": 5.6, "sun": [-3.0, -60.0], "e": 0.5, "c": "#ff9a78", "amb": "#5a6da6", "ae": 0.55, "hz": "#8f9db8", "hs": "#f3b48c", "zen": "#2a4272", "mid": "#6f86ab", "lit": "#e3b9a6", "cm": "#8595b6", "cl": "#4c6088", "bo": "#262b40", "k": [120, 0.0007, 80, 0.93], "st": 0.6, "su": [0.95, 0.58, 0.40], "sk": [0.27, 0.33, 0.52], "gr": [0.22, 0.20, 0.24]},
	{"h": 7.5, "sun": [-23.0, -54.0], "e": 1.6, "c": "#ffd294", "amb": "#87a6ed", "ae": 0.5, "hz": "#a9d0da", "hs": "#ffe9c2", "zen": "#2f79bd", "mid": "#70b6d8", "lit": "#fffdf6", "cm": "#b4cfe3", "cl": "#7aa6c9", "bo": "#30343c", "k": [200, 0.00055, 90, 0.92], "st": 0.5, "su": [1.52, 1.35, 1.09], "sk": [0.35, 0.46, 0.65], "gr": [0.40, 0.35, 0.28]},
	{"h": 13.0, "sun": [-46.0, 30.0], "e": 1.45, "c": "#fff0d0", "amb": "#7facff", "ae": 0.48, "hz": "#a6d0de", "hs": "#f6f1da", "zen": "#2f7cc4", "mid": "#79bfe0", "lit": "#fffdf6", "cm": "#c2dbea", "cl": "#84b0d3", "bo": "#30383f", "k": [230, 0.0005, 90, 0.90], "st": 0.35, "su": [1.50, 1.42, 1.23], "sk": [0.35, 0.47, 0.66], "gr": [0.39, 0.36, 0.30]},
	{"h": 17.3, "sun": [-17.0, 58.0], "e": 1.5, "c": "#ffb566", "amb": "#8390e0", "ae": 0.5, "hz": "#ecdcb6", "hs": "#ffd48a", "zen": "#4683ba", "mid": "#a3cad8", "lit": "#fff6dc", "cm": "#e2d3c4", "cl": "#94a6c2", "bo": "#3a2c30", "k": [170, 0.0006, 90, 0.92], "st": 0.7, "su": [2.35, 1.60, 0.88], "sk": [0.35, 0.39, 0.53], "gr": [0.38, 0.29, 0.24]},
	{"h": 19.0, "sun": [-4.0, 70.0], "e": 0.55, "c": "#ff7f58", "amb": "#4c60a0", "ae": 0.5, "hz": "#a39c9c", "hs": "#f8ae70", "zen": "#2a4c80", "mid": "#7490aa", "lit": "#f6c39a", "cm": "#9a95a6", "cl": "#4c5f86", "bo": "#1a2036", "k": [120, 0.0008, 70, 0.95], "st": 0.6, "su": [1.50, 0.80, 0.42], "sk": [0.27, 0.32, 0.47], "gr": [0.25, 0.20, 0.21]},
	{"h": 23.0, "sun": [-35.0, 20.0], "e": 0.35, "c": "#a8c0ff", "amb": "#33466e", "ae": 0.4, "hz": "#2a3f62", "hs": "#52688f", "zen": "#0b1630", "mid": "#1a2c50", "lit": "#7f97bb", "cm": "#3d5278", "cl": "#1a2849", "bo": "#101626", "k": [120, 0.0008, 70, 0.95], "st": 0.3, "su": [0.20, 0.28, 0.42], "sk": [0.085, 0.125, 0.23], "gr": [0.05, 0.06, 0.09]},
]
const COLOURS := {"hz": "haze_col", "hs": "haze_sun", "lit": "cloud_lit", "cm": "cloud_mid", "cl": "cloud_low", "bo": "bounce"}
const GREYED := ["hz", "hs", "zen", "mid", "lit", "cm", "cl", "c"]
## Visual layer of rock and everything on it. Only this layer gets the sun that throws shadows: here a sun
## with shadows is added after gamma, which the world's materials allow for and other people's do not.
const LAND_LAYER := 2
## The same as in World, which the island bake does not have.
const MIRROR_ONLY := 4
const MAIN_ONLY := 8
const SHADOW_FAR := 620.0
## The white of a slim bank of cloud at any hour, and how much of it is mixed in.
const CLEAN := Color(1.0, 0.98, 0.955, 0.85)
const NO_KITE := Vector4(0.0, -99999.0, 0.0, 0.0)

static var _paints: Dictionary[String, ShaderMaterial] = {}
static var _pictures: Array[ImageTexture] = []

var sea_level := 0.0
var _hour := {}
var _land_sun := DirectionalLight3D.new()
var _sun := DirectionalLight3D.new()
var _look := Environment.new()
var _dome := ShaderMaterial.new()
## For the main picture and, coarser, for the mirror.
var _seas: Array[MeshInstance3D] = []
var _falling: WeatherLook = null
var _dressed := false
## This flight hides in slim banks: their inside is white and not the beige of the evening.
var clean := false


## The one material made from sky/shaders/<name>.gdshader. `own` gives an island a copy for its colours.
static func paint(called: String, own := "") -> ShaderMaterial:
	_ready_globals()
	var id := called + ":" + own
	if not _paints.has(id):
		var made := ShaderMaterial.new()
		made.shader = load(called if called.begins_with("res://") else "res://sky/shaders/%s.gdshader" % called)
		_paints[id] = made
	return _paints[id]


static func tell(called: StringName, value: Variant) -> void:
	RenderingServer.global_shader_parameter_set(called, value)


## For what the sky itself uses too: its shader has values of its own (see sky.gdshader).
func _tell_all(called: StringName, value: Variant) -> void:
	tell(called, value)
	_dome.set_shader_parameter(called, value)


## Gives the shaders' global values their first content. Where project.godot declares them, for scenes without a sky,
## they exist already; the island bake and older copies of the project declare none, so there they are added.
static func _ready_globals() -> void:
	if not _pictures.is_empty():
		return
	for i in 2:
		var noise := FastNoiseLite.new()
		noise.seed = 11 + i
		if i == 0:
			noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
			noise.frequency = 0.012
			noise.fractal_octaves = 5
		else:
			noise.noise_type = FastNoiseLite.TYPE_CELLULAR
			noise.frequency = 0.016
			noise.cellular_return_type = FastNoiseLite.RETURN_DISTANCE
			noise.fractal_type = FastNoiseLite.FRACTAL_NONE
		var picture := noise.get_seamless_image(512, 512)
		picture.generate_mipmaps()
		_pictures.append(ImageTexture.create_from_image(picture))
	var declared := ProjectSettings.has_setting("shader_globals/sun_dir")
	var add := func(called: StringName, type: RenderingServer.GlobalShaderParameterType, value: Variant) -> void:
		if declared:
			RenderingServer.global_shader_parameter_set(called, value)
		else:
			RenderingServer.global_shader_parameter_add(called, type, value)
	add.call(&"sun_dir", RenderingServer.GLOBAL_VAR_TYPE_VEC3, Vector3.UP)
	add.call(&"shape_k", RenderingServer.GLOBAL_VAR_TYPE_VEC2, Vector2(1.0, 0.0))
	add.call(&"kite_at", RenderingServer.GLOBAL_VAR_TYPE_VEC4, NO_KITE)
	add.call(&"kite_2", RenderingServer.GLOBAL_VAR_TYPE_VEC4, NO_KITE)
	add.call(&"kite_stands", RenderingServer.GLOBAL_VAR_TYPE_VEC2, Vector2.ZERO)
	add.call(&"kite_size", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 1.0)
	add.call(&"haze_k", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4(200.0, 0.0004, 70.0, 0.9))
	for one: String in COLOURS.values():
		add.call(StringName(one), RenderingServer.GLOBAL_VAR_TYPE_COLOR, Color.WHITE)
	for one: StringName in [&"kw_time", &"cloud_y"]:
		add.call(one, RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.0)
	add.call(&"nz", RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D, _pictures[0])
	add.call(&"bl", RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D, _pictures[1])


## For what is too small or too heavy for the mirror's picture.
static func keep_out_of_mirror(from: Node) -> void:
	if from is GeometryInstance3D:
		(from as GeometryInstance3D).layers = MAIN_ONLY
	for node: GeometryInstance3D in from.find_children("*", "GeometryInstance3D", true, false):
		node.layers = MAIN_ONLY


## The suns alone, which is all a run without a window needs: other parts ask them where the sun stands.
func _init() -> void:
	_land_sun.layers = LAND_LAYER # a camera that does not see the land, like the mirror's, draws no shadows for it
	_land_sun.light_cull_mask = 1 << (LAND_LAYER - 1)
	_land_sun.shadow_enabled = true
	# Kites throw no shadow with the sun. The player's and the nearest other one have a soft one straight ahead, see kw_under.
	_land_sun.shadow_caster_mask = 1 << (LAND_LAYER - 1)
	_land_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	_land_sun.directional_shadow_split_1 = 0.22
	_land_sun.directional_shadow_max_distance = SHADOW_FAR
	_land_sun.shadow_bias = 0.10 # soft edges need more room above the ground, or it is striped by its own shadow
	_land_sun.shadow_normal_bias = 3.0
	_land_sun.shadow_blur = 2.0
	add_child(_land_sun)
	_sun.light_cull_mask = ~(1 << (LAND_LAYER - 1)) & 0xFFFFF
	add_child(_sun)


## Everything that is only seen.
func dress() -> void:
	_dressed = true
	_ready_globals()
	_dome.shader = load("res://sky/shaders/sky.gdshader")
	_dome.set_shader_parameter("nz", _pictures[0])
	_dome.set_shader_parameter("bl", _pictures[1]) # for look/soft/soft_sky.gdshader
	var dome := Sky.new()
	dome.sky_material = _dome
	_look.background_mode = Environment.BG_SKY
	_look.sky = dome
	_look.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_look.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	_look.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_look.tonemap_white = 1.0 # AN_WHITE in look/anime_move.gdshaderinc: change both together
	_look.adjustment_enabled = true
	_look.adjustment_saturation = 1.05
	_look.adjustment_contrast = 1.02
	# For everybody else's materials. The world's own ones write their haze themselves.
	_look.fog_enabled = true
	_look.fog_mode = Environment.FOG_MODE_DEPTH
	_look.fog_sky_affect = 0.0
	var place := WorldEnvironment.new()
	place.environment = _look
	add_child(place)
	_make_sea(200, 125, 11200.0, MAIN_ONLY)
	_make_sea(80, 90, 1500.0, MIRROR_ONLY) # which sees 700 m


## 0 to 24.
func set_hour(hour: float, weather := 0.0) -> void:
	hour = fposmod(hour, 24.0)
	var next := 0
	while next < HOURS.size() and HOURS[next]["h"] <= hour:
		next += 1
	var a := HOURS[(next - 1 + HOURS.size()) % HOURS.size()]
	var b := HOURS[next % HOURS.size()]
	var share := smoothstep(0.0, 1.0, fposmod(hour - a["h"], 24.0) / fposmod(b["h"] - a["h"], 24.0))
	_hour = {}
	for field: String in a:
		if a[field] is String:
			_hour[field] = Color.html(a[field]).lerp(Color.html(b[field]), share)
		elif a[field] is Array:
			_hour[field] = range(a[field].size()).map(func(j: int) -> float: return lerpf(a[field][j], b[field][j], share))
		else:
			_hour[field] = lerpf(a[field], b[field], share)
	if weather > 0.0: # grey weather: the sun goes soft and colours drain towards slate
		for field: String in GREYED:
			var colour: Color = _hour[field]
			var light := colour.get_luminance()
			_hour[field] = colour.lerp(Color(light * 0.62, light * 0.68, light * 0.78), weather * 0.88)
		_hour["e"] *= lerpf(1.0, 0.3, weather)
		_hour["st"] = lerpf(_hour["st"], 1.0, weather)
		_hour["k"][1] *= 1.0 + 2.2 * weather
	for sun: DirectionalLight3D in [_land_sun, _sun]:
		sun.rotation_degrees = Vector3(_hour["sun"][0], _hour["sun"][1], 0.0)
		sun.light_energy = _hour["e"]
		sun.light_color = _hour["c"]
	if not _dressed:
		return
	_tell_all(&"sun_dir", _sun.basis.z.normalized())
	for field: String in COLOURS:
		_tell_all(COLOURS[field], _hour[field])
	var grey := func(light: Array, share: float) -> Vector3:
		var own := Vector3(light[0], light[1], light[2])
		return own.lerp(Vector3.ONE * own.dot(Vector3(0.3, 0.6, 0.1)) * share, weather * 0.85)
	tell(&"soft_sun", grey.call(_hour["su"], 0.35))
	tell(&"soft_sky", grey.call(_hour["sk"], 0.95))
	tell(&"soft_ground", grey.call(_hour["gr"], 0.8))
	_look.ambient_light_color = _hour["amb"]
	_look.ambient_light_energy = _hour["ae"]
	_dome.set_shader_parameter("cover", weather)
	_dome.set_shader_parameter("streak", _hour["lit"])
	set_inside_cloud(0.0, 25.0, 10.0)


func set_sea(level: float) -> void:
	sea_level = level
	for sea in _seas:
		sea.position.y = level
	tell(&"cloud_y", level)


## amount: 0 clear, 1 inside. sight: metres until nothing is left to see but dark rock, which goes at shape_sight. clear: metres in front of the camera
## without haze; give the way to the player's kite, or the kite itself vanishes.
func set_inside_cloud(amount: float, sight: float, clear: float, shape_sight := 60.0) -> void:
	var k: Array = _hour["k"]
	var thick := lerpf(k[1], 3.0 / sight, amount * amount)
	var start := lerpf(k[0], clear, smoothstep(0.0, 0.25, amount))
	tell(&"shape_k", Vector2(2.2 / shape_sight / thick, smoothstep(0.3, 1.0, amount)))
	tell(&"haze_k", Vector4(start, thick, k[2], lerpf(k[3], 1.0, amount)))
	tell(&"soft_cloud", amount)
	tell(&"soft_inside", smoothstep(0.3, 1.0, amount))
	# White and lit through, not the blue of the distance.
	var haze := (_hour["hz"] as Color).lerp(_hour["lit"], 0.45 * amount).lerp(_hour["cm"], 0.35 * amount)
	if clean:
		haze = haze.lerp(Color(CLEAN, 1.0), CLEAN.a * amount)
	_tell_all(&"haze_col", haze)
	_tell_all(&"haze_sun", (_hour["hs"] as Color).lerp(haze, amount * 0.85))
	# Inside, the haze is the cloud. The heaps' own surfaces would only show as hard edges in the white.
	for called: String in _paints:
		if called.begins_with("cloud:"):
			_paints[called].set_shader_parameter("opacity", 1.0 - smoothstep(0.4, 1.0, amount))
	_dome.set_shader_parameter("disc", 1.0 - amount)
	_dome.set_shader_parameter("streaks", _hour["st"] * (1.0 - amount))
	_dome.set_shader_parameter("middle", (_hour["mid"] as Color).lerp(haze, amount))
	_dome.set_shader_parameter("zenith", (_hour["zen"] as Color).lerp(haze.darkened(0.15), amount))
	_look.fog_light_color = _keep(haze)
	_look.fog_depth_begin = start
	_look.fog_depth_end = start + 3.0 / thick
	_look.fog_depth_curve = 0.6
	_look.fog_density = lerpf(k[3], 1.0, amount)


## an_keep() of look/keep.gdshaderinc, for the engine's own fog.
static func _keep(color: Color) -> Color:
	var made := color
	for i in 3:
		var c := minf(color[i], 1.0)
		made[i] = c * (0.84083 + c * (0.32641 + c * (-0.6011 + c * 0.23341)))
	return made


## "snow", "rain" or "".
func set_falling(what: String) -> void:
	if _falling != null:
		_falling.queue_free()
		_falling = null
	if what == "snow" or what == "rain":
		_falling = WeatherLook.snow() if what == "snow" else WeatherLook.rain()
		keep_out_of_mirror(_falling)
		add_child(_falling)


## The sheet of cloud lies under the camera and moves in steps, so that it never swims.
func follow(camera: Vector3) -> void:
	for sea in _seas:
		sea.position = Vector3(snappedf(camera.x, 24.0), sea_level, snappedf(camera.z, 24.0))


## The sea's own mesh, for a cloud that hangs overhead.
func sheet() -> ArrayMesh:
	return _seas[0].mesh


func _make_sea(around: int, rings: int, reach: float, seen_by: int) -> void:
	var sea := MeshInstance3D.new()
	var reaches: Array[float] = [6.0, 9.0, 13.0, 19.0, 28.0] # nobody sees the cloud right below him from nearer than this
	while reaches.size() < rings:
		reaches.append(40.0 * pow(reach / 40.0, (reaches.size() - 5.0) / (rings - 6.0)))
	var points := PackedVector3Array()
	var corners := PackedInt32Array()
	for j in rings:
		var radius := reaches[j]
		for i in around:
			var angle := TAU * (i + (j % 2) * 0.5) / around
			points.append(Vector3(cos(angle) * radius, 0.0, sin(angle) * radius))
	for j in rings - 1:
		for i in around:
			var a := j * around + i
			var b := j * around + (i + 1) % around
			corners.append_array([a, b, b + around, a, b + around, a + around])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_INDEX] = corners
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.custom_aabb = AABB(Vector3(-15000.0, -300.0, -15000.0), Vector3(30000.0, 700.0, 30000.0))
	sea.mesh = mesh
	sea.material_override = paint("sea")
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sea.layers = seen_by
	add_child(sea)
	_seas.append(sea)
