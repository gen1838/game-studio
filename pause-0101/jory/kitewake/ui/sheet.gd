class_name UiSheet
extends Control
## A letter read on a deck, in flight: a sheet of paper beside Tam. It comes with Events.line_spoken for a line with
## "where": "letter" and stays until she leaves the deck or the player puts it away. The flight goes on behind it.
## The button is that of the line: standing on a deck, the kite itself does nothing with it.

const PAD := 26.0
const MOST := 460.0
## So long she may lose touch with the deck without the sheet going, in seconds: a kite that rolls out can hop.
const HOP := 0.4
## A button that was already going down when the sheet came does not mean the sheet.
const DEAF := 0.3

var page := 0

var _text := ""
## Its lines in red ink.
var _red: Array[String] = []
var _pages: Array[String] = []
var _since := 0.0
## When she last stood on the deck; -1 before that. A letter that is early waits until she stands.
var _stood := -1.0
var _button := UiGlyph.new()


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	visible = false
	_button.action = &"line"
	add_child(_button)
	Events.line_spoken.connect(_spoken)


static func is_letter(text: String) -> bool:
	return Words.has(text) and str(Words.line(text).get("where", "")) == "letter"


## A letter cut into pages between its paragraphs, so that large text still fits. Where that would leave a page
## less than half full, such as "Dear Gran," alone, the next paragraph is cut between its sentences.
static func cut(text: String, wide: float, room: float, high: int) -> Array[String]:
	var tall := func(words: String) -> float: return UiLook.font().get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, wide, high).y
	var made: Array[String] = [""]
	for part: String in text.split("\n\n"):
		var longer := part if made[-1].is_empty() else made[-1] + "\n\n" + part
		if tall.call(longer) <= room:
			made[-1] = longer
			continue
		if not made[-1].is_empty() and tall.call(made[-1]) >= room * 0.5:
			made.append("")
		var between := "" if made[-1].is_empty() else "\n\n"
		for sentence: String in part.strip_edges().replace(". ", ".\t").replace("! ", "!\t").replace("? ", "?\t").split("\t"):
			longer = made[-1] + between + sentence
			between = " "
			if made[-1].is_empty() or tall.call(longer) <= room:
				made[-1] = longer
			else:
				made.append(sentence)
	return made


## The lines somebody else wrote into it in red: "red_lines": [first, last] in the story, counted from 0.
static func red_of(entry: Dictionary) -> Array[String]:
	var found: Array[String] = []
	var which: Variant = entry.get("red_lines")
	if which is Array and which.size() == 2:
		var lines: PackedStringArray = str(entry["text"]).split("\n")
		for i: int in range(maxi(0, int(which[0])), mini(int(which[1]) + 1, lines.size())):
			if not lines[i].strip_edges().is_empty():
				found.append(lines[i])
	return found


## Writes words, as far as `shown` letters, on `paper`. Lines break where the finished text breaks, so that no word jumps.
static func write(paper: CanvasItem, text: String, red: Array[String], at: Vector2, wide: float, high: int, shown := INF) -> void:
	var whole := TextParagraph.new()
	whole.width = wide
	whole.add_string(text, UiLook.font(), high)
	for i: int in whole.get_line_count():
		var part := whole.get_line_range(i)
		var words := text.substr(part.x, maxi(0, mini(part.y, int(minf(shown, text.length()))) - part.x)).strip_edges(false)
		if not words.is_empty():
			# A page may hold only a part of a line, so the whole one is looked for.
			var begins := text.rfind("\n", part.x - 1) + 1 if part.x > 0 else 0
			var line := text.substr(begins, (text.find("\n", part.x) if text.find("\n", part.x) >= 0 else text.length()) - begins).strip_edges()
			var is_red := red.any(func(one: String) -> bool: return line in one)
			paper.draw_string(UiLook.other_hand() if is_red else UiLook.font(), at + Vector2(0.0, whole.get_line_ascent(i)), words, HORIZONTAL_ALIGNMENT_LEFT, -1, high, UiLook.DANGER if is_red else UiLook.INK)
		at.y += whole.get_line_size(i).y


func clear() -> void:
	_text = ""
	_red = []
	_pages = []
	page = 0
	_stood = -1.0
	visible = false


func is_open() -> bool:
	return not _text.is_empty() and _stood >= 0.0


func _spoken(_who: String, text: String) -> void:
	if is_letter(text):
		clear()
		_text = Words.text(text)
		_red = red_of(Words.line(text))


## Between `at`, its upper left corner, and the height `foot`. `hidden`: a whistle needs the eye; the sheet comes back.
func place(at: Vector2, most: float, foot: float, hidden: bool) -> void:
	if _text.is_empty():
		return
	if "landed" in (Game.world.player.call(&"flags") if Game.world.player.has_method(&"flags") else []):
		if _stood < 0.0:
			_since = Game.seconds()
			UiMenu.cue("letter")
		_stood = Game.seconds()
	elif _stood >= 0.0 and Game.seconds() > _stood + HOP:
		clear()
		return
	visible = is_open() and not hidden
	if not visible:
		return
	if Game.phase == Game.FLYING and Game.seconds() > _since + DEAF and Input.is_action_just_pressed(&"line"):
		_turn()
		if _text.is_empty():
			return
	var font := UiLook.font()
	var high := UiLook.size(UiLook.BODY)
	var wide := minf(most, MOST * lerpf(1.0, UiLook.text_scale, 0.5))
	_button.tall = 32.0 * lerpf(1.0, UiLook.text_scale, 0.6)
	var under := _button.tall + 18.0
	_pages = cut(_text, wide - PAD * 2.0, foot - at.y - PAD * 2.0 - under, high)
	# Another size of text may have left fewer pages.
	page = mini(page, _pages.size() - 1)
	size = Vector2(wide, font.get_multiline_string_size(_pages[page], HORIZONTAL_ALIGNMENT_LEFT, wide - PAD * 2.0, high).y + PAD * 2.0 + under)
	position = Vector2(at.x, at.y + maxf(0.0, (foot - at.y - size.y) * 0.5)).round()
	_button.size = _button.custom_minimum_size
	_button.position = Vector2(PAD, size.y - PAD - _button.tall + 6.0)
	queue_redraw()


func _turn() -> void:
	UiMenu.cue("page")
	if page + 1 < _pages.size():
		page += 1
	else:
		clear()


func _button_words() -> String:
	return UiText.of("letter_over" if page + 1 < _pages.size() else "letter_away")


func _draw() -> void:
	if _pages.is_empty():
		return
	draw_style_box(UiPaper.panel(UiLook.LIGHT, 4), Rect2(Vector2.ZERO, size))
	var font := UiLook.font()
	var high := UiLook.size(UiLook.BODY)
	write(self, _pages[page], _red, Vector2(PAD, PAD), size.x - PAD * 2.0, high)
	high = UiLook.size(UiLook.SMALL)
	var middle := _button.position.y + _button.tall * 0.5
	draw_string(font, Vector2(PAD + _button.size.x + 12.0, middle + (font.get_ascent(high) - font.get_descent(high)) * 0.5), _button_words(), HORIZONTAL_ALIGNMENT_LEFT, -1, high, UiLook.INK)
