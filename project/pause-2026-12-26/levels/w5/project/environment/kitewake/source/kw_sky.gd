class_name KwSky
extends Node3D
# Sun, sky, haze and cloud sea for the whole game.
#   sky.set_hour(7.5)      0 to 24, blends between the rows below
#   sky.set_cloud(-128.0)  top of the cloud sea in metres (a flight's sea_level)
#   sky.set_time(t)        seconds of game time: moves cloud and cloth. Never the clock
#   sky.set_weather(0.8, "snow")   0 clear to 1 grey, with snow, rain or nothing
#   sky.set_murk(0..1, sight, clear)  1 = inside cloud; sight = metres until nothing is left to see (the design: 25);
#                         clear = metres in front of the camera without haze: use the distance to the player's kite, or it vanishes
const HOURS := [
	{"h": 5.6, "sun": [-3.0, -60.0], "e": 0.5, "c": "#ff9a78", "amb": "#5a6da6", "ae": 0.55, "hz": "#7f86ad", "hs": "#f0a080", "zen": "#1a2a55", "mid": "#4c5f95", "lit": "#c79aa0", "cm": "#717ba6", "cl": "#37436e", "bo": "#262b40", "k": [120, 0.0006, 80, 0.93], "st": 0.6},
	{"h": 7.5, "sun": [-23.0, -54.0], "e": 1.6, "c": "#ffd294", "amb": "#87a6ed", "ae": 0.5, "hz": "#bcd6ea", "hs": "#ffe3b0", "zen": "#1f60b4", "mid": "#5fb0e4", "lit": "#fff3de", "cm": "#a3bde6", "cl": "#5f84c6", "bo": "#30343c", "k": [220, 0.00034, 70, 0.9], "st": 0.5},
	{"h": 13.0, "sun": [-46.0, 30.0], "e": 1.45, "c": "#fff0d0", "amb": "#7facff", "ae": 0.48, "hz": "#a9d2ee", "hs": "#eef0e0", "zen": "#1053ae", "mid": "#4aa4e2", "lit": "#fffdf4", "cm": "#9fc3ea", "cl": "#4d83c8", "bo": "#30383f", "k": [260, 0.0003, 70, 0.88], "st": 0.35},
	{"h": 17.3, "sun": [-17.0, 58.0], "e": 1.5, "c": "#ffb566", "amb": "#8390e0", "ae": 0.5, "hz": "#eccbb4", "hs": "#ffcb78", "zen": "#31629e", "mid": "#90b4cc", "lit": "#ffe0ae", "cm": "#cfb2c6", "cl": "#7a72ae", "bo": "#3a2c30", "k": [160, 0.00045, 70, 0.92], "st": 0.7},
	{"h": 19.0, "sun": [-4.0, 70.0], "e": 0.55, "c": "#ff7f58", "amb": "#4c60a0", "ae": 0.5, "hz": "#4f5c8c", "hs": "#e8795a", "zen": "#101a40", "mid": "#36406f", "lit": "#c88088", "cm": "#5a6290", "cl": "#232d55", "bo": "#1a2036", "k": [120, 0.0008, 70, 0.95], "st": 0.6},
	{"h": 23.0, "sun": [-35.0, 20.0], "e": 0.35, "c": "#a8c0ff", "amb": "#33466e", "ae": 0.4, "hz": "#26365a", "hs": "#4a5f8c", "zen": "#070d22", "mid": "#142040", "lit": "#7288b0", "cm": "#34466c", "cl": "#141f3c", "bo": "#101626", "k": [120, 0.0008, 70, 0.95], "st": 0.3},
]
const COLS := {"hz": "haze_col", "hs": "haze_sun", "lit": "cloud_lit", "cm": "cloud_mid", "cl": "cloud_low", "bo": "bounce"}
var sun := DirectionalLight3D.new()
var env := Environment.new()
var mat := ShaderMaterial.new()
var sheet: MeshInstance3D
var now := {}
var grey := 0.0
var falling: KwAir
var _hour := 9.0
var _turn := 0.0
static func g(k: String, v: Variant) -> void: RenderingServer.global_shader_parameter_set(k, v)
static var tex: Array[ImageTexture] = []

func _init() -> void:
	if tex.is_empty():
		for i in 2:
			var n := FastNoiseLite.new(); n.seed = 11 + i
			if i == 0: n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; n.frequency = 0.012; n.fractal_octaves = 5
			else: n.noise_type = FastNoiseLite.TYPE_CELLULAR; n.frequency = 0.016; n.cellular_return_type = FastNoiseLite.RETURN_DISTANCE; n.fractal_type = FastNoiseLite.FRACTAL_NONE
			var im := n.get_seamless_image(512, 512); im.generate_mipmaps(); tex.append(ImageTexture.create_from_image(im))
	g("nz", tex[0]); g("bl", tex[1]); g("kw_time", 0.0)
	mat.shader = load("res://sky.gdshader"); var s := Sky.new(); s.sky_material = mat
	env.background_mode = Environment.BG_SKY; env.sky = s
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC; env.tonemap_white = 2.2; env.tonemap_exposure = 1.0
	env.adjustment_enabled = true; env.adjustment_saturation = 1.05; env.adjustment_contrast = 1.02
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	sun.shadow_enabled = true; sun.directional_shadow_max_distance = 620; sun.shadow_bias = 0.06; sun.shadow_normal_bias = 1.6; sun.shadow_blur = 1.3; add_child(sun)
	_sea()

