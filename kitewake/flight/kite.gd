class_name Kite
extends CharacterBody3D
## One kite in the world, flown by any pilot: `pilot.think(kite, delta) -> KiteInput`.
## The rules are in FlightModel and Crossbow. This moves the body, meets rock and decks, lets bolts hit,
## keeps the hull and tells Events. Its looks are the child "Look" (look/kite_model.gd).
##
## What a pilot may offer besides `think`:
## - `bolt_damage() -> float`: he is a rival. His bolts do this much, and the player's bolts can hit him.
## - `friend`: true for one who shoots for the player, as Vesna does in flight 16. The player's bolts pass him by.
## - `target`: the kite his bolts can hit. Without it, the player.
## - `bolt_direction() -> Vector3`: where his next bolt goes. Without it, along the nose.
## - `open`: while true, the player's bolts do more.
## - `fall(kite, delta) -> KiteInput`: asked instead of `think` once he has fallen.
##
## Land is collision layer 1. A deck to land on is a body on that layer in the group "deck".

const DECK := &"deck"
const LAND := 1
## Metres from the kite's middle to what it touches.
const RADIUS := 1.5

var model := FlightModel.new()
var bow := Crossbow.new()
var pilot: Object = null
var hull := 0.0
var fallen := false
## What the pilot asked in this tick, for looks, sound and display.
var asked := KiteInput.new()

var speed: float:
	get:
		return model.speed

## Shots wound into the crossbow's spring.
var shots: float:
	get:
		return bow.shots
	set(value):
		bow.shots = value

var _in_cloud := false
var _hull_wait := 0.0
var _bell_wait := 0.0

@onready var _look: Node3D = get_node_or_null("Look")


## Before the looks are built: everybody but the player wears the kite that has his name.
func _enter_tree() -> void:
	var look := get_node_or_null("Look")
	if look != null and name != &"player" and &"person" in look:
		look.set(&"person", str(name))


## Puts the kite into the air with a fresh state: nothing of an earlier flight survives.
func place_at(pose: Transform3D, at_speed: float) -> void:
	var angles := pose.basis.get_euler()
	model = FlightModel.new(pose.origin, angles.y, angles.x, at_speed)
	bow = Crossbow.new()
	hull = Rules.num("player_kite.hull")
	asked = KiteInput.new()
	fallen = false
	_in_cloud = false
	_hull_wait = 0.0
	_bell_wait = 0.0
	velocity = model.velocity
	transform = Transform3D(model.basis, model.position)
	show()
	set_physics_process(true)
	if is_inside_tree():
		reset_physics_interpolation()


func flags() -> Array[String]:
	var now: Array[String] = []
	if model.stalled:
		now.append("stalled")
	if model.landed:
		now.append("landed")
	if model.slipping():
		now.append("slipping")
	if _in_cloud:
		now.append("cloud")
	if is_open():
		now.append("open")
	if fallen:
		now.append("fallen")
	return now


## Hits count more now. The rival decides when: after a clean dodge, a stall, or his own mistake.
func is_open() -> bool:
	return not fallen and pilot != null and pilot.get(&"open") == true


## Somebody the player's bolts can hit: he can shoot, and does not say that he is a friend.
func is_foe() -> bool:
	return not fallen and pilot != null and pilot.has_method(&"bolt_damage") and pilot.get(&"friend") != true


func _physics_process(delta: float) -> void:
	_hull_wait = maxf(_hull_wait - delta, 0.0)
	_bell_wait = maxf(_bell_wait - delta, 0.0)
	asked = _ask_pilot(delta)
	var air := Air.sample(model.position)

	var before := model.position
	air.lift += _deck_help()
	model.step(asked, air, delta)
	# Swept, so that nothing is thin enough or fast enough to pass through.
	var hit := move_and_collide(model.position - before)
	model.position = position
	if hit != null:
		_touch(hit)
	elif model.landed and not test_move(global_transform, Vector3.DOWN):
		model.leave_deck()
	basis = model.basis
	velocity = model.velocity

	_shoot(delta)
	_tell(air)
	_check_fall()
	if _look != null:
		_look.call(&"show_flight", model, delta)


