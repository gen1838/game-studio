class_name UiDisplay
extends Control
## The in-flight display. Shows only what the kites and the rules say; it owns no state of the game.
## Everything is paint that comes in from the edge of the screen, after the painting the owner chose (D63, D70).
## Lower left: speed, height and bolts; over them the wing when it is hurt, what the air does and why the nose eases, and
## the goal. Upper left: who speaks. Right of the middle: the steps of the warm-up. An attack: slip_sign.gd.
## Middle: aim, the word over an open rival, and rings where a bell answers.

const BELL_SECONDS := 1.4
const SAME_BELL := 0.3
## Marks for something beside the picture stay this far inside it.
const INSET := 46.0
const TOP := 12.0
## Writing begins so far from the left edge, and the lowest stroke ends so far over the lower one.
const START := 46.0
const FOOT := 26.0
## The numbers and the bolts keep in one row while it ends so far left of the middle.
const ROW_ENDS := 120.0
## Words stay this far from the line through the middle of the screen.
const MIDDLE := 180.0
## The card of the warm-up a little farther, because in a circle, and with open wings, a wing tip hangs down beside it.
const STEP_FROM := 224.0
## A letter beside her while she stands: beyond the wing tips, or on a less wide screen above them. Shares of the height.
const SHEET_FROM := 0.35
const SHEET_FOOT := 0.55
const SHEET_LEAST := 340.0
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
var sheet := UiSheet.new()
var numbers := UiNumbers.new()
var wing_sign := UiWingSign.new()
var slip_sign := UiSlipSign.new()

## Everything that has a place of its own on the screen right now: "speed", "kite", "goal", "talk", "mirror",
## "warning", "banner", "lesson", "sign", "letter", "again", and the names. Nothing may cover anything else; tests/test_ui_flight.gd checks it.
var parts: Dictionary[String, Rect2] = {}

## For a still picture at the end of a flight: set it to true, and only the spoken line stays. Every flight starts
## with false. After a fall everything is back, and the ring of "start again" still answers its button.
var only_words := false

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
var _again_paint := UiStroke.make("low_2")
var _again_ring := UiStroke.make("ring", "cream")
var _again_box := Rect2()


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	# A restart comes before anybody else's part of the tick, right after Game.
	process_physics_priority = -90
	for part: Control in [numbers, wing_sign, _again_paint, _again_ring, slip_sign, mirror, prompt, air_line, lesson, air_sign, sheet]:
		add_child(part)
	_again_paint.clear()
	_again_ring.clear()
	Events.flight_started.connect(func(_flight: String, _seed: int) -> void: UiStroke.prepare())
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
	only_words = false
	_lifted = 0.0
	air_sign.clear()
	_open_rivals.clear()
	_rings.clear()
	mirror.clear()
	slip_sign.clear()
	prompt.clear()
	prompt.goal = ""
	air_line.clear()
	lesson.clear()
	sheet.clear()


## Distance of the words from the left and right edge. On very wide screens they come in towards the eye, and the paint is longer.
func edge() -> float:
	return maxf(START, (size.x - 1500.0) * 0.5 + START - UiLook.MARGIN)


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


func _is_player(kite: Node3D) -> bool:
	return Game.world != null and kite == Game.world.player


