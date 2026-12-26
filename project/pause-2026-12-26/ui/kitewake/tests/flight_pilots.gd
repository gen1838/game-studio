extends RefCounted
## Scripted pilots for the practice sky, and the way to put them there. They get no help: they answer
## `think` like everybody else, and the beginner's hands go through PlayerPilot like the player's.


## Starts the first flight in the practice sky with this pilot on the player's kite.
static func start(pilot: Object, place: Dictionary = {}) -> Kite:
	Game.start_flight("first_flight", 1)
	var world := Game.world
	if world.sky.scene_file_path != "res://flight/practice/practice_sky.tscn":
		world.remove_child(world.sky)
		world.sky.queue_free()
		world.sky = (load("res://flight/practice/practice_sky.tscn") as PackedScene).instantiate()
		world.add_child(world.sky)
		world.sky.call(&"setup", world.flight)
		Air.source = world.sky
	var kite: Kite = world.player
	world.put(kite, place)
	if pilot != null:
		kite.pilot = pilot
	return kite


static func course() -> PracticeCourse:
	return Game.world.sky.get(&"course")


## How many different beginners fly with each device. One in the common checks, which must stay quick.
## Set KITEWAKE_BEGINNERS to try more.
static func beginners() -> int:
	return maxi(1, int(OS.get_environment("KITEWAKE_BEGINNERS")))


## Knows where to go and what a kite can do. Sees what a player sees: poles, seeds, deck, its own speed.
class Reader:
	extends RefCounted
	var uses_column := true
	## Degrees of the climb that follows, for the pilot without warm air.
	var gentle := 10.0
	## Slows this pilot's reading of the air: a beginner circles wider and corrects less.
	var skill := 1.0
	var sky: Node = null
	var climbing := false
	var on_final := false
	var stalls := 0
	var _was_stalled := false

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var model: FlightModel = kite.get(&"model")
		var wish := plan(model)
		var asked := KiteInput.new()
		asked.steer = Vector2(wish.x, clampf((wish.y - rad_to_deg(model.pitch)) / 14.0, -1.0, 1.0))
		asked.spread = wish.z
		return asked

	## x: turn, -1 to 1. y: wanted nose in degrees. z: spread.
	func plan(model: FlightModel) -> Vector3:
		if sky == null:
			sky = Game.world.sky
		if model.stalled and not _was_stalled:
			stalls += 1
		_was_stalled = model.stalled
		var course: PracticeCourse = sky.get(&"course")
		if course.finished():
			return Vector3(0.0, 0.0, 1.0)
		if course.stage == course.poles.size():
			return _land(model)
		var pole := course.poles[course.stage]
		if course.stage == 1 and uses_column:
			if model.position.y < pole.y + 6.0:
				climbing = true
			elif model.position.y > pole.y + 32.0:
				climbing = false
			if climbing:
				return _circle(model, sky.get(&"column"), 40.0, model.position.y)
		var wish := _circle(model, pole, 48.0, pole.y + 20.0)
		if not uses_column and course.stage == 1:
			# The best that can be done without warm air: spend all speed at once, then climb gently.
			climbing = climbing or model.speed <= 17.0
			wish.y = gentle if climbing else 30.0
		return wish

	## Flies to a circle about a point and stays on it, turning the way it arrived.
	func _circle(model: FlightModel, middle: Vector3, radius: float, height: float) -> Vector3:
		var off := Vector2(middle.x - model.position.x, middle.z - model.position.z)
		var away := off.length()
		var heading := model.heading()
		var ahead := Vector2(heading.x, heading.z).normalized()
		var to := off.normalized()
		var side := 1.0 if ahead.cross(to) >= 0.0 else -1.0
		# From outside, aim past the middle; on the circle, along it.
		var lead := asin(clampf(radius / maxf(away, 1.0), 0.0, 1.0))
		if away < radius:
			lead = PI / 2.0 + clampf((radius - away) / radius, 0.0, 1.0) * 0.6
		var wanted := to.rotated(-side * lead)
		var error := ahead.angle_to(wanted)
		var turn := error / deg_to_rad(28.0)
		if away < radius * 1.3:
			turn += side * model.speed / (radius * model.turn_rate(model.speed)) * skill
		var climb := rad_to_deg(atan2(height - model.position.y, maxf(away, 60.0)))
		var nose := clampf(climb, -30.0, 7.0)
		if model.speed < 21.0:
			nose = minf(nose, -4.0)
		return Vector3(clampf(turn, -1.0, 1.0), _over_land(model, nose), 0.0)

	## Does not dive into the island it is flying over.
	func _over_land(model: FlightModel, nose: float) -> float:
		for ground: Vector3 in sky.get(&"grounds"):
			if Vector2(ground.x - model.position.x, ground.z - model.position.z).length() < 75.0 and absf(model.position.y - ground.y - 6.0) < 14.0:
				return maxf(nose, 2.0)
		return nose

	func _land(model: FlightModel) -> Vector3:
		var deck: Vector3 = sky.get(&"deck")
		var way: Vector3 = sky.get(&"deck_way")
		var off := model.position - deck
		var out := off.dot(way)
		var right := way.cross(Vector3.UP)
		var gate := deck + way * 300.0 + Vector3.UP * 62.0
		if on_final and (out < -25.0 or model.position.y < deck.y - 4.0):
			on_final = false
		if not on_final:
			# Too low for a good approach: back to the warm air first.
			if model.position.y < deck.y + 34.0:
				climbing = true
			elif model.position.y > deck.y + 100.0:
				climbing = false
			if climbing:
				return _circle(model, sky.get(&"column"), 40.0, model.position.y)
			var to := gate - model.position
			if Vector2(to.x, to.z).length() < 70.0 or (out > 200.0 and absf(off.dot(right)) < 30.0 and model.heading().dot(way) < -0.8):
				on_final = true
			return _toward(model, gate, 27.0)
		# Down a line that ends at the near third of the deck. The sinking air is corrected as it is felt.
		var line := deck.y + 1.5 + maxf(out - 14.0, 0.0) * 0.19
		var carrot := deck + way * minf(out - 70.0, 200.0)
		var wish := _toward(model, carrot, 0.0)
		wish.y = clampf(-10.0 + (line - model.position.y) * 1.6 - model.velocity.y * 0.3, -28.0, 14.0)
		var wanted_speed := 19.5 if out < 130.0 else 27.0
		wish.z = clampf((model.speed - wanted_speed) / 3.0, 0.0, 1.0)
		if model.speed < 17.0:
			wish.y = minf(wish.y, -8.0)
		return wish

	func _toward(model: FlightModel, at: Vector3, _speed: float) -> Vector3:
		var to := at - model.position
		var heading := model.heading()
		var error := Vector2(heading.x, heading.z).angle_to(Vector2(to.x, to.z))
		var away := Vector2(to.x, to.z).length()
		var nose := clampf(rad_to_deg(atan2(to.y, maxf(away, 40.0))), -30.0, 7.0)
		if model.speed < 20.0:
			nose = minf(nose, -4.0)
		return Vector3(clampf(error / deg_to_rad(28.0), -1.0, 1.0), nose if on_final else _over_land(model, nose), 0.0)


