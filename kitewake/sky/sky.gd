class_name WorldSky
extends Node3D
## The world of one flight, built from its file and flights/map.json: islands, light, weather, cloud and
## moving air. core/world.gd makes it, calls `setup(flight)` and asks `sample_air` through Air.sample().

## Seeds in a column when the flight's file does not say how many.
const SEEDS := 300
## A column that reaches this high above the sea has a small flat cloud over it, this far above its top.
const CAP_FROM := 250.0
const CAP_ABOVE := 45.0
const CAP_SIZE := [84.0, 26.0, 60.0]
## Seconds in which the signs of an air appear or go, when a flight turns it on or off.
const TURN := 1.5

## True: draw also without a window, for checks.
static var always_visible := false

var map: LaneMap = null
var light: SkyLight = null

var _air: Array = []
## By the name of an air: the small cloud over it, whether it is on, how much of its signs is there, and those signs.
var _caps: Dictionary[String, Dictionary] = {}
var _on: Dictionary[String, bool] = {}
var _there: Dictionary[String, float] = {}
var _signs: Dictionary[String, Node3D] = {}
var _paints: Dictionary[String, Array] = {}
var _sea := 0.0
var _sight := 25.0


func setup(flight: Dictionary) -> void:
	map = LaneMap.new(flight)
	_air = map.air()
	_sea = flight.get("sea_level", 0.0)
	_sight = Rules.num("sky.cloud_sight")
	var seen := always_visible or DisplayServer.get_name() != "headless"
	if seen:
		var weather: Dictionary = flight.get("weather", {})
		light = SkyLight.new()
		add_child(light)
		light.set_hour(flight.get("time_of_day", 9.0), weather.get("grey", 0.0))
		light.set_sea(_sea)
		light.set_falling(weather.get("falling", ""))
		_far_clouds(flight)
	for i in _air.size():
		var air: Dictionary = _air[i]
		_on[air["id"]] = true
		if air["kind"] == "warm" and int(air.get("seeds", SEEDS)) >= SEEDS and air["top"] - _sea >= CAP_FROM:
			_caps[air["id"]] = {"kind": "cloud", "at": [air["at"][0], air["top"] + CAP_ABOVE, air["at"][1]], "size": CAP_SIZE}
		if seen:
			_show_signs(air, i)
	var islands := map.islands()
	for id: String in islands:
		add_child(SkyIsland.make(id, islands[id], seen))
	set_process(seen)


func sample_air(at: Vector3, out: Air) -> void:
	for air: Dictionary in _air:
		var amount := LaneMap.amount(air, at)
		if amount <= 0.0:
			continue
		if air["kind"] == "cloud":
			out.cloud = maxf(out.cloud, amount)
		else:
			out.lift += LaneMap.lift(air) * amount
	for id: String in _caps:
		if _on[id]:
			out.cloud = maxf(out.cloud, LaneMap.amount(_caps[id], at))
	out.cloud = maxf(out.cloud, smoothstep(_sea + 2.0, _sea - 6.0, at.y))
	# Nobody climbs out over the top of the world.
	var ceiling := Rules.num("sky.ceiling")
	if at.y > ceiling:
		out.lift -= Rules.num("sky.ceiling_sink") * smoothstep(ceiling, ceiling + 15.0, at.y)


## Air that begins or ends during a flight. The runner turns its entry in `map`, which is what sample_air
## asks; this does the same for the small cloud over it and for all that is seen, which comes and goes softly.
func show_air(id: String, on: bool) -> void:
	if not _on.has(id):
		push_error("WorldSky: this flight has no air called \"%s\"" % id)
		return
	_on[id] = on
	if _signs.has(id) and Game.seconds() < 0.1: # a start or a restart, not a change
		_there[id] = 1.0 if on else 0.0
		_fade(id)


func _fade(id: String) -> void:
	_signs[id].visible = _there[id] > 0.0
	for paint: ShaderMaterial in _paints[id]:
		paint.set_shader_parameter("there", _there[id])


func _process(delta: float) -> void:
	SkyLight.tell(&"kw_time", Game.seconds())
	for id: String in _signs:
		var wanted := 1.0 if _on[id] else 0.0
		if _there[id] != wanted:
			_there[id] = move_toward(_there[id], wanted, delta / TURN)
			_fade(id)
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var eye := camera.get_global_transform_interpolated().origin
	light.follow(eye)
	var here := Air.new()
	sample_air(eye, here)
	var clear := 8.0
	var player: Node3D = Game.world.player if Game.world != null else null
	if is_instance_valid(player):
		var kite := player.get_global_transform_interpolated().origin
		if kite.distance_to(eye) < 60.0:
			# The whole kite stays clear, and what the rules say at the kite is what the player sees.
			clear = kite.distance_to(eye) + 5.0
			var there := Air.new()
			sample_air(kite, there)
			here.cloud = (here.cloud + there.cloud) * 0.5
	light.set_inside_cloud(here.cloud, _sight, clear)


func _show_signs(air: Dictionary, number: int) -> void:
	var id: String = air["id"]
	var at: Array = air["at"]
	var signs := Node3D.new()
	signs.name = id
	add_child(signs)
	match air["kind"]:
		"warm":
			var top: float = air["top"]
			var count := int(air.get("seeds", SEEDS))
			if count > 0:
				signs.add_child(AirSigns.warm(Vector3(at[0], _sea, at[1]), LaneMap.warm_radius(air), top - _sea, LaneMap.lift(air), count))
			if _caps.has(id):
				SkyCloud.put(signs, 3, Transform3D(Basis.from_scale(Vector3(0.8, 0.55, 1.0)), LaneMap.point(_caps[id]["at"])), false, id)
		"sink":
			signs.add_child(AirSigns.sinking(LaneMap.point(at), LaneMap.point(air["size"]), -LaneMap.lift(air)))
		"cloud":
			SkyCloud.bank(signs, number + 1, LaneMap.point(at), LaneMap.point(air["size"]), id)
	_signs[id] = signs
	_paints[id] = []
	for node: GeometryInstance3D in signs.find_children("*", "GeometryInstance3D", true, false):
		if node.material_override not in _paints[id]:
			_paints[id].append(node.material_override)
	_there[id] = 1.0
	_fade(id)


## Great heaps far to both sides of the lane give the eye something to measure distance with. They stay out
## of reach, so that no cloud a player can enter is without its rules.
func _far_clouds(flight: Dictionary) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = str(flight.get("title", "sky")).hash()
	for i in 16:
		var side := -1.0 if i % 2 == 0 else 1.0
		var big := chance.randf_range(1.6, 3.4)
		var at := Vector3(side * chance.randf_range(1100.0, 3200.0), _sea - 22.0 * big, lerpf(-2600.0, 5200.0, (i + chance.randf()) / 16.0))
		SkyCloud.put(self, chance.randi() % 3, Transform3D(Basis(Vector3.UP, chance.randf() * TAU).scaled(Vector3(big, big * chance.randf_range(0.8, 1.5), big)), at), true)
	for i in 5: # across both ends of the lane
		var big := chance.randf_range(2.4, 4.0)
		SkyCloud.put(self, i % 3, Transform3D(Basis(Vector3.UP, chance.randf_range(-0.4, 0.4)).scaled(Vector3(big, big, big)), Vector3(-1600.0 + i * 800.0, _sea - 24.0 * big, -2900.0 - chance.randf() * 900.0)), true)