func _process(delta: float) -> void:
	if not visible or Game.world == null or not is_instance_valid(Game.world.player):
		return
	for i: int in range(_rings.size() - 1, -1, -1):
		if Game.seconds() - _rings[i]["from"] > BELL_SECONDS:
			_rings.remove_at(i)
	var still := _is_still()
	var down: bool = Game.phase == Game.DOWN
	var danger := mirror.in_danger()
	UiStroke.night = _night()
	# Tam, the kite, the aim and nearly every target are in the middle: in a climb the aim goes up to the top,
	# in a dive the kite goes down to the foot. So words stand at the left, speech above and the goal below.
	numbers.start = edge()
	numbers.slowing = air_sign.slowing
	numbers.climbing = air_sign.climbing
	numbers.place(size.y - FOOT, size.x * 0.5 - ROW_ENDS, not still, delta)
	var foot := numbers.position.y - 6.0
	# As if she were hurt already: a red stroke must not move when the first bolt hits.
	var pile := foot - UiWingSign.tall()
	wing_sign.place(foot, edge(), not still and _is_hurt(), delta)
	if wing_sign.visible:
		foot = wing_sign.position.y - 6.0
	var most := clampf(size.x * 0.5 - size.y * WING - edge(), GOAL_LEAST, GOAL_MOST)
	air_sign.place(Vector2(edge(), foot), danger, delta)
	_lifted = move_toward(_lifted, air_sign.size.y + 8.0 if air_sign.visible else 0.0, delta * 400.0)
	if air_sign.visible:
		_lifted = maxf(_lifted, air_sign.size.y + 8.0)
	prompt.place(Vector2(edge(), foot - _lifted), most, delta)
	var taken := prompt.position.y if prompt.visible else foot - _lifted
	air_line.place(Vector2(edge(), TOP), size.x * 0.5 - edge() - MIDDLE, taken - 14.0)
	# Beside Tam, where her wings and her feet never come.
	lesson.place(Vector2(size.x * 0.5 + STEP_FROM, size.y - UiLook.MARGIN), size.x * 0.5 - UiLook.MARGIN - STEP_FROM - (edge() - START), size.x, delta)
	if danger or down:
		lesson.visible = false
	# Where the step stands, up to the top. The ring of "start again" keeps its place below.
	var beside := size.x * 0.5 - edge() - size.y * SHEET_FROM
	var sheet_foot := size.y - UiLook.MARGIN - 78.0 * UiLook.text_scale - 24.0 - _again_tall()
	if beside < SHEET_LEAST:
		beside = size.x * 0.5 - edge() - STEP_FROM
		sheet_foot = minf(sheet_foot, size.y * SHEET_FOOT)
	sheet.place(Vector2(size.x - edge() - beside, TOP), beside, sheet_foot, danger or down)
	lesson.visible = lesson.visible and not sheet.visible
	if still:
		for part: Control in [lesson, sheet, air_sign]:
			part.visible = false
	slip_sign.size = size
	slip_sign.place(null if still or down else mirror.attacker(), mirror.teaches_slip(), pile, numbers.reach(), delta)
	var watched := _watched(delta)
	_see_through(air_line, watched, 1.0, delta)
	# One thing at a time: a step of the warm-up has its own words, the nose is more urgent, and under a whistle there is only
	# the whistle: the red stroke names the button itself.
	_see_through(prompt, watched, 0.0 if still or danger or lesson.visible or air_sign.what in ["ease", "turn"] else 1.0, delta)
	mirror.position = Vector2((size.x - mirror.size.x) * 0.5, 12.0)
	# Whoever has fallen needs no mirror, and the banner needs the middle.
	mirror.visible = not down and not still
	mirror.keep_off.clear()
	if slip_sign.where.has_area():
		mirror.keep_off.append(Rect2(slip_sign.where.position - mirror.position, slip_sign.where.size))
	_place_again(delta)
	_collect_parts()
	_thin_out(watched, delta)
	queue_redraw()


## 0 by day, 1 by night, from the hour of the sky.
func _night() -> float:
	var sky := Game.world.sky
	if not is_instance_valid(sky) or not sky.has_method(&"hour_now"):
		return 0.0
	var hour: float = fposmod(sky.call(&"hour_now"), 24.0)
	return maxf(smoothstep(18.8, 20.5, hour), 1.0 - smoothstep(4.5, 6.2, hour))


func _is_hurt() -> bool:
	return number_of(Game.world.player, &"hull") < Rules.num("player_kite.hull")


