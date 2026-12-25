class_name Kite
extends CharacterBody3D
## One kite in the world, flown by any pilot: `pilot.think(kite, delta) -> KiteInput`.
## The rules are in FlightModel. This moves the body, meets rock and decks, keeps hull and spring,
## and tells Events. Its looks are the child "Look" and can be replaced (see kite_look.gd).
##
## Land is collision layer 1. A deck to land on is a body on that layer in the group "deck".

const DECK := &"deck"
## Metres from the kite's middle to what it touches.
const RADIUS := 1.5

var model := FlightModel.new()
var pilot: Object = null
var hull := 0.0
## Shots wound into the crossbow's spring.
var shots := 0.0
var fallen := false
## What the pilot asked in this tick, for looks, sound and display.
var asked := KiteInput.new()

var speed: float:
	get:
		return model.speed

var _in_cloud := false
var _hull_wait := 0.0
var _bell_wait := 0.0

@onready var _look: Node3D = get_node_or_null("Look")


## Puts the kite into the air with a fresh state: nothing of an earlier flight survives.
func place_at(pose: Transform3D, at_speed: float) -> void:
	var angles := pose.basis.get_euler()
	model = FlightModel.new(pose.origin, angles.y, angles.x, at_speed)
	hull = Rules.num("player_kite.hull")
	shots = Rules.num("player_arms.spring_size")
	asked = KiteInput.new()
	fallen = false
	_in_cloud = false
	_hull_wait = 0.0
	_bell_wait = 0.0
	velocity = model.velocity
	transform = Transform3D(model.basis, model.position)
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
	if fallen:
		now.append("fallen")
	return now


func _physics_process(delta: float) -> void:
	_hull_wait = maxf(_hull_wait - delta, 0.0)
	_bell_wait = maxf(_bell_wait - delta, 0.0)
	asked = KiteInput.new()
	if pilot != null and not fallen:
		var wish: KiteInput = pilot.call(&"think", self, delta)
		asked = wish.clamped()
	var air := Air.sample(model.position)

	var before := model.position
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

	_wind_spring(delta)
	_tell(air)
	_check_fall()
	if _look != null:
		_look.call(&"show_flight", model, delta)


func _touch(hit: KinematicCollision3D) -> void:
	var normal := hit.get_normal()
	var ground := hit.get_collider() as Node
	if normal.y > 0.7 and ground != null and ground.is_in_group(DECK):
		if model.landed:
			return
		if model.can_land():
			var touched := model.speed
			model.touch_down()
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


## Damage from rock, bolts or anything else.
func lose_hull(amount: float, reason: String) -> void:
	if fallen or amount <= 0.0:
		return
	hull = maxf(hull - amount, 0.0)
	Events.hull_changed.emit(self, hull)
	if hull <= 0.0:
		_fall(reason)


func _wind_spring(delta: float) -> void:
	var rate := (model.speed - Feel.num("spring.wind_from")) / Feel.num("spring.wind_per_shot")
	rate = clampf(rate, 0.0, Feel.num("spring.wind_most"))
	shots = minf(shots + rate * delta, Rules.num("player_arms.spring_size"))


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


func _fall(reason: String) -> void:
	if fallen:
		return
	fallen = true
	Events.kite_fell.emit(self, reason)
