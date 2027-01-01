class_name HighMistLook
extends Node3D
## The signs of the high cloud in flight 26, close below it. One draw, none while you are far below.
## Mist: swathes that begin 15 metres below the underside and get thicker upwards, until the white itself takes over. They
## tell by height alone how near the ceiling is, also while it stands still.
##
##   var signs := HighMistLook.new()      add_child(signs)
##   signs.follow(under())                every frame, from SkyHighCloud
##
## White and grey like cloud, broad and soft: never like the slim slate strokes of sinking air.

const SHADER := preload("res://look/effects/high_mist.gdshader")
## Metres below the underside at which the mist begins. The same number as in the shader.
const BELOW := 15.0
const MIST_BOX := Vector3(150.0, 40.0, 150.0)

var _mist := _make(170, MIST_BOX)


func _ready() -> void:
	add_child(_mist)


## `underside`: its height in metres as the rules count it.
func follow(underside: float) -> void:
	var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
	if camera == null:
		return
	var below := underside - camera.global_position.y
	_mist.visible = below < BELOW + MIST_BOX.y * 0.5 and below > -12.0
	if _mist.visible:
		var paint := _mist.material_override as ShaderMaterial
		paint.set_shader_parameter(&"underside", underside)
		paint.set_shader_parameter(&"calm", 1.0 if Options.on("reduce_motion") else 0.0)


static func _make(count: int, box: Vector3) -> MultiMeshInstance3D:
	var paint := EffectShapes.paint(SHADER)
	paint.set_shader_parameter(&"size", box)
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.mesh = EffectShapes.card()
	many.instance_count = count
	for i in count:
		# Spread evenly and not by chance, which would leave holes.
		var n := i + 0.5
		many.set_instance_transform(i, Transform3D.IDENTITY)
		many.set_instance_custom_data(i, Color(fposmod(n * 0.8192, 1.0), fposmod(n * 0.6710, 1.0), fposmod(n * 0.5497, 1.0), n / count))
	var made := MultiMeshInstance3D.new()
	made.multimesh = many
	made.material_override = paint
	made.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	made.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	made.custom_aabb = AABB(Vector3.ONE * -9e4, Vector3.ONE * 18e4)
	made.visible = false
	return made