## The same wish, reached late and roughly: decides four times a second, acts 0.3 s after seeing, misses
## by up to a third, sometimes freezes, and does not know that a circle needs a held stick.
class Beginner:
	extends Reader
	const LATE := 18
	const EVERY := 15
	var hands := PlayerPilot.STICK
	var pilot := PlayerPilot.new()
	var _chance := RandomNumberGenerator.new()
	var _seen: Array[Vector3] = []
	var _wish := Vector3.ZERO
	var _tick := 0
	var _frozen := 0

	func _init(with: StringName, seed_value: int) -> void:
		hands = with
		pilot.device = with
		_chance.seed = seed_value
		skill = 0.55

	func done() -> void:
		pilot.free()

	func think(kite: Node3D, delta: float) -> KiteInput:
		var model: FlightModel = kite.get(&"model")
		var now := plan(model)
		# What is wanted of the nose is a change: remember it as seen, not as it is when the hand moves.
		_seen.append(Vector3(now.x, now.y - rad_to_deg(model.pitch), now.z))
		var seen: Vector3 = _seen.pop_front() if _seen.size() > LATE else Vector3.ZERO
		_tick += 1
		_frozen = maxi(_frozen - 1, 0)
		if _tick % EVERY == 0 and _frozen == 0:
			_wish = seen
			_wish.x = clampf(_wish.x * _chance.randf_range(0.65, 1.35) + _chance.randf_range(-0.12, 0.12), -1.0, 1.0)
			_wish.y += _chance.randf_range(-5.0, 5.0)
			_wish.z = 1.0 if _wish.z > 0.5 else 0.0
			if _chance.randf() < 0.04:
				_frozen = 45
		var asked := KiteInput.new()
		asked.spread = _wish.z
		var stick := Vector2(_wish.x, clampf(_wish.y / 22.0, -1.0, 1.0))
		match hands:
			PlayerPilot.KEYS:
				var held := Vector2(signf(stick.x) if absf(stick.x) > 0.4 else 0.0, signf(stick.y) if absf(stick.y) > 0.3 else 0.0)
				# Taps: holds a key only for as long as the wish is strong.
				if absf(stick.x) < 0.8 and _tick % EVERY > EVERY * absf(stick.x):
					held.x = 0.0
				if absf(stick.y) < 0.8 and _tick % EVERY > EVERY * absf(stick.y):
					held.y = 0.0
				asked.steer = pilot.steer(held, Vector2.ZERO, model, delta)
			PlayerPilot.MOUSE:
				var counts := Vector2.ZERO
				if _tick % EVERY < 8:
					counts.x = (_wish.x - pilot.lean) * Feel.num("pilot.mouse_lean") / 10.0
					counts.y = -_wish.y / Feel.num("pilot.mouse_nose") / 30.0
				# A hand moves whole counts and shakes.
				counts = (counts + Vector2(_chance.randf_range(-1.5, 1.5), _chance.randf_range(-1.5, 1.5))).round()
				asked.steer = pilot.steer(Vector2.ZERO, counts, model, delta)
			_:
				asked.steer = pilot.steer(stick, Vector2.ZERO, model, delta)
		return asked
