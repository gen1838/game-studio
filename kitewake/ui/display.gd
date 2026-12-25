class_name UiDisplay
extends Control
## The in-flight display. Shows only what the kites and the rules say; it owns no state of the game.
## Left plate: speed and height. Right plate: kite and shots, only when there is shooting, or you are hurt.
## Middle: stall, aim, the word over an open rival, and rings where a bell answers.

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
## The goal is narrower than speech, because the wing tip comes near it, and more so on a less wide screen.
const GOAL_LEAST := 300.0
const GOAL_MOST := 370.0
const WING := 0.36
## How much is left of words that something passes behind, and metres up to which it matters.
const THIN := 0.25
const WATCHED_TO := 700.0

var mirror := UiMirror.new()
var prompt := UiPrompt.new()
var air_line := UiAirLine.new()

## Everything that has a place of its own on the screen right now: "speed", "kite", "goal", "talk", "mirror",
## "warning", "banner", and the names. Nothing may cover anything else; tests/test_ui_flight.gd checks it.
var parts: Dictionary[String, Rect2] = {}

var _stalled := false
var _open_rivals: Dictionary[Node3D, float] = {}
## Bells on their way or just heard. Each: {"at": Vector3, "from": seconds, "false": bool, "who": id or "",
## "kite": its instance, "struck": seconds}.
var _rings: Array[Dictionary] = []
var _faces := UiFaces.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	for part: Control in [mirror, prompt, air_line]:
		add_child(part)
	Events.flight_started.connect(func(_flight: String, _seed: int) -> void: clear())
	Events.kite_stalled.connect(func(kite: Node3D) -> void: _stalled = _stalled or _is_player(kite))
	Events.kite_recovered.connect(func(kite: Node3D) -> void: _stalled = _stalled and not _is_player(kite))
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


func clear() -> void:
	_stalled = false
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
	return Vector2(30.0 + 214.0 * lerpf(1.0, UiLook.text_scale, 0.85), step * 2.0 + 18.0)


func _is_player(kite: Node3D) -> bool:
	return Game.world != null and kite == Game.world.player


func _process(delta: float) -> void:
	if not visible or Game.world == null or not is_instance_valid(Game.world.player):
		return
	for i: int in range(_rings.size() - 1, -1, -1):
		if Game.seconds() - _rings[i]["from"] > BELL_SECONDS:
			_rings.remove_at(i)
	var plate := plate_size()
	var stalled := _is_stalled(Game.world.player)
	# Tam, the kite, the aim and nearly every target are in the middle: in a climb the aim goes up to the top,
	# in a dive the kite goes down to the foot. So words stand at the left, speech above and the goal below.
	var room := size.x * 0.5 - edge() - MIDDLE
	air_line.held = stalled
	air_line.place(Vector2(edge(), TOP), room)
	prompt.place(Vector2(edge(), size.y - UiLook.MARGIN - plate.y - 10.0), clampf(size.x * 0.5 - size.y * WING - edge(), GOAL_LEAST, GOAL_MOST), true)
	var watched := _watched()
	_see_through(air_line, watched, 1.0, delta)
	# A stall takes the place of both: one thing at a time.
	_see_through(prompt, watched, 0.0 if stalled else 1.0, delta)
	mirror.position = Vector2((size.x - mirror.size.x) * 0.5, 12.0)
	# Whoever has fallen needs no mirror, and the banner needs the middle.
	mirror.visible = Game.phase != Game.DOWN
	_collect_parts(plate)
	queue_redraw()


## Where the aim and every kite ahead stand on the screen.
func _watched() -> Array[Vector2]:
	var found: Array[Vector2] = []
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return found
	var places: Array[Vector3] = [aim_point(Game.world.player)]
	for kite: Node3D in Game.world.kites():
		if not _is_player(kite) and kite.global_position.distance_to(camera.global_position) < WATCHED_TO:
			places.append(kite.global_position)
	for place: Vector3 in places:
		if not camera.is_position_behind(place):
			found.append(_to_screen(camera, place))
	return found


## Words never hide a kite or the aim: while one is under them, they thin out.
func _see_through(words: Control, watched: Array[Vector2], usual: float, delta: float) -> void:
	var box := words.get_rect().grow(20.0)
	var to := minf(usual, THIN) if watched.any(box.has_point) else usual
	# A stall counts at once.
	words.modulate.a = to if usual <= 0.0 else move_toward(words.modulate.a, to, delta * 5.0)


