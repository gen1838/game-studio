extends RefCounted
## Pictures from a flight as a scripted player sees it, only when asked:
## KITEWAKE_PICTURES="<folder> <flight> <moment>,<moment>... [<step to begin with, or -> [<who flies>]]" with a window.
## A moment is seconds, or <step>+<seconds in it>. Draws only just before each one.

const Pilots := preload("res://tests/flights_pilots.gd")
## Long enough for the mirror too, which draws only every third time.
const WARM := 0.6


func test_pictures(t: Check) -> void:
	t.ok(true, "")
	var asked := OS.get_environment("KITEWAKE_PICTURES").split(" ", false)
	if asked.size() < 3:
		return
	var moments := Array(asked[2].split(","))
	var spent := [0.0]
	RenderingServer.render_loop_enabled = false
	var watch := func() -> void:
		spent[0] += 1.0 / 60.0
		if moments.is_empty():
			RenderingServer.render_loop_enabled = false
			Game.to_harbour()
			return
		if Game.world == null or Game.world.runner == null:
			return
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var moment: PackedStringArray = (moments[0] as String).split("+")
		var left: float = float(moment[0]) - spent[0]
		if moment.size() == 2:
			left = float(moment[1]) - facts.in_step if facts.step == moment[0] else INF
			if facts.step != moment[0] and moment[0] in facts.done:
				# That step was shorter than asked: no picture rather than an old one.
				print("NO PICTURE ", moments.pop_front())
				return
		RenderingServer.render_loop_enabled = left < WARM
		if RenderingServer.render_loop_enabled and Game.world != null and Game.world.sky != null:
			# Pilots.start() switches it off to save time, but it makes the white inside a cloud.
			Game.world.sky.set_process(true)
		if left <= 0.0:
			moments.pop_front()
			var file := "%s/%s-%03d-%s.png" % [asked[0], asked[1].get_file(), int(spent[0]), facts.step]
			(Engine.get_main_loop() as SceneTree).root.get_texture().get_image().save_png(file)
	var hands: Callable = Pilots.fighter("beginner", true, 1)
	match asked[1].get_file():
		"pascos_stairs":
			hands = Pilots.good(load("res://tests/test_flights_play.gd").STAIRS_GOOD)
		"nine_to_me":
			hands = load("res://tests/test_flights_rescue.gd").new().call(&"_hands", 1, false)
		"kind_regards":
			var regards: GDScript = load("res://tests/test_flights_regards.gd")
			hands = func(_map: LaneMap, _step: int) -> Object: return regards.new().call(&"hands")
		"furnace_breath":
			var furnace: GDScript = load("res://tests/test_flights_furnace.gd")
			hands = func(_map: LaneMap, _step: int) -> Object: return furnace.new().call(&"hands")
		"everyone_wants_metal":
			var metal: GDScript = load("res://tests/test_flights_metal.gd")
			hands = func(_map: LaneMap, _step: int) -> Object: return metal.new().call(&"hands")
		"two_kites":
			var two: GDScript = load("res://tests/test_flights_bell.gd")
			hands = func(_map: LaneMap, _step: int) -> Object: return two.new().call(&"hands")
		"as_agreed":
			var agreed: GDScript = load("res://tests/test_flights_agreed.gd")
			hands = func(_map: LaneMap, _step: int) -> Object: return agreed.new().call(&"hands")
		"worst_pilots_pace":
			var leader: Object = load("res://tests/test_flights_crossing.gd").Leader.new(asked[4] if asked.size() > 4 else "beginner", 1)
			hands = func(_map: LaneMap, _step: int) -> Object: return leader
		"the_toll":
			hands = func(_map: LaneMap, _step: int) -> Object: return load("res://tests/test_flights_toll.gd").new().call(&"hands")
		"soup":
			hands = func(_map: LaneMap, _step: int) -> Object: return load("res://tests/test_flights_soup.gd").Shadow.new("clouds", 1)
		"please_bank_left":
			hands = func(map: LaneMap, _step: int) -> Object: return load("res://tests/test_flights_bank.gd").Closer.new(map, "rocks beginner", 1)
		"the_goose":
			var goose: GDScript = load("res://tests/test_flights_goose.gd")
			hands = func(_map: LaneMap, _step: int) -> Object: return goose.new().call(&"hands")
		"both_of_us", "nobody_saw", "lamp_at_sunday":
			var sunday: GDScript = load("res://tests/test_flights_%s.gd" % {"both_of_us": "fergus", "nobody_saw": "nobody_saw", "lamp_at_sunday": "lamp"}[asked[1].get_file()])
			hands = func(_map: LaneMap, _step: int) -> Object: return sunday.new().call(&"hands")
	await Pilots.fly(t, asked[1], hands, 900.0, 1000, watch, asked[3] if asked.size() > 3 and asked[3] != "-" else "")
	RenderingServer.render_loop_enabled = true