## The numbers have no other corner to go to. While Tam in a hard slip, or somebody else, is behind them, they thin out.
func _thin_out(watched: Array[Vector2], delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	var own: Array[Rect2] = _own_kite(camera, Game.world.player) if camera != null else []
	for part: Control in [numbers, wing_sign]:
		if part.visible:
			var box := part.get_rect()
			var behind := own.any(box.intersects) or watched.any(box.grow(14.0).has_point)
			part.modulate.a = move_toward(part.modulate.a, THIN if behind else 1.0, delta * (10.0 if behind else 4.0))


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


func _again_tall() -> float:
	return 64.0 * lerpf(1.0, UiLook.text_scale, 0.5)


func _collect_parts() -> void:
	parts.clear()
	if numbers.visible and not _is_still():
		parts["speed"] = numbers.get_rect()
	if wing_sign.visible and not _is_still():
		parts["kite"] = wing_sign.get_rect()
	if _again > 0.0:
		parts["again"] = _again_box
	if slip_sign.where.has_area():
		parts["warning"] = slip_sign.where
	if prompt.visible and prompt.modulate.a > 0.0:
		parts["goal"] = prompt.get_rect()
	if lesson.visible:
		parts["lesson"] = lesson.get_rect()
	if sheet.visible:
		parts["letter"] = sheet.get_rect()
	if air_sign.visible:
		parts["sign"] = air_sign.get_rect()
	if air_line.visible:
		parts["talk"] = air_line.get_rect()
	if mirror.visible:
		for part: String in mirror.parts:
			parts[part] = Rect2(mirror.position + mirror.parts[part].position, mirror.parts[part].size)
	if Game.phase == Game.DOWN:
		parts["banner"] = _banner_box(_down_foot(), _down_words(), UiText.of("down_help"))


## While the button is held the brush draws its ring, on a stroke from the right edge.
func _place_again(delta: float) -> void:
	var tall := _again_tall()
	var words := UiStroke.font().get_string_size(UiText.of("restart_hold"), HORIZONTAL_ALIGNMENT_LEFT, -1, UiLook.size(UiPrompt.HIGH)).x
	var foot := size.y - FOOT
	if lesson.visible:
		foot = lesson.position.y - 12.0
	if slip_sign.where.has_area() and slip_sign.is_right():
		foot = minf(foot, slip_sign.where.position.y - 20.0)
	var left := size.x - edge() - words - tall - 14.0
	_again_box = Rect2(left, foot - tall, size.x - left, tall)
	_again_paint.lay_right(left, size.x, foot - tall, foot)
	_again_paint.want(_again > 0.0, delta)
	var ring := tall * 0.86
	_again_ring.put(Rect2(left + 8.0, foot - (tall + ring) * 0.5, ring, ring))
	_again_ring.show_share(clampf(_again / HOLD_AGAIN, 0.0, 1.0))


func _draw_again(box: Rect2) -> void:
	var cream := Color(UiStroke.PAINT["cream"][1], _again_paint.words())
	var tall := box.size.y
	draw_arc(box.position + Vector2(8.0 + tall * 0.43, tall * 0.5), tall * 0.306, 0.0, TAU, 48, Color(cream, cream.a * 0.35), 3.0, true)
	var font := UiStroke.font()
	var high := UiLook.size(UiPrompt.HIGH)
	draw_string(font, Vector2(box.position.x + tall + 14.0, box.get_center().y + (font.get_ascent(high) - font.get_descent(high)) * 0.5), UiText.of("restart_hold"), HORIZONTAL_ALIGNMENT_LEFT, -1, high, cream)


func _is_still() -> bool:
	return only_words and Game.phase != Game.DOWN


## A name in the sky, beside everything that is there already.
## `also`: what else it must not cover, besides Tam and her wings.
func _name(words: String, at: Vector2, also: Array[Rect2] = [], colour := "blue") -> void:
	parts["sky %d" % parts.size()] = UiLook.name_tag(self, words, at, Rect2(Vector2.ZERO, size).grow(-8.0), _parts_taken() + _own + _aim_box() + also, false, colour)


## The ring of the aim, which nothing may cover.
func _aim_box() -> Array[Rect2]:
	var camera := get_viewport().get_camera_3d()
	var found: Array[Rect2] = []
	var aim := aim_point(Game.world.player)
	if camera != null and not camera.is_position_behind(aim):
		found.append(Rect2(_to_screen(camera, aim), Vector2.ZERO).grow(20.0))
	return found


func _parts_taken() -> Array[Rect2]:
	return Array(parts.values(), TYPE_RECT2, &"", null)


func _draw() -> void:
	if Game.world == null or not is_instance_valid(Game.world.player):
		return
	var kite := Game.world.player
	var camera := get_viewport().get_camera_3d()
	_own = _own_kite(camera, kite) if camera != null else []
	if not _is_still():
		_draw_rings()
		_draw_rivals(kite)
		_draw_friends_attackers()
		_draw_way()
	if _again_paint.is_on():
		_draw_again(_again_box)
	if Game.phase == Game.DOWN:
		_banner(_down_foot(), _down_words(), UiText.of("down_help"))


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


static func number_of(kite: Node3D, field: StringName) -> float:
	var found: Variant = kite.get(field)
	return float(found) if found is float or found is int else 0.0


func _banner_high() -> int:
	return roundi(46.0 * lerpf(1.0, UiLook.text_scale, 0.6))


func _banner_box(foot: Vector2, big: String, small: String) -> Rect2:
	var text := UiLook.size(UiPrompt.HIGH)
	var wide := maxf(UiStroke.font(true).get_string_size(big, HORIZONTAL_ALIGNMENT_LEFT, -1, _banner_high()).x, UiStroke.font().get_string_size(small, HORIZONTAL_ALIGNMENT_LEFT, -1, text).x)
	var tall := UiStroke.font(true).get_height(_banner_high()) + UiStroke.font().get_height(text) + 26.0
	return Rect2(foot - Vector2(wide * 0.5 + 34.0, tall), Vector2(wide + 68.0, tall))


## Its lower edge is at `foot`.
func _banner(foot: Vector2, big: String, small: String) -> void:
	var cream: Array = UiStroke.PAINT["cream"]
	var box := _banner_box(foot, big, small)
	var high := UiLook.size(UiPrompt.HIGH)
	UiStroke.dab(self, "blue", box.grow_individual(-box.size.x * 0.02, -8.0, -box.size.x * 0.04, -8.0))
	var y := box.position.y + 11.0 + UiStroke.font(true).get_ascent(_banner_high())
	draw_string(UiStroke.font(true), Vector2(box.position.x, y), big, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, _banner_high(), cream[1])
	y += UiStroke.font(true).get_descent(_banner_high()) + UiStroke.font().get_ascent(high)
	draw_string(UiStroke.font(), Vector2(box.position.x, y), small, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, high, cream[0])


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
		_name(UiText.of("open"), top - Vector2(0.0, UiLook.size(UiLook.SMALL) + 16.0), busy, "cream")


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
## it is. They stay with a kite that can be seen, also while it falls; in cloud a bell tells only where it was.
## A false bell comes in two halves, without a name. Behind the player the mirror shows it; beside the
## view, the edge does.
func _draw_rings() -> void:
	var camera := get_viewport().get_camera_3d()
	var behind: Array[Dictionary] = []
	for ring: Dictionary in _rings:
		var age: float = Game.seconds() - ring["from"]
		var place: Vector3 = ring["at"]
		var from := instance_from_id(ring["kite"]) as Node3D if ring["kite"] != 0 and not ring["false"] else null
		if UiMirror.is_here(from) and not "cloud" in _flags(from):
			place = from.get_global_transform_interpolated().origin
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
