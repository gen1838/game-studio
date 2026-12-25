extends MeshInstance3D
## A simple picture of the wakes: two pale lines behind every other kite, in the middle of the lift. The line
## you ride turns gold. A stand-in until look/effects/ shows it well; Wake.line gives the same places there.

const PALE := Color(1.0, 1.0, 1.0, 0.75)
const GOLD := Color(1.0, 0.80, 0.30, 1.0)
const INK := Color(0.14, 0.22, 0.38, 0.45)
## Metres from the eye at which the lines have faded.
const SEEN := 180.0

var _lines := ImmediateMesh.new()


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3.ONE * -9000.0, Vector3.ONE * 18000.0)
	mesh = _lines
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.vertex_color_use_as_albedo = true
	material_override = paint


func _process(_delta: float) -> void:
	_lines.clear_surfaces()
	var camera := get_viewport().get_camera_3d()
	var rider := get_parent() as Kite
	if camera == null or rider == null or Game.world == null or not Wake.blows(Game.world.flight):
		return
	global_transform = Transform3D.IDENTITY
	var eye := camera.get_global_transform_interpolated().origin
	var at := rider.get_global_transform_interpolated().origin
	var points := PackedVector3Array()
	var colours := PackedColorArray()
	for other: Node3D in Game.world.kites():
		if other == rider or not other is Kite or not (other as Kite).leaves_wake():
			continue
		var from := other.get_global_transform_interpolated().origin
		var fade := clampf((SEEN - eye.distance_to(from)) / SEEN * 2.0, 0.0, 1.0)
		# What he leaves is behind him, so with him behind the eye there is nothing to see.
		if fade <= 0.0 or camera.is_position_behind(from):
			continue
		var place := (other as Kite).wake.beside(at, rider.wake_reach())
		for side: float in [-1.0, 1.0]:
			var ridden := rider.model.wake > 0.0 and place.is_finite() and signf(place.x) == side
			var line := (other as Kite).wake.line(side, rider.wake_reach(), from)
			_stroke(points, colours, line, eye, 0.42, INK, fade)
			_stroke(points, colours, line, eye, 0.22, GOLD if ridden else PALE, fade)
	if points.is_empty():
		return
	_lines.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in points.size():
		_lines.surface_set_color(colours[i])
		_lines.surface_add_vertex(points[i])
	_lines.surface_end()


## A band that faces the eye and is pointed at both ends.
func _stroke(points: PackedVector3Array, colours: PackedColorArray, line: PackedVector3Array, eye: Vector3, wide: float, colour: Color, fade: float) -> void:
	var last := line.size() - 1
	if last < 1:
		return
	var left := PackedVector3Array()
	var right := PackedVector3Array()
	for i in line.size():
		var way := line[mini(i + 1, last)] - line[maxi(i - 1, 0)]
		var across := way.cross(line[i] - eye).normalized() * wide * 0.5 * sin(PI * clampf(float(i) / last, 0.04, 0.96))
		left.append(line[i] - across)
		right.append(line[i] + across)
	var paint := Color(colour, colour.a * fade)
	for i in last:
		for corner: Vector3 in [left[i], right[i], left[i + 1], right[i], right[i + 1], left[i + 1]]:
			points.append(corner)
			colours.append(paint)
