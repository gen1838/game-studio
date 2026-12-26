class_name EffectShapes
extends RefCounted
## Small shared shapes and the crowd they are drawn in. All wind is drawn as tapered strokes.


## A flat stroke along Z from 0 to 1, one wide, thick in the middle, pointed at both ends. UV.x is its length.
static func stroke(cuts: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in cuts:
		var a := float(i) / cuts
		var b := float(i + 1) / cuts
		for corner: Vector2 in [Vector2(a, -1), Vector2(a, 1), Vector2(b, -1), Vector2(a, 1), Vector2(b, 1), Vector2(b, -1)]:
			st.set_uv(Vector2(corner.x, corner.y))
			st.add_vertex(Vector3(corner.y * 0.5 * pow(sin(PI * clampf(corner.x, 0.0, 1.0)), 0.7), 0.0, corner.x))
	return st.commit()


## UV.x: 1 light part, 0 dark part. Crowds without colours of their own lose COLOR in this renderer.
static func seed_shape() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 7:
		var angle := TAU * i / 7.0
		var out := Vector3(cos(angle), 0.45, sin(angle))
		var side := Vector3(-sin(angle), 0.0, cos(angle)) * 0.2
		st.set_uv(Vector2(1, 0))
		for p: Vector3 in [Vector3.ZERO, out - side, out + side]:
			st.add_vertex(p)
	st.set_uv(Vector2(0, 0))
	for p: Vector3 in [Vector3(-0.05, 0, 0), Vector3(0.05, 0, 0), Vector3(0.12, -1.0, 0), Vector3(0, 0, -0.05), Vector3(0, 0, 0.05), Vector3(0, -1.0, 0.12)]:
		st.add_vertex(p)
	return st.commit()


## A leaf, folded along its middle.
static func leaf_shape() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [-1.0, 1.0]:
		st.set_uv(Vector2(1.0 if side > 0.0 else 0.0, 0))
		for p: Vector3 in [Vector3(0, 0, -1.0), Vector3(0.55 * side, 0.25, 0.0), Vector3(0, 0, 0.8), Vector3(0, 0, 0.8), Vector3(0.04 * side, 0.0, 0.8), Vector3(0.04 * side, 0.1, 1.35)]:
			st.add_vertex(p)
	return st.commit()


## A square for shaders that draw their shape themselves. UV goes from -1 to 1.
static func card() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		st.set_uv(corner)
		st.add_vertex(Vector3(corner.x, corner.y, 0))
	return st.commit()


## Many copies in one draw call. Each gets four random numbers in INSTANCE_CUSTOM.
static func crowd(shape: Mesh, count: int, paint: ShaderMaterial, chance: RandomNumberGenerator) -> MultiMeshInstance3D:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.mesh = shape
	many.instance_count = count
	for i in count:
		many.set_instance_transform(i, Transform3D.IDENTITY)
		many.set_instance_custom_data(i, Color(chance.randf(), chance.randf(), chance.randf(), chance.randf()))
	var shown := MultiMeshInstance3D.new()
	shown.multimesh = many
	shown.material_override = paint
	shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shown.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	return shown


static func paint(shader: Shader) -> ShaderMaterial:
	var made := ShaderMaterial.new()
	made.shader = shader
	return made
