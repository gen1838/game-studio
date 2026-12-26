class_name UiDisplay
extends Control
## The in-flight display. Shows only what the kites and the rules say; it owns no state of the game.
## Left plate: speed and height. Right plate: kite and shots, only when there is shooting, or you are hurt.
## Over the left plate: what the air does, and why the nose eases. Right of the middle: the steps of the warm-up.
## Middle: aim, the word over an open rival, and rings where a bell answers.

const ROW := 30.0
## Speeds shown on the bar, in m/s.
const BAR_FROM := 6.0
const BAR_TO := 66.0
const BELL_SECONDS := 1.4
const SAME_BELL := 0.3
## Marks for something beside the picture stay this far inside it.
const INSET := 46.0
const TOP := 12.0
## Words stay this far from the line through the middle of the screen.
const MIDDLE := 180.0
## The card of the warm-up a little farther, because in a circle, and with open wings, a wing tip hangs down beside it.
const STEP_FROM := 224.0
## The goal is narrower than speech, because the wing tip comes near it, and more so on a less wide screen.
const GOAL_LEAST := 300.0
const GOAL_MOST := 370.0
const WING := 0.36
## How much is left of words that something passes behind, and metres up to which it matters.
const THIN := 0.25
const WATCHED_TO := 700.0
## Words thin out before a kite gets there: so many seconds ahead.
const AHEAD := 0.35
## Seconds for which "start again" must be held. Its key lies beside those that steer and slip.
const HOLD_AGAIN := 0.6

var mirror := UiMirror.new()
var prompt := UiPrompt.new()
var air_line := UiAirLine.new()
var lesson := UiLesson.new()
var air_sign := UiAirSign.new()

## Everything that has a place of its own on the screen right now: "speed", "kite", "goal", "talk", "mirror",
## "warning", "banner", "lesson", "sign", and the names. Nothing may cover anything else; tests/test_ui_flight.gd checks it.
var parts: Dictionary[String, Rect2] = {}

## Tam and her wings on the screen, in this picture.
var _own: Array[Rect2] = []
## Where each kite stood on the screen in the last picture, by its instance.
var _was: Dictionary[int, Vector2] = {}
## How far the goal has made room for the sign below it.
var _lifted := 0.0
## Why the player fell last: "bolt", "rock" or "cloud_sea".
var _fell_by := ""
## On which side the way home was last, -1 or 1, so that the arrow does not jump while it lies straight behind.
var _side := 1.0
var _open_rivals: Dictionary[Node3D, float] = {}
## Bells on their way or just heard. Each: {"at": Vector3, "from": seconds, "false": bool, "who": id or "",
## "kite": its instance, "struck": seconds}.
var _rings: Array[Dictionary] = []
var _faces := UiFaces.new()
## How long "start again" has been held; -1 after it has worked, until the button is let go.
var _again := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	# A restart comes before anybody else's part of the tick, right after Game.
	process_physics_priority = -90
	for part: Control in [mirror, prompt, air_line, lesson, air_sign]:
		add_child(part)
	Events.flight_started.connect(func(_flight: String, _seed: int) -> void: clear())
	Events.kite_fell.connect(func(kite: Node3D, reason: String) -> void: _fell_by = reason if _is_player(kite) else _fell_by)
	Events.kite_opened.connect(func(kite: Node3D, seconds: float) -> void:
		if not _is_player(kite) and UiMirror.is_here(kite):
			UiMirror.when_gone(kite, _close)
			_open_rivals[kite] = Game.seconds() + seconds)
	Events.kite_closed.connect(_close)
	Events.kite_removed.connect(_close)
	Events.bell_answered.connect(_bell)
	Events.bell_rung.connect(func(kite: Node3D, at: Vector3) -> void:
		if _ear().distance_to(at) <= Rules.num("later.bell_reach"):
			_bell(kite, at, false))


func _close(kite: Node3D) -> void:
	_open_rivals.erase(kite)


## Starts the flight again once the button has been held; a ring shows how long. Let go, nothing happens.
## After a fall there is nothing to lose, so one press is enough.
func _physics_process(delta: float) -> void:
	if Game.phase == Game.DOWN and Input.is_action_just_pressed(&"restart"):
		_again = -1.0
		Game.restart()
	elif not Input.is_action_pressed(&"restart"):
		_again = 0.0
	elif Game.phase not in [Game.FLYING, Game.DOWN]:
		_again = -1.0
	elif _again >= 0.0:
		_again += delta
		if _again >= HOLD_AGAIN:
			_again = -1.0
			Game.restart()


