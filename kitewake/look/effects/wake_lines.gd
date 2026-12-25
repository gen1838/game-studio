class_name WakeLines
extends MeshInstance3D
## The wakes of all other kites, for the one who could ride them: two pale strokes behind each kite, in the middle of the
## lift. The one you ride turns gold and gets broader, because gold means that the air lifts you.
##
##   add_child(WakeLines.new())   under the player's kite
##
## Where they are comes from Wake.line. It only shows and never changes the game. One draw call for all.

const SHADER := preload("res://look/effects/wake_lines.gdshader")
## Metres from the eye at which the lines have gone.
const SEEN := 180.0
## How far lines keep from the aim, in halves of the screen's height, and from the middle of a kite, in metres.
const AIM_CLEAR := 0.1
const KITE_CLEAR := 3.5
## As many places as the shader takes.
const CLEARS := 9
## So fast a line turns gold or pale again, in shares a second.
const TURN := 7.0

var _lines := ImmediateMesh.new()
var _paint: ShaderMaterial = null
## How gold each line is, by kite and side.
var _gold: Dictionary = {}


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3.ONE * -9000.0, Vector3.ONE * 18000.0)
	mesh = _lines
	_paint = EffectShapes.paint(SHADER)
	material_override = _paint
	# Never seen. While there is no wake the mesh is empty, and core/preparing.gd could not draw it before the flight.
	var sample := MeshInstance3D.new()
	sample.mesh = EffectShapes.card()
	sample.material_override = _paint
	sample.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sample.hide()
	add_child(sample)


func _process(delta: float) -> void:
	_lines.clear_surfaces()
	var camera := get_viewport().get_camera_3d()
	var rider := get_parent() as Kite
	if camera == null or rider == null or Game.world == null or not Wake.blows(Game.world.flight):
		_gold.clear()
		return
	global_transform = Transform3D.IDENTITY
	_paint.set_shader_parameter(&"calm", 1.0 if Options.on("reduce_motion") else 0.0)
	var eye := camera.get_global_transform_interpolated().origin
	var at := rider.get_global_transform_interpolated().origin
	var reach := rider.wake_reach()
	var shown: Array = []
	var gold := {}
	for other: Node3D in Game.world.kites():
		if other == rider or not other is Kite or not (other as Kite).leaves_wake():
			continue
		var from := other.get_global_transform_interpolated().origin
		var fade := clampf((SEEN - eye.distance_to(from)) / SEEN * 2.0, 0.0, 1.0)
		# What he leaves is behind him, so with him behind the eye there is nothing to see.
		if fade <= 0.0 or camera.is_position_behind(from):
			continue
		var wake := (other as Kite).wake
		var place := wake.beside(at, reach)
		for side: float in [-1.0, 1.0]:
			# Only one wake lifts at a time, however many there are.
			var ridden := rider.model.wake > 0.0 and rider.wake_of == other and place.is_finite() and signf(place.x) == side
			var key := "%d %d" % [other.get_instance_id(), int(side)]
			gold[key] = move_toward(_gold.get(key, 0.0), 1.0 if ridden else 0.0, delta * TURN)
			shown.append([wake.line(side, reach, from), gold[key], fade])
	_gold = gold
	show_lines(_lines, shown)
	_keep_clear(camera, rider)


## Tells the shader where the aim and the other kites are on the screen.
func _keep_clear(camera: Camera3D, rider: Kite) -> void:
	var view := camera.get_global_transform_interpolated().affine_inverse()
	var tall := tan(deg_to_rad(camera.fov * 0.5))
	var pose := rider.get_global_transform_interpolated()
	var clear := PackedVector3Array()
	# The bolt goes along the nose.
	var ahead: Vector3 = view * (pose.origin - pose.basis.z * 150.0)
	if ahead.z < -1.0:
		clear.append(Vector3(ahead.x / -ahead.z / tall, ahead.y / -ahead.z / tall, AIM_CLEAR))
	for other: Node3D in Game.world.kites():
		var at := view * other.get_global_transform_interpolated().origin
		if other != rider and at.z < -1.0 and clear.size() < CLEARS:
			clear.append(Vector3(at.x / -at.z / tall, at.y / -at.z / tall, KITE_CLEAR / -at.z / tall))
	_paint.set_shader_parameter(&"clears", clear.size())
	clear.resize(CLEARS)
	_paint.set_shader_parameter(&"clear", clear)


## Each of `shown`: the places from the kite backwards, how gold it is, how much of it is there (both 0 to 1).
static func show_lines(into: ImmediateMesh, shown: Array) -> void:
	into.clear_surfaces()
	shown = shown.filter(func(one: Array) -> bool: return (one[0] as PackedVector3Array).size() > 1)
	if shown.is_empty():
		return
	# One strip for all, because each point costs time twelve times over. Between two lines it is folded to nothing.
	into.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for k in shown.size():
		var one: Array = shown[k]
		# Far away nobody sees the corners.
		var line: PackedVector3Array = _rounded(one[0]) if one[2] >= 1.0 else one[0]
		var last := line.size() - 1
		var long := 0.0
		for i in last:
			long += line[i].distance_to(line[i + 1])
		into.surface_set_color(Color(one[1], one[2], 0.0))
		into.surface_set_uv2(Vector2(long, 0.0))
		var behind := 0.0
		for i in line.size():
			if i > 0:
				behind += line[i].distance_to(line[i - 1])
			into.surface_set_normal((line[mini(i + 1, last)] - line[maxi(i - 1, 0)]).normalized())
			into.surface_set_uv(Vector2(behind, -1.0))
			into.surface_add_vertex(line[i])
			if i == 0 and k > 0:
				into.surface_add_vertex(line[i])
			into.surface_set_uv(Vector2(behind, 1.0))
			into.surface_add_vertex(line[i])
		if k < shown.size() - 1:
			into.surface_add_vertex(line[last])
	into.surface_end()


## Two pieces for one, along a curve through all places: they lie 3.5 m apart, and corners would show.
static func _rounded(line: PackedVector3Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	var last := line.size() - 1
	for i in last:
		out.append(line[i])
		out.append(line[i].cubic_interpolate(line[i + 1], line[maxi(i - 1, 0)], line[mini(i + 2, last)], 0.5))
	out.append(line[last])
	return out