func _ask_pilot(delta: float) -> KiteInput:
	if pilot == null:
		return KiteInput.new()
	if not fallen:
		return (pilot.call(&"think", self, delta) as KiteInput).clamped()
	var wish: KiteInput = pilot.call(&"fall", self, delta) if pilot.has_method(&"fall") else _sink()
	wish.fire = false
	wish.line = false
	wish.slip = Vector2.ZERO
	return wish.clamped()


## A torn kite: wings open, down in slow circles, ringing until someone comes.
func _sink() -> KiteInput:
	var wish := KiteInput.new()
	var off := -deg_to_rad(Feel.num("fall.nose")) - model.pitch
	wish.steer = Vector2(Feel.num("fall.turn"), clampf(off * 3.0, -1.0, 1.0))
	wish.spread = 1.0
	wish.bell = true
	return wish


## Near enough counts as down (land.forgive_height), without a jump in the picture: for a kite that is
## landing, slow and with open wings, the air carries it over the edge of a deck it would just miss, and
## settles it when it floats just above one. Metres a second upwards.
func _deck_help() -> float:
	if fallen or model.landed or model.stalled or asked.spread < 0.5 or model.speed > Rules.num("flight.landing_speed_max"):
		return 0.0
	var near := Rules.num("land.forgive_height")
	var foot := model.position + Vector3.DOWN * RADIUS
	var ahead := Vector3(-sin(model.yaw), 0.0, -cos(model.yaw))
	var away := 0.0
	while away <= Feel.num("handling.deck_reach"):
		var top := _deck_top(foot + ahead * away, near)
		if is_finite(top):
			if away == 0.0:
				return -Feel.num("handling.deck_settle") if foot.y > top else 0.0
			# High enough to clear the edge by a hand's width at the moment the kite gets there.
			var climb := (top + 0.3 - foot.y) / maxf((away - RADIUS) / model.speed, 0.1)
			return clampf(climb - model.velocity.y, 0.0, Feel.num("handling.deck_lift")) if foot.y < top + 0.3 else 0.0
		away += 1.5
	return 0.0


## Height of a deck straight above or below a place, at most `near` metres away, or INF.
func _deck_top(at: Vector3, near: float) -> float:
	var ray := PhysicsRayQueryParameters3D.create(at + Vector3.UP * near, at + Vector3.DOWN * near, LAND)
	var found := get_world_3d().direct_space_state.intersect_ray(ray)
	if found.is_empty() or not (found["collider"] as Node).is_in_group(DECK) or (found["normal"] as Vector3).y < 0.7:
		return INF
	return (found["position"] as Vector3).y


func _touch(hit: KinematicCollision3D) -> void:
	var normal := hit.get_normal()
	var ground := hit.get_collider() as Node
	if normal.y > 0.7 and ground != null and ground.is_in_group(DECK):
		if model.landed:
			return
		if model.can_land():
			var touched := model.speed
			model.touch_down()
			# A torn kite that comes to rest on a deck has not landed.
			if not fallen:
				Events.landed.emit(self, touched)
		else:
			model.skip_off(normal)
		return
	if model.landed:
		# Rolled against something on the deck.
		model.speed = 0.0
		return
	var square := model.hit_rock(normal)
	if _hull_wait <= 0.0 and not fallen:
		_hull_wait = Feel.num("rock.hull_wait")
		lose_hull(lerpf(Feel.num("rock.hull_graze"), Feel.num("rock.hull_head_on"), square), "rock")


## Damage from rock, bolts or anything else, before the setting "Damage to you".
func lose_hull(amount: float, reason: String) -> void:
	var cost := cost_of(amount)
	if fallen or cost <= 0.0:
		return
	hull = maxf(hull - cost, 0.0)
	Events.hull_changed.emit(self, hull)
	if hull <= 0.0:
		_fall(reason)


## What a hit takes from this hull. Only the player has the setting that lowers it.
func cost_of(damage: float) -> float:
	return damage * Options.num("help_damage") if _is_player() else damage


func _is_player() -> bool:
	return Game.world != null and Game.world.player == self


# The crossbow

