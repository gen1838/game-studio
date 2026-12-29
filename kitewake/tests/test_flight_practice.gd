extends RefCounted
## Scripted pilots fly the first flight in the practice sky, from start to landing.

const Pilots := preload("res://tests/flight_pilots.gd")
const HEIGHT := "sky.second_island_height"


func test_reader_finishes(t: Check) -> void:
	var pilot := Pilots.Reader.new()
	var goals: Array[String] = []
	var listen := func(words: String) -> void: goals.append(words)
	Events.goal_changed.connect(listen)
	var told := await _course(t, pilot, 240.0)
	Events.goal_changed.disconnect(listen)
	t.ok(told["done"], "the pilot who reads the air: %s" % told)
	t.equal(told["falls"], 0, "falls")
	# The display shows the goals. The sky writes nothing itself, so nothing can cover it.
	var wanted: Array[String] = []
	var plan := PracticeCourse.new(Pilots.course().poles)
	for stage in plan.poles.size() + 2:
		plan.stage = stage
		wanted.append(plan.text())
	t.equal(goals, wanted, "each goal is told once, from the start to free flight")
	t.equal(Game.world.sky.find_children("*", "CanvasLayer", true, false).size(), 0, "layers of its own")


func test_beginner_finishes_with_every_device(t: Check) -> void:
	for hands: StringName in [PlayerPilot.STICK, PlayerPilot.KEYS, PlayerPilot.MOUSE]:
		for seed_value in Pilots.beginners():
			var pilot := Pilots.Beginner.new(hands, seed_value + 1)
			var told := await _course(t, pilot, 420.0)
			pilot.done()
			t.ok(told["done"], "beginner %d with %s: %s" % [seed_value + 1, hands, told])


## With crates or a bell on the line all the same is possible: circling up in warm air, and landing.
func test_beginner_finishes_with_a_load(t: Check) -> void:
	for load_name: StringName in [FlightModel.LIGHT, FlightModel.HEAVY]:
		for hands: StringName in [PlayerPilot.STICK, PlayerPilot.KEYS, PlayerPilot.MOUSE]:
			for seed_value in Pilots.beginners():
				var pilot := Pilots.Beginner.new(hands, seed_value + 1)
				var told := await _course(t, pilot, 600.0, load_name)
				pilot.done()
				print("FLOWN practice, %s, beginner %d with %s: %s" % [load_name, seed_value + 1, hands, told])
				t.ok(told["done"], "%s, beginner %d with %s: %s" % [load_name, seed_value + 1, hands, told])


## The second pole asks for warm air: flying straight at it must fail.
func test_second_pole_needs_warm_air(t: Check) -> void:
	var pilot := Pilots.Reader.new()
	pilot.uses_column = false
	var kite := Pilots.start(pilot)
	var course := Pilots.course()
	var second := course.poles[1]
	var highest := -INF
	for tick in 60 * 40:
		await t.ticks(1)
		if course.stage == 1 and Vector2(kite.position.x - second.x, kite.position.z - second.z).length() < 110.0:
			highest = kite.position.y - second.y
			break
	t.ok(course.stage == 1, "still short of the second pole")
	t.ok(highest < -5.0, "arrives %.0f m above the second island's ground, which is %.0f m higher" % [highest, Rules.num(HEIGHT)])


func _course(t: Check, pilot: Object, seconds: float, load_name := FlightModel.NOTHING) -> Dictionary:
	var kite := Pilots.start(pilot)
	var falls := 0
	var tick := 0
	while tick < seconds * 60.0:
		await t.ticks(1)
		tick += 1
		if Game.world.player != kite:
			# The game restarted: a new kite with the player's own pilot.
			falls += 1
			kite = Game.world.player
			kite.pilot = pilot
		kite.weight = load_name
		if Pilots.course().finished():
			break
	var times: Array[int] = []
	for time: float in Pilots.course().times:
		times.append(roundi(time))
	return {"done": Pilots.course().finished(), "times": times, "falls": falls, "hull": roundi(kite.hull), "stalls": pilot.get(&"stalls")}
