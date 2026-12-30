extends RefCounted
## The Crack's layouts in grey blocks: flown by several hands, with the seconds at every place, knocks and room left.

const Pilots := preload("res://tests/flights_pilots.gd")
const Grey := preload("res://tests/crack/grey.gd")
## name: speed wanted in the last bend, m before it at which he brakes, seconds late, metres of wobble
const HANDS := {
	"good": [31.0, 34.0, 0.12, 1.0], "careful": [27.0, 90.0, 0.2, 2.0], "beginner": [29.0, 22.0, 0.35, 4.0],
	"clumsy": [29.0, 14.0, 0.5, 6.0], "no brake": [99.0, 0.0, 0.2, 2.0], "bold": [99.0, 0.0, 0.1, 0.8]}


func test_fly(t: Check) -> void:
	for layout: String in _layouts():
		for who: String in HANDS:
			for number in (3 if who in ["beginner", "clumsy", "no brake"] else 1):
				await _one(t, layout, who, number + 1)


## Pictures, with a window: along the line as "good" flies it, then from outside. CRACK_PICTURES=<folder>
func test_pictures(t: Check) -> void:
	var to := OS.get_environment("CRACK_PICTURES")
	for layout: String in _layouts():
		var shots: Array = JSON.parse_string(FileAccess.get_file_as_string("/tmp/claude-0/s/599889995537/scratchpad/levels/crack/%s/shots.json" % layout))
		var along: Array = shots.filter(func(one: Array) -> bool: return one.size() == 2)
		RenderingServer.render_loop_enabled = false
		var warm := [0]
		var watch := func(pilot: Object, _grey: Object) -> void:
			if along.is_empty() or pilot.metres < float(along[0][1]):
				RenderingServer.render_loop_enabled = false
				return
			RenderingServer.render_loop_enabled = true
			for layer: Node in t.tree.root.find_children("*", "CanvasLayer", true, false):
				(layer as CanvasLayer).visible = false
			warm[0] += 1
			if warm[0] >= 3:
				warm[0] = 0
				var shot: Array = along.pop_front()
				t.tree.root.get_texture().get_image().save_png("%s/%s-%s.png" % [to, layout, shot[0]])
		await _one(t, layout, "good", 1, watch)
		RenderingServer.render_loop_enabled = true
		var grey := Grey.new("/tmp/claude-0/s/599889995537/scratchpad/levels/crack/" + layout)
		Pilots.start("unfinished/crack")
		await t.ticks(2)
		grey.build(Game.world, "/tmp/claude-0/s/599889995537/scratchpad/levels/crack/" + layout)
		await t.ticks(2)
		grey.people(Game.world, JSON.parse_string(FileAccess.get_file_as_string("/tmp/claude-0/s/599889995537/scratchpad/levels/crack/%s/people.json" % layout)))
		for layer: Node in t.tree.root.find_children("*", "CanvasLayer", true, false):
			(layer as CanvasLayer).visible = false
		var camera := Camera3D.new()
		camera.far = 20000.0
		camera.cull_mask &= ~4
		Game.world.add_child(camera)
		for shot: Array in shots.filter(func(one: Array) -> bool: return one.size() == 4):
			camera.fov = shot[3]
			camera.look_at_from_position(Vector3(shot[1][0], shot[1][1], shot[1][2]), Vector3(shot[2][0], shot[2][1], shot[2][2]))
			camera.make_current()
			await t.ticks(3)
			for i in 2:
				await RenderingServer.frame_post_draw
			t.tree.root.get_texture().get_image().save_png("%s/%s-%s.png" % [to, layout, shot[0]])
		Game.to_harbour()
	t.ok(true, "")


func _layouts() -> Array:
	return Array(OS.get_environment("CRACK").split(",", false)) if OS.get_environment("CRACK") != "" else ["gorge"]