func clear() -> void:
	_lifted = 0.0
	air_sign.clear()
	_open_rivals.clear()
	_rings.clear()
	mirror.clear()
	prompt.clear()
	prompt.goal = ""
	air_line.clear()


## Distance of the plates from the left and right edge. On very wide screens they come in towards the eye.
func edge() -> float:
	return maxf(UiLook.MARGIN, (size.x - 1500.0) * 0.5)


## Shows a bell when its sound arrives, as somebody who hears it would notice it.
func _bell(kite: Node3D, at: Vector3, false_bell: bool) -> void:
	if not Options.on("sound_signs") or Game.world == null or not is_instance_valid(Game.world.player) or _is_player(kite):
		return
	# A bell may have no kite, but the kite of a flight that is over has no bell.
	if kite != null and not UiMirror.is_here(kite):
		return
	var id := kite.get_instance_id() if is_instance_valid(kite) else 0
	for ring: Dictionary in _rings:
		# One stroke may come as bell_rung and as bell_answered.
		if id != 0 and ring["kite"] == id and Game.seconds() - ring["struck"] < SAME_BELL:
			return
	var arrives := Game.seconds() + _ear().distance_to(at) / Rules.num("later.bell_sound_speed")
	# Nobody can tell whose bell a false one is.
	var who := "" if false_bell else _faces.who_flies(kite)
	_rings.append({"at": at, "from": arrives, "false": false_bell, "who": who, "kite": id, "struck": Game.seconds()})


func _ear() -> Vector3:
	var camera := get_viewport().get_camera_3d()
	return camera.global_position if camera != null else Vector3.ZERO


## Size of the two plates in the lower corners. The words between them must fit the space that is left.
func plate_size() -> Vector2:
	var step := ROW * UiLook.text_scale
	return Vector2(30.0 + 234.0 * lerpf(1.0, UiLook.text_scale, 0.85), step * 2.0 + 18.0)


## The right plate has no row for shots in a flight without a crossbow.
func _kite_plate() -> Vector2:
	return plate_size() - Vector2(0.0, 0.0 if is_armed() else ROW * UiLook.text_scale)


func _is_player(kite: Node3D) -> bool:
	return Game.world != null and kite == Game.world.player


func _process(delta: float) -> void:
	if not visible or Game.world == null or not is_instance_valid(Game.world.player):
		return
	for i: int in range(_rings.size() - 1, -1, -1):
		if Game.seconds() - _rings[i]["from"] > BELL_SECONDS:
			_rings.remove_at(i)
	var plate := plate_size()
	# Tam, the kite, the aim and nearly every target are in the middle: in a climb the aim goes up to the top,
	# in a dive the kite goes down to the foot. So words stand at the left, speech above and the goal below.
	var room := size.x * 0.5 - edge() - MIDDLE
	air_line.place(Vector2(edge(), TOP), room)
	var most := clampf(size.x * 0.5 - size.y * WING - edge(), GOAL_LEAST, GOAL_MOST)
	var foot := size.y - UiLook.MARGIN - plate.y - 10.0
	air_sign.place(Vector2(edge(), foot), mirror.in_danger())
	_lifted = move_toward(_lifted, air_sign.size.y + 8.0 if air_sign.visible else 0.0, delta * 400.0)
	if air_sign.visible:
		_lifted = maxf(_lifted, air_sign.size.y + 8.0)
	# Beside Tam, where her wings and her feet never come. A hurt kite's plate stays below it.
	lesson.place(Vector2(size.x * 0.5 + STEP_FROM, size.y - UiLook.MARGIN - (_kite_plate().y + 10.0 if _shows_kite(Game.world.player) else 0.0)), size.x * 0.5 - edge() - STEP_FROM, delta)
	if mirror.in_danger() or Game.phase == Game.DOWN:
		lesson.visible = false
	prompt.place(Vector2(edge(), foot - _lifted), most, true)
	var watched := _watched(delta)
	_see_through(air_line, watched, 1.0, delta)
	# One thing at a time: a step of the warm-up has its own words, and the nose is more urgent.
	_see_through(prompt, watched, 0.0 if lesson.visible or air_sign.what in ["ease", "turn"] else 1.0, delta)
	mirror.position = Vector2((size.x - mirror.size.x) * 0.5, 12.0)
	# Whoever has fallen needs no mirror, and the banner needs the middle.
	mirror.visible = Game.phase != Game.DOWN
	_collect_parts(plate)
	queue_redraw()


