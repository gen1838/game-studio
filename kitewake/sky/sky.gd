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
## Seconds in which the spot under the feet darkens at touch-down.
const TOUCH := 0.2
## Seconds of flight in which the light moves to another hour.
const HOUR_TURN := 20.0

## True: draw also without a window, for checks.
static var always_visible := false

var map: LaneMap = null
var light: SkyLight = null
## The ceiling of cloud that comes down in flight 26, or null.
var high: SkyHighCloud = null

var _air: Array = []
## The light moves from one hour to another, starting at a second of the flight.
var _hour_from := 9.0
var _hour_way := 0.0
var _hour_start := 0.0
var _grey := 0.0
## By the name of an air: the small cloud over it, whether it is on, how much of its signs is there, and those signs.
var _caps: Dictionary[String, Dictionary] = {}
var _on: Dictionary[String, bool] = {}
var _there: Dictionary[String, float] = {}
var _stands := Vector2.ZERO
## Clear rooms inside clouds: [the cloud without its hole, middle, half the size].
var _rooms: Array[Array] = []
var _signs: Dictionary[String, Node3D] = {}
var _paints: Dictionary[String, Array] = {}
## The slim banks of this flight, see SkyCloud.
var _slim: Array[Dictionary] = []
var _sea := 0.0
var _sight := 25.0
var _shape_sight := 60.0


func setup(flight: Dictionary) -> void:
	map = LaneMap.new(flight)
	_air = map.air()
	_sea = flight.get("sea_level", 0.0)
	_sight = Rules.num("sky.cloud_sight")
	_shape_sight = Rules.num("cloud.shape_sight")
	var seen := always_visible or DisplayServer.get_name() != "headless"
	var weather: Dictionary = flight.get("weather", {})
	_grey = weather.get("grey", 0.0)
	light = SkyLight.new()
	add_child(light)
	if seen:
		light.dress()
		SkyLight.tell(&"kite_size", KiteMesh.SIZE)
		light.set_sea(_sea)
		light.set_falling(weather.get("falling", ""))
		_far_clouds(flight)
	if flight.has("high_cloud"):
		high = SkyHighCloud.new(flight["high_cloud"], _sea)
		_grey = high.grey()
		add_child(high)
		if seen:
			high.dress(light.sheet())
	_hour_from = flight.get("time_of_day", 9.0)
	light.set_hour(_hour_from, _grey)
	for i in _air.size():
		var air: Dictionary = _air[i]
		if SkyCloud.slim(air):
			_slim.append(air)
			light.clean = true
		_on[air["id"]] = true
		if air.has("hole"):
			var whole := air.duplicate()
			whole.erase("hole")
			_rooms.append([whole, LaneMap.point(air["hole"]["at"]), LaneMap.point(air["hole"]["size"]) * 0.5])
		if air["kind"] == "warm" and int(air.get("seeds", SEEDS)) >= SEEDS and air["top"] - _sea >= CAP_FROM:
			_caps[air["id"]] = {"kind": "cloud", "at": [air["at"][0], air["top"] + CAP_ABOVE, air["at"][1]], "size": CAP_SIZE}
		if seen:
			_show_signs(air, i)
	var islands := map.islands()
	# Steam is cloud that has been through a rock. The higher the cloud, the cooler the springs (story, 2b). Where
	# the cloud takes an island before that, its machines stop then.
	var warm := _air.filter(func(air: Dictionary) -> bool: return air["kind"] in ["warm", "puff"])
	for id: String in islands:
		var steam := clampf(1.0 - _sea / float(islands[id].get("gone_at", 120.0)), 0.0, 1.0)
		add_child(SkyIsland.make(id, islands[id], seen, steam, warm))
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
	if high != null:
		out.cloud = maxf(out.cloud, high.white(at.y))
	# Nobody climbs out over the top of the world.
	var ceiling := Rules.num("sky.ceiling")
	if at.y > ceiling:
		out.lift -= Rules.num("sky.ceiling_sink") * smoothstep(ceiling, ceiling + 15.0, at.y)


## Moves the light to another hour by the shorter way round the clock, at once when a flight starts. It goes by
## the flight's own seconds and also without a window, because pilots ask where the sun stands.
func show_hour(hour: float) -> void:
	var now := hour_now()
	_hour_from = now
	_hour_way = wrapf(hour - now, -12.0, 12.0)
	_hour_start = Game.seconds()
	if _hour_start < 0.1:
		_hour_from = hour
		_hour_way = 0.0
		light.set_hour(hour, _grey)


## The high cloud comes down to its next height (0, 1, 2), or closes after the last one. See SkyHighCloud.
func lower_cloud(step: int) -> void:
	if high == null:
		push_error("WorldSky: this flight has no \"high_cloud\"")
		return
	high.lower(step)


func hour_now() -> float:
	return fposmod(_hour_from + _hour_way * clampf((Game.seconds() - _hour_start) / HOUR_TURN, 0.0, 1.0), 24.0)


