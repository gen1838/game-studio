extends Node
## QA's own driver. Copied over core/driver/test_driver.gd in a private copy of the commit, never in the product.
## `-- --qa=<session.gd> --out=<folder>` plays a session with real key, mouse and gamepad events.

class Watch:
	extends Logger
	var lock := Mutex.new()
	var errors: Array[String] = []
	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _n: bool, type: int, traces: Array[ScriptBacktrace]) -> void:
		var place := "%s:%d %s" % [file, line, function]
		for t: ScriptBacktrace in traces:
			if t.get_frame_count() > 0:
				place = "%s:%d %s" % [t.get_frame_file(0), t.get_frame_line(0), t.get_frame_function(0)]
				break
		var s := "%s %s (%s)" % ["WARN" if type == ERROR_TYPE_WARNING else "ERROR", rationale if rationale else code, place]
		lock.lock()
		if s not in errors: errors.append(s)
		lock.unlock()
	func _log_message(_m: String, _e: bool) -> void: pass

var watch := Watch.new()
var out := ""
var f: FileAccess
var ticks := 0
var texts := {}
var told_errors := 0
var session: Node
var state_every := 30
var held := {}
var drawing := false
var free_drawing := false

func _init() -> void:
	OS.add_logger(watch)

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	process_physics_priority = 1000
	var path := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--qa="): path = a.trim_prefix("--qa=")
		if a.begins_with("--out="): out = a.trim_prefix("--out=")
	if path.is_empty(): return
	f = FileAccess.open(out + "/log.txt", FileAccess.WRITE)
	for s: Dictionary in Events.get_script().get_script_signal_list():
		var n: String = s["name"]
		Events.connect(n, func(...v: Array) -> void: note("EVENT %s %s" % [n, " ".join(v.map(plain))]))
	Events.gate_passed.connect(func(k: Node3D, _i: Variant) -> void: if k == P: gates += 1)
	var g := GDScript.new()
	g.source_code = FileAccess.get_file_as_string(path)
	if g.reload() != OK:
		note("SESSION DOES NOT COMPILE"); get_tree().quit(3); return
	session = g.new()
	session.set("d", self)
	add_child(session)
	begin.call_deferred()

func begin() -> void:
	note("BUILD %s size %s" % [Game.build_id, get_window().size])
	RenderingServer.render_loop_enabled = false
	await session.call("play")
	note("SAVE FILE " + FileAccess.get_file_as_string("user://save.json"))
	note("END errors=%d" % watch.errors.size())
	f.flush()
	await Game.quit(0)

func plain(v: Variant) -> String:
	if v is Node: return String(v.name)
	if v is Vector3: return "(%.0f,%.0f,%.0f)" % [v.x, v.y, v.z]
	if v is float: return "%.2f" % v
	return str(v)

func t() -> float: return ticks / 60.0

func note(s: String) -> void:
	f.store_line("%7.2f %s" % [t(), s]); f.flush()

func _physics_process(_d: float) -> void:
	if f == null: return
	ticks += 1
	# The loading cover waits for real pictures.
	if Game.preparing != RenderingServer.render_loop_enabled and not free_drawing:
		RenderingServer.render_loop_enabled = Game.preparing
		note("LOADING COVER %s, wall %.1f s" % ["up" if Game.preparing else "gone", Time.get_ticks_msec() / 1000.0])
	while told_errors < watch.errors.size():
		note(watch.errors[told_errors]); told_errors += 1
	if ticks % 3 == 0: read_screen()
	if ticks % 6 == 0: more_words()
	if ticks % state_every == 0 and Game.world != null and Game.world.player != null and is_instance_valid(Game.world.player):
		var p: Node3D = Game.world.player
		var s := "STATE %s pos=%s v=%.1f hull=%s flags=%s" % [Game.phase, plain(p.position), p.speed, plain(p.hull), p.flags()]
		for k: Node3D in Game.world.kites():
			if k != p: s += " | %s %s v=%.0f hull=%s %s" % [k.name, plain(k.position), k.speed, plain(k.hull), k.flags()]
		note(s)

## Every text a player can see, noted when it appears or goes.
func seen() -> Dictionary:
	var now := {}
	walk(get_tree().root, now)
	return now