## Where the aim and every kite ahead stand on the screen, and where the kites will be in a moment.
func _watched(delta: float) -> Array[Vector2]:
	var found: Array[Vector2] = []
	var here: Dictionary[int, Vector2] = {}
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return found
	var aim := aim_point(Game.world.player)
	if not camera.is_position_behind(aim):
		found.append(_to_screen(camera, aim))
	for kite: Node3D in Game.world.kites():
		var place := kite.get_global_transform_interpolated().origin
		if _is_player(kite) or camera.is_position_behind(place) or place.distance_to(camera.global_position) > WATCHED_TO:
			continue
		var at := _to_screen(camera, place)
		var id := kite.get_instance_id()
		here[id] = at
		var way: Vector2 = (at - _was.get(id, at)) / maxf(delta, 0.001) * AHEAD
		for i: int in 4:
			found.append(at + way * i / 3.0)
	_was = here
	return found


## Words never hide a kite or the aim: while one is under them, they thin out.
func _see_through(words: Control, watched: Array[Vector2], usual: float, delta: float) -> void:
	var box := words.get_rect().grow(20.0)
	var to := minf(usual, THIN) if watched.any(box.has_point) else usual
	# What takes their place counts at once, and so does a kite that is there before the words are.
	var new: bool = not words.visible or not parts.values().any(func(box_before: Rect2) -> bool: return box_before == words.get_rect())
	words.modulate.a = to if usual <= 0.0 or new and to < usual else move_toward(words.modulate.a, to, delta * (10.0 if to < words.modulate.a else 5.0))


func _collect_parts(plate: Vector2) -> void:
	var kite := Game.world.player
	parts.clear()
	parts["speed"] = Rect2(Vector2(edge(), size.y - UiLook.MARGIN - plate.y), plate)
	if _shows_kite(kite):
		parts["kite"] = Rect2(size - Vector2(edge(), UiLook.MARGIN) - _kite_plate(), _kite_plate())
	if _again > 0.0:
		var tall := 64.0 * lerpf(1.0, UiLook.text_scale, 0.5)
		var wide := tall + 22.0 + UiLook.font().get_string_size(UiText.of("restart_hold"), HORIZONTAL_ALIGNMENT_LEFT, -1, UiLook.size(UiLook.BODY)).x
		var top := lesson.position.y if lesson.visible else size.y - UiLook.MARGIN - plate.y
		parts["again"] = Rect2(Vector2(size.x - edge() - wide, top - 12.0 - tall), Vector2(wide, tall))
	if prompt.visible and prompt.modulate.a > 0.0:
		parts["goal"] = prompt.get_rect()
	if lesson.visible:
		parts["lesson"] = lesson.get_rect()
	if air_sign.visible:
		parts["sign"] = air_sign.get_rect()
	if air_line.visible:
		parts["talk"] = air_line.get_rect()
	if mirror.visible:
		for part: String in mirror.parts:
			parts[part] = Rect2(mirror.position + mirror.parts[part].position, mirror.parts[part].size)
	if Game.phase == Game.DOWN:
		parts["banner"] = _banner_box(_down_foot(), _down_words(), UiText.of("down_help"))


## The ring fills while the button is held.
func _draw_again(box: Rect2) -> void:
	draw_style_box(UiPaper.tag(UiLook.PLATE, 9), box)
	var middle := box.position + Vector2(box.size.y * 0.5 + 2.0, box.size.y * 0.5)
	var radius := box.size.y * 0.3
	draw_arc(middle, radius, 0.0, TAU, 48, UiLook.INK, 13.0, true)
	draw_arc(middle, radius, 0.0, TAU, 48, UiLook.PLATE, 8.0, true)
	draw_arc(middle, radius, -PI * 0.5, -PI * 0.5 + TAU * clampf(_again / HOLD_AGAIN, 0.0, 1.0), 48, UiLook.FOCUS, 8.0, true)
	var font := UiLook.font()
	var high := UiLook.size(UiLook.BODY)
	draw_string(font, Vector2(box.position.x + box.size.y + 6.0, middle.y + (font.get_ascent(high) - font.get_descent(high)) * 0.5), UiText.of("restart_hold"), HORIZONTAL_ALIGNMENT_LEFT, -1, high, UiLook.INK)