func _one(t: Check, layout: String, who: String, number: int, watch := Callable()) -> Dictionary:
	var folder := "/tmp/claude-0/s/599889995537/scratchpad/levels/crack/" + layout
	var grey := Grey.new(folder)
	var pilot := Threader.new(grey, who, number)
	var seen := {"room": 99.0, "where": Vector3.ZERO, "at": {}, "speed": {}, "built": false, "out": 0.0, "steep": 0.0}
	var each := func() -> void:
		if Game.world == null or Game.world.player == null:
			return
		var kite: Node3D = Game.world.player
		var room := -grey.empty(kite.position)
		if pilot.metres > float(grey.knots[2]["m"]) + 12.0 and pilot.metres < _end(grey) and room < seen["room"]:
			seen["room"] = room
			seen["where"] = kite.position
		for knot: Dictionary in grey.knots:
			if knot.has("name") and pilot.metres >= float(knot["m"]) and not seen["at"].has(knot["name"]):
				seen["at"][knot["name"]] = Game.world.runner.get(&"facts").seconds
				seen["speed"][knot["name"]] = kite.get(&"speed")
		if seen["out"] == 0.0 and kite.position.x > -80.0:
			seen["out"] = Game.world.runner.get(&"facts").seconds
		if watch.is_valid():
			watch.call(pilot, grey)
	var start: Array = [grey.way[0].x, grey.way[0].y, grey.way[0].z]
	var made := func(_map: LaneMap, _step: int) -> Object:
		if not seen["built"]:
			seen["built"] = true
			grey.build(Game.world, folder)
			if FileAccess.file_exists(folder + "/people.json"):
				grey.people(Game.world, JSON.parse_string(FileAccess.get_file_as_string(folder + "/people.json")))
			var to := grey.way[1] - grey.way[0]
			Game.world.put(Game.world.player, {"position": start, "yaw": rad_to_deg(atan2(to.x, -to.z)), "pitch": 0, "speed": 34})
		return pilot
	var how := await Pilots.fly(t, "unfinished/crack", made, 60.0, 1000, each)
	var beats: Array = []
	for called: String in seen["at"]:
		beats.append("%s %.1f s %.0f m/s" % [called, seen["at"][called], seen["speed"][called]])
	print("FLOWN %s, %s %d: %s; out %.1f s; least room %.0f m at %s, falls %d, knocks %d %s" % [layout, who, number, ", ".join(beats), seen["out"], seen["room"], Vector3i(seen["where"]), how["falls"], how["facts"].bumps, how["where"].slice(0, 7)])
	t.ok(who in ["no brake"] or how["falls"] == 0, "%s %d comes through %s" % [who, number, layout])
	return how


static func _end(grey: Object) -> float:
	for knot: Dictionary in grey.knots:
		if knot.get("name", "") == "exit":
			return float(knot["m"])
	return 0.0


## Flies along the line as somebody who sees it: towards a point ahead, a moment late, never quite there.
class Threader:
	extends RefCounted
	var metres := 0.0
	var _grey: Object = null
	var _way: PackedVector3Array = []
	var _far: PackedFloat32Array = [0.0]
	var _i := 0
	var _hand: Array = []
	var _bend := 0.0
	var _old: Array[KiteInput] = []
	var _chance := RandomNumberGenerator.new()
	var _off := Vector3.ZERO
	var _to_off := Vector3.ZERO
	var _again := 0.0

	func _init(grey: Object, who: String, number: int) -> void:
		_grey = grey
		_way = grey.way
		if who == "bold" and not grey.bold.is_empty():
			_way = grey.way.slice(0, int(grey.bold_from / 3.0))
			_way.append_array(grey.bold)
		_hand = HANDS[who]
		_chance.seed = number * 7 + who.length()
		for i in range(1, _way.size()):
			_far.append(_far[-1] + 3.0)
		for knot: Dictionary in grey.knots:
			if knot.get("name", "") == "last bend":
				_bend = float(knot["m"])

	func think(kite: Node3D, delta: float) -> KiteInput:
		var way := _way
		for i in range(_i, mini(_i + 12, way.size())):
			if way[i].distance_to(kite.position) < way[_i].distance_to(kite.position):
				_i = i
		metres = _far[_i]
		var speed: float = kite.get(&"speed")
		_again -= delta
		if _again <= 0.0:
			_again = 0.8
			var much: float = _hand[3]
			_to_off = Vector3(_chance.randf_range(-much, much), _chance.randf_range(-much, much) * 0.6, _chance.randf_range(-much, much))
		_off = _off.move_toward(_to_off, 8.0 * delta)
		var ahead := mini(_i + int(maxf(speed * 0.55, 12.0) / 3.0), way.size() - 1)
		var wish := Steering.toward(kite, way[ahead] + _off)
		var to_bend := _bend - 18.0 - metres
		if to_bend < _hand[1] and metres < _bend + 25.0 and speed > _hand[0]:
			wish.z = clampf((speed - _hand[0]) / 3.0, 0.0, 1.0)
		_old.append(Steering.ask(kite, wish))
		while _old.size() > int(_hand[2] * 60.0) + 1:
			_old.pop_front()
		return _old[0]
