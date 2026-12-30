class_name SharedLook
extends Node3D
## What you see of a load between two kites, flight 21: a rope from each kite to the bell, and the sign for a gust at the kite
## that it will lift or drop. Effects has one, hidden, from the start of every flight.
##
##   var look := Effects.share(shared_load, you, other)   each time the load is taken, also after a restart
##   look.bell_at()    where the ring of the bell is in this picture; draw the bell there, in _process
##
## All else it asks the load and its line: gust_seen starts a sign, gust_on says how long it blows, strain reddens the ropes.
## A sign is one draw while it is there, a rope one.

const GUST := preload("res://look/effects/gust.gdshader")
const ROPE := preload("res://look/effects/line.gdshader")
const CORD := Color(0.93, 0.85, 0.68)
const RED := Color(0.86, 0.10, 0.07)
## Metres from the kite, along the wind, where a gust begins to be seen, where it stands when it starts to blow, and how far past.
const COMES := -6.0
const MEETS := -0.5
const PAST := 14.0
## Metres a second of the painted air: on its way, and blowing.
const SLOW := 5.0
const FAST := 17.0

static var _wind: ArrayMesh = null

var _load: SharedLoad = null
var _kites: Array[Kite] = []
var _ropes: Array[MeshInstance3D] = []
var _signs: Array[MeshInstance3D] = []
## For each kite: seconds since the sign, negative without one; how far it has come, how far the air has gone, how much is there.
var _since: Array[float] = [-1.0, -1.0]
var _edge: Array[float] = [COMES, COMES]
var _moved: Array[float] = [0.0, 0.0]
var _there: Array[float] = [0.0, 0.0]
var _red := 0.0
var _time := 0.0


func _init() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if _wind == null:
		_wind = _build()
	for i in 2:
		_ropes.append(_part(LineLook._build(), ROPE))
		(_ropes[i].material_override as ShaderMaterial).set_shader_parameter(&"hooked", false)
		_signs.append(_part(_wind, GUST))


func take(load_: SharedLoad, you: Kite, other: Kite) -> void:
	_load = load_
	_kites = [you, other]
	_since = [-1.0, -1.0]
	_there = [0.0, 0.0]
	_red = 0.0
	load_.gust_seen.connect(_on_gust_seen)


## Between the kites as they are drawn, not as the rules last counted them: so nothing trembles between two ticks.
func bell_at() -> Vector3:
	if not _holds():
		return Vector3.ZERO
	var middle := (_kites[0].get_global_transform_interpolated().origin + _kites[1].get_global_transform_interpolated().origin) * 0.5
	return middle + Vector3.DOWN * Rules.num("carry.share_line")


func clear() -> void:
	_load = null
	_since = [-1.0, -1.0]
	follow(0.0)


func _holds() -> bool:
	return _kites.size() == 2 and is_instance_valid(_load) and not _load.is_queued_for_deletion() and _load.is_inside_tree() and is_instance_valid(_kites[0]) and is_instance_valid(_kites[1])


func _on_gust_seen(who: int, lift: float) -> void:
	_since[who] = 0.0
	_edge[who] = COMES
	_there[who] = 0.0
	(_signs[who].material_override as ShaderMaterial).set_shader_parameter(&"up", 1.0 if lift > 0.0 else -1.0)


## Every frame, from Effects.
func follow(delta: float) -> void:
	var holds := _holds()
	for i in 2:
		_ropes[i].visible = holds
		_signs[i].visible = holds and _since[i] >= 0.0
	if not holds:
		return
	var calm := Options.on("reduce_motion")
	_time += delta
	_red = move_toward(_red, smoothstep(0.3, 0.55, _load.line.strain), delta * 3.0)
	var bell := bell_at()
	for i in 2:
		_hang(i, bell, calm)
		if _since[i] >= 0.0:
			_blow(i, delta, calm)


func _blow(i: int, delta: float, calm: bool) -> void:
	_since[i] += delta
	var warning := Feel.num("shared.gust_warning")
	var on := absf(_load.line.gust_on(i))
	if _since[i] < warning:
		_there[i] = minf(_since[i] / 0.15, 1.0)
		_edge[i] = lerpf(COMES, MEETS, _since[i] / warning)
		_moved[i] += delta * SLOW * (0.5 if calm else 1.0)
	else:
		_edge[i] = minf(_edge[i] + delta * FAST * 1.5, PAST)
		_moved[i] += delta * FAST * (0.4 if calm else 1.0)
		# A little patience at its start: the rule counts in ticks.
		if on == 0.0 and _since[i] > warning + 0.2:
			_there[i] -= delta / 0.25
			if _there[i] <= 0.0:
				_since[i] = -1.0
				return
	var paint := _signs[i].material_override as ShaderMaterial
	paint.set_shader_parameter(&"at", _kites[i].get_global_transform_interpolated().origin)
	paint.set_shader_parameter(&"edge", _edge[i])
	paint.set_shader_parameter(&"moved", _moved[i])
	paint.set_shader_parameter(&"there", _there[i])
	paint.set_shader_parameter(&"calm", 1.0 if calm else 0.0)


func _hang(i: int, bell: Vector3, calm: bool) -> void:
	var from := _kites[i].get_global_transform_interpolated() * LineLook.HAND
	var way := bell - from
	var aside := way.cross(Vector3.UP).normalized()
	# Heavy: nearly straight. Under strain it is quite straight, and hums.
	var sag := way.length() * 0.025 * (1.0 - _red)
	var hum := 0.0 if calm else 0.05 * _red * sin(_time * 70.0 + i)
	var rope := PackedVector3Array()
	rope.resize(LineLook.PLACES)
	for k in LineLook.PLACES:
		var t := k / float(LineLook.PLACES - 1)
		var bow := 4.0 * t * (1.0 - t)
		rope[k] = from + way * t + Vector3.DOWN * bow * sag + aside * bow * hum
	var paint := _ropes[i].material_override as ShaderMaterial
	paint.set_shader_parameter(&"rope", rope)
	paint.set_shader_parameter(&"cord", CORD.lerp(RED, _red))


func _part(shape: Mesh, shader: Shader) -> MeshInstance3D:
	var made := MeshInstance3D.new()
	made.mesh = shape
	var paint := EffectShapes.paint(shader)
	paint.render_priority = 1
	made.material_override = paint
	made.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	made.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	made.custom_aabb = AABB(Vector3.ONE * -9e4, Vector3.ONE * 18e4)
	made.visible = false
	add_child(made)
	return made


static func _build() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	const STROKES := 16
	const CUTS := 10
	const BITS := 26
	for i in STROKES + BITS:
		var bit := i >= STROKES
		# Spread evenly and not by chance, which would leave holes.
		var n := i + 0.5
		st.set_custom(0, Color(fposmod(n * 0.6180, 1.0), fposmod(n * 0.7549, 1.0), fposmod(n * 0.5698, 1.0), fposmod(n * 0.8192, 1.0)))
		st.set_uv2(Vector2(1.0 if bit else 0.0, 0.0))
		if bit:
			for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				st.set_uv(corner)
				st.add_vertex(Vector3.ZERO)
			continue
		for cut in CUTS:
			var a := float(cut) / CUTS
			var b := float(cut + 1) / CUTS
			for corner: Vector2 in [Vector2(a, -1), Vector2(a, 1), Vector2(b, -1), Vector2(a, 1), Vector2(b, 1), Vector2(b, -1)]:
				st.set_uv(corner)
				st.add_vertex(Vector3.ZERO)
	return st.commit()