func walk(n: Node, now: Dictionary) -> void:
	if n is CanvasItem and not n.visible: return
	if n is CanvasLayer and not n.visible: return
	if n is CanvasItem and n.modulate.a < 0.05: return
	for prop: String in ["text", "words"]:
		var v: Variant = n.get(prop) if n is Control else null
		if v is String and not v.is_empty(): now[v] = n.get_path()
	for c: Node in n.get_children(): walk(c, now)
func read_screen() -> void:
	var now := seen()
	for s: String in now:
		if not texts.has(s): note("TEXT+ %s   <%s>" % [s.replace("\n", " / "), String(now[s]).get_file()])
	for s: String in texts:
		if not now.has(s): note("TEXT- %s" % s.replace("\n", " / "))
	texts = now
func sees(part: String) -> bool:
	for s: String in seen():
		if s.containsn(part): return true
	return false

func wait(seconds: float) -> void:
	for i: int in maxi(1, roundi(seconds * 60)): await get_tree().physics_frame
func until(what: Callable, limit: float) -> bool:
	var end := ticks + int(limit * 60)
	while ticks < end:
		if what.call(): return true
		await get_tree().physics_frame
	return false

func snap(name: String) -> void:
	await get_tree().physics_frame
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png(out + "/" + name + ".png")
	note("PICTURE %s  wall %.0f s" % [name, Time.get_ticks_msec() / 1000.0])

# ---- hands
func key(code: int, down: bool) -> void:
	if held.get(code, false) == down: return
	held[code] = down
	var e := InputEventKey.new()
	e.physical_keycode = code; e.keycode = code; e.pressed = down
	if code >= 32 and code < 127: e.unicode = code
	Input.parse_input_event(e)
func tap(code: int, seconds: float = 0.08) -> void:
	key(code, true); await wait(seconds); key(code, false); await wait(0.05)
func let_go() -> void:
	for c: int in held.keys(): key(c, false)
func mouse(dx: float, dy: float) -> void:
	var e := InputEventMouseMotion.new()
	e.relative = Vector2(dx, dy); e.screen_relative = Vector2(dx, dy)
	e.position = get_viewport().get_mouse_position()
	Input.parse_input_event(e)
