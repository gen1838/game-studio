class_name BoltsLook
extends Node3D
## All bolts in the air, in one draw call. Bolts fly straight, so a start, a speed and a clock are enough.

const SHADER := preload("res://look/effects/bolt.gdshader")
const MOST := 96

## {"at": start, "speed": velocity, "age", "hostile", "by"}
var _flying: Array[Dictionary] = []
var _many: MultiMesh


func _ready() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		st.set_uv(corner)
		st.set_uv2(Vector2(1, 0))
		st.add_vertex(Vector3(corner.x, corner.y, 0))
	for side: Vector3 in [Vector3.RIGHT, Vector3.UP]:
		for p: Vector3 in [side, -side, Vector3(0, 0, 1)]:
			st.set_uv(Vector2.ZERO)
			st.set_uv2(Vector2.ZERO)
			st.add_vertex(p)
	var shown := EffectShapes.crowd(st.commit(), MOST, EffectShapes.paint(SHADER), RandomNumberGenerator.new())
	shown.custom_aabb = AABB(Vector3.ONE * -9000.0, Vector3.ONE * 18000.0)
	_many = shown.multimesh
	_many.visible_instance_count = 0
	add_child(shown)


func fire(at: Vector3, velocity: Vector3, hostile: bool, by: Object = null, life: float = 1.9) -> void:
	if _flying.size() >= MOST:
		_flying.pop_front()
	_flying.append({"at": at, "speed": velocity, "age": 0.0, "hostile": hostile, "by": by, "life": life})


## The nearest bolt to a hit stops there.
func stop(at: Vector3, by: Object = null) -> void:
	var best := -1
	var nearest := 15.0
	for i in _flying.size():
		var bolt := _flying[i]
		var away := (bolt["at"] as Vector3 + bolt["speed"] as Vector3 * float(bolt["age"])).distance_to(at)
		if away < nearest and (by == null or bolt["by"] == by):
			nearest = away
			best = i
	if best >= 0:
		_flying.remove_at(best)


func clear() -> void:
	_flying.clear()


func _process(delta: float) -> void:
	for i in range(_flying.size() - 1, -1, -1):
		_flying[i]["age"] += delta
		if _flying[i]["age"] > _flying[i]["life"]:
			_flying.remove_at(i)
	_many.visible_instance_count = _flying.size()
	for i in _flying.size():
		var bolt := _flying[i]
		var speed: Vector3 = bolt["speed"]
		var up := Vector3.UP if absf(speed.normalized().y) < 0.98 else Vector3.RIGHT
		_many.set_instance_transform(i, Transform3D(Basis.looking_at(speed, up), bolt["at"] + speed * float(bolt["age"])))
		var left := float(bolt["life"]) - float(bolt["age"])
		_many.set_instance_custom_data(i, Color(1.0 if bolt["hostile"] else 0.0, clampf(left / 0.25, 0.0, 1.0) * clampf(float(bolt["age"]) / 0.03, 0.3, 1.0), 0, 0))