func _physics_process(_delta: float) -> void:
	if high != null and high.turning():
		_grey = high.grey()
		light.set_hour(hour_now(), _grey)
	if _hour_way != 0.0:
		light.set_hour(hour_now(), _grey)
		if Game.seconds() - _hour_start >= HOUR_TURN:
			_hour_from = hour_now()
			_hour_way = 0.0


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
	if high != null:
		high.follow(eye)
	_throw_shadows(eye, delta)
	var here := Air.new()
	sample_air(eye, here)
	var clear := 8.0
	var player: Node3D = Game.world.player if Game.world != null else null
	if is_instance_valid(player):
		var wing := player.get_global_transform_interpolated()
		var kite := wing.origin
		if kite.distance_to(eye) < 60.0:
			# The whole kite stays clear, and what the rules say at the kite is what the player sees.
			clear = kite.distance_to(eye) + 5.0
			var there := Air.new()
			sample_air(kite, there)
			here.cloud = (here.cloud + there.cloud) * 0.5
	for air in _slim:
		# It is small, and the camera is often on the other side of its edge than the kite. What counts is whether he is hidden.
		SkyLight.paint(SkyCloud.BODY, air["id"]).set_shader_parameter("clear", clear)
		if is_instance_valid(player):
			var hidden := LaneMap.amount(air, player.get_global_transform_interpolated().origin)
			if maxf(hidden, LaneMap.amount(air, eye)) > 0.0:
				here.cloud = smoothstep(0.15, 0.7, hidden)
	for room: Array in _rooms:
		# In a clear room inside a cloud the white begins at the room's wall, wherever the camera looks.
		var around := LaneMap.amount(room[0], eye)
		var wall := _way_out(room[1], room[2], eye, -camera.get_global_transform_interpolated().basis.z)
		if around > here.cloud and wall > 0.0:
			clear = lerpf(clear, maxf(clear, wall), clampf((around - here.cloud) / around, 0.0, 1.0))
			here.cloud = around
	light.set_inside_cloud(here.cloud, _sight, clear, _shape_sight)
	for air in _slim:
		# From inside only its soft body is there: a heap would be a sheet in the white.
		var away := ((eye - LaneMap.point(air["at"])) / (LaneMap.point(air["size"]) * 0.5)).length()
		SkyLight.paint("cloud", air["id"]).set_shader_parameter("opacity", smoothstep(1.0, 1.3, away) * (1.0 - here.cloud))


## Where the shaders draw the shadow of the player's kite and of the nearest other one, see kw_under.
func _throw_shadows(eye: Vector3, delta: float) -> void:
	var places: Array[Vector4] = [SkyLight.NO_KITE, SkyLight.NO_KITE]
	var stands := Vector2.ZERO
	var nearest := INF
	for kite: Node3D in Game.world.kites() if Game.world != null else []:
		if not is_instance_valid(kite) or not kite.is_visible_in_tree():
			continue
		var wing := kite.get_global_transform_interpolated()
		var at := wing.origin
		var other := 0 if kite == Game.world.player else 1
		if other == 1:
			if at.distance_to(eye) >= nearest:
				continue
			nearest = at.distance_to(eye)
		# Who hangs in flight stands behind his wing on the deck. Who lies, like Tam, gets up right under it.
		var look := kite.get_node_or_null(^"Look") as KiteModel
		if look != null and look.kite != null and look.kite.lies == 0.0:
			at += wing.basis.z * look.kite.pilot_at.z * 0.7 * _stands[other]
		places[other] = Vector4(at.x, at.y, at.z, atan2(wing.basis.x.z, wing.basis.x.x))
		stands[other] = 1.0 if kite.has_method(&"flags") and "landed" in kite.call(&"flags") else 0.0
	SkyLight.tell(&"kite_at", places[0])
	SkyLight.tell(&"kite_2", places[1])
	_stands = _stands.move_toward(stands, delta / TOUCH)
	SkyLight.tell(&"kite_stands", _stands)


## Metres from a point inside an egg to its shell, along a direction. 0 from outside.
static func _way_out(middle: Vector3, half: Vector3, from: Vector3, way: Vector3) -> float:
	var p := (from - middle) / half
	var d := way / half
	var inside := 1.0 - p.length_squared()
	return 0.0 if inside <= 0.0 else (-p.dot(d) + sqrt(p.dot(d) * p.dot(d) + d.length_squared() * inside)) / d.length_squared()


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
				signs.add_child(SeedsLook.column(Vector3(at[0], _sea, at[1]), LaneMap.warm_radius(air), top - _sea, LaneMap.lift(air), count))
			SkyLight.keep_out_of_mirror(signs)
			if _caps.has(id):
				SkyCloud.put(signs, 3, Transform3D(Basis.from_scale(Vector3(0.8, 0.55, 1.0)), LaneMap.point(_caps[id]["at"])), false, id)
		"puff": # warm air that comes in beats
			signs.add_child(PuffLook.puffing(Vector3(at[0], _sea, at[1]), LaneMap.warm_radius(air), float(air["top"]) - _sea, map.puff(id), int(air.get("seeds", SEEDS))))
			SkyLight.keep_out_of_mirror(signs)
		"sink":
			signs.add_child(LeavesLook.sinking(LaneMap.point(at), LaneMap.point(air["size"]), -LaneMap.lift(air)))
			SkyLight.keep_out_of_mirror(signs)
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
