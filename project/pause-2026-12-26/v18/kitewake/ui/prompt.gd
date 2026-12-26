class_name UiPrompt
extends Control
## One short line that names a button. Comes with Events.goal_changed(key) and goes with the next one or an
## empty key. A line of the story may carry "action" ("slip"), or its words name one: "[slip] when he whistles".
## Then it stays until the player has done it, because it teaches.
## Without a button it is a goal: it shows for a few seconds and stays readable in the pause menu.

const GOAL_SECONDS := 6.0
const DONE_SECONDS := 0.7

var words := ""
var action: StringName = &""
## The last words without a button, for the pause menu: a hint about a button does not replace the goal.
var goal := ""

var _glyph := UiGlyph.new()
## Where the words begin, and how wide they may be. The button stands above the words when
## beside it only a tall, narrow column would be left.
var _words_at := Vector2.ZERO
var _words_wide := 0.0
var _until := -1.0
var _done := false
## How long the player has been doing what the prompt asks, and since when it shows.
var _doing := 0.0
var _since := 0.0


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_glyph.tall = 36.0
	add_child(_glyph)
	visible = false
	Events.goal_changed.connect(_goal)


func clear() -> void:
	words = ""
	action = &""
	_done = false
	visible = false


## Shows words with the button of an action, or without one. For the flight runner's own use too.
func show_line(text: String, with_action: StringName) -> void:
	words = text
	action = with_action
	var named := RegEx.create_from_string("\\[([a-z_]+)\\]").search(text)
	if named != null and (named.get_string(1) == "steer" or InputMap.has_action(named.get_string(1))):
		action = StringName(named.get_string(1))
		words = text.replace(named.get_string(0), "").strip_edges()
		words = words.left(1).to_upper() + words.substr(1)
	# A picture of a button alone does not say what it does.
	if words.is_empty() and not action.is_empty():
		words = UiText.of("fire_help" if action == &"fire" else String(action))
	_doing = 0.0
	_since = Game.seconds()
	_done = false
	_until = -1.0 if not action.is_empty() else Game.seconds() + GOAL_SECONDS
	_glyph.tall = 36.0 * lerpf(1.0, UiLook.text_scale, 0.6)
	_glyph.action = action
	if action.is_empty():
		goal = words
	visible = action.is_empty() or Options.on("help_prompts")


func _goal(key: String) -> void:
	if key.is_empty():
		if visible and not action.is_empty():
			_finish()
		else:
			clear()
			goal = ""
		return
	var entry := Words.line(key) if Words.has(key) else {"text": Words.fill(key)}
	show_line(entry["text"], StringName(str(entry.get("action", ""))))


## Watches the player's own kite: the prompt goes once the thing is done, whoever asked for it.
func _physics_process(_delta: float) -> void:
	if not visible or _done or action.is_empty() or Game.phase != Game.FLYING or Game.seconds() - _since < 1.0:
		return
	var asked: Variant = Game.world.player.get(&"asked") if is_instance_valid(Game.world.player) else null
	if not asked is KiteInput:
		return
	var at_once := false
	match action:
		&"steer":
			_doing += asked.steer.length() * _delta
		&"spread":
			_doing += asked.spread * _delta
		&"fire":
			_doing += _delta if asked.fire else 0.0
		&"slip":
			at_once = asked.slip != Vector2.ZERO
		&"bell":
			at_once = asked.bell
		&"line":
			at_once = asked.line
	if at_once or _doing > 0.6:
		_finish()


func _finish() -> void:
	# A tick for the eye, then gone.
	_done = true
	_until = Game.seconds() + DONE_SECONDS


## `foot` is the middle of its lower edge, or the left end of it.
func place(foot: Vector2, room: float, left := false) -> void:
	if _until >= 0.0 and Game.seconds() > _until:
		visible = false
		if _done:
			clear()
	if not visible:
		return
	var font := UiLook.font()
	var high := UiLook.size(UiLook.BODY)
	var glyph := _glyph.custom_minimum_size.x + 14.0 if not action.is_empty() else 0.0
	var one_line := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, high).x + 2.0
	var above := glyph > 0.0 and one_line > room - glyph - 36.0 and (glyph > (room - 36.0) * 0.3
		or font.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, room - glyph - 36.0, high).y > font.get_height(high) * 3.5)
	if above:
		glyph = 0.0
	_words_wide = minf(one_line, room - glyph - 36.0)
	var text := font.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, _words_wide, high)
	size = Vector2(_words_wide + glyph + 36.0, maxf(text.y, _glyph.tall) + 16.0)
	if above:
		size.y = _glyph.tall + 6.0 + text.y + 18.0
	_words_at = Vector2(18.0 + glyph, _glyph.tall + 15.0 if above else (size.y - text.y) * 0.5)
	position = (foot - Vector2(0.0 if left else size.x * 0.5, size.y)).round()
	_glyph.position = Vector2(18.0, 9.0 if above else (size.y - _glyph.tall) * 0.5)
	_glyph.size = _glyph.custom_minimum_size
	queue_redraw()


func _draw() -> void:
	var font := UiLook.font()
	var high := UiLook.size(UiLook.BODY)
	draw_style_box(UiPaper.tag(UiLook.PLATE, 5), Rect2(Vector2.ZERO, size))
	draw_multiline_string(font, _words_at + Vector2(0.0, font.get_ascent(high)), words, HORIZONTAL_ALIGNMENT_LEFT, _words_wide, high, -1, UiLook.INK)
	if _done:
		var at := Vector2(size.x - 6.0, 4.0)
		draw_circle(at, 17.0, UiLook.INK, true, -1.0, true)
		draw_polyline(PackedVector2Array([at + Vector2(-8, 0), at + Vector2(-2, 7), at + Vector2(9, -7)]), UiLook.LIGHT, 4.0, true)
