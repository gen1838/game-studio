extends RefCounted
## Speed and moving air with closed eyes: the wind thins out as the kite slows, the cloth begins to flutter,
## and warm air sounds different from sinking air and from a climb on one's own speed.

const WINDS: Array[String] = ["calm", "level", "fast"]


## Steers as told. With `hold` above 0 it keeps that speed, whatever the flight rule makes of the climb.
class Hand:
	extends RefCounted
	var steer := Vector2.ZERO
	var hold := 0.0

	func think(kite: Node3D, _delta: float) -> KiteInput:
		if hold > 0.0:
			kite.model.speed = hold
		var asked := KiteInput.new()
		asked.steer = steer
		return asked


## A sky with the same moving air everywhere.
class Moving:
	extends Node
	var lift := 0.0

	func sample_air(_at: Vector3, out: Air) -> void:
		out.lift = lift


var _hand := Hand.new()
var _sky := Moving.new()
var _me: Node3D = null


func _begin(t: Check, place := {}) -> void:
	Game.start_flight("first_flight", 1)
	_hand = Hand.new()
	_me = Game.world.player
	_me.pilot = _hand
	_sky.lift = 0.0
	Air.source = _sky
	var from := {"position": [0, 1500, 0], "speed": 34}
	from.merge(place, true)
	Game.world.put(_me, from)
	await t.ticks(60)


func _end() -> void:
	Game.to_harbour()
	_sky.free()


## Loudness of one loop now, 0 to 1 and more, its place in the mix included.
func _loud(kind: String) -> float:
	var player := Sound._it._loops[kind]
	return db_to_linear(player.volume_db) if player.playing and not player.stream_paused else 0.0


func _wind() -> float:
	var power := 0.0
	# The three files are made equally loud.
	for kind: String in WINDS:
		power += _loud(kind) ** 2
	return sqrt(power)


func _at(t: Check, speed: float) -> Dictionary:
	_hand.hold = speed
	await t.ticks(90)
	return {"wind": _wind(), "luff": _loud("luff"), "flutter": _loud("flutter")}


## Each speed held for a while, as in the slow climb that may last for minutes.
func test_every_speed_has_its_sound(t: Check) -> void:
	await _begin(t)
	var fast := await _at(t, 56.0)
	var level := await _at(t, 34.0)
	var slow := await _at(t, 20.0)
	var least := await _at(t, 14.5)
	t.ok(fast["wind"] > level["wind"] * 1.4 and level["wind"] > slow["wind"] * 1.4 and slow["wind"] > least["wind"], "less wind with less speed: %s" % [[fast, level, slow, least]])
	t.ok(fast["luff"] + fast["flutter"] + level["luff"] + level["flutter"] < 0.01, "the cloth is still at 34 and faster")
	t.ok(slow["luff"] > 0.1 and slow["flutter"] < 0.01, "only the light flutter at 20: %s" % slow)
	t.ok(least["flutter"] > 0.3, "a clear one near the lowest speed: %s" % least)
	var again := await _at(t, 20.0)
	t.ok(again["flutter"] < 0.01, "and it stops when the speed is back")
	t.equal(t.errors(), [] as Array[String], "no error")
	_end()


## Flown, not held: up from level flight, then down again.
func test_a_climb_and_a_dive(t: Check) -> void:
	await _begin(t)
	var before := _wind()
	_hand.steer = Vector2(0, 0.7)
	var from := _me.position.y
	var heard_first := 0.0
	var slowest := INF
	for i: int in 400:
		await t.ticks(1)
		slowest = minf(slowest, _me.speed)
		if _loud("luff") > 0.02:
			heard_first = maxf(heard_first, _me.speed)
			if _me.speed < 20.0:
				break
	t.ok(_me.position.y > from + 20.0, "it climbs")
	t.ok(slowest < 21.0, "and slows down, to %.0f" % slowest)
	t.ok(heard_first > 20.0 and heard_first < 28.0, "the cloth begins in time, at %.0f m/s" % heard_first)
	t.ok(_wind() < before * 0.8, "the wind has thinned out: %.2f from %.2f" % [_wind(), before])
	t.ok(_loud("warm") + _loud("sinking") < 0.01, "a climb on one's own speed is not warm air")
	_hand.steer = Vector2(0, -1)
	await t.ticks(100)
	_hand.steer = Vector2.ZERO
	for i: int in 300:
		await t.ticks(1)
		if _me.speed > 48.0:
			break
	await t.ticks(20)
	t.ok(_me.speed > 45.0, "a dive: %.0f m/s" % _me.speed)
	t.ok(_wind() > before * 1.2 and _loud("luff") + _loud("flutter") < 0.01, "full wind and no flutter: %.2f from %.2f" % [_wind(), before])
	_end()


func test_warm_and_sinking_air(t: Check) -> void:
	await _begin(t)
	_hand.hold = 30.0
	_sky.lift = 8.0
	await t.ticks(90)
	var strong := _loud("warm")
	t.ok(strong > 0.3 and _loud("sinking") < 0.01, "warm air")
	_sky.lift = 4.0
	await t.ticks(90)
	t.ok(_loud("warm") > 0.15 and _loud("warm") < strong, "weak warm air is softer, and heard")
	_sky.lift = -6.0
	await t.ticks(90)
	t.ok(_loud("sinking") > 0.3 and _loud("warm") < 0.01, "sinking air")
	_sky.lift = 0.0
	await t.ticks(90)
	t.ok(_loud("sinking") + _loud("warm") < 0.01, "still air is silent")
	_sky.lift = 8.0
	await t.ticks(90)
	Game.to_harbour()
	await t.ticks(90)
	t.ok(_loud("warm") + _loud("sinking") + _loud("luff") + _loud("flutter") < 0.01, "nothing of it in the harbour")
	t.equal(t.errors(), [] as Array[String], "no error")
	_sky.free()


## The whistle takes these sounds down like all others, and none of them is on its bus.
func test_danger_stays_on_top(t: Check) -> void:
	await _begin(t)
	var sound := Sound._it
	var ducks: Dictionary = sound._mix["ducks"]["warning"]
	for kind: String in ["luff", "flutter", "warm", "sinking", "calm", "level", "fast"]:
		var bus := String(sound._loops[kind].bus)
		t.ok(bus != "Warning" and float(ducks.get(bus, 0.0)) <= -9.0, "%s on %s gives way" % [kind, bus])
	_end()