func _shows_kite(kite: Node3D) -> bool:
	return is_armed() or _number(kite, "hull") < Rules.num("player_kite.hull")


## A name in the sky, beside everything that is there already.
## `also`: what else it must not cover, besides Tam and her wings.
func _name(words: String, at: Vector2, also: Array[Rect2] = []) -> void:
	parts["sky %d" % parts.size()] = UiLook.name_tag(self, words, at, Rect2(Vector2.ZERO, size).grow(-8.0), _parts_taken() + _own + also)


func _parts_taken() -> Array[Rect2]:
	return Array(parts.values(), TYPE_RECT2, &"", null)


func _draw() -> void:
	if Game.world == null or not is_instance_valid(Game.world.player):
		return
	var kite := Game.world.player
	var camera := get_viewport().get_camera_3d()
	_own = _own_kite(camera, kite) if camera != null else []
	_draw_rings()
	_draw_rivals(kite)
	_draw_friends_attackers()
	_draw_way()
	_draw_left(kite)
	if _shows_kite(kite):
		_draw_right(kite)
	if parts.has("again"):
		_draw_again(parts["again"])
	if Game.phase == Game.DOWN:
		_banner(_down_foot(), _down_words(), UiText.of("down_help"), UiLook.CALM)


## A little above the middle, or lower where a long line in large words comes down so far.
func _down_foot() -> Vector2:
	var foot := Vector2(size.x * 0.5, size.y * 0.42)
	var box := _banner_box(foot, _down_words(), UiText.of("down_help"))
	if air_line.visible and box.intersects(air_line.get_rect().grow(10.0)):
		foot.y = air_line.get_rect().end.y + 14.0 + box.size.y
	return foot


## Not every fall ends in the cloud.
func _down_words() -> String:
	return UiText.of("down_hit" if _fell_by in ["bolt", "rock"] else "down")


## A flight's file may say "crossbow": true or false. Otherwise: whenever somebody else is in the air.
static func is_armed() -> bool:
	return Game.world.flight.get("crossbow", Game.world.kites().size() > 1)


func _flags(kite: Node3D) -> Array:
	return kite.call(&"flags") if kite.has_method(&"flags") else []


func _number(kite: Node3D, field: StringName) -> float:
	var found: Variant = kite.get(field)
	return float(found) if found is float or found is int else 0.0


# Plates

func _draw_left(kite: Node3D) -> void:
	var plate := plate_size()
	var box := Rect2(Vector2(edge(), size.y - UiLook.MARGIN - plate.y), plate)
	draw_style_box(UiPaper.tag(UiLook.PLATE, 3), box)
	var step := ROW * UiLook.text_scale
	var speed := _number(kite, &"speed")
	var stall := Rules.num("flight.stall_speed")
	var landed := "landed" in _flags(kite)
	var slow := not landed and (speed < stall + 3.0 or "stalled" in _flags(kite))
	var at := box.position + Vector2(15.0, 9.0)
	var bar := _row(at, step, plate.x, UiText.of("slow" if slow else "speed"), str(roundi(speed)), slow, air_sign.slowing)
	_bar_line(bar)
	var zone := Rect2(bar.position, Vector2(_on_bar(bar, stall) - bar.position.x, bar.size.y))
	draw_rect(zone, Color(UiLook.DANGER, 0.9))
	for x: float in range(int(zone.position.x) + 2, int(zone.end.x), 7):
		draw_line(Vector2(x, zone.end.y), Vector2(minf(x + 7.0, zone.end.x), zone.position.y), UiLook.PLATE, 2.0, true)
	var asked: Variant = kite.get(&"asked")
	if asked is KiteInput and asked.spread > 0.1:
		# While the wings are open: the fastest speed that still lands.
		var land := _on_bar(bar, Rules.num("flight.landing_speed_max"))
		draw_line(Vector2(land, bar.position.y - 6.0), Vector2(land, bar.end.y + 5.0), UiLook.INK, 3.0, true)
		draw_line(Vector2(land - 14.0, bar.end.y + 5.0), Vector2(land, bar.end.y + 5.0), UiLook.INK, 3.0, true)
	_marker(Vector2(_on_bar(bar, speed), bar.get_center().y), air_sign.slowing)

	var above := kite.global_position.y - Game.world.sea_level
	var low := above < 30.0 and not landed
	bar = _row(at + Vector2(0.0, step), step, plate.x, UiText.of("low" if low else "height"), str(roundi(above)), low)
	_bar_line(bar)
	# Won or lost right now: one, two or three arrows between the number and its bar.
	var pace := absf(air_sign.climbing)
	if pace > 0.8 and not landed:
		var arrow := 15.0 * lerpf(1.0, UiLook.text_scale, 0.6)
		UiAirSign.chevrons(self, Vector2(bar.position.x - arrow * 0.5 - 12.0, bar.get_center().y), 1 if pace < 5.0 else 2 if pace < 12.0 else 3, -signf(air_sign.climbing), arrow, UiLook.INK)
	var puff := bar.size.y * (0.75 if not low else 1.1)
	for i: int in 3:
		var centre := Vector2(bar.position.x + 4.0 + i * puff * 0.95, bar.get_center().y + 1.0)
		UiLook.piece(self, UiLook.ring(centre, Vector2(puff, puff) * (0.85 - i * 0.18), 14), UiLook.LIGHT, 2.0)
	_marker(Vector2(lerpf(bar.position.x, bar.end.x, clampf(above / Rules.num("later.flying_room_start"), 0.0, 1.0)), bar.get_center().y))


