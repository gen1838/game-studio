class_name SteamLook
extends RefCounted
## Steam in the anime look. From a copper pipe: small puffs with a beat, big, smaller, smallest, a rest.
## From a chimney: one soft curl that pinches off with the same kind of beat. Both lean over with the wind and end by
## breaking up. It says that somebody is home and never lifts a kite: short, white, lying down, no spiral, no gold.
##
##   add_child(SteamLook.at([[Vector3(0, 15, -1.5), 1.15, "chimney"], [Vector3(4, 8, 0), 1.6, "pipe"]], strength))
##
## Each vent: where steam leaves, its size (1 is a house), and "pipe" or "chimney", which it is without a word.
## `strength`: 0 to 1, how strong the springs are. Weak ones wait longer and puff smaller.
## Two draw calls at most for one call. Moved by the sky's game time: the same second gives the same picture.

const PUFF := preload("res://look/effects/steam_puff.gdshader")
const CURL := preload("res://look/effects/steam_curl.gdshader")
## Puffs in one beat, and cuts along a curl.
const BEAT := 3
const CUTS := 36
## The furthest a wisp of size 1 gets from its vent before it has gone, in metres along the ground, and how high.
const DRIFT := 12.0
const RISE := 5.0
## Nobody sees it beyond this many metres.
const SEEN := 700.0

static var _paints: Array[ShaderMaterial] = []


static func at(vents: Array, strength := 1.0) -> Node3D:
	var steam := Node3D.new()
	steam.name = "Steam"
	var pipes := vents.filter(func(vent: Array) -> bool: return vent.size() > 2 and vent[2] == "pipe")
	var chimneys := vents.filter(func(vent: Array) -> bool: return vent.size() < 3 or vent[2] != "pipe")
	for paint in _both():
		paint.set_shader_parameter(&"strength", clampf(strength, 0.0, 1.0))
	if not pipes.is_empty():
		steam.add_child(_crowd(_card(), pipes, BEAT, _paints[0]))
	if not chimneys.is_empty():
		steam.add_child(_crowd(_band(), chimneys, 1, _paints[1]))
	return steam


## With "Less motion" steam hangs almost still over its vent, slower and without the sway. It is there all the same.
static func be_calm(calm: bool) -> void:
	for paint in _both():
		paint.set_shader_parameter(&"calm", 1.0 if calm else 0.0)


static func _both() -> Array[ShaderMaterial]:
	if _paints.is_empty():
		_paints = [EffectShapes.paint(PUFF), EffectShapes.paint(CURL)]
	return _paints


static func _crowd(shape: Mesh, vents: Array, each: int, paint: ShaderMaterial) -> MultiMeshInstance3D:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.mesh = shape
	many.instance_count = vents.size() * each
	var room := AABB(vents[0][0], Vector3.ZERO)
	for i in vents.size():
		var place: Vector3 = vents[i][0]
		var size := float(vents[i][1])
		room = room.merge(AABB(place, Vector3.ZERO).grow(size * RISE + DRIFT))
		# Chosen by the place, so that no two neighbours beat together and nothing changes from run to run.
		var own := fposmod(place.x * 0.137 + place.z * 0.291 + place.y * 0.053, 1.0)
		for k in each:
			many.set_instance_transform(i * each + k, Transform3D(Basis.from_scale(Vector3.ONE * size), place))
			many.set_instance_custom_data(i * each + k, Color(own, k / 4.0, fposmod(own * 7.31, 1.0), fposmod(own * 3.77 + 0.4, 1.0)))
	var shown := MultiMeshInstance3D.new()
	shown.multimesh = many
	shown.material_override = paint
	shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shown.custom_aabb = room
	shown.visibility_range_end = SEEN + room.size.length() * 0.5
	return shown


static func _card() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		st.set_uv(corner)
		st.add_vertex(Vector3(corner.x, corner.y, 0))
	return st.commit()


## UV.x: how far along, 0 at the chimney. UV.y: -1 and 1, the two sides.
static func _band() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in CUTS:
		var a := float(i) / CUTS
		var b := float(i + 1) / CUTS
		for corner: Vector2 in [Vector2(a, -1), Vector2(a, 1), Vector2(b, -1), Vector2(a, 1), Vector2(b, 1), Vector2(b, -1)]:
			st.set_uv(corner)
			st.add_vertex(Vector3(corner.y, corner.x, 0))
	return st.commit()
