class_name Effects
extends Node3D
## Everything the wind and the fight leave in the air. World adds look/effects.tscn; it listens to Events and
## never changes the game. Also reachable by hand: `bolts.fire`, `marks.burst`, `streaks.start`, `bells.ring`.
## From anywhere: `Effects.great_bell(place)` in the same moment as Sound.ring("bell_great", place).
## A kite's looks (its child "Look") are told about damage, the warning and the bell when they can answer.

static var _it: Effects = null

var bolts := BoltsLook.new()
var marks := MarksLook.new()
## The same: art's viewer calls it by this name.
var scraps := marks
var streaks := StreaksLook.new()
var speed_lines := SpeedLines.new()
var bells := BellGlow.new()
## The line that can be thrown next, and those that hold a crate.
var line := LineLook.new()
var _full: Array[LineLook] = []
## Ropes and gusts of a load between two kites.
var shared := SharedLook.new()
var cloud_light := CloudLight.new()
var seeds := SeedsLook.round_view()
var leaves := LeavesLook.round_view()
## Scraps of the cloud you are in: they show that you move.
var mist := WeatherLook.scraps()
## The soft edge of the heap before you.
var edge := WeatherLook.edge()

## Full hull of each kite: the most ever seen.
var _hull: Dictionary = {}


## Maud's great bell, wherever it hangs. The whole cloud lights up from there. Does nothing outside a flight.
static func great_bell(place: Vector3) -> void:
	if is_instance_valid(_it):
		_it.cloud_light.ring(place)
		_it.bells.toll(place)


## The great bell between two kites: its ropes and the signs of its gusts, until the load is set down. Null outside a flight.
static func share(load_: SharedLoad, you: Kite, other: Kite) -> SharedLook:
	if not is_instance_valid(_it):
		return null
	_it.shared.take(load_, you, other)
	return _it.shared


## A puff of steam at `place`, `strength` 0..1. Does nothing outside a flight.
static func steam_puff(place: Vector3, strength := 1.0) -> void:
	if is_instance_valid(_it):
		_it.marks.steam(place, strength)


func _enter_tree() -> void:
	_it = self


func _exit_tree() -> void:
	if _it == self:
		_it = null


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for part: Node in [bolts, marks, streaks, speed_lines, bells, cloud_light, seeds, leaves, line, shared, mist, edge]:
		add_child(part)
	var events := get_node_or_null(^"/root/Events")
	if events == null:
		return
	_hear(events, &"bolt_fired", _on_bolt_fired)
	_hear(events, &"bolt_hit", _on_bolt_hit)
	_hear(events, &"kite_slipped", func(kite: Node3D, _way: Vector2) -> void: streaks.start(kite))
	_hear(events, &"bell_rung", _on_bell_rung)
	_hear(events, &"bell_answered", func(kite: Node3D, at: Vector3, false_bell: bool) -> void: bells.ring(at, false_bell, kite))
	_hear(events, &"hull_changed", _on_hull_changed)
	# Each warning has exactly one end, also when he breaks off, falls or is removed. No seconds are counted here.
	_hear(events, &"attack_warned", func(kite: Node3D, target: Node3D) -> void: _warn(kite, target == _player()))
	_hear(events, &"attack_ended", func(kite: Node3D) -> void: _warn(kite, false))
	_hear(events, &"kite_opened", func(kite: Node3D, _most: float) -> void: marks.open(kite))
	_hear(events, &"kite_closed", func(kite: Node3D) -> void: marks.close(kite))
	_hear(events, &"kite_fell", func(kite: Node3D, _reason: String) -> void: marks.fall(kite, _sea(), _cloth(kite)))
	_hear(events, &"landed", func(kite: Node3D, speed: float) -> void: marks.dust(kite, clampf(inverse_lerp(6.0, 24.0, speed), 0.0, 1.0)))
	_hear(events, &"took_off", func(kite: Node3D) -> void: marks.dust(kite, 0.25))
	_hear(events, &"line_thrown", func(kite: Node3D) -> void: _free_line().throw(kite))
	_hear(events, &"line_caught", func(kite: Node3D, _what: String) -> void: _free_line().caught(kite))
	_hear(events, &"kite_removed", _on_kite_removed)
	_hear(events, &"flight_started", func(_flight: String, _seed: int) -> void: clear())
	# The settings can only change while the game is not flying.
	_hear(events, &"phase_changed", func(_from: StringName, _to: StringName) -> void: _read_settings())
	_read_settings()
	CloudTop.prepare()
	add_child(_lamp_sample)
	add_child(_light_sample)
	add_child(_lane_light)


