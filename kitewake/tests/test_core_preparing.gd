extends RefCounted
## Nothing may be drawn in flight in a way that was not drawn before it (core/preparing.gd): the graphics driver
## would compile it then, and the flight would stop for up to two seconds.

const Pilots := preload("res://tests/flights_pilots.gd")
const Play := preload("res://tests/test_flights_play.gd")


## Looks at the ways themselves and measures no time, so it needs no graphics card.
func test_no_new_way_of_drawing_in_flight(t: Check) -> void:
	WorldSky.always_visible = true
	var hands: Dictionary[String, Callable] = {
		"the_letter": Pilots.good(Play.LETTER_WARM),
		"pascos_stairs": Pilots.good(Play.STAIRS_GOOD),
		"first_whistle": Pilots.fighter("beginner", true, 1),
	}
	for flight in hands:
		var known: Dictionary[String, bool] = {}
		var late: Dictionary[String, String] = {}
		var state := {"tick": 0}
		await Pilots.fly(t, flight, hands[flight], 240.0, 1000, func() -> void:
			state["tick"] += 1
			if state["tick"] % 30 != 1 or Game.world.sky == null:
				return
			for node: GeometryInstance3D in Game.world.find_children("*", "GeometryInstance3D", true, false):
				for way in Preparing.ways(node):
					if state["tick"] == 1:
						known[way] = true
					elif not known.has(way) and not late.has(way):
						late[way] = "%s after %.0f s" % [Game.world.get_path_to(node), state["tick"] / 60.0])
		t.ok(known.size() > 5, "%s: only %d ways were found at its start" % [flight, known.size()])
		for way in late:
			t.ok(false, "%s: \"%s\" is first there in flight: %s" % [flight, way, late[way]])
	WorldSky.always_visible = false


## Ladle's fires stand far from the start and show only from near. The cover has to find them all the same.
func test_fires_are_prepared(t: Check) -> void:
	WorldSky.always_visible = true
	Game.start_flight("ring_for_ladle", 1)
	var found := {}
	for node in Preparing.missing(Game.world):
		for way in Preparing.ways(node):
			found[way.get_slice(",", 0)] = true
	for shader: String in ["fire.gdshader", "furnace_glow.gdshader"]:
		t.ok(found.has(shader), "%s is not drawn before the flight" % shader)
	Game.to_harbour()
	WorldSky.always_visible = false


## Stands in for the node that changes how things are drawn (group `look_switch`).
class Look extends Node:
	var seen: Array[Dictionary] = []

	func _init() -> void:
		add_to_group(&"look_switch")

	func refresh() -> void:
		seen.append({"preparing": Game.preparing, "nodes": Game.world.find_children("*", "", true, false).size(), "player": Game.world.player})


## The look has its say once a start, with all of the flight there, and before the ways of drawing are counted.
func test_drawn_look_comes_before_preparing(t: Check) -> void:
	var look := Look.new()
	t.tree.root.add_child(look)
	Preparing.on = true
	Preparing._done.clear()
	Game.start_flight("the_letter", 1)
	t.ok(Game.preparing, "the flight is prepared")
	t.equal(look.seen, [{"preparing": false, "nodes": Game.world.find_children("*", "", true, false).size(), "player": Game.world.player}], "at the start")
	while Game.preparing:
		await RenderingServer.frame_post_draw
	Game.restart()
	t.equal(look.seen.size(), 2, "calls after a restart")
	t.equal(look.seen[-1]["player"], Game.world.player, "the kite it sees after a restart")
	Game.to_harbour()
	Preparing.on = false
	look.free()


## The clock stands still behind the cover, all that was held back is shown again, and nothing is left behind.
func test_drawn_preparing(t: Check) -> void:
	Preparing.on = true
	Game.start_flight("first_flight", 1)
	t.ok(Game.preparing and t.tree.paused, "the first flight of a program is prepared")
	var first := Preparing.missing(Game.world).size()
	var nodes := Game.world.find_children("*", "", true, false).size()
	t.ok(first > 3, "only %d things to prepare" % first)
	var pictures := 0
	while Game.preparing and pictures < 200:
		await RenderingServer.frame_post_draw
		pictures += 1
		t.equal(Game.tick, 0, "the clock while preparing") if Game.preparing else null
	t.ok(not Game.preparing and not t.tree.paused, "it ends by itself")
	t.equal(Preparing.missing(Game.world).size(), 0, "what is still to prepare")
	t.equal(Game.world.find_children("*", "", true, false).size(), nodes, "nodes in the world afterwards")
	await t.ticks(5)
	t.ok(Game.tick > 0, "the flight goes on")
	Game.restart()
	t.ok(not Game.preparing, "a restart has nothing to prepare")
	Game.to_harbour()
	Preparing.on = false
