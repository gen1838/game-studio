class_name SteamLook
extends RefCounted
## Steam in the anime look. Each plume stands on its vent with a fat white stem, goes over into a chain of rounded puffs
## that lean with the wind, and ends in small curls. A copper pipe breathes, three puffs and a rest, and has about twice the
## steam of a chimney, so that a machine is found by it. It never lifts a kite: white, lying over, no spiral, no gold.
##
##   add_child(SteamLook.at([[Vector3(0, 15, -1.5), 1.15, "chimney"], [Vector3(4, 8, 0), 1.6, "pipe"]], strength))
##
## Each vent: the middle of its mouth, its size (1 is a house), and "pipe" or "chimney", which it is without a word.
## `strength`: 0 to 1, how strong the springs are. Weak ones puff smaller and more slowly. Each call may have its own.
## One draw call for one call. Moved by the sky's game time: the same second gives the same picture.

const PLUME := preload("res://look/effects/steam_plume.gdshader")
## The furthest steam gets from its vent before it has gone, in metres along the wind, and how high at size 1.
const DRIFT := 19.0
const RISE := 15.0
## Nobody sees it beyond this many metres.
const SEEN := 900.0

static var _paint: ShaderMaterial = null


static func at(vents: Array, strength := 1.0) -> Node3D:
	var steam := Node3D.new()
	steam.name = "Steam"
	if not vents.is_empty():
		steam.add_child(_crowd(vents, clampf(strength, 0.0, 1.0)))
	return steam


## With "Less motion" steam rises slowly and almost straight over its vent. It is there all the same.
static func be_calm(calm: bool) -> void:
	_one().set_shader_parameter(&"calm", 1.0 if calm else 0.0)


static func _one() -> ShaderMaterial:
	if _paint == null:
		_paint = EffectShapes.paint(PLUME)
	return _paint


static func _crowd(vents: Array, strength: float) -> MultiMeshInstance3D:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.mesh = EffectShapes.card()
	many.instance_count = vents.size()
	var room := AABB(vents[0][0], Vector3.ZERO)
	for i in vents.size():
		var place: Vector3 = vents[i][0]
		var size := float(vents[i][1])
		room = room.merge(AABB(place, Vector3.ZERO).grow(size * RISE + DRIFT))
		# Chosen by the place, so that no two neighbours beat together and nothing changes from run to run.
		var own := fposmod(place.x * 0.137 + place.z * 0.291 + place.y * 0.053, 1.0)
		var pipe := 1.0 if vents[i].size() > 2 and vents[i][2] == "pipe" else 0.0
		many.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * size), place))
		# Strength goes with the vent and not into the shared paint, because each island has springs of its own.
		many.set_instance_custom_data(i, Color(own, strength, fposmod(own * 7.31, 1.0), pipe))
	var shown := MultiMeshInstance3D.new()
	shown.multimesh = many
	shown.material_override = _one()
	shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shown.custom_aabb = room
	shown.visibility_range_end = SEEN + room.size.length() * 0.5
	return shown