## Under the mirror's place while the glass is away, else at the left, where nobody speaks during a stall.
func _stall_foot() -> Vector2:
	var box := _banner_box(Vector2.ZERO, UiText.of("stall"), UiText.of("stall_help"))
	return Vector2(edge() + box.size.x * 0.5 if mirror.is_out() or mirror.in_danger() else size.x * 0.5, TOP + box.size.y)


func _collect_parts(plate: Vector2) -> void:
	var kite := Game.world.player
	parts.clear()
	parts["speed"] = Rect2(Vector2(edge(), size.y - UiLook.MARGIN - plate.y), plate)
	if _shows_kite(kite):
		parts["kite"] = Rect2(size - Vector2(edge(), UiLook.MARGIN) - plate, plate)
	if prompt.visible and prompt.modulate.a > 0.0:
		parts["goal"] = prompt.get_rect()
	if air_line.visible:
		parts["talk"] = air_line.get_rect()
	if mirror.visible:
		for part: String in mirror.parts:
			parts[part] = Rect2(mirror.position + mirror.parts[part].position, mirror.parts[part].size)
	if Game.phase == Game.DOWN:
		parts["banner"] = _banner_box(Vector2(size.x * 0.5, size.y * 0.42), UiText.of("down"), UiText.of("down_help"))
	elif _is_stalled(kite):
		parts["banner"] = _banner_box(_stall_foot(), UiText.of("stall"), UiText.of("stall_help"))


func _shows_kite(kite: Node3D) -> bool:
	return _is_armed() or _number(kite, "hull") < Rules.num("player_kite.hull")


## A name in the sky, beside everything that is there already.
## `also`: what else it must not cover.
func _name(words: String, at: Vector2, also: Array[Rect2] = []) -> void:
	parts["sky %d" % parts.size()] = UiLook.name_tag(self, words, at, Rect2(Vector2.ZERO, size).grow(-8.0), _parts_taken() + also)


func _parts_taken() -> Array[Rect2]:
	return Array(parts.values(), TYPE_RECT2, &"", null)


func _draw() -> void:
	if Game.world == null or not is_instance_valid(Game.world.player):
		return
	var kite := Game.world.player
	_draw_rings()
	_draw_rivals(kite)
	_draw_friends_attackers()
	_draw_left(kite)
	if _shows_kite(kite):
		_draw_right(kite)
	if _is_stalled(kite) and Game.phase != Game.DOWN:
		_banner(_stall_foot(), UiText.of("stall"), UiText.of("stall_help"))
	elif Game.phase == Game.DOWN:
		_banner(Vector2(size.x * 0.5, size.y * 0.42), UiText.of("down"), UiText.of("down_help"), UiLook.CALM)


func _is_stalled(kite: Node3D) -> bool:
	return "stalled" in _flags(kite) or _stalled


## A flight's file may say "crossbow": true or false. Otherwise: whenever somebody else is in the air.
func _is_armed() -> bool:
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
	var slow := not landed and (speed < stall + 3.0 or _is_stalled(kite))
	var at := box.position + Vector2(15.0, 9.0)
	var bar := _row(at, step, plate.x, UiText.of("slow" if slow else "speed"), str(roundi(speed)), slow)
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
	_marker(Vector2(_on_bar(bar, speed), bar.get_center().y))

	var above := kite.global_position.y - Game.world.sea_level
	var low := above < 30.0 and not landed
	bar = _row(at + Vector2(0.0, step), step, plate.x, UiText.of("low" if low else "height"), str(roundi(above)), low)
	_bar_line(bar)
	var puff := bar.size.y * (0.75 if not low else 1.1)
	for i: int in 3:
		var centre := Vector2(bar.position.x + 4.0 + i * puff * 0.95, bar.get_center().y + 1.0)
		UiLook.piece(self, UiLook.ring(centre, Vector2(puff, puff) * (0.85 - i * 0.18), 14), UiLook.LIGHT, 2.0)
	_marker(Vector2(lerpf(bar.position.x, bar.end.x, clampf(above / Rules.num("later.flying_room_start"), 0.0, 1.0)), bar.get_center().y))


