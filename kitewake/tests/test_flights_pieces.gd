extends RefCounted
## Each shared piece by itself, with a kite that is moved by hand.

const Pilots := preload("res://tests/flights_pilots.gd")
const FLIGHT := {
	"islands": ["doorstep"], "places": {"pole": [0, 100, 0], "far": [300, 100, 0]},
	"air": [{"id": "warm", "kind": "warm", "at": [500, 500], "top": 200}, {"id": "white", "kind": "cloud", "at": [0, 100, 900], "size": [100, 100, 100]}],
}


class Puppet:
	extends Node3D
	var speed := 30.0
	var velocity := Vector3.ZERO
	var marks: Array[String] = []
	func flags() -> Array[String]:
		return marks


func _facts(t: Check) -> FlightFacts:
	var facts := FlightFacts.new(LaneMap.new(FLIGHT))
	facts.player = Puppet.new()
	t.tree.root.add_child(facts.player)
	facts.player.position = Vector3(0.0, 100.0, 5000.0)
	return facts


func _move(piece: FlightPiece, to: Vector3) -> StringName:
	piece.facts.player.position = to
	piece.facts.update(1.0 / 60.0)
	return piece.tick(1.0 / 60.0)


func test_goto(t: Check) -> void:
	var facts := _facts(t)
	var piece := FlightPiece.make({"id": "a", "piece": "goto", "place": "far", "within": 30}, facts)
	t.equal(_move(piece, Vector3(260, 100, 0)), &"", "40 m away")
	t.equal(_move(piece, Vector3(275, 100, 0)), FlightPiece.DONE, "25 m away")
	facts.player.free()


func test_round(t: Check) -> void:
	var facts := _facts(t)
	var piece := FlightPiece.make({"id": "a", "piece": "round", "place": "pole"}, facts)
	for x in range(-100, 101, 2):
		t.ok(_move(piece, Vector3(x, 110, 20)) == &"", "straight past is not round")
	for way: float in [1.0, -1.0]:
		piece = FlightPiece.make({"id": "a", "piece": "round", "place": "pole"}, facts)
		var needed := 0
		while needed < 360 and _move(piece, Vector3(50, 0, 0).rotated(Vector3.UP, way * deg_to_rad(needed)) + Vector3(0, 110, 0)) == &"":
			needed += 1
		t.near(needed, 200.0, 2.0, "degrees until it counts")
	piece = FlightPiece.make({"id": "a", "piece": "round", "place": "pole"}, facts)
	for degrees in 720:
		t.ok(_move(piece, Vector3(50, 0, 0).rotated(Vector3.UP, deg_to_rad(degrees)) + Vector3(0, 200, 0)) == &"", "high above does not count")
	facts.player.free()


func test_climb(t: Check) -> void:
	var facts := _facts(t)
	var piece := FlightPiece.make({"id": "a", "piece": "climb", "to": 150, "place": "warm"}, facts)
	var column := facts.map.place("warm") * Vector3(1, 0, 1)
	t.equal(_move(piece, column + Vector3(0, 149, 0)), &"", "in the column, too low")
	t.equal(_move(piece, column + Vector3(500, 151, 0)), &"", "high enough, but not there yet")
	t.equal(_move(piece, column + Vector3(0, 151, 0)), FlightPiece.DONE, "in the column at the line")
	t.equal(_move(piece, column + Vector3(0, 400, 0)), FlightPiece.DONE, "or anywhere above it")
	facts.player.free()


func test_land(t: Check) -> void:
	var facts := _facts(t)
	var piece := FlightPiece.make({"id": "a", "piece": "land", "on": "doorstep.harbour"}, facts)
	t.equal(_move(piece, Vector3(0, 151, 0)), &"", "over the deck, still flying")
	facts.player.marks = ["landed"] as Array[String]
	t.equal(_move(piece, Vector3(0, 151, 0)), FlightPiece.DONE, "down")
	t.equal(_move(piece, Vector3(0, 151, 900)), &"", "down somewhere else")
	facts.player.free()


