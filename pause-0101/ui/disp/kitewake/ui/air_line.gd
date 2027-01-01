class_name UiAirLine
extends Control
## Words shouted in the air: one line at a time, at the top left, off the kite and the aim. A whistle takes it away until the attack
## has passed. Lines marked "must" in the story wait for that; the rest is dropped.
## A line with "cuts": true takes the place of the one that shows and of all that wait; they do not come back.
## Under a whistle it waits like a "must".
## A letter is no speech: sheet.gd shows it.

const GAP := 0.25
const TALK := 30.0
const NAME := 19.0
## Longer lines are broken here.
const LINE := 300.0
## How tall the speaker stands above the paint.
const BUST := 166.0
const LEAST_BUST := 84.0

## Set by ui.gd: answers whether an attack is under way.
var danger := Callable()

var _waiting: Array[Dictionary] = []
var _now: Dictionary = {}
var _until := 0.0
var _faces: UiFaces = null
## What the paint carries; it stays while it is wiped away.
var _said: Dictionary = {}
var _words := Vector2.ZERO
var _bust := Vector2.ZERO
var _head := Control.new()
var _measured := {}
var _start := 46.0
var _stroke := UiStroke.make("talk_1")


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	visible = false
	_faces = UiFaces.new()
	_head.show_behind_parent = true
	var mixes := CanvasItemMaterial.new()
	mixes.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	_head.material = mixes
	_head.draw.connect(_draw_head)
	add_child(_head)
	add_child(_stroke)
	Events.line_spoken.connect(say)
	Events.flight_started.connect(func(_flight: String, _seed: int) -> void: _faces.prepare_busts(self, speakers(), BUST))


## Everybody who may speak in the air in this flight. Tam also speaks when a flight has no line of its own.
static func speakers() -> Array[String]:
	var found: Array[String] = ["tam"]
	for line: Dictionary in Game.world.flight.get("lines", []):
		var key := str(line.get("say", ""))
		var who := str(Words.line(key).get("who", "")) if Words.has(key) else ""
		if not who.is_empty() and who not in found and not UiSheet.is_letter(key):
			found.append(who)
	return found


func clear() -> void:
	_stroke.clear()
	_until = 0.0
	_waiting.clear()
	_now = {}
	visible = false


## `text` is a key of the story's lines, or finished words.
func say(speaker: String, text: String) -> void:
	if UiSheet.is_letter(text):
		return
	var entry := Words.line(text) if Words.has(text) else {"who": speaker, "text": text}
	var must: bool = entry.get("must", str(entry.get("note", "")).contains("must"))
	if str(entry["who"]).is_empty():
		entry["who"] = speaker
	if entry.get("cuts", false):
		must = true
		_waiting.clear()
		_now = {}
		_until = -1.0
	entry["must"] = must
	if _in_danger() and not must:
		return
	_waiting.append(entry)
	# Chatter never makes the plot late: of the lines that wait, only the newest that is no must stays.
	var spare := _waiting.filter(func(line: Dictionary) -> bool: return not line["must"])
	while spare.size() > 1:
		_waiting.erase(spare.pop_front())


## Reading time, from the number of letters.
static func seconds_for(text: String) -> float:
	return clampf(1.1 + text.length() / 15.0, 1.8, 6.0)


## `corner`: where the words begin, and the upper edge. `room` is the most the words may be wide, `foot` how far down it may
## all go: where that is little, with large words, the speaker is smaller, and at last not there.
func place(corner: Vector2, room: float, foot: float) -> void:
	if _in_danger():
		if not _now.is_empty() and _now["must"]:
			_waiting.push_front(_now)
		_now = {}
		_until = -1.0
		_waiting = _waiting.filter(func(line: Dictionary) -> bool: return line["must"])
	elif Game.seconds() > _until + (GAP if not _now.is_empty() else 0.0):
		_now = {} if _waiting.is_empty() else _waiting.pop_front()
		if not _now.is_empty():
			_until = Game.seconds() + seconds_for(_now["text"])
	var there := not _now.is_empty() and Game.seconds() <= _until
	if there:
		_said = _now
		_start = corner.x
		_words = _evenly(_said["text"], minf(room, LINE * UiLook.text_scale), _high())
		_words.x = maxf(minf(_words.x, room), _name_wide())
		var under := _name_tall() + _words.y + 30.0
		_bust = Vector2.ZERO
		if _has_face():
			var tall := minf(BUST, foot - corner.y - under)
			_bust = _faces.bust_size(_said["who"], tall) if tall >= LEAST_BUST else Vector2.ZERO
		position = Vector2(0.0, corner.y)
		# The paint also reaches past the shoulders above it, or a sleeve shows through its dry end.
		size = Vector2(maxf(_start + _words.x + 10.0, _face_room()), _bust.y + under)
		_stroke.lay(size.x, _bust.y, size.y)
	_stroke.want(there, get_process_delta_time())
	visible = _stroke.is_on()
	_head.queue_redraw()
	queue_redraw()


## How far a portrait needs the paint; 0 without one.
func _face_room() -> float:
	return _start - 22.0 + _bust.x * 0.94 if _bust.y > 0.0 else 0.0


## Speech is larger than other words already and grows a little less with them.
static func _high() -> int:
	return roundi(TALK * lerpf(1.0, UiLook.text_scale, 0.6))


func _in_danger() -> bool:
	return danger.is_valid() and danger.call()


func _has_face() -> bool:
	return _faces.has_picture(_said["who"])


func _name_tall() -> float:
	return UiStroke.font().get_height(UiLook.size(NAME)) - 2.0 if not _faces.name_of(_said["who"]).is_empty() else 0.0


func _name_wide() -> float:
	return UiStroke.font().get_string_size(_faces.name_of(_said["who"]), HORIZONTAL_ALIGNMENT_LEFT, -1, UiLook.size(NAME)).x


## The narrowest block with as few lines as `most` allows, so that no word is left alone on the last line.
func _evenly(text: String, most: float, high: int) -> Vector2:
	if _measured.get("of") == [text, most, high]:
		return _measured["is"]
	var font := UiStroke.font(true)
	var best := font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, most, high)
	var wide := most
	while wide > most * 0.4:
		wide -= 8.0
		var now := font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, wide, high)
		if now.y > best.y + 1.0 or now.x > wide:
			break
		best = now
	_measured = {"of": [text, most, high], "is": best}
	return best


## The speaker stands free behind the paint, which covers where the picture ends.
func _draw_head() -> void:
	if not _said.is_empty() and _bust.y > 0.0:
		_faces.draw_bust(_head, _said["who"], Vector2(_start - 22.0, 14.0), _bust.y, BUST, _stroke.words(), modulate.a)


func _draw() -> void:
	if _said.is_empty():
		return
	var cream: Array = UiStroke.PAINT["cream"]
	var font := UiStroke.font(true)
	var high := _high()
	var strong := _stroke.words()
	var y := _bust.y + 13.0
	draw_string(UiStroke.font(), Vector2(_start, y + UiStroke.font().get_ascent(UiLook.size(NAME))), _faces.name_of(_said["who"]), HORIZONTAL_ALIGNMENT_LEFT, -1, UiLook.size(NAME), Color(cream[0], strong))
	draw_multiline_string(font, Vector2(_start, y + _name_tall() + font.get_ascent(high)), _said["text"], HORIZONTAL_ALIGNMENT_LEFT, _words.x + 2.0, high, -1, Color(cream[1], strong))
