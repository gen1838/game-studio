extends RefCounted
## What a warning sounds like says whom it is for: an attack on you, an attack on somebody else, or a friend
## who has your attacker in her sights.

const ATTACKS: Array[String] = ["whistle_left", "whistle_behind", "whistle_right", "whistle_other"]


## Flies straight on, as an enemy or as a friend.
class Straight:
	extends RefCounted
	var friend := false

	func _init(is_friend := false) -> void:
		friend = is_friend

	func think(_kite: Node3D, _delta: float) -> KiteInput:
		return KiteInput.new()

	func bolt_damage() -> float:
		return 1.0


func _hush() -> void:
	Sound._it._quiet()
	Sound._it._cue_ready.clear()


## The calls that have sounded since _hush.
func _calls() -> Array[String]:
	var found: Array[String] = []
	for cue: String in Sound._it._cue_ready:
		if cue in ATTACKS or cue == "got_him":
			found.append(cue)
	return found


func test_whom_a_warning_is_for(t: Check) -> void:
	var sound := Sound._it
	Game.start_flight("first_flight", 1)
	var world := Game.world
	world.put(world.player, {"position": [0, 1500, 0]})
	var friend := world.add_kite(&"vesna", Straight.new(true), {"position": [25, 1500, 0]})
	var raider := world.add_kite(&"raider", Straight.new(), {"position": [0, 1500, -100]})
	await t.ticks(3)

	_hush()
	Events.attack_warned.emit(friend, raider)
	t.equal(_calls(), ["got_him"] as Array[String], "a friend at a raider")
	t.ok(sound._attackers.is_empty() and sound._fight_until < 0.0 and not sound._duck_until.has("warning"), "nothing else says danger")
	var stream := sound._streams["got_him.wav"]
	t.ok(sound._placed.any(func(voice: Dictionary) -> bool: return voice["player"].stream == stream and voice["player"].playing), "it comes from where she flies")
	Events.attack_ended.emit(friend)

	_hush()
	Events.attack_warned.emit(raider, friend)
	t.equal(_calls(), ["whistle_other"] as Array[String], "a raider at the friend")
	Events.attack_ended.emit(raider)

	_hush()
	Events.attack_warned.emit(raider, world.player)
	Events.attack_warned.emit(friend, raider)
	var both := _calls()
	t.ok(both.size() == 2 and both[0] in ATTACKS and both[0] != "whistle_other" and both[1] == "got_him", "both at once: %s" % [both])
	t.ok(sound._duck_until.has("warning") and sound._attackers.size() == 1, "the attack on you still comes first")
	Events.attack_ended.emit(friend)
	t.equal(sound._attackers.size(), 1, "her end does not end his attack")
	Events.attack_ended.emit(raider)
	t.equal(t.errors(), [] as Array[String], "no error")
	Game.to_harbour()


## No attack may be mistaken for it: other files, and never the same recording at another pitch.
func test_its_own_recording(t: Check) -> void:
	var cues: Dictionary = Sound._it._mix["cues"]
	for name: String in ATTACKS:
		t.ok(cues[name]["files"] != cues["got_him"]["files"], "not the recording of " + name)
	t.ok(Sound._it._streams["got_him.wav"].get_length() < 0.5, "over in half a second")


## Vesna herself, as in flight 16, with a raider ahead of her.
func test_vesna_calls(t: Check) -> void:
	Game.start_flight("first_flight", 1)
	var world := Game.world
	world.player.pilot = Straight.new()
	world.put(world.player, {"position": [0, 1500, 0]})
	var pilot := Vesna.new()
	pilot.setup({"friend": true, "long_shots": true})
	var vesna := world.add_kite(&"vesna", pilot, {"position": [25, 1500, 10]})
	var raider := world.add_kite(&"raider", Straight.new(), {"position": [25, 1500, -170]})
	var warned: Array[Node3D] = []
	var listen := func(kite: Node3D, target: Node3D) -> void:
		if kite == vesna:
			warned.append(target)
	Events.attack_warned.connect(listen)
	_hush()
	for i: int in 600:
		await t.ticks(1)
		if not warned.is_empty():
			break
	Events.attack_warned.disconnect(listen)
	t.equal(warned, [raider] as Array[Node3D], "she takes aim at the raider")
	t.equal(_calls(), ["got_him"] as Array[String], "her call, and no attack whistle")
	t.errors()
	Game.to_harbour()