func test_race(t: Check) -> void:
	var facts := _facts(t)
	facts.kites["rival"] = Puppet.new()
	facts.kites["rival"].position = Vector3(100, 100, 0)
	var piece := FlightPiece.make({"id": "a", "piece": "race", "against": "rival", "place": "far", "within": 50}, facts)
	t.equal(_move(piece, Vector3(0, 100, 0)), &"", "on the way")
	t.near(piece.get(&"lead"), -100.0, 0.1, "metres behind")
	t.equal(_move(piece, Vector3(260, 100, 0)), FlightPiece.DONE, "there")
	facts.kites["rival"].free()
	facts.player.free()


func test_carry(t: Check) -> void:
	var facts := _facts(t)
	var step := {"id": "a", "piece": "carry", "from": "pole", "place": "far", "spoils": {"faster": 45, "slip": true, "bump": true}}
	var piece := FlightPiece.make(step, facts)
	t.equal(_move(piece, Vector3(300, 100, 0)), &"", "nothing to hand over yet")
	_move(piece, Vector3(0, 100, 0))
	t.equal(_move(piece, Vector3(200, 100, 0)), &"", "loaded")
	facts.player.speed = 50.0
	var ticks := 0
	while _move(piece, Vector3(200, 100, 0)) == &"" and ticks < 600:
		ticks += 1
	t.near(ticks, 90.0, 3.0, "ticks at 50 m/s until the goose has had enough")
	facts.player.speed = 30.0
	for spoil: String in ["slip", "bump"]:
		piece = FlightPiece.make(step, facts)
		_move(piece, Vector3(0, 100, 0))
		if spoil == "slip":
			facts.player.marks = ["slipping"] as Array[String]
		else:
			facts.bumps += 1
		t.equal(_move(piece, Vector3(200, 100, 0)), FlightPiece.FAILED, "a %s spoils it" % spoil)
		facts.player.marks = [] as Array[String]
	piece = FlightPiece.make(step, facts)
	_move(piece, Vector3(0, 100, 0))
	t.equal(_move(piece, Vector3(290, 100, 0)), FlightPiece.DONE, "brought")
	facts.player.free()


func test_a_piece_nobody_made_is_reported(t: Check) -> void:
	t.ok(FlightPiece.make({"id": "a", "piece": "juggle"}, null) == null, "none")
	t.equal(t.errors().size(), 1, "and said")


func test_conditions(t: Check) -> void:
	var facts := _facts(t)
	facts.update(2.0)
	t.ok(facts.is_true({"at": 2}) and not facts.is_true({"at": 3}), "at")
	t.ok(facts.is_true({"at": 2, "never_in": "warm"}) and not facts.is_true({"at": 3, "never_in": "warm"}), "every field must hold")
	t.ok(facts.is_true([{"at": 3}, {"at": 1}]), "a list: any of them")
	facts.player.position = Vector3(500, 100, 500)
	facts.update(2.0)
	t.ok(facts.is_true({"in": "warm", "been_in": "warm"}), "in the column")
	facts.player.position = Vector3(500, 100, 700)
	facts.update(1.0)
	t.ok(facts.is_true({"left": "warm"}) and not facts.is_true({"in": "warm"}), "fallen out of it")
	facts.said["hello"] = 6.0
	t.ok(not facts.is_true({"after": "hello"}), "not read yet")
	facts.update(1.0)
	t.ok(facts.is_true({"after": "hello"}) and not facts.is_true({"after": "hello", "wait": 3}), "read, but not three seconds ago")
	facts.player.free()