func point(at: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = at; e.global_position = at; e.relative = Vector2(1, 1); e.screen_relative = Vector2(1, 1)
	Input.parse_input_event(e)
func button(index: int, down: bool, at: Vector2 = Vector2(640, 360)) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = index; e.pressed = down; e.position = at; e.global_position = at
	Input.parse_input_event(e)
func click_on(part: String) -> bool:
	for c: Node in get_tree().root.find_children("*", "Control", true, false):
		if c.is_visible_in_tree() and c.get("text") is String and String(c.get("text")).containsn(part):
			var at: Vector2 = c.get_global_transform_with_canvas() * (c.size / 2)
			at = get_viewport().get_screen_transform() * at
			point(at); await wait(0.1); button(1, true, at); await wait(0.08); button(1, false, at); await wait(0.1)
			return true
	note("NOT FOUND TO CLICK: " + part)
	return false
func pad(b: int, down: bool) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = b; e.pressed = down; e.pressure = 1.0 if down else 0.0
	Input.parse_input_event(e)
func pad_tap(b: int) -> void:
	pad(b, true); await wait(0.1); pad(b, false); await wait(0.1)
func axis(a: int, v: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = a; e.axis_value = v
	Input.parse_input_event(e)

# ---- what the ui says without a text property
var air_text := ""
var talk_text := ""
var stamp := 0
var gates := 0
var more := {}
func more_words() -> void:
	var ui: Node = get_tree().root.find_child("Ui", true, false)
	for n: Node in get_tree().root.find_children("*", "Control", true, false):
		if n is UiTalk and n.is_visible_in_tree():
			var l: Dictionary = n.now()
			var s := "%s: %s" % [l.get("who", ""), l.get("text", "")]
			if s != talk_text:
				talk_text = s; note("TALK " + s.replace("\n", " / "))
		if n is UiLesson or n is UiAirSign:
			var c := ""
			if n is UiLesson and n.is_visible_in_tree() and not n.now.is_empty():
				c = "LESSON %s | %s" % [Words.text(n.now["goal"]), "Done" if n.is_done() else Words.text(n.now["hint"])]
			elif n is UiAirSign and n.is_visible_in_tree(): c = "SIGN " + n.what
			var called := "lesson" if n is UiLesson else "sign"
			if c != more.get(called, ""):
				more[called] = c; note(c if c else called.to_upper() + " (gone)")
		if n is UiAirLine:
			var a := ""
			if n.visible and not n._now.is_empty(): a = "%s: %s" % [n._now["who"], n._now["text"]]
			if a != air_text:
				air_text = a; note("AIR " + (a if a else "(gone)"))
func walls() -> void: note("WALL %.1f" % (Time.get_ticks_msec() / 1000.0))

# ---- flying by hand
var P: Node3D:
	get: return Game.world.player if Game.world != null and is_instance_valid(Game.world.player) else null
var style := "mouse"   # mouse, keys, pad
var clumsy := 0.0      # 0 good .. 1 bad
var rng := RandomNumberGenerator.new()
var _want := Vector2.ZERO
var _next_look := 0
func flying() -> bool: return Game.phase == &"flying" and P != null and not Game.preparing
## Steer towards a yaw (degrees, 0 = towards Doorstep, 90 = right) and a pitch. Hands look again only every `react` ticks.
func steer_to(yaw_deg: float, pitch_deg: float, react: int = 10) -> void:
	if not flying(): return
	var m: Object = P.model
	if ticks >= _next_look:
		_next_look = ticks + react + rng.randi_range(0, int(20 * clumsy))
		var yaw_now := rad_to_deg(-m.yaw)
		var err := wrapf(yaw_deg - yaw_now, -180, 180)
		_want = Vector2(clampf(err / 35.0, -1, 1), pitch_deg)
		if clumsy > 0: _want += Vector2(rng.randfn(0, 0.35 * clumsy), rng.randfn(0, 9 * clumsy))
		_want.x = clampf(_want.x, -1, 1)
	hands()
func hands() -> void:
	var m: Object = P.model
	var pilot: Object = P.pilot
	match style:
		"mouse":
			var dx := clampf((_want.x - pilot.lean) * 260, -35, 35)
			var aim: float = pilot.aim_pitch if pilot.device == &"mouse" else m.pitch
			var dy := clampf(-(_want.y - rad_to_deg(aim)) / 0.13, -35, 35)
			if absf(dx) + absf(dy) > 1: mouse(roundf(dx), roundf(dy))
		"keys":
			if OS.get_environment("QA_FINE") == "2":   # short taps, as a practised hand does
				var up: float = clampf((_want.y - rad_to_deg(m.pitch)) / 12.0, -1, 1)
				key(KEY_LEFT, _want.x < pilot._keys.x - 0.12); key(KEY_RIGHT, _want.x > pilot._keys.x + 0.12)
				key(KEY_UP, up > pilot._keys.y + 0.12); key(KEY_DOWN, up < pilot._keys.y - 0.12)
				return
			var fine := 0.06 if OS.get_environment("QA_FINE") else 0.25
			key(KEY_LEFT, _want.x < -fine); key(KEY_RIGHT, _want.x > fine)
			var pe: float = _want.y - rad_to_deg(m.pitch)
			var few := 1.5 if OS.get_environment("QA_FINE") else 5.0
			key(KEY_UP, pe > few); key(KEY_DOWN, pe < -few)
		"pad":
			var pe2: float = _want.y - rad_to_deg(m.pitch)
			axis(0, _want.x); axis(1, clampf(-pe2 / 15.0, -1, 1))
func aim_at(to: Vector3) -> Vector2:
	var v: Vector3 = to - P.position
	return Vector2(rad_to_deg(atan2(v.x, -v.z)), rad_to_deg(atan2(v.y, Vector2(v.x, v.z).length())))
func brake(down: bool) -> void:
	if style == "pad": axis(4, 1.0 if down else 0.0)
	else: key(KEY_SPACE, down)
## Fly at a point until within `near` metres. Climbs no steeper than `up` degrees.
func go(to: Vector3, near: float = 30, limit: float = 60, up: float = 12, fast: float = 99) -> bool:
	var end := ticks + int(limit * 60)
	while ticks < end and flying():
		var v: Vector3 = P.position - to
		if v.length() < near: brake(false); return true
		var a := aim_at(to)
		steer_to(a.x, clampf(a.y, -50, up if P.speed > 22 else -8))
		brake(P.speed > fast)
		await get_tree().physics_frame
	brake(false)
	note("GO ended early: %s to %s" % [Game.phase, plain(to)])
	return false
## Circle round a point until this height.
func circle(at: Vector3, height: float, limit: float = 60, radius: float = 32) -> bool:
	var end := ticks + int(limit * 60)
	while ticks < end and flying():
		if P.position.y >= height: return true
		var v: Vector3 = P.position - at; v.y = 0
		var around := Vector3(-v.z, 0, v.x).normalized()
		var dir := around - v.normalized() * clampf((v.length() - radius) / 25.0, -1, 1)
		steer_to(rad_to_deg(atan2(dir.x, -dir.z)) , 2, 4)
		await get_tree().physics_frame
	return false
## Glide to a deck: line up from +z, spread, touch down.
func land(deck: Vector3, limit: float = 60) -> bool:
	var end := ticks + int(limit * 60)
	while ticks < end and flying():
		if P.model.landed: note("DOWN on deck"); await wait(1.5); brake(false); return true
		var v: Vector3 = deck - P.position
		var a := aim_at(deck + Vector3(0, 1, 12))
		steer_to(a.x, clampf(a.y, -40, 5), 5)
		var dist := Vector2(v.x, v.z).length()
		brake(P.speed > 21 and dist < 150)
		await get_tree().physics_frame
	brake(false)
	return Game.phase == &"harbour"

# ---- a fight, as somebody who has read the hints. plan: "climb" (warm air between attacks), "chase", "nothing"
var warned := -1
func fight(plan: String, limit: float, react_slip: float = 0.5, slip_ok: bool = true, columns: Array = []) -> void:
	var end := ticks + int(limit * 60)
	var w := func(_k: Node3D, target: Node3D) -> void:
		if target == P: warned = ticks
	Events.attack_warned.connect(w)
	var firing := false
	var side := 1
	while ticks < end and Game.phase in [&"flying", &"down", &"paused"]:
		if not flying():
			await get_tree().physics_frame; continue
		var foe: Node3D = null
		for k: Node3D in Game.world.kites():
			if k != P: foe = k
		if warned > 0 and ticks - warned > react_slip * 60:
			warned = -1
			if slip_ok:
				side = -side
				key(KEY_SHIFT, true); key(KEY_D if side > 0 else KEY_A, true)
				await wait(0.1)
				key(KEY_D, false); key(KEY_A, false); key(KEY_SHIFT, false)
				if plan == "design":   # the plan of game-design.md: slip, then dive, then follow him up with that speed
					var away := rad_to_deg(-P.model.yaw)
					for i: int in 80:
						if not flying(): break
						steer_to(away, -35, 3)
						await get_tree().physics_frame
				if not flying(): continue
		var shoot := false
		if plan != "nothing" and foe != null and is_instance_valid(foe):
			var gap: Vector3 = foe.position - P.position
			var lead: Vector3 = foe.position + foe.velocity * (gap.length() / 120.0)
			var a := aim_at(lead)
			var h: Vector3 = P.velocity.normalized()
			var off := rad_to_deg(h.angle_to(gap.normalized()))
			shoot = off < 9 and gap.length() < 140
			var go_for: bool = plan == "chase" or "open" in foe.flags() or (gap.length() < 160 and off < 50)
			if go_for or columns.is_empty():
				steer_to(a.x, clampf(a.y, -45, 25 if P.speed > 26 else -5), 6)
			else:
				var best: Vector3 = columns[0]
				for c: Vector3 in columns:
					if Vector2(c.x - P.position.x, c.z - P.position.z).length() < Vector2(best.x - P.position.x, best.z - P.position.z).length(): best = c
				var v: Vector3 = P.position - best; v.y = 0
				if v.length() > 90:
					var b := aim_at(Vector3(best.x, P.position.y, best.z)); steer_to(b.x, 2, 6)
				elif P.position.y < 390:
					var around := Vector3(-v.z, 0, v.x).normalized()
					var dir := around - v.normalized() * clampf((v.length() - (45 if plan == "design" else 34)) / 25.0, -1, 1)
					steer_to(rad_to_deg(atan2(dir.x, -dir.z)), 2, 4)
				else: steer_to(a.x, clampf(a.y, -30, 5), 6)
		if shoot != firing:
			firing = shoot
			if style == "pad": axis(5, 1.0 if firing else 0.0)
			else: button(1, firing)
		await get_tree().physics_frame
	if firing: button(1, false); axis(5, 0.0)
	Events.attack_warned.disconnect(w)

func read_talk(name: String, pictures: bool = true) -> void:
	for i: int in 40:
		if not sees("Skip the talk"): break
		await wait(2.5)
		if pictures: await snap("%s_%02d" % [name, i])
		await tap(KEY_ENTER)
		await wait(0.1)

## A sensible human: keeps speed, flies straight when the whistle comes, slips, then goes for him while he is in front.
## `climbs`: uses warm air between attacks. `react`: seconds until the slip. Shots only when well aimed.
func fight2(limit: float, react: float, climbs: bool, columns: Array, aim_noise: float = 0.0) -> void:
	var end := ticks + int(limit * 60)
	var st := {"warn": -1, "over": -9999}
	var w := func(_k: Node3D, target: Node3D) -> void:
		if target == P: st["warn"] = ticks
	var o := func(_k: Node3D) -> void: st["over"] = ticks
	Events.attack_warned.connect(w); Events.attack_ended.connect(o)
	var firing := false
	var side := 1
	var column := Vector3.INF
	while ticks < end and Game.phase in [&"flying", &"down", &"paused"]:
		if not flying(): await get_tree().physics_frame; st["warn"] = -1; continue
		var foe: Node3D = null
		for k: Node3D in Game.world.kites():
			if k != P: foe = k
		if foe == null: await get_tree().physics_frame; continue
		var shoot := false
		var here := rad_to_deg(-P.model.yaw)
		if st["warn"] > 0:
			steer_to(here, -3, 6)
			if ticks - st["warn"] > react * 60:
				st["warn"] = -1; side = -side
				key(KEY_SHIFT, true); key(KEY_D if side > 0 else KEY_A, true); await wait(0.1)
				key(KEY_D, false); key(KEY_A, false); key(KEY_SHIFT, false)
				if not flying(): continue
		var gap: Vector3 = foe.position - P.position
		var dist := gap.length()
		var lead: Vector3 = foe.position + (foe.velocity) * (dist / 150.0)
		var a := aim_at(lead)
		var off := rad_to_deg(P.velocity.normalized().angle_to((lead - P.position).normalized()))
		var hot: bool = "open" in foe.flags() or ticks - st["over"] < 180
		if st["warn"] < 0:
			if (hot and dist < 220) or (dist < 150 and off < 40):
				var up := 40.0 if P.speed > 30 else (20.0 if P.speed > 24 else 0.0)
				steer_to(a.x + rng.randfn(0, aim_noise), clampf(a.y + rng.randfn(0, aim_noise), -50, up), 3)
				shoot = off < 7 and dist < 170
			elif climbs and P.position.y < 370:
				if column == Vector3.INF or ticks % 600 == 0:
					column = columns[0]
					for c: Vector3 in columns:
						if Vector2(c.x - P.position.x, c.z - P.position.z).length() < Vector2(column.x - P.position.x, column.z - P.position.z).length(): column = c
				var v: Vector3 = P.position - column; v.y = 0
				if v.length() > 90: steer_to(aim_at(Vector3(column.x, 0, column.z)).x, 0, 6)
				else:
					var dir: Vector3 = Vector3(-v.z, 0, v.x).normalized() - v.normalized() * clampf((v.length() - 42) / 25.0, -1, 1)
					steer_to(rad_to_deg(atan2(dir.x, -dir.z)), -2 if P.speed < 27 else 1, 4)
			else: steer_to(a.x, clampf(a.y, -30, 8 if P.speed > 27 else -4), 10)
		if shoot != firing:
			firing = shoot
			if style == "pad": axis(5, 1.0 if firing else 0.0)
			else: button(1, firing)
		await get_tree().physics_frame
	button(1, false); axis(5, 0.0)
	Events.attack_warned.disconnect(w); Events.attack_ended.disconnect(o)

# ---- do words cover Tam, the aim or a rival? (call watch_words once; results in the log, first case of each kind as picture)
var cover := {}
var cover_on := false
func screen_box(points: Array) -> Rect2:
	var cam := get_viewport().get_camera_3d()
	var box := Rect2()
	var first := true
	for q: Vector3 in points:
		if cam.is_position_behind(q): return Rect2()
		var s: Vector2 = cam.unproject_position(q)
		s = s * (_disp().size / Vector2(get_viewport().get_visible_rect().size))
		if first: box = Rect2(s, Vector2.ZERO); first = false
		else: box = box.expand(s)
	return box
func _disp() -> Control:
	for n: Node in get_tree().root.find_children("*", "Control", true, false):
		if n.get("air_line") != null and n.get("prompt") != null: return n
	return null
func tam_box() -> Rect2:
	var look: Node3D = P.get_node("Look")
	var at: Vector3 = look.kite.pilot_at
	var pts := []
	for o: Vector3 in [Vector3(-0.4, 0.9, 0), Vector3(0.4, 0.9, 0), Vector3(-0.3, -1.1, 0), Vector3(0.3, -1.1, 0)]: pts.append(look.global_transform * (at + o))
	return screen_box(pts)
func watch_words(seconds_each: float = 0.1) -> void:
	cover_on = true
	while cover_on:
		await wait(seconds_each)
		if not flying(): continue
		var disp := _disp()
		if disp == null or not disp.visible: continue
		cover["all"] = cover.get("all", 0.0) + seconds_each
		var things := {"tam": tam_box(), "wing": screen_box(P.get_node("Look").tip_points())}
		var cam := get_viewport().get_camera_3d()
		var a: Vector3 = disp.aim_point(P)
		if not cam.is_position_behind(a) and Game.world.kites().size() > 1: things["aim"] = screen_box([a]).grow(12)
		for k: Node3D in Game.world.kites():
			if k != P and k.position.distance_to(P.position) < 700 and k.has_node("Look"):
				var b := screen_box(k.get_node("Look").tip_points() + [k.global_position])
				if b != Rect2(): things["rival"] = b.grow(3)
		var parts: Dictionary = disp.parts.duplicate()
		for part: String in parts:
			var alpha := 1.0
			if part == "goal": alpha = disp.prompt.modulate.a
			if part == "talk": alpha = disp.air_line.modulate.a
			for what: String in things:
				if parts[part].intersects(things[what]):
					var name := "%s_over_%s" % [part.get_slice(" ", 0), what] + ("_thin" if alpha < 0.9 else "")
					cover[name] = cover.get(name, 0.0) + seconds_each
					if cover[name] < seconds_each * 1.5 or (what != "wing" and is_equal_approx(cover[name], 1.0)):
						note("COVER %s: %s over %s, alpha %.2f" % [name, parts[part], things[what], alpha])
						await snap("cover_" + name)
func words_result() -> void:
	cover_on = false
	note("COVER RESULT %s" % JSON.stringify(cover))

# ---- the lesson of flight 1, done as its card says. The player looks at the card, then moves.
func lesson_move() -> String:
	var r: Variant = Game.world.runner.get(&"lesson") if flying() and is_instance_valid(Game.world.runner) else null
	return r["move"] if r is Dictionary and not r.is_empty() and float(r["share"]) < 1.0 else ("done" if r is Dictionary and not r.is_empty() else "")
func learn(at: Vector3, limit: float = 150, pictures: bool = true) -> bool:
	await until(func() -> bool: return lesson_move() != "", 3)
	var end := ticks + int(limit * 60)
	var last := ""
	var since := 0
	var shots := {}
	while ticks < end and flying():
		var m := lesson_move()
		if m == "": return true
		if m != last:
			note("DOING %s" % m); last = m; since = ticks
		var here := rad_to_deg(-P.model.yaw)
		if ticks - since < 60 and m != "circle": steer_to(aim_at(at).x, 0)
		elif m == "dive": steer_to(aim_at(at).x, -30)
		elif m == "climb": steer_to(aim_at(at).x, 30)
		elif m == "circle":
			var v: Vector3 = P.position - at; v.y = 0
			if v.length() > 120: steer_to(aim_at(at).x, 3)
			else:
				var dir: Vector3 = Vector3(-v.z, 0, v.x).normalized() - v.normalized() * clampf((v.length() - 34) / 25.0, -1, 1)
				steer_to(rad_to_deg(atan2(dir.x, -dir.z)), 2, 4)
		if pictures and ticks - since == 90 and not shots.has(m): shots[m] = 1; await snap("lesson_%s_a" % m)
		elif pictures and ticks - since == 330 and not shots.has(m + "b"): shots[m + "b"] = 1; await snap("lesson_%s_b" % m)
		await get_tree().physics_frame
	return false
## One press of whatever says "yes" on this device, on the button with these words.
func choose(words: String) -> void:
	if style == "mouse": await click_on(words)
	elif style == "pad": await pad_tap(JOY_BUTTON_A)
	else: await tap(KEY_ENTER)
