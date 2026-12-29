extends RefCounted
## Private. Films moments of a real flight as rows of pictures.
const Pilots := preload("res://tests/flights_pilots.gd")
var job: Dictionary
var tick := 0
var due: Dictionary = {}
var now_file := ""
var taken: Dictionary = {}

func _want(what: String, kite: Variant) -> void:
	var mine: bool = kite == null or kite == Game.world.player
	for film: Dictionary in job["films"]:
		if film["on"] != what or film.get("who", "any") == ("rival" if mine else "player"):
			continue
		var name: String = film["name"]
		if tick < int(film.get("after", 0.0) * 60) or taken.get(name, 0) >= int(film.get("most", 1)) or tick < taken.get(name + "_t", -1):
			continue
		if film.has("within") and kite != null and (kite as Node3D).position.distance_to(Game.world.player.position) > film["within"]:
			continue
		if film.has("in_view") and not _seen(kite):
			continue
		var n: int = taken.get(name, 0)
		taken[name] = n + 1
		var i := 0
		for at: float in film["at"]:
			var when := tick + maxi(roundi(at * 60), 0)
			while due.has(when): when += 1
			due[when] = "%s/%s_%d_%02d.png" % [job["out"], name, n, i]
			taken[name + "_t"] = when
			i += 1
		print("FILM %s %d at %.2f s, %.0f m away" % [name, n, tick / 60.0, 0.0 if mine else (kite as Node3D).position.distance_to(Game.world.player.position)])

func _seen(kite: Node3D) -> bool:
	var camera := Game.get_viewport().get_camera_3d()
	return camera != null and camera.is_position_in_frustum(kite.global_position)

func _drawn() -> void:
	if now_file != "":
		Game.get_viewport().get_texture().get_image().save_png(now_file)
		now_file = ""

func _look() -> void:
	tick += 1
	if tick == 1:
		Game.world.sky.set_process(true)
		Options.put("reduce_motion", job.get("calm", false))
		Events.phase_changed.emit(&"flying", &"flying")
	if job.has("clock"):
		for at: float in job["clock"]:
			if tick == roundi(at * 60):
				due[tick] = "%s/clock_%06.2f.png" % [job["out"], at]
	if job.has("weak"):
		# Only to see the fall sooner.
		for kite: Node3D in Game.world.kites():
			if kite != Game.world.player and float(kite.get(&"hull")) > job["weak"]:
				kite.set(&"hull", job["weak"])
	if job.has("put") and tick == int(job["put"]["tick"]):
		Game.world.put(Game.world.player, job["put"]["me"])
		for kite: Node3D in Game.world.kites():
			if kite != Game.world.player and job["put"].has("him"):
				Game.world.put(kite, job["put"]["him"])
				if job["put"].get("fell", false):
					kite.call(&"lose_hull", 1000.0, "rock")
	var on := false
	for k in 3:
		on = on or due.has(tick + k)
	RenderingServer.render_loop_enabled = on
	now_file = due.get(tick, "")

func test_film(t: Check) -> void:
	job = JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("FILM")))
	DirAccess.make_dir_recursive_absolute(job["out"])
	RenderingServer.render_loop_enabled = false
	RenderingServer.frame_post_draw.connect(_drawn)
	var hooks := {
		"bolt_fired": func(k: Node3D, _a: Vector3, _b: Vector3) -> void: _want("bolt_fired", k),
		"bolt_hit": func(k: Node3D, _b: Node3D, _d: float, _p: Vector3) -> void: _want("bolt_hit", k),
		"kite_opened": func(k: Node3D, _s: float) -> void: _want("kite_opened", k),
		"kite_closed": func(k: Node3D) -> void: _want("kite_closed", k),
		"kite_fell": func(k: Node3D, _r: String) -> void: _want("kite_fell", k),
		"kite_slipped": func(k: Node3D, _r: Vector2) -> void: _want("kite_slipped", k),
		"attack_warned": func(k: Node3D, _r: Node3D) -> void: _want("attack_warned", k),
		"landed": func(k: Node3D, _r: float) -> void: _want("landed", k),
		"took_off": func(k: Node3D) -> void: _want("took_off", k),
		"bell_rung": func(k: Node3D, _p: Vector3) -> void: _want("bell_rung", k),
	}
	for s: String in hooks:
		Events.connect(s, hooks[s])
	var pilot: Callable
	if job.has("shadow"):
		var soup: GDScript = load("res://tests/test_flights_soup.gd")
		pilot = func(_map: LaneMap, _step: int) -> Object: return soup.get(&"Shadow").new(job["shadow"], 1)
	elif job.has("path"):
		pilot = Pilots.good(job["path"])
	else:
		pilot = Pilots.fighter(job.get("who", "beginner"), job.get("climbs", true), int(job.get("seed", 1)))
	var how := await Pilots.fly(t, job["flight"], pilot, job.get("seconds", 60.0), 1000, _look, job.get("from_step", ""))
	RenderingServer.render_loop_enabled = true
	print("FILM end %.1f s, falls %d, %s" % [how["seconds"], how["falls"], how["ended"]])
	t.ok(true, "")
