class_name KwAir
extends MultiMeshInstance3D
# Signs of moving air. They run on game time (KwSky.set_time), so a replay looks the same. One draw call each.
#   KwAir.warm(at, radius, height)   seeds climb in a spiral; hang a small flat cloud on top with KwCloud.put
#   KwAir.sink(at, box)              leaves torn off an island fall down its sheltered side
#   KwAir.snow(strength) / rain(strength)   follows the camera
static func _make(mode: int, n: int, size: Vector3, flow: Vector3, sheet: Vector2, a: String, b: String) -> KwAir:
	var i := KwAir.new(); var m := MultiMesh.new(); var q := QuadMesh.new(); q.subdivide_width = 1; m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = q; m.instance_count = n
	for j in n: m.set_instance_transform(j, Transform3D.IDENTITY)
	var s := ShaderMaterial.new(); s.shader = load("res://air.gdshader")
	for e in [["mode", mode], ["size", size], ["flow", flow], ["sheet", sheet], ["col_a", Color.html(a)], ["col_b", Color.html(b)]]: s.set_shader_parameter(e[0], e[1])
	i.multimesh = m; i.material_override = s; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	i.custom_aabb = AABB(-size * 1.6, size * 3.2) if mode < 2 else AABB(Vector3.ONE * -9e4, Vector3.ONE * 18e4); return i
static func warm(at: Vector3, radius := 60.0, height := 250.0, lift := 8.0) -> KwAir:
	var i := _make(0, 420, Vector3(radius, height, radius), Vector3(0, lift, 0), Vector2(4.6, 0.95), "#ffd873", "#fffbea"); i.position = at; return i
static func sink(at: Vector3, box: Vector3, fall := 6.0) -> KwAir:
	var i := _make(1, 260, box, Vector3(2.0, fall, 0), Vector2(3.2, 1.9), "#c0571d", "#7a4a1a"); i.position = at; return i
static func snow(strength := 1.0) -> KwAir: return _make(2, int(4200 * strength), Vector3(70, 50, 70), Vector3(9, -5, 2), Vector2(0.12, 0.09), "#ffffff", "#e6eefc")
static func rain(strength := 1.0) -> KwAir: return _make(2, int(2200 * strength), Vector3(60, 44, 60), Vector3(12, -30, 3), Vector2(1.5, 0.025), "#c9d8ea", "#a9bdd8")
