class_name SmallLight
extends MeshInstance3D
## The small lamp that hangs under a kite, so that one can follow it at dusk: Vesna in flight 17.
## Warm white, neither gold (lift) nor red (danger). It burns steadily and lights nothing up. One draw call.
## A kite gets one by `kite.set_meta(&"light", true)`; look/effects/effects.gd does the rest.

const SHADER := preload("res://look/effects/small_light.gdshader")
## Where it hangs: below the bar, a little behind.
const HANGS := Vector3(0.0, -1.55, 0.55)

static var _paint: ShaderMaterial = null


func _init() -> void:
	if _paint == null:
		_paint = EffectShapes.paint(SHADER)
		_paint.render_priority = 3 # after the lines of kites
	var card := QuadMesh.new()
	card.size = Vector2(2.0, 2.0)
	mesh = card
	material_override = _paint
	top_level = true
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	custom_aabb = AABB(Vector3.ONE * -12.0, Vector3.ONE * 24.0)
	visible = false


func follow(kite: Node3D) -> void:
	visible = kite.is_visible_in_tree()
	global_transform = Transform3D(Basis.IDENTITY, kite.get_global_transform_interpolated() * HANGS)