func _draw_right(kite: Node3D) -> void:
	var plate := _kite_plate()
	var box := Rect2(size - Vector2(edge(), UiLook.MARGIN) - plate, plate)
	draw_style_box(UiPaper.tag(UiLook.PLATE, 4), box)
	var step := ROW * UiLook.text_scale
	var at := box.position + Vector2(15.0, 9.0)
	var full := Rules.num("player_kite.hull")
	var hull := _number(kite, &"hull")
	var bar := _row(at, step, plate.x, UiText.of("kite"), str(ceili(maxf(hull, 0.0))), hull <= full * 0.34)
	# Five patches of cloth. A lost one leaves an empty, stitched place.
	var gap := 5.0
	var wide := (bar.size.x - gap * 4.0) / 5.0
	for i: int in 5:
		var patch := Rect2(bar.position.x + i * (wide + gap), bar.position.y - 2.0, wide, bar.size.y + 4.0)
		var part := clampf(hull / full * 5.0 - i, 0.0, 1.0)
		draw_rect(patch, Color(UiLook.INK, 0.16))
		if part > 0.02:
			draw_rect(Rect2(patch.position, Vector2(patch.size.x * part, patch.size.y)), UiLook.DANGER if hull <= full * 0.34 else UiLook.FOCUS)
		draw_rect(patch, UiLook.INK, false, 2.0)
	if not is_armed():
		return
	var most := roundi(Rules.num("player_arms.spring_size"))
	var shots := _number(kite, &"shots")
	bar = _row(at + Vector2(0.0, step), step, plate.x, UiText.of("shots"), str(floori(shots)), shots < 1.0)
	var pace := bar.size.x / most
	for i: int in most:
		var x := bar.position.x + (i + 0.5) * pace
		var part := clampf(shots - i, 0.0, 1.0)
		var top := Vector2(x, bar.position.y - 5.0)
		var foot := Vector2(x, bar.end.y + 5.0)
		draw_line(top, foot, Color(UiLook.INK, 0.3), 2.0, true)
		if part > 0.02:
			draw_line(foot, foot.lerp(top, part), UiLook.INK if part >= 1.0 else UiLook.METAL.darkened(0.25), 5.0, true)
		if part >= 1.0:
			draw_colored_polygon(PackedVector2Array([top + Vector2(-4.5, 3.0), top + Vector2(0, -4.0), top + Vector2(4.5, 3.0)]), UiLook.INK)


## One row of a plate: name, number, and the space that is left for its picture.
func _row(at: Vector2, step: float, wide: float, called: String, number: String, urgent: bool, slowing := 0.0) -> Rect2:
	var font := UiLook.font()
	var high := UiLook.size(UiLook.SMALL)
	var base := at.y + (step + font.get_ascent(high) - font.get_descent(high)) * 0.5
	var name_wide := 62.0 * UiLook.text_scale
	if slowing > 0.1:
		# The whole row stands out as a dark flag whose tip sinks, before anything happens.
		var low := step * 0.28 * slowing
		var flag := PackedVector2Array([Vector2(at.x - 8.0, at.y + 1.0), Vector2(at.x + name_wide - 1.0, at.y + 1.0 + low * 0.5), Vector2(at.x + name_wide - 1.0, at.y + step - 1.0 + low), Vector2(at.x - 8.0, at.y + step - 1.0)])
		draw_colored_polygon(flag, UiLook.INK)
	if urgent:
		draw_rect(Rect2(at.x - 5.0, at.y + 2.0, name_wide + 4.0, step - 4.0), UiLook.DANGER)
	draw_string(font, Vector2(at.x, base), called, HORIZONTAL_ALIGNMENT_LEFT, -1, high, UiLook.LIGHT if urgent or slowing > 0.1 else UiLook.INK)
	var digits := step * 0.62
	var number_wide := 52.0 * UiLook.text_scale
	UiLook.letters(self, number, Vector2(at.x + name_wide + number_wide - UiLook.letters_width(number, digits) - 4.0, at.y + (step - digits) * 0.5), digits, UiLook.INK)
	var from := at.x + name_wide + number_wide + 12.0 + 20.0 * lerpf(1.0, UiLook.text_scale, 0.6)
	return Rect2(from, at.y + step * 0.5 - 5.0, at.x + wide - 32.0 - from, 10.0)