## World takes the effects of a flight out of the tree and frees them only at the end of the tick. What is still
## said until then belongs to the next flight or to nobody. Disconnecting would not do: a signal that ends the
## flight has already chosen whom it calls.
func _hear(events: Node, called: StringName, todo: Callable) -> void:
	events.connect(called, func(...values: Array) -> void:
		if is_inside_tree():
			todo.callv(values))


func _read_settings() -> void:
	var calm: bool = Options.on("reduce_motion")
	SteamLook.be_calm(calm)
	SeedsLook.be_calm(calm)
	LeavesLook.be_calm(calm)
	speed_lines.be_calm(calm)
	marks.be_calm(calm)
	line.be_calm(calm)
	WeatherLook.be_calm(calm)
	for held in _full:
		held.be_calm(calm)


func clear() -> void:
	bolts.clear()
	marks.clear()
	streaks.clear()
	bells.clear()
	line.clear()
	shared.clear()
	for held in _full:
		held.queue_free()
	_full.clear()
	cloud_light.clear()
	_hull.clear()


func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var at := camera.get_global_transform_interpolated().origin
	var air := Air.sample(at)
	bells.follow(at, air.cloud, delta)
	var world := _world()
	cloud_light.follow(at, air.cloud, world.get(&"sea_level") if world != null else -100000.0, delta)
	seeds.follow(maxf(air.lift - 0.5, 0.0), delta)
	leaves.follow(maxf(-air.lift - 0.5, 0.0), delta)
	_shine(delta)
	_burn(delta)
	mist.follow(air.cloud)
	var map: LaneMap = world.get(&"sky").get(&"map") if world != null and is_instance_valid(world.get(&"sky")) else null
	# Fewer scraps in a slim bank, which has a soft body: at most three layers over each other.
	mist.multimesh.visible_instance_count = 30 if map != null and map.air().any(func(air: Dictionary) -> bool: return SkyCloud.slim(air)) else -1
	edge.near(map.air() if map != null else [], at, air.cloud)
	_tie_loads()
	line.follow(delta)
	shared.follow(delta)
	for held in _full:
		held.follow(delta)
	var player := _player()
	speed_lines.follow(at, player.get(&"velocity") if player != null else Vector3.ZERO, delta)


func _world() -> Node:
	var game := get_node_or_null(^"/root/Game")
	var world: Variant = game.get(&"world") if game != null else null
	return world if is_instance_valid(world) else null


func _player() -> Node3D:
	var world := _world()
	var player: Variant = world.get(&"player") if world != null else null
	return player if is_instance_valid(player) else null


func _look(kite: Node3D) -> Node:
	return kite.get_node_or_null(^"Look") if is_instance_valid(kite) else null


func _on_bolt_fired(kite: Node3D, at: Vector3, velocity: Vector3) -> void:
	bolts.fire(at, velocity, kite != _player() and not _friend(kite), kite)


func _on_bolt_hit(kite: Node3D, by: Node3D, _damage: float, at: Vector3) -> void:
	var place := bolts.stop(at, by, kite)
	var carried: Variant = kite.get(&"velocity") if is_instance_valid(kite) else null
	var open: bool = is_instance_valid(kite) and kite.has_method(&"is_open") and kite.call(&"is_open")
	marks.burst(place, carried if carried is Vector3 else Vector3.ZERO, _cloth(kite), open)


## Main and second cloth of this kite, for what is torn off it.
func _cloth(kite: Node3D) -> Array[Color]:
	var look := _look(kite)
	if look != null and look.has_method(&"cloth_colors"):
		return look.call(&"cloth_colors")
	return MarksLook.CLOTH


func _sea() -> float:
	var world := _world()
	return world.get(&"sea_level") if world != null else -100000.0


func _on_bell_rung(kite: Node3D, at: Vector3) -> void:
	var look := _look(kite)
	if look != null and look.has_method(&"ring_bell"):
		look.call(&"ring_bell")
	if kite != _player():
		bells.ring(at, false, kite)


