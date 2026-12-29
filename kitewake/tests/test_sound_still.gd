extends RefCounted
## Flight 12: at touchdown on Sunday the wind goes, and the harbour clock is heard alone.

const DECK := Vector3(74, 152, 2104)


class Rest:
	extends RefCounted
	func think(_kite: Node3D, _delta: float) -> KiteInput:
		return KiteInput.new()


func _winds() -> float:
	var sum := 0.0
	for kind: String in ["calm", "level", "fast", "luff", "flutter", "warm", "sinking"]:
		var player := Sound._it._loops[kind]
		sum += db_to_linear(player.volume_db) if player.playing else 0.0
	return sum


## Standing on Sunday's deck, with the music stopped as the flight does it.
func _land(t: Check) -> Node3D:
	Game.start_flight("first_flight", 1)
	var flight := Game.world.flight
	flight["order"] = 12
	flight["islands"] = ["sunday"]
	flight["changes"] = {"sunday": {"decks": {"harbour": {"at": [DECK.x, DECK.y, DECK.z]}}}}
	Sound._it._clear_machines()
	Sound._it._place_machines()
	var me := Game.world.player
	me.pilot = Rest.new()
	Game.world.put(me, {"position": [DECK.x, DECK.y + 2, DECK.z + 28], "speed": 20})
	# No deck to touch in this flight, so the kite is held on one.
	me.set_physics_process(false)
	me.model.touch_down()
	Sound.music("")
	await t.ticks(90)
	return me


func test_only_the_clock(t: Check) -> void:
	var me := await _land(t)
	var usual := _winds()
	t.ok(usual > 0.005, "without asking a rest of wind stays: %.3f" % usual)
	t.equal(Sound._it._machines.size(), 1, "Sunday's clock is there")
	var clock: AudioStreamPlayer3D = Sound._it._machines[0]["player"]
	var before := clock.volume_db
	Sound.still(true)
	await t.ticks(14)
	var half := _winds()
	t.ok(half > usual * 0.15 and half < usual * 0.9, "it fades and is not cut: %.3f of %.3f" % [half, usual])
	await t.ticks(26)
	for i: int in 9:
		await t.ticks(20)
		t.ok(_winds() == 0.0, "no wind for three seconds")
		t.ok(clock.playing and clock.volume_db > -1.0, "the clock: %.1f dB, before %.1f" % [clock.volume_db, before])
	t.ok(Sound._it._pieces.values().all(func(piece: Dictionary) -> bool: return not piece["player"].playing), "no music")
	Sound.still(false)
	await t.ticks(60)
	t.near(_winds(), usual, 0.002, "the wind is back")
	t.near(clock.volume_db, before, 0.5, "the clock steps back")
	Sound.still(true)
	await t.ticks(60)
	me.model.leave_deck()
	await t.ticks(60)
	t.ok(_winds() > 0.005, "in the air there is always wind")
	Game.to_harbour()


func test_it_ends_with_the_flight(t: Check) -> void:
	await _land(t)
	Sound.still(true)
	await t.ticks(40)
	Game.restart()
	await t.ticks(60)
	t.ok(not Sound._it._still and _winds() > 0.01, "a restart has its wind")
	Sound.still(true)
	Game.to_harbour()
	t.ok(not Sound._it._still, "nor does it reach the harbour")
	t.equal(t.errors(), [] as Array[String], "no error")