func _bar_line(bar: Rect2) -> void:
	var y := bar.get_center().y
	draw_line(Vector2(bar.position.x, y), Vector2(bar.end.x, y), UiLook.INK, 3.0, true)
	draw_line(Vector2(bar.end.x, y - 5.0), Vector2(bar.end.x, y + 5.0), UiLook.INK, 3.0, true)


func _on_bar(bar: Rect2, speed: float) -> float:
	return lerpf(bar.position.x, bar.end.x, clampf(inverse_lerp(BAR_FROM, BAR_TO, speed), 0.0, 1.0))


## A small kite. While speed runs out it turns into an arrow that points down: nose down.
func _marker(at: Vector2, slowing := 0.0) -> void:
	var shape := PackedVector2Array()
	for each: Array in [[Vector2(0, -11), Vector2(0, -7)], [Vector2(8, -2), Vector2(14, -13)], [Vector2(0, 11), Vector2(0, 15)], [Vector2(-8, -2), Vector2(-14, -13)]]:
		shape.append(at + (each[0] as Vector2).lerp(each[1], slowing))
	UiLook.piece(self, shape, UiLook.FOCUS, 2.5)


func _banner_letter() -> float:
	return 34.0 * lerpf(1.0, UiLook.text_scale, 0.6)


func _banner_box(foot: Vector2, big: String, small: String) -> Rect2:
	var text := UiLook.size(UiLook.BODY)
	var wide := maxf(UiLook.letters_width(big, _banner_letter()), UiLook.font().get_string_size(small, HORIZONTAL_ALIGNMENT_LEFT, -1, text).x)
	var tall := _banner_letter() + UiLook.font().get_height(text) + 30.0
	return Rect2(foot - Vector2(wide * 0.5 + 24.0, tall), Vector2(wide + 48.0, tall))


## Its lower edge is at `foot`.
func _banner(foot: Vector2, big: String, small: String, colour := UiLook.DANGER) -> void:
	var font := UiLook.font()
	var letter := _banner_letter()
	var text := UiLook.size(UiLook.BODY)
	var box := _banner_box(foot, big, small)
	var paper := UiPaper.tag(colour, 6)
	paper.stitch = UiLook.PLATE
	draw_style_box(paper, box)
	UiLook.letters(self, big, Vector2(foot.x - UiLook.letters_width(big, letter) * 0.5, box.position.y + 18.0), letter, UiLook.LIGHT)
	draw_string(font, Vector2(box.position.x, box.position.y + letter + 22.0 + font.get_ascent(text)), small, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, text, UiLook.LIGHT)


# Marks in the sky

## Where a bolt would go, 150 m ahead. In a rough wake the aim swings about, and the ring with it.
static func aim_point(kite: Node3D) -> Vector3:
	var pose := kite.get_global_transform_interpolated()
	var way: Vector3 = kite.call(&"aim_way") if kite.has_method(&"aim_way") else Vector3.FORWARD
	return pose.origin + pose.basis * way * 150.0


