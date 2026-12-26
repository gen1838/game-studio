class_name UiTalk
extends UiMenu
## Talk in the harbour: Tam on the left, whoever she talks to on the right, and one box in the speaker's
## colour with name and words. A spoken line appears letter by letter, or at once by the setting "talk_words";
## Next shows the rest of it first. A line with "where": "letter" is read as a letter and appears at once.
## Lines come by key from story/lines.json.

signal finished()

const LETTERS_A_SECOND := 45.0
## A sound for every so many letters.
const TICK := 3
## The tune of a new name in the lane book starts when the pencil stops.
const PENCIL_SECONDS := 1.5

## Set by ui.gd: somebody has signed the lane book in the flight before this talk.
var new_name := false

var _keys: Array[String] = []
var _at := 0
var _page := 0
## The last line that has been shown. Going back to one shows it at once and without a sound.
var _heard := -1
## How many letters of the line show.
var _shown := 0.0
var _tune_in := -1.0
var _faces := UiFaces.new()
var _guest := ""
var _box: _Box = null
var _next: Button = null
var _buttons: HBoxContainer = null


func build() -> void:
	_box = _Box.new()
	_box.talk = self
	_box.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_box.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_box)
	_buttons = HBoxContainer.new()
	_buttons.add_theme_constant_override(&"separation", 46)
	add_child(_buttons)
	_buttons.add_child(button(UiText.of("skip"), func() -> void: finished.emit()))
	_buttons.add_child(button(UiText.of("back"), func() -> void: _go(-1)))
	_next = button(UiText.of("next"), func() -> void: _go(1))
	_buttons.add_child(_next)
	first = _next
	_show()


func begin(keys: Array[String]) -> void:
	_keys = keys
	_at = 0
	_page = 0
	_guest = ""
	_heard = -1
	for key: String in keys:
		var who: String = Words.line(key)["who"]
		if who != "tam" and not who.is_empty():
			_guest = who
			break
	_last = null
	_show()


## The line on show. Of a long letter: the page on show.
func now() -> Dictionary:
	if _at >= _keys.size():
		return {"who": "", "text": ""}
	var line := Words.line(_keys[_at])
	if line.get("where", "") == "letter":
		var pages := _box.pages(line["text"])
		line["text"] = pages[mini(_page, pages.size() - 1)]
		line["more"] = pages.size()
	return line


func back() -> void:
	_go(-1)


func can_go_back() -> bool:
	return _at + _page > 0


func is_complete() -> bool:
	return _shown >= now()["text"].length()


func _go(by: int) -> void:
	if by > 0 and not is_complete():
		_shown = INF
		_box.queue_redraw()
		return
	var pages: int = now().get("more", 1)
	if _page + by >= 0 and _page + by < pages:
		_page += by
		cue("page")
		_show()
		return
	_page = 0
	if _at + by >= _keys.size():
		finished.emit()
		return
	_at = maxi(0, _at + by)
	_show()


func _show() -> void:
	if _box == null or _keys.is_empty():
		return
	var line := now()
	if line["who"] != "tam" and not str(line["who"]).is_empty():
		_guest = line["who"]
	if _buttons.get_child_count() > 1:
		(_buttons.get_child(1) as Button).disabled = _at + _page == 0
		if _at + _page == 0 and on_top:
			_next.grab_focus()
	_box.queue_redraw()
	_shown = INF
	if _at <= _heard or _at >= _keys.size():
		return
	_heard = _at
	if line.get("where", "") != "letter":
		sound(&"speaker", [line["who"]])
		if Options.word("talk_words") == "letters":
			_shown = 0.0
	elif line["who"] != "book":
		cue("letter")
	elif new_name:
		new_name = false
		cue("sign")
		_tune_in = PENCIL_SECONDS
	else:
		cue("page")


func _process(delta: float) -> void:
	super(delta)
	var box := _box.words_box()
	_buttons.reset_size()
	_buttons.position = Vector2(minf(size.x - UiLook.MARGIN, size.x * 0.5 + 590.0) - 14.0 - _buttons.size.x, size.y - 18.0 - _buttons.size.y)
	if box.size != _box.last_size:
		_box.queue_redraw()
	if on_top and not is_complete():
		var before := int(_shown) / TICK
		_shown = minf(_shown + delta * LETTERS_A_SECOND, now()["text"].length())
		if int(_shown) / TICK > before:
			sound(&"text_tick")
		_box.queue_redraw()
	if _tune_in > 0.0:
		_tune_in -= delta
		if _tune_in <= 0.0:
			cue("name_signed")


## A click anywhere but on a button goes on too.
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_go(1)


