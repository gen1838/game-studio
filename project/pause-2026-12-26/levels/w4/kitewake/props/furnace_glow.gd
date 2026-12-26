class_name FurnaceGlow
extends Node3D
## The fire's light on the stones of Ladle's furnace, one draw. Stands where the furnace stands and turned the same way.
## It is in the group "fires" and takes the same call as FireLook, `be(&"dying")`, so one order to the group moves both.
## The light draws back to the mouth as the flames sink, and is gone when the coals are cold. By props.

const MODEL := preload("res://props/furnace_glow.glb")
const SHADER := preload("res://props/furnace_glow.gdshader")
const FAR := 150.0

var state := &"burning"
var _paint := ShaderMaterial.new()
var _from := Vector2.ONE
var _now := Vector2.ONE
var _age := 0.0
var _takes := 0.0


func _init() -> void:
	add_to_group(&"fires")
	_paint.shader = SHADER
	var model := MODEL.instantiate()
	add_child(model)
	for shown: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		shown.material_override = _paint
		shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if str(shown.name).begins_with("far_"):
			shown.visibility_range_begin = FAR
			shown.visibility_range_end = 900.0
		else:
			shown.visibility_range_end = FAR
	set_process(false)


func _ready() -> void:
	_paint.set_shader_parameter(&"calm", 1.0 if Options.on("reduce_motion") else 0.0)


func be(next: StringName, seconds := -1.0) -> void:
	if not FireLook.STATES.has(next):
		push_error("FurnaceGlow: a fire cannot be \"%s\"" % next)
		return
	state = next
	_from = _now
	_age = 0.0
	_takes = FireLook.STATES[next][2] if seconds < 0.0 else seconds
	set_process(true)
	_process(0.0)


func _process(delta: float) -> void:
	_age += delta
	var share := 1.0 if _takes <= 0.0 else minf(_age / _takes, 1.0)
	var to := Vector2(FireLook.STATES[state][0], FireLook.STATES[state][1])
	# In step with FireLook: the flames go first, the coals follow slowly.
	_now = Vector2(lerpf(_from.x, to.x, smoothstep(0.0, 0.7, share)), lerpf(_from.y, to.y, smoothstep(0.2, 1.0, share)))
	var light := _now.x * 0.65 + _now.y * 0.35
	_paint.set_shader_parameter(&"light", light)
	visible = light > 0.01
	if share >= 1.0:
		set_process(false)