## Where the crossbow points, and the word over a rival that is open. The strokes round him are look/effects/marks.gd.
func _draw_rivals(kite: Node3D) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null or Game.phase == Game.DOWN or not is_armed():
		return
	var busy: Array[Rect2] = []
	var ahead := aim_point(kite)
	if not camera.is_position_behind(ahead):
		var at := _to_screen(camera, ahead)
		for paint: Array in [[UiLook.INK, 5.0], [UiLook.LIGHT, 2.0]]:
			draw_arc(at, 15.0, 0.0, TAU, 32, paint[0], paint[1], true)
			draw_circle(at, 1.0 + paint[1] * 0.5, paint[0], true, -1.0, true)
		busy.append(Rect2(at, Vector2.ZERO).grow(20.0))
	var open: Array[Vector2] = []
	for rival: Node3D in _open_rivals:
		if not is_instance_valid(rival) or Game.seconds() > _open_rivals[rival] + 0.1:
			continue
		var place := rival.get_global_transform_interpolated().origin
		if camera.is_position_behind(place):
			continue
		var at := _to_screen(camera, place)
		# Beside the picture there are no strokes, and a word alone would point at nothing.
		if Rect2(Vector2.ZERO, size).has_point(at):
			open.append(at - Vector2(0.0, _strokes(camera, place)))
			busy.append(Rect2(at, Vector2.ZERO).grow(_strokes(camera, place)))
	for top: Vector2 in open:
		_name(UiText.of("open"), top - Vector2(0.0, UiLook.size(UiLook.SMALL) + 16.0), busy)


## How far the strokes round an open rival reach on the screen: OPEN in look/effects/marks.gd and marks.gdshader.
func _strokes(camera: Camera3D, place: Vector3) -> float:
	var deep := maxf(-(camera.global_transform.affine_inverse() * place).z, 0.05)
	var one := size.y / 1080.0
	return clampf(12.5 * camera.get_camera_projection().y.y * size.y * 0.5 / deep, 62.0 * one, 270.0 * one)


## The size of the wings against the first model. Tam herself keeps her height. Asked in this way, because the
## constant is younger than this file: without it the wings have their first size.
static func kite_size() -> float:
	return (load("res://look/kite_mesh.gd") as Script).get_script_constant_map().get("SIZE", 1.0)


## The player's own kite on the screen, as a few boxes: the wings in pieces, so that a banked wing leaves room
## beside it, and Tam from the bar to her feet, as wide as her arms and her open legs.
func _own_kite(camera: Camera3D, kite: Node3D) -> Array[Rect2]:
	var pose := kite.get_global_transform_interpolated()
	var found: Array[Rect2] = []
	var wing := kite_size()
	# With open wings her legs hang lower.
	var model: Variant = kite.get(&"model")
	var hang: float = 0.58 * model.spread if model is FlightModel else 0.0
	var pieces: Array[Array] = [[Vector3(-0.5, 1.5 * wing, 0), Vector3(0.5, -0.65 - hang, 1.6)]]
	for side: float in [-1.0, 1.0]:
		for i: int in 4:
			pieces.append([Vector3(side * 0.9 * i, 1.5, 0) * wing, Vector3(side * 0.9 * (i + 1), 0.3, 0) * wing])
	for piece: Array in pieces:
		var box := Rect2()
		for i: int in 4:
			var corner: Vector3 = [piece[0], piece[1], Vector3(piece[0].x, piece[1].y, -1.3 * wing), Vector3(piece[1].x, piece[0].y, 1.3 * wing)][i]
			var place := pose * corner
			if camera.is_position_behind(place):
				continue
			var at := _to_screen(camera, place)
			box = Rect2(at, Vector2.ZERO) if box == Rect2() else box.expand(at)
		if box != Rect2():
			found.append(box.grow(6.0))
	return found


## A whistle that is meant for a friend: the red pennant over his attacker, and whom he is after. Then a friend
## who aims for you: a round blue disc over her, and that she is helping. Behind the player the mirror shows it.
func _draw_friends_attackers() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	for kite: Node3D in mirror.others:
		_mark_over(camera, kite, mirror.others[kite], false)
	for kite: Node3D in mirror.helpers:
		# An attack on you is the only message while it lasts.
		_mark_over(camera, kite, "" if mirror.in_danger() else mirror.helpers[kite], true)


