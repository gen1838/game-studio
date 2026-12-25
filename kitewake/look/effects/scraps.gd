class_name ScrapsLook
extends Node3D
## Bursts of torn cloth where a bolt hits. Six at once at most, one draw call each.

const SHADER := preload("res://look/effects/scraps.gdshader")
const BURSTS := 6
const LIFE := 1.7

var _bursts: Array[MultiMeshInstance3D] = []
var _ages: Array[float] = []
var _next := 0


func _ready() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p: Vector3 in [Vector3(-1, 0, -0.6), Vector3(0.9, 0.1, -0.8), Vector3(-0.7, 0.15, 0.7), Vector3(0.9, 0.1, -0.8), Vector3(0.5, -0.1, 0.4), Vector3(-0.7, 0.15, 0.7)]:
		st.set_uv2(Vector2.ZERO)
		st.add_vertex(p)
	for part: float in [2.0, 1.0]:
		for i in 7:
			var angle := TAU * i / 7.0 + 0.2
			var reach := 1.0 if i % 2 == 0 else 0.72
			st.set_uv2(Vector2(part, 0))
			for p: Vector3 in [Vector3(cos(angle - 0.45), sin(angle - 0.45), 0) * 0.34, Vector3(cos(angle), sin(angle), 0) * reach, Vector3(cos(angle + 0.45), sin(angle + 0.45), 0) * 0.34]:
				st.add_vertex(p)
			for p: Vector3 in [Vector3.ZERO, Vector3(cos(angle - 0.45), sin(angle - 0.45), 0) * 0.34, Vector3(cos(angle + 0.45), sin(angle + 0.45), 0) * 0.34]:
				st.add_vertex(p)
	var shape := st.commit()
	var chance := RandomNumberGenerator.new()
	chance.seed = 21
	for i in BURSTS:
		var burst := EffectShapes.crowd(shape, 15, EffectShapes.paint(SHADER), chance)
		burst.custom_aabb = AABB(Vector3.ONE * -80.0, Vector3.ONE * 160.0)
		burst.visible = false
		add_child(burst)
		_bursts.append(burst)
		_ages.append(LIFE)


## `carried`: velocity of the kite that was hit.
func burst(at: Vector3, carried: Vector3, cloth_a: Color = Color("f2e0bd"), cloth_b: Color = Color("c26640")) -> void:
	var shown := _bursts[_next]
	_ages[_next] = 0.0
	_next = (_next + 1) % BURSTS
	shown.global_position = at
	shown.visible = true
	var paint := shown.material_override as ShaderMaterial
	paint.set_shader_parameter(&"carried", carried)
	paint.set_shader_parameter(&"cloth_a", cloth_a)
	paint.set_shader_parameter(&"cloth_b", cloth_b)
	paint.set_shader_parameter(&"age", 0.0)


func _process(delta: float) -> void:
	for i in BURSTS:
		if _bursts[i].visible:
			_ages[i] += delta
			_bursts[i].visible = _ages[i] < LIFE
			(_bursts[i].material_override as ShaderMaterial).set_shader_parameter(&"age", _ages[i])