func _on_hull_changed(kite: Node3D, hull: float) -> void:
	_hull[kite] = maxf(_hull.get(kite, 100.0), hull)
	var look := _look(kite)
	if look != null and look.has_method(&"set_hurt"):
		look.call(&"set_hurt", 1.0 - hull / float(_hull[kite]))


## Red means danger to you. A friend never carries it. A rival raises the pennant only when he attacks you; his bolts
## are always red, because you must keep away from them whoever they are meant for.
func _friend(kite: Node3D) -> bool:
	return is_instance_valid(kite) and kite.has_method(&"is_friend") and kite.call(&"is_friend")


func _warn(kite: Node3D, up: bool) -> void:
	up = up and not _friend(kite)
	var look := _look(kite)
	if look != null and look.has_method(&"set_pennant"):
		look.call(&"set_pennant", up)


func _free_line() -> LineLook:
	if line.holds():
		_full.append(line)
		line = LineLook.new()
		line.be_calm(Options.on("reduce_motion"))
		add_child(line)
	return line


## What hangs beside the player from the start gets its rope without a throw.
func _tie_loads() -> void:
	for load_: Node in get_tree().get_nodes_in_group(LineLook.CRATES):
		if load_ is Node3D and load_.has_meta(LineLook.TIED) and not load_.has_meta(LineLook.TAKEN) and _player() != null:
			_free_line().tie(_player(), load_)


func _on_kite_removed(kite: Node3D) -> void:
	_hull.erase(kite)


## Light of each patrol that is in the air.
var _lamps: Dictionary = {}
## Never used. With it the way of drawing is there before the flight begins, see core/preparing.gd.
var _lamp_sample := LampLook.new()
var _light_sample := SmallLight.new()
## Small lights of kites with the meta `light`, whoever flies them.
const LIGHT := &"light"
var _lights: Dictionary = {}


## Where a mirror hangs on a kite, until Vesna's model has one of its own.
const MIRROR := Vector3(0.8, -0.35, 0.1)


## Only who is on the side the mirror faces can see its light.
func _on_mirror(kite: Node3D) -> void:
	var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
	if camera == null or not is_instance_valid(kite) or not kite.is_inside_tree():
		return
	var at := kite.global_transform * MIRROR
	var patrol := kite.get(&"pilot") as Patrol
	if patrol != null and (camera.global_position - at).dot(patrol.lamp_way) > 0.0:
		marks.glint(at, kite.get(&"velocity"))


func _shine(delta: float) -> void:
	var world := _world()
	var kites: Array = world.call(&"kites") if world != null else []
	for kite: Variant in _lamps.keys():
		if not is_instance_valid(kite) or kite not in kites or not (kite as Node3D).get(&"pilot") is Patrol:
			(_lamps[kite] as Node).queue_free()
			_lamps.erase(kite)
	for kite: Node3D in kites:
		var patrol := kite.get(&"pilot") as Patrol
		if patrol == null:
			continue
		if not patrol.lamp:
			var told := _on_mirror.bind(kite)
			if not patrol.mirror_glints.is_connected(told):
				patrol.mirror_glints.connect(told)
		if not _lamps.has(kite):
			_lamps[kite] = LampLook.new()
			add_child(_lamps[kite])
		(_lamps[kite] as LampLook).follow(kite, patrol, _player(), delta)
	_small_lights(kites)


## The lane's lamp, when a step of the flight has lit it.
var _lane_light := LaneLight.new()


func _burn(delta: float) -> void:
	var world := _world()
	var runner: Variant = world.get(&"runner") if world != null else null
	var facts: FlightFacts = runner.get(&"facts") if is_instance_valid(runner) else null
	_lane_light.burn(LaneLight.lit(facts, runner.flight.get("steps", [])) if facts != null and facts.map != null else Vector3.INF, delta)


func _small_lights(kites: Array) -> void:
	for kite: Variant in _lights.keys():
		if not is_instance_valid(kite) or kite not in kites or not (kite as Node3D).get_meta(LIGHT, false):
			(_lights[kite] as Node).queue_free()
			_lights.erase(kite)
	for kite: Node3D in kites:
		if not kite.get_meta(LIGHT, false):
			continue
		if not _lights.has(kite):
			_lights[kite] = SmallLight.new()
			add_child(_lights[kite])
		(_lights[kite] as SmallLight).follow(kite)