func _draw_right(kite: Node3D) -> void:
	var plate := plate_size()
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
func _row(at: Vector2, step: float, wide: float, called: String, number: String, urgent: bool) -> Rect2:
	var font := UiLook.font()
	var high := UiLook.size(UiLook.SMALL)
	var base := at.y + (step + font.get_ascent(high) - font.get_descent(high)) * 0.5
	var name_wide := 62.0 * UiLook.text_scale
	if urgent:
		draw_rect(Rect2(at.x - 5.0, at.y + 2.0, name_wide + 4.0, step - 4.0), UiLook.DANGER)
	draw_string(font, Vector2(at.x, base), called, HORIZONTAL_ALIGNMENT_LEFT, -1, high, UiLook.LIGHT if urgent else UiLook.INK)
	var digits := step * 0.62
	var number_wide := 52.0 * UiLook.text_scale
	UiLook.letters(self, number, Vector2(at.x + name_wide + number_wide - UiLook.letters_width(number, digits) - 4.0, at.y + (step - digits) * 0.5), digits, UiLook.INK)
	var from := at.x + name_wide + number_wide + 12.0
	return Rect2(from, at.y + step * 0.5 - 5.0, at.x + wide - 32.0 - from, 10.0)


func _bar_line(bar: Rect2) -> void:
	var y := bar.get_center().y
	draw_line(Vector2(bar.position.x, y), Vector2(bar.end.x, y), UiLook.INK, 3.0, true)
	draw_line(Vector2(bar.end.x, y - 5.0), Vector2(bar.end.x, y + 5.0), UiLook.INK, 3.0, true)


func _on_bar(bar: Rect2, speed: float) -> float:
	return lerpf(bar.position.x, bar.end.x, clampf(inverse_lerp(BAR_FROM, BAR_TO, speed), 0.0, 1.0))


## A small kite.
func _marker(at: Vector2) -> void:
	UiLook.piece(self, PackedVector2Array([at + Vector2(0, -11), at + Vector2(8, -2), at + Vector2(0, 11), at + Vector2(-8, -2)]), UiLook.FOCUS, 2.5)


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
	if camera == null or Game.phase == Game.DOWN or not _is_armed():
		return
	var busy := _own_kite(camera, kite)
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


## The player's own kite on the screen, as a few boxes: the wings in pieces, so that a banked wing leaves room
## beside it, and Tam from the bar to her feet.
func _own_kite(camera: Camera3D, kite: Node3D) -> Array[Rect2]:
	var pose := kite.get_global_transform_interpolated()
	var found: Array[Rect2] = []
	var pieces: Array[Array] = [[Vector3(0, 1.5, 0), Vector3(0, -1.33, 1.3)]]
	for side: float in [-1.0, 1.0]:
		for i: int in 4:
			pieces.append([Vector3(side * 0.9 * i, 1.5, 0), Vector3(side * 0.9 * (i + 1), 0.3, 0)])
	for piece: Array in pieces:
		var box := Rect2()
		for i: int in 4:
			var corner: Vector3 = [piece[0], piece[1], Vector3(piece[0].x, piece[1].y, -1.3), Vector3(piece[1].x, piece[0].y, 1.3)][i]
			var place := pose * corner
			if camera.is_position_behind(place):
				continue
			var at := _to_screen(camera, place)
			box = Rect2(at, Vector2.ZERO) if box == Rect2() else box.expand(at)
		if box != Rect2():
			found.append(box.grow(6.0))
	return found


## A whistle that is meant for a friend: the red pennant over his attacker, and whom he is after.
## Behind the player the mirror shows it.
func _draw_friends_attackers() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	for kite: Node3D in mirror.others:
		if not is_instance_valid(kite) or camera.is_position_behind(kite.global_position):
			continue
		var place := kite.get_global_transform_interpolated().origin
		var above := clampf(size.y * 3.0 / camera.global_position.distance_to(place), 14.0, 90.0)
		var at := _to_screen(camera, place) - Vector2(0.0, above + 48.0)
		# The pennant and the name above it stay together, and both stay off the mirror.
		var name_high := UiLook.size(UiLook.SMALL) + 16.0
		var box := Rect2(at - Vector2(19.0, name_high), Vector2(38.0, name_high + 48.0))
		box = UiLook.free_place(box, Rect2(Vector2.ZERO, size).grow(-INSET), _parts_taken())
		at = box.position + Vector2(19.0, name_high)
		parts["pennant %d" % parts.size()] = Rect2(at - Vector2(19.0, 0.0), Vector2(38.0, 48.0))
		UiLook.pennant(self, at, 30.0, 42.0)
		_name(mirror.others[kite], at - Vector2(0.0, name_high))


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
