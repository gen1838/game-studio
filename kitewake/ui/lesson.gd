class_name UiLesson
extends Control
## One step of the warm-up in flight 1: broad paint with the movement to make on the device in use, what it is for,
## and a bar that fills. It reads `lesson` of the flight's runner every picture and keeps no time of its own, so a step
## stays until it is done: {"move": "dive", "climb" or "circle", "goal": key, "hint": key, "share": 0 to 1,
## "gained": metres, in "climb" only}. Empty: no step.

const PICTURE := 104.0
const BAR := 18.0
const PAD := 18.0
const BODY := 22.0
## Seconds for one movement of the picture.
const PACE := 1.6

## The step that shows, or {}.
var now: Dictionary = {}

var _share := 0.0
var _picture := PICTURE
var _hint_at := 0.0
var _hint_x := 0.0
var _bar_at := 0.0
var _paint := UiStroke.make("card")


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	visible = false
	add_child(_paint)


## A step belongs to its flight: the next one must not begin with the old card.
func clear() -> void:
	now = {}
	_share = 0.0
	visible = false


## `at`: its lower left corner. `most`: its greatest width. The paint comes in from the right edge of the screen, at `edge`.
func place(at: Vector2, most: float, edge: float, delta: float) -> void:
	now = read()
	visible = not now.is_empty()
	if now.is_empty():
		_paint.clear()
		return
	# A new step, or the same one from its start, begins empty.
	if float(now.get("share", 0.0)) <= 0.0:
		_share = 0.0
	_share = move_toward(_share, clampf(float(now.get("share", 0.0)), 0.0, 1.0), delta * 2.0)
	# Large words need the whole width: then the picture is smaller and stands beside the goal alone.
	var large := UiLook.text_scale > 1.2
	_picture = 84.0 if large else PICTURE
	var font := UiStroke.font()
	var wide := most - _picture - PAD * 3.0
	_hint_at = PAD + font.get_multiline_string_size(Words.text(now["goal"]), HORIZONTAL_ALIGNMENT_LEFT, wide, _big()).y + 4.0
	_hint_x = PAD * 2.0 + _picture
	if large:
		_hint_at = maxf(_hint_at, PAD + _picture + 6.0)
		_hint_x = PAD
		wide = most - PAD * 2.0
	# The room is that of the story's own hint, so that the card keeps its size when the words change.
	var words := maxf(font.get_multiline_string_size(Words.text(now["hint"]), HORIZONTAL_ALIGNMENT_LEFT, wide, UiLook.size(BODY)).y, _letter() + 8.0)
	if now.has("gained"):
		words += font.get_height(UiLook.size(BODY))
	_bar_at = maxf(_hint_at + words, PAD + _picture) + 12.0
	size = Vector2(most, _bar_at + BAR + PAD)
	position = (at - Vector2(0.0, size.y)).round()
	_paint.lay_card(-6.0, edge - position.x, 0.0, size.y)
	_paint.want(true, delta)
	queue_redraw()


static func read() -> Dictionary:
	var runner := Game.world.runner if Game.world != null else null
	var found: Variant = runner.get(&"lesson") if is_instance_valid(runner) else null
	return found if found is Dictionary and found.has_all(["move", "goal", "hint"]) else {}


func is_done() -> bool:
	return float(now.get("share", 0.0)) >= 1.0


## "stick", "mouse" or "keys": what the player steers with.
static func device() -> String:
	if UiDevice.pad:
		return "stick"
	var pilot: Variant = Game.world.player.get(&"pilot") if Game.world != null and is_instance_valid(Game.world.player) else null
	return "keys" if pilot is Object and pilot.get(&"device") == &"keys" else "mouse"


## Which way the hand moves: up is a mouse pushed away, a stick pushed up, or the upper key.
static func way(move: String, turned_round: bool, side := -1.0) -> Vector2:
	if move == "circle":
		return Vector2(side, 0.0)
	return Vector2.UP if (move == "climb") != turned_round else Vector2.DOWN


## The goal is large already, so the player's text size makes it no larger than the other words.
static func _big() -> int:
	return maxi(27, UiLook.size(BODY))


func _letter() -> float:
	return 30.0 * lerpf(1.0, UiLook.text_scale, 0.6)


func _draw() -> void:
	if now.is_empty():
		return
	var cream: Color = UiStroke.PAINT["cream"][1]
	var font := UiStroke.font()
	var x := PAD * 2.0 + _picture
	var wide := size.x - x - PAD
	var high := _big()
	draw_multiline_string(font, Vector2(x, PAD + font.get_ascent(high)), Words.text(now["goal"]), HORIZONTAL_ALIGNMENT_LEFT, wide, high, -1, cream)
	high = UiLook.size(BODY)
	x = _hint_x
	wide = size.x - x - PAD
	if is_done():
		var tall := _letter()
		UiLook.badge(self, Vector2(x + tall * 0.6, _hint_at + 4.0 + tall * 0.5), tall * 0.6)
		draw_string(UiStroke.font(true), Vector2(x + tall * 1.5, _hint_at + 4.0 + tall * 0.86), UiText.of("done"), HORIZONTAL_ALIGNMENT_LEFT, -1, int(tall * 1.2), cream)
	else:
		draw_multiline_string(font, Vector2(x, _hint_at + font.get_ascent(high)), Words.text(now["hint"]), HORIZONTAL_ALIGNMENT_LEFT, wide, high, -1, cream)
	if now.has("gained"):
		draw_string(font, Vector2(x, _bar_at - 12.0 - font.get_descent(high)), UiText.of("gained") % maxi(0, roundi(now["gained"])), HORIZONTAL_ALIGNMENT_LEFT, wide, high, cream)
	# The bar fills with paint: an empty bed, and over it the same dab as far as he has come.
	var bar := Rect2(PAD, _bar_at, size.x - PAD * 2.0, BAR)
	draw_rect(bar, UiLook.INK)
	draw_rect(bar, cream, false, 2.0)
	var dab := UiStroke.texture("dab_cream")
	var inner := bar.grow(-3.0)
	draw_texture_rect_region(dab, Rect2(inner.position, Vector2(inner.size.x * _share, inner.size.y)), Rect2(30.0, 24.0, (dab.get_width() - 84.0) * _share, dab.get_height() - 48.0))
	_draw_movement(Vector2(PAD + _picture * 0.5, PAD + _picture * 0.5))