## A fall goes back to the last checkpoint with what was said and done. A restart begins again.
func test_checkpoints(t: Check) -> void:
	Pilots.start("pascos_stairs")
	await t.ticks(5)
	var runner: Node = Game.world.runner
	Game.world.player.set(&"pilot", Pilots.Idle.new())
	runner.call(&"skip_to", "washing")
	await t.ticks(5)
	t.equal(runner.get(&"step"), 1, "one step on")
	var spoken := runner.get(&"facts").said.size() as int
	t.ok(spoken > 0, "something was said")
	Events.kite_fell.emit(Game.world.player, "check")
	await t.ticks(int(Rules.num("sky.restart_time") * 60.0) + 8)
	runner = Game.world.runner
	t.equal(Game.phase, Game.FLYING, "flying again")
	t.equal(runner.get(&"step"), 1, "at the same step")
	t.ok(runner.get(&"facts").said.size() >= spoken, "nothing is said twice")
	t.near(Game.world.player.position.y, 176.0, 8.0, "at the checkpoint's height")
	t.ok(runner.get(&"facts").said.has("a1_f2_210"), "Pasco welcomes you back")
	Game.restart()
	await t.ticks(5)
	t.equal(Game.world.runner.get(&"step"), 0, "a restart by hand begins at the beginning")
	Game.to_harbour()


## A rival who was shot down stays down, whatever happens to the player afterwards: after a fall, and put back without one.
func test_the_fallen_stay_down(t: Check) -> void:
	for falls: bool in [true, false]:
		Pilots.start("unfinished/kind_regards")
		await t.ticks(5)
		# One rival: his fall ends the step, and the next one keeps a checkpoint.
		Game.world.runner.call(&"skip_to", "first")
		await t.ticks(5)
		await _shoot_down(t, "raider_a")
		t.equal((Game.world.runner.get(&"facts") as FlightFacts).step, "between", "on to the next step")
		await _back(t, falls)
		t.equal(_raiders(), [] as Array[String], "one rival, down: stays down, fall %s" % falls)
		# Two rivals, one of them down.
		Game.world.runner.call(&"skip_to", "home")
		await t.ticks(5)
		await _shoot_down(t, "raider_c")
		Game.world.runner.call(&"_keep", {"position": [330, 235, 2740], "yaw": 80, "speed": 30})
		await _back(t, falls)
		t.equal(_raiders(), ["raider_d"] as Array[String], "two rivals, one down: only the other is back, fall %s" % falls)
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		t.ok(facts.bout.hull("raider_d") > 0.0 and facts.bout.hull("raider_c") == 0.0, "with a hull of his own")
		Game.to_harbour()


func _shoot_down(t: Check, id: String) -> void:
	(Game.world.runner.get(&"facts").kites[id] as Kite).lose_hull(1000.0, "bolt")
	await t.ticks(5)


func _back(t: Check, falls: bool) -> void:
	if falls:
		(Game.world.player as Kite).lose_hull(1000.0, "rock")
		await t.ticks(int(Rules.num("sky.restart_time") * 60.0) + 30)
	else:
		Game.world.runner.call(&"back_to_checkpoint")
		await t.ticks(30)


func _raiders() -> Array[String]:
	var there: Array[String] = []
	for id: String in Game.world.runner.get(&"facts").kites:
		if id.begins_with("raider"):
			there.append(id)
	return there


## Flying away for ever brings you back.
func test_nobody_gets_lost(t: Check) -> void:
	Pilots.start("pascos_stairs")
	await t.ticks(5)
	Game.world.player.set(&"pilot", Pilots.Idle.new())
	Game.world.put(Game.world.player, {"position": [0, 200, -4000]})
	await t.ticks(60 * 11)
	t.ok(Game.world.player.position.length() < 600.0, "back near the start, found %s" % Game.world.player.position)
	Game.to_harbour()


func test_signing_the_book(t: Check) -> void:
	Game.load_progress("")
	var runner: GDScript = load("res://flights/runner.gd")
	runner.call(&"sign_book", [])
	t.ok(not Game.progress["flags"].has("signatures"), "nobody signed")
	runner.call(&"sign_book", ["tam"])
	runner.call(&"sign_book", ["barnaby"])
	runner.call(&"sign_book", ["tam"])
	t.equal(Game.progress["flags"]["signatures"], ["tam", "barnaby"], "each once, in order")
	Game.load_progress("")