func _sea() -> void: # rings that grow with distance; follows the camera on a grid so that it never swims
	var st := PackedVector3Array(); var ix := PackedInt32Array(); var na := 220; var nr := 170
	for j in nr:
		var r := 6.0 * pow(1.046, j)
		for i in na: st.append(Vector3(cos(TAU * (i + (j % 2) * 0.5) / na) * r, 0, sin(TAU * (i + (j % 2) * 0.5) / na) * r))
	for j in nr - 1:
		for i in na:
			var a := j * na + i; var b := j * na + (i + 1) % na; ix.append_array([a, b, b + na, a, b + na, a + na])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = st; arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); m.custom_aabb = AABB(Vector3(-15000, -300, -15000), Vector3(30000, 700, 30000))
	sheet = MeshInstance3D.new(); sheet.mesh = m; sheet.material_override = KwIsland.mat("sea"); sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(sheet)

func follow(cam: Vector3) -> void: sheet.position = Vector3(snappedf(cam.x, 24.0), sheet.position.y, snappedf(cam.z, 24.0))
func set_cloud(y: float) -> void: sheet.position.y = y; g("cloud_y", y)
func set_time(t: float) -> void: g("kw_time", t)
func set_murk(a: float, sight := 240.0, clear := 8.0) -> void:
	var k: Array = now.k; g("haze_k", Vector4(lerpf(k[0], clear, a), lerpf(k[1], 3.0 / sight, a), k[2], lerpf(k[3], 1.0, a)))
	var hz := (now.hz as Color).darkened(0.42 * a); g("haze_col", hz); g("haze_sun", (now.hs as Color).lerp(hz, a * 0.85)); mat.set_shader_parameter("disc", 1.0 - a); mat.set_shader_parameter("streaks", now.st * (1.0 - a))
	mat.set_shader_parameter("middle", (now.mid as Color).lerp(hz, a)); mat.set_shader_parameter("zenith", (now.zen as Color).lerp(hz.darkened(0.5), a))
func set_hour(h: float, turn := 0.0) -> void: # turn: degrees added to the sun's compass direction
	h = fposmod(h, 24.0); var i := 0
	while i < HOURS.size() and HOURS[i].h <= h: i += 1
	var a: Dictionary = HOURS[(i - 1 + HOURS.size()) % HOURS.size()]; var b: Dictionary = HOURS[i % HOURS.size()]
	var span := fposmod(b.h - a.h, 24.0); var t := smoothstep(0.0, 1.0, fposmod(h - a.h, 24.0) / span)
	now = {}
	for k: String in a:
		if a[k] is String: now[k] = Color.html(a[k]).lerp(Color.html(b[k]), t)
		elif a[k] is Array: now[k] = range(a[k].size()).map(func(j: int) -> float: return lerpf(a[k][j], b[k][j], t))
		else: now[k] = lerpf(a[k], b[k], t)
	sun.rotation_degrees = Vector3(now.sun[0], now.sun[1] + turn, 0); sun.light_energy = now.e; sun.light_color = now.c
	g("sun_dir", sun.basis.z.normalized())
	for k: String in COLS: g(COLS[k], now[k])
	env.ambient_light_color = now.amb; env.ambient_light_energy = now.ae
	if grey > 0.0: # grey weather: the sun goes soft, colours drain towards slate
		for k: String in ["hz", "hs", "zen", "mid", "lit", "cm", "cl", "c"]:
			var c: Color = now[k]; var l := c.get_luminance(); now[k] = c.lerp(Color(l * 0.62, l * 0.68, l * 0.78), grey * 0.88)
		sun.light_energy = now.e * lerpf(1.0, 0.3, grey); sun.light_color = now.c; now.st = lerpf(now.st, 1.0, grey); now.k[1] *= 1.0 + 2.2 * grey
		for k: String in COLS: g(COLS[k], now[k])
		for e in [["zenith", "zen"], ["middle", "mid"]]: mat.set_shader_parameter(e[0], now[e[1]])
	mat.set_shader_parameter("cover", grey)
	mat.set_shader_parameter("streak", now.lit); set_murk(0.0)
	if _hour != h or _turn != turn: _hour = h; _turn = turn
# 0 clear, 1 heavy grey. fall: "", "snow" or "rain".
func set_weather(a: float, fall := "") -> void:
	grey = a; if falling != null: falling.queue_free(); falling = null
	if fall == "snow": falling = KwAir.snow()
	elif fall == "rain": falling = KwAir.rain()
	if falling != null: add_child(falling)
	set_hour(_hour, _turn)
