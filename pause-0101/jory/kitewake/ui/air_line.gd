class_name UiAirLine
extends Control
## Words shouted in the air: one line at a time, at the top left, off the kite and the aim. A whistle takes it away until the attack
## has passed. Lines marked "must" in the story wait for that; the rest is dropped.
## A line with "cuts": true takes the place of the one that shows and of all that wait; they do not come back.
## Under a whistle it waits like a "must".
## A letter is no speech: sheet.gd shows it.

const GAP := 0.25

## Set by ui.gd: answers whether an attack is under way.
var danger := Callable()

var _waiting: Array[Dictionary] = []
var _now: Dictionary = {}
var _until := 0.0
var _faces: UiFaces = null


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	visible = false
	_faces = UiFaces.new()
	Events.line_spoken.connect(say)
	Events.flight_started.connect(func(_flight: String, _seed: int) -> void: _faces.prepare(self, speakers(), _face_size()))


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


## `corner` is its upper left one, `room` the most it may be wide.
func place(corner: Vector2, room: float) -> void:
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
	visible = not _now.is_empty() and Game.seconds() <= _until
	if not visible:
		return
	var font := UiLook.font()
	var high := UiLook.size(UiLook.BODY + 1)
	var face := _face_room()
	var wide := minf(maxf(font.get_string_size(_now["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, high).x + 2.0, _name_width()), room - face - 40.0)
	var tall := font.get_multiline_string_size(_now["text"], HORIZONTAL_ALIGNMENT_LEFT, wide, high).y
	size = Vector2(wide + face + 40.0, tall + _name_height() + 20.0)
	if _has_face():
		size.y = maxf(size.y, _face_size().y + 20.0)
	position = corner.round()
	queue_redraw()


func _in_danger() -> bool:
	return danger.is_valid() and danger.call()


## Width kept for the portrait. Nothing for somebody who has none.
func _face_room() -> float:
	return _face_size().x + 8.0 if _has_face() else 4.0


func _has_face() -> bool:
	return _faces.has_picture(_now["who"])


## Always the same shape, whatever the words need: a short line must not cut the face.
func _face_size() -> Vector2:
	return (Vector2(76.0, 84.0) * lerpf(1.0, UiLook.text_scale, 0.4)).round()


func _name_height() -> float:
	return 17.0 * UiLook.text_scale


func _name_width() -> float:
	return UiLook.letters_width(_faces.name_of(_now["who"]), _name_height())


func _draw() -> void:
	if _now.is_empty():
		return
	var font := UiLook.font()
	var high := UiLook.size(UiLook.BODY + 1)
	draw_style_box(UiPaper.tag(UiLook.PLATE, 7), Rect2(Vector2.ZERO, size))
	if _has_face():
		var frame := Rect2(Vector2(10.0, 10.0), _face_size())
		draw_rect(frame, _faces.colour_of(_now["who"]))
		_faces.draw_head(self, _now["who"], frame)
		draw_rect(frame, UiLook.INK, false, 3.0)
	var x := _face_room() + 16.0
	UiLook.letters(self, _faces.name_of(_now["who"]), Vector2(x, 10.0), _name_height(), UiLook.DANGER)
	draw_multiline_string(font, Vector2(x, 12.0 + _name_height() + font.get_ascent(high)), _now["text"], HORIZONTAL_ALIGNMENT_LEFT, size.x - x - 16.0, high, -1, UiLook.INK)
