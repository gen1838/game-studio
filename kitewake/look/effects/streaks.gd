class_name StreaksLook
extends Node3D
## Slip streaks: five tapered strokes from the wing tips and the middle, for half a second. One draw call a kite.

const SHADER := preload("res://look/effects/streaks.gdshader")
const PLACES := 16
## Places in use: a third of a second, so that the strokes end before they reach the camera.
const KEPT := 9

## {"kite", "age", "time", "path", "shown", "paint"}
var _running: Array[Dictionary] = []
var _shape: ArrayMesh


func _ready() -> void:
	var stroke := EffectShapes.stroke(14).surface_get_arrays(0)
	var points: PackedVector3Array = stroke[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = stroke[Mesh.ARRAY_TEX_UV]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for start: Vector2 in [Vector2(-2.5, 0.6), Vector2(2.5, 0.6), Vector2(-1.3, -0.1), Vector2(1.3, -0.1), Vector2(0.0, -0.5)]:
		for i in points.size():
			st.set_uv(uvs[i])
			st.set_uv2(start)
			st.add_vertex(points[i])
	_shape = st.commit()
	# Never seen. With it the way of drawing is there before the flight begins, see core/preparing.gd.
	_stroke(EffectShapes.paint(SHADER)).hide()


func start(kite: Node3D, time: float = 0.5) -> void:
	var paint := EffectShapes.paint(SHADER)
	_running.append({"kite": kite, "age": 0.0, "time": time, "path": PackedVector3Array(), "shown": _stroke(paint), "paint": paint, "wait": 0.0})


func _stroke(paint: ShaderMaterial) -> MeshInstance3D:
	var shown := MeshInstance3D.new()
	shown.mesh = _shape
	shown.material_override = paint
	shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shown.custom_aabb = AABB(Vector3.ONE * -9000.0, Vector3.ONE * 18000.0)
	add_child(shown)
	return shown


func clear() -> void:
	for run in _running:
		run["shown"].queue_free()
	_running.clear()


func _process(delta: float) -> void:
	for i in range(_running.size() - 1, -1, -1):
		var run := _running[i]
		var kite: Variant = run["kite"]
		run["age"] += delta
		run["wait"] -= delta
		var fade := 1.0 - clampf((float(run["age"]) - float(run["time"])) / 0.35, 0.0, 1.0)
		if fade <= 0.0 or not is_instance_valid(kite) or not (kite as Node3D).is_inside_tree():
			run["shown"].queue_free()
			_running.remove_at(i)
			continue
		var at := (kite as Node3D).get_global_transform_interpolated()
		var path: PackedVector3Array = run["path"]
		# The newest place is first and moves with the kite; a new one is kept every 40 ms.
		if path.is_empty() or (run["wait"] <= 0.0 and run["age"] <= run["time"]):
			run["wait"] = 0.04
			path.insert(0, at.origin)
			if path.size() > KEPT:
				path.resize(KEPT)
		elif run["age"] <= run["time"]:
			path[0] = at.origin
		run["path"] = path
		var full := path.duplicate()
		full.resize(PLACES)
		for k in range(path.size(), PLACES):
			full[k] = path[path.size() - 1]
		var paint: ShaderMaterial = run["paint"]
		paint.set_shader_parameter(&"path", full)
		paint.set_shader_parameter(&"used", float(path.size()))
		paint.set_shader_parameter(&"fade", fade)
		if run["age"] <= run["time"]:
			paint.set_shader_parameter(&"across", at.basis.x)
			paint.set_shader_parameter(&"up", at.basis.y)
