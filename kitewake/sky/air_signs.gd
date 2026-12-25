class_name AirSigns
extends MultiMeshInstance3D
## What shows moving air: seeds rising in a spiral, leaves torn off an island falling, snow and rain round the
## camera. The shader moves them with game time, so a replay looks the same. One draw call each.

enum { RISING, FALLING, ROUND_CAMERA }


static func warm(at: Vector3, radius: float, height: float, lift: float, count: int) -> AirSigns:
	var signs := _make(RISING, count, Vector3(radius, height, radius), Vector3(0.0, lift, 0.0), Vector2(4.6, 0.95), "#ffd873", "#fffbea")
	signs.position = at
	return signs


static func sinking(at: Vector3, box: Vector3, fall: float) -> AirSigns:
	var signs := _make(FALLING, clampi(int(box.x * box.y * box.z / 40000.0), 260, 1100), box, Vector3(2.0, fall, 0.0), Vector2(1.7, 1.0), "#c0571d", "#7a4a1a")
	signs.position = at
	return signs


static func snow() -> AirSigns:
	return _make(ROUND_CAMERA, 4200, Vector3(70.0, 50.0, 70.0), Vector3(9.0, -5.0, 2.0), Vector2(0.12, 0.09), "#ffffff", "#e6eefc")


static func rain() -> AirSigns:
	return _make(ROUND_CAMERA, 2200, Vector3(60.0, 44.0, 60.0), Vector3(12.0, -30.0, 3.0), Vector2(1.5, 0.025), "#c9d8ea", "#a9bdd8")


static func _make(mode: int, count: int, size: Vector3, flow: Vector3, sheet: Vector2, colour_a: String, colour_b: String) -> AirSigns:
	var signs := AirSigns.new()
	var many := MultiMesh.new()
	var quad := QuadMesh.new()
	quad.subdivide_width = 1
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = quad
	many.instance_count = count
	for i in count:
		many.set_instance_transform(i, Transform3D.IDENTITY)
	var paint := SkyLight.paint("air").duplicate() as ShaderMaterial
	var values := {"mode": mode, "size": size, "flow": flow, "sheet": sheet, "col_a": Color.html(colour_a), "col_b": Color.html(colour_b)}
	for called: String in values:
		paint.set_shader_parameter(called, values[called])
	signs.multimesh = many
	signs.material_override = paint
	signs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	signs.custom_aabb = AABB(-size * 1.6, size * 3.2) if mode != ROUND_CAMERA else AABB(Vector3.ONE * -9e4, Vector3.ONE * 18e4)
	return signs