class _Box:
	extends Control

	var talk: UiTalk = null
	var last_size := Vector2.ZERO

	func _text_size() -> int:
		return UiLook.size(UiLook.TALK)

	func _letter_wide() -> float:
		return minf(size.x - 2.0 * UiLook.MARGIN, 780.0 * lerpf(1.0, UiLook.text_scale, 0.7))

	func _foot() -> float:
		return size.y - 34.0 - 46.0 * UiLook.text_scale

	## A letter is cut into pages between its paragraphs, so that large text still fits.
	func pages(text: String) -> Array[String]:
		var made: Array[String] = []
		var room := _foot() - 66.0 - 62.0
		for part: String in text.split("\n\n"):
			var longer := part if made.is_empty() else made[-1] + "\n\n" + part
			var tall := UiLook.font().get_multiline_string_size(longer, HORIZONTAL_ALIGNMENT_LEFT, _letter_wide() - 72.0, _text_size()).y
			if made.is_empty() or tall > room:
				made.append(part)
			else:
				made[-1] = longer
		return made

	## The box grows with its words and always ends above the buttons.
	func words_box() -> Rect2:
		var line := talk.now()
		var letter: bool = line.get("where", "") == "letter"
		var foot := _foot()
		var wide := _letter_wide() if letter else minf(size.x - 2.0 * UiLook.MARGIN, 1180.0)
		var text := UiLook.font().get_multiline_string_size(line["text"], HORIZONTAL_ALIGNMENT_LEFT, wide - 72.0, _text_size())
		var tall := maxf(text.y, _text_size() * 2.8) + (66.0 if letter else 58.0)
		return Rect2((size.x - wide) * 0.5, foot - tall, wide, tall)

	func _draw() -> void:
		var line := talk.now()
		var letter: bool = line.get("where", "") == "letter"
		var box := words_box()
		last_size = box.size
		var who: String = line["who"]
		if not letter:
			_portrait("tam", who == "tam", box, line)
			if not talk._guest.is_empty():
				_portrait(talk._guest, who == talk._guest, box, line)
		var paper := UiPaper.panel(UiLook.LIGHT if letter else talk._faces.colour_of(who), 4)
		paper.stitch = UiLook.STITCH if letter else Color(UiLook.INK, 0.45)
		draw_style_box(paper, box)
		_words(line["text"], box.position + Vector2(36.0, 36.0 if letter else 29.0), box.size.x - 72.0)
		var called := talk._faces.name_of(who)
		if called.is_empty():
			return
		var high := 26.0 * lerpf(1.0, UiLook.text_scale, 0.5)
		var board := Vector2(UiLook.letters_width(called, high) + 48.0, high + 26.0)
		var x := box.position.x + 26.0 if who == "tam" or letter else box.end.x - 26.0 - board.x
		var sign := UiPaper.tag(UiLook.BOARD, 12)
		sign.nails = true
		draw_style_box(sign, Rect2(Vector2(x, box.position.y - board.y + 14.0), board))
		UiLook.letters(self, called, Vector2(x + 24.0, box.position.y - board.y + 27.0), high, UiLook.INK)

	## The words as far as they show. Lines break where the finished text breaks, so that no word jumps.
	func _words(text: String, at: Vector2, wide: float) -> void:
		var whole := TextParagraph.new()
		whole.width = wide
		whole.add_string(text, UiLook.font(), _text_size())
		for i: int in whole.get_line_count():
			var part := whole.get_line_range(i)
			var till := mini(part.y, int(minf(talk._shown, text.length())))
			var words := text.substr(part.x, maxi(0, till - part.x)).strip_edges(false)
			if not words.is_empty():
				draw_string(UiLook.font(), at + Vector2(0.0, whole.get_line_ascent(i)), words, HORIZONTAL_ALIGNMENT_LEFT, -1, _text_size(), UiLook.INK)
			at.y += whole.get_line_size(i).y

	## Speaker in full colour and forward; listener smaller, lower and paler.
	func _portrait(who: String, speaks: bool, box: Rect2, line: Dictionary) -> void:
		var drawn := talk._faces.picture(who, speaks and line.get("face", "") == "second")
		if drawn == null:
			return
		# Head and shoulders: some second pictures end at the chest, and nobody may jump when the face changes.
		var part := Rect2(0.0, 0.0, drawn.get_width(), drawn.get_height() * talk._faces.shown(who))
		var scale_to := minf(box.position.y - 8.0, 370.0) * (1.0 if speaks else 0.84) / (drawn.get_height() * UiFaces.SHOWN)
		var high := part.size.y * scale_to
		var wide := part.size.x * scale_to
		var left := who == "tam"
		var x := box.position.x + 40.0 if left else box.end.x - 40.0 - wide
		draw_texture_rect_region(drawn, Rect2(x, box.position.y - high + 8.0, wide, high), part, Color.WHITE if speaks else UiLook.LISTENER)