func _mark_over(camera: Camera3D, kite: Node3D, words: String, friend: bool) -> void:
	if not is_instance_valid(kite) or camera.is_position_behind(kite.global_position):
		return
	var place := kite.get_global_transform_interpolated().origin
	var above := clampf(size.y * 3.0 / camera.global_position.distance_to(place), 14.0, 90.0)
	var mark := Vector2(38.0, 38.0 if friend else 48.0)
	var at := _to_screen(camera, place) - Vector2(0.0, above + mark.y)
	# The mark and the words above it stay together, and both stay off the mirror.
	var high := 0.0 if words.is_empty() else UiLook.size(UiLook.SMALL) + 16.0
	var box := Rect2(at - Vector2(mark.x * 0.5, high), Vector2(mark.x, high + mark.y))
	box = UiLook.free_place(box, Rect2(Vector2.ZERO, size).grow(-INSET), _parts_taken() + _own)
	at = box.position + Vector2(mark.x * 0.5, high)
	parts["%s %d" % ["helper" if friend else "pennant", parts.size()]] = Rect2(at - Vector2(mark.x * 0.5, 0.0), mark)
	if friend:
		UiLook.badge(self, at + Vector2(0.0, mark.y * 0.5), 15.0)
	else:
		UiLook.pennant(self, at, 30.0, 42.0)
	if not words.is_empty():
		_name(words, at - Vector2(0.0, high))


## The way back for somebody who has gone astray: `way` of the flight's runner, INF while all is well. A mark over
## the place while it is in view, else an arrow at the edge on the side to which to turn.
func _draw_way() -> void:
	var way: Variant = Game.world.runner.get(&"way") if is_instance_valid(Game.world.runner) else null
	var camera := get_viewport().get_camera_3d()
	if not way is Vector3 or not (way as Vector3).is_finite() or camera == null or Game.phase == Game.DOWN:
		return
	var room := Rect2(Vector2.ZERO, size).grow(-INSET)
	var at := _to_screen(camera, way)
	var seen := not camera.is_position_behind(way) and room.has_point(at)
	var angle := PI * 0.5
	if seen:
		at.y -= 34.0
	else:
		var to: Vector3 = (camera.global_transform.affine_inverse() * (way as Vector3)).normalized()
		if absf(to.x) > 0.1:
			_side = signf(to.x)
		# Behind her, up and down mean little: the arrow says left or right.
		var turn := Vector2(to.x, -to.y) if to.z < 0.0 else Vector2(_side, clampf(-to.y, -0.4, 0.4))
		turn = turn.normalized()
		var half := room.size * 0.5
		at = room.get_center() + turn * minf(half.x / maxf(absf(turn.x), 0.001), half.y / maxf(absf(turn.y), 0.001))
		angle = turn.angle()
	var box := UiLook.free_place(Rect2(at, Vector2.ZERO).grow(26.0), Rect2(Vector2.ZERO, size).grow(-INSET + 26.0), _parts_taken() + _own)
	parts["way"] = box
	var arrow := PackedVector2Array()
	for point: Vector2 in [Vector2(24, 0), Vector2(-14, -20), Vector2(-5, 0), Vector2(-14, 20)]:
		arrow.append(box.get_center() + point.rotated(angle))
	UiLook.halo(self, arrow, 3.5)
	UiLook.piece(self, arrow, UiLook.FOCUS, 3.5)


## A bell, for players who do not hear it: rings round the place it came from, tighter when nearer, and whose
## it is. A false bell comes in two halves, without a name. Behind the player the mirror shows it; beside the
## view, the edge does.
func _draw_rings() -> void:
	var camera := get_viewport().get_camera_3d()
	var behind: Array[Dictionary] = []
	for ring: Dictionary in _rings:
		var age: float = Game.seconds() - ring["from"]
		var place: Vector3 = ring["at"]
		if age < 0.0 or ring["false"] and age > 0.5 and age < 0.8:
			continue
		var called := "" if ring["who"].is_empty() else _faces.name_of(ring["who"])
		if camera == null or camera.is_position_behind(place):
			behind.append({"at": place, "called": called})
			continue
		var at := _to_screen(camera, place)
		at = at.clamp(Vector2.ZERO, size)
		var far := camera.global_position.distance_to(place)
		var wide := remap(clampf(far, 40.0, 400.0), 40.0, 400.0, 34.0, 190.0)
		var strong := 1.0 - smoothstep(BELL_SECONDS * 0.7, BELL_SECONDS, age)
		for i: int in 3:
			var radius := wide * (0.5 + 0.25 * i)
			draw_arc(at, radius, 0.0, TAU, 48, Color(UiLook.INK, 0.85 * strong), 7.0, true)
			draw_arc(at, radius, 0.0, TAU, 48, Color(UiLook.METAL.lightened(0.25), strong), 3.5, true)
		if not called.is_empty():
			_name(called, at + Vector2(0.0, wide - 14.0))
	mirror.bells = behind


func _to_screen(camera: Camera3D, place: Vector3) -> Vector2:
	return camera.unproject_position(place)