func _shoot(delta: float) -> void:
	bow.wind(model.speed, delta)
	var way := -basis.z
	if pilot != null and pilot.has_method(&"bolt_direction"):
		way = pilot.call(&"bolt_direction")
	var bolt := bow.pull(asked.fire and _may_shoot(), position, way, model.speed, delta)
	if bolt != null:
		Events.bolt_fired.emit(self, bolt.at, bolt.way * bow.bolt_speed)
	if bow.ran_dry:
		Events.shots_empty.emit(self)
	if bow.bolts.is_empty():
		return
	var mine := _is_player()
	for hit: Crossbow.Hit in bow.fly(delta, _marks(mine), _hit_radius(mine), _rock_between):
		_strike(hit, mine)


## The same rule by which the display shows shots: a flight may say it, otherwise when somebody else is here.
func _may_shoot() -> bool:
	if fallen or model.landed:
		return false
	return not _is_player() or bool(Game.world.flight.get("crossbow", Game.world.kites().size() > 1))


## Whom these bolts can hit. The player's: every rival, never a friend. A rival's: only his target, so that
## nobody dies of a bolt that was meant for somebody else.
func _marks(mine: bool) -> Array[Node3D]:
	var marks: Array[Node3D] = []
	if mine:
		for other: Node3D in Game.world.kites():
			if other != self and other is Kite and other.is_foe():
				marks.append(other)
		return marks
	var target: Variant = pilot.get(&"target") if pilot != null else null
	if not is_instance_valid(target) and Game.world != null:
		target = Game.world.player
	if is_instance_valid(target) and target is Kite and target != self and not target.fallen:
		marks.append(target)
	return marks


func _hit_radius(mine: bool) -> float:
	if not mine:
		return Rules.num("first_rival.hit_radius_on_you")
	var usual := Rules.num("player_arms.hit_radius_on_rival")
	return maxf(Feel.num("help.aim_radius"), usual) if Options.on("help_aim") else usual


func _rock_between(from: Vector3, to: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(from, to, LAND)
	return not get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func _strike(hit: Crossbow.Hit, mine: bool) -> void:
	var mark: Kite = hit.mark
	if mark.fallen:
		return
	# Reckoned before anybody hears of it: a second hit closes an open rival while he listens.
	var damage := 0.0
	if mine:
		damage = Rules.num("player_arms.bolt_damage") * Crossbow.force(hit.bolt.kite_speed)
		if mark.is_open():
			damage *= Rules.num("player_arms.open_multiplier")
	elif pilot != null and pilot.has_method(&"bolt_damage"):
		damage = pilot.call(&"bolt_damage")
	# On the cloth, also when a near miss counted.
	var place := mark.position + (hit.at - mark.position).limit_length(RADIUS)
	Events.bolt_hit.emit(mark, self, mark.cost_of(damage), place)
	mark.lose_hull(damage, "bolt")


func _tell(air: Air) -> void:
	for what: StringName in model.happened:
		match what:
			FlightModel.STALLED:
				Events.kite_stalled.emit(self)
			FlightModel.RECOVERED:
				Events.kite_recovered.emit(self)
			FlightModel.SLIPPED:
				Events.kite_slipped.emit(self, model.slip_asked)
			FlightModel.TOOK_OFF:
				Events.took_off.emit(self)
	if asked.bell and _bell_wait <= 0.0:
		_bell_wait = Rules.num("later.bell_wait")
		Events.bell_rung.emit(self, position)
	# Two limits, so that a ragged edge does not ring in and out.
	if not _in_cloud and air.cloud > 0.5:
		_in_cloud = true
		Events.cloud_entered.emit(self)
	elif _in_cloud and air.cloud < 0.3:
		_in_cloud = false
		Events.cloud_left.emit(self)


func _check_fall() -> void:
	var sea := Game.world.sea_level if Game.world != null else 0.0
	if position.y < sea - Rules.num("later.cloud_sea_lost_depth"):
		_fall("cloud_sea")
		if not _is_player():
			# Out of sight, until somebody puts him into the air again.
			hide()
			set_physics_process(false)


func _fall(reason: String) -> void:
	if fallen:
		return
	fallen = true
	bow.bolts.clear()
	Events.kite_fell.emit(self, reason)