func _draw_movement(middle: Vector2) -> void:
	var time := Game.seconds()
	var still := Options.on("reduce_motion") or is_done()
	# There, a short rest, and back at once: the movement is shown in one direction only.
	var gone := 1.0 if still else smoothstep(0.1, 0.65, fposmod(time / PACE, 1.0))
	var side := -1.0 if still or fposmod(time / PACE, 4.0) < 2.0 else 1.0
	var to := way(now["move"], Options.on("invert_y"), side)
	var one := _picture / 104.0
	match device():
		"mouse":
			_mouse(middle, to, gone, one)
		"stick":
			UiLook.piece(self, UiLook.ring(middle, Vector2(35, 35) * one, 36), UiLook.OFF, 3.0)
			_arrow(middle + to * 45.0 * one, to, one * 0.8)
			var knob := middle + to * 13.0 * gone * one
			UiLook.piece(self, UiLook.ring(knob, Vector2(19, 19) * one), UiLook.INK, 3.0)
			draw_arc(knob, 12.0 * one, 0.0, TAU, 28, UiLook.OFF, 2.0, true)
		"keys":
			_keys(middle, to, gone, one)


## A mouse on its cloth, seen from above: up is away from the player.
func _mouse(middle: Vector2, to: Vector2, gone: float, one: float) -> void:
	var cloth := Rect2(middle - Vector2(50, 50) * one, Vector2(100, 100) * one)
	draw_style_box(UiPaper.tag(UiLook.OFF, 12), cloth)
	var body := Vector2(17, 25) * one
	var at := middle + to * lerpf(-20.0, 4.0, gone) * one
	UiLook.piece(self, UiLook.ring(at, body, 32), UiLook.LIGHT, 3.0)
	draw_line(at + Vector2(-body.x, -4.0 * one), at + Vector2(body.x, -4.0 * one), UiLook.INK, 2.0, true)
	draw_line(at + Vector2(0.0, -body.y), at + Vector2(0.0, -4.0 * one), UiLook.INK, 2.0, true)
	_arrow(middle + to * 40.0 * one, to, one)


## The four keys that steer, as they lie on the keyboard; the one to hold goes down.
func _keys(middle: Vector2, to: Vector2, gone: float, one: float) -> void:
	var wide := 31.0 * one
	var step := 34.0 * one
	for each: Array in [[&"steer_up", Vector2.UP], [&"steer_left", Vector2.LEFT], [&"steer_down", Vector2.DOWN], [&"steer_right", Vector2.RIGHT]]:
		var key: Vector2 = each[1]
		var at := middle + Vector2(key.x * step, (-0.5 if key == Vector2.UP else 0.5) * step)
		var held := key == to
		var down := 4.0 * one * (gone if held else 0.0)
		var box := Rect2(at - Vector2(wide, wide) * 0.5, Vector2(wide, wide))
		draw_rect(Rect2(box.position + Vector2(0.0, 5.0 * one), box.size), UiLook.INK)
		box.position.y += down
		draw_rect(box, UiLook.FOCUS if held else UiLook.LIGHT)
		draw_rect(box, UiLook.INK, false, 3.0 if held else 2.0)
		var called := UiGlyph._key_name(Options.event_of(each[0], false))
		if called in ["Up", "Down", "Left", "Right"]:
			_arrow(box.get_center(), {"Up": Vector2.UP, "Down": Vector2.DOWN, "Left": Vector2.LEFT, "Right": Vector2.RIGHT}[called], one * 0.6, false)
		else:
			var high := int(wide * (0.6 if called.length() < 2 else 0.34))
			var font := UiLook.font()
			draw_string(font, Vector2(box.position.x, box.get_center().y + (font.get_ascent(high) - font.get_descent(high)) * 0.5), called.left(5), HORIZONTAL_ALIGNMENT_CENTER, wide, high, UiLook.INK)


func _arrow(at: Vector2, to: Vector2, one: float, loud := true) -> void:
	var points := PackedVector2Array()
	for point: Vector2 in [Vector2(11, 0), Vector2(-5, -13), Vector2(-5, 13)]:
		points.append(at + point.rotated(to.angle()) * one)
	UiLook.piece(self, points, UiLook.FOCUS if loud else UiLook.INK, 3.0 if loud else 0.0)
