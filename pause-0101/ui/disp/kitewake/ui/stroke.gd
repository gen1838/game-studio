class_name UiStroke
extends Control
## One sweep of paint. It paints itself on in a few pictures and is wiped away as quickly; with "Less motion" it is simply
## there or not. The pictures are ours: project/kitewake/ui/sources/ makes them, 2.5 pixels for one unit.

const DOT := 2.5
## Share of a calm stroke, from its start, that is closed enough to write on. It is drawn out for more.
const CLOSED := 0.57
## A long stroke ends as short as a small one: its dry end is drawn at this share of its length.
const SHORT := 0.5
## The card is closed up to here; its ragged end is this wide, and half of it lies under the margin.
const CARD_CLOSED := 0.74
const CARD_TEETH := 44.0
const SECONDS := 0.16
## Dark, body and light of each paint.
const PAINT := {
	"blue": [Color("142036"), Color("213554"), Color("546c8e")],
	"red": [Color("681416"), Color("9a2020"), Color("ca564a")],
	"cream": [Color("cdbb96"), Color("f0e6cc"), Color("fffaec")],
}
## In the dark blue is deeper, with paler hairs, so that it stands out from a night sky as well.
const NIGHT := {
	"blue": [Color("080d18"), Color("101a2c"), Color("7389aa")],
	# Brighter: the red of the day is as dark as the night sky for whoever does not see red.
	"red": [Color("8a1c1a"), Color("b42c2a"), Color("e07a66")],
}

static var _pictures := {}
## 0 by day, 1 by night. The display sets it.
static var night := 0.0

var picture := "low_1"
var paint := "blue"
var box := Rect2()

var _shown := 0.0
var _gone := 0.0
var _wanted := false
var _longer := 0.0
## Where the right edge of the screen is, for a stroke that comes from there; else -1.
var _from_right := -1.0
var _look: ShaderMaterial = null
var _told := []
var _last := []


static func make(of: String, colour := "blue") -> UiStroke:
	var made := UiStroke.new()
	made.picture = of
	made.paint = colour
	made.show_behind_parent = true
	return made


static func texture(of: String) -> Texture2D:
	if not _pictures.has(of):
		_pictures[of] = load("res://ui/brush/%s.png" % of)
	return _pictures[of]


static func font(slanted := false) -> Font:
	var file := "Caladea-Italic" if slanted else "Caladea-Regular"
	if not _pictures.has(file):
		_pictures[file] = load("res://ui/brush/%s.ttf" % file)
	return _pictures[file]


## Loads everything before a flight: in an attack nothing may stop the picture.
static func prepare() -> void:
	for of: String in ["low_1", "low_2", "talk_1", "talk_2", "tall_1", "tall_2", "red_1", "slip", "whistle", "bolts", "wing", "card", "ring", "dab_blue", "dab_cream", "dab_red"]:
		texture(of)
	font()
	font(true)


## A short dab behind a few words, for places that are drawn and have no stroke of their own.
static func dab(on: CanvasItem, colour: String, where: Rect2, strong := 1.0) -> void:
	on.draw_texture_rect(texture("dab_" + colour), where.grow_individual(where.size.x * 0.10, where.size.y * 0.16, where.size.x * 0.16, where.size.y * 0.16), false, Color(1.0, 1.0, 1.0, strong))


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_look = ShaderMaterial.new()
	_look.shader = load("res://ui/brush/stroke.gdshader")
	material = _look
	_tell()


## True while any paint is on the screen.
func is_on() -> bool:
	return _shown > 0.0 and _gone < 1.0


## How strongly the words on it stand: they come when the paint is there, and go with it.
func words() -> float:
	return clampf((_shown - 0.35) / 0.4, 0.0, 1.0) * clampf(1.0 - _gone * 1.8, 0.0, 1.0)


## Paints it on, or wipes it away.
func want(there: bool, delta: float, seconds := SECONDS) -> void:
	if there and not _wanted:
		_shown = 0.0
		_gone = 0.0
	_wanted = there
	var step := 2.0 if Options.on("reduce_motion") else delta / seconds
	if there:
		_shown = minf(_shown + step, 1.0)
	else:
		_gone = minf(_gone + step, 1.0)
	visible = is_on()
	_tell()


## Shows it up to a share, without a time of its own.
func show_share(share: float) -> void:
	_shown = share
	_gone = 0.0
	visible = share > 0.0
	_tell()


func clear() -> void:
	_shown = 0.0
	_gone = 0.0
	_wanted = false
	visible = false


func _tell() -> void:
	var now := [_shown, _gone, night if NIGHT.has(paint) else 0.0]
	if _look == null or now == _told:
		return
	if _told.is_empty() or now[2] != _told[2]:
		for i: int in 3:
			_look.set_shader_parameter([&"dark", &"body", &"light"][i], (PAINT[paint][i] as Color).lerp(NIGHT.get(paint, PAINT[paint])[i], now[2]))
		# The red is as dark as the night sky: there its edge is left as bare paper.
		if paint == "red":
			_look.set_shader_parameter(&"paper", Color(PAINT["cream"][1], now[2]))
	_look.set_shader_parameter(&"shown", _shown)
	_look.set_shader_parameter(&"gone", _gone)
	_told = now


## A calm stroke from the left edge of the screen: writing ends at `to`, and stands between `top` and `foot`.
func lay(to: float, top: float, foot: float) -> void:
	var tall := foot - top
	picture = ("low" if tall < 74.0 else "talk" if tall < 128.0 else "tall") + picture.right(2)
	var wide := texture(picture).get_size().x / DOT
	_longer = maxf(to - wide * CLOSED, 0.0)
	_from_right = -1.0
	put(Rect2(to - wide * CLOSED, top - tall * 0.10, wide, tall * 1.20))


## The same from the right edge, which is at `right`: writing begins at `from`.
func lay_right(from: float, right: float, top: float, foot: float) -> void:
	lay(right - from, top, foot)
	_from_right = right
	put(box)


## The broad paint behind a step, from the right edge: writing begins at `from`.
func lay_card(from: float, right: float, top: float, foot: float) -> void:
	picture = "card"
	_from_right = right
	put(Rect2(0.0, top - (foot - top) * 0.05, right - from + CARD_TEETH * 0.6, (foot - top) * 1.10))


func put(where: Rect2) -> void:
	box = where
	if _last != [box, _longer, _from_right, picture]:
		_last = [box, _longer, _from_right, picture]
		queue_redraw()


## How far the dry end reaches past the words.
func tail() -> float:
	return box.size.x * (1.0 - CLOSED) * (SHORT if _longer > 0.0 else 1.0)


func _draw() -> void:
	var whole := texture(picture)
	if _from_right >= 0.0:
		draw_set_transform(Vector2(_from_right, 0.0), 0.0, Vector2(-1.0, 1.0))
	if picture == "card":
		_draw_two(whole, CARD_CLOSED, box.size.x - CARD_TEETH, CARD_TEETH)
	elif _longer > 0.0:
		# Only the closed beginning is drawn out, and the dry end is short.
		var closed := box.position.x + box.size.x * CLOSED
		_draw_two(whole, CLOSED, closed, box.size.x * (1.0 - CLOSED) * SHORT)
	else:
		draw_texture_rect(whole, box, false)


func _draw_two(whole: Texture2D, share: float, first: float, second: float) -> void:
	var cut := share * whole.get_width()
	draw_texture_rect_region(whole, Rect2(0.0, box.position.y, first, box.size.y), Rect2(0.0, 0.0, cut, whole.get_height()))
	draw_texture_rect_region(whole, Rect2(first, box.position.y, second, box.size.y), Rect2(cut, 0.0, whole.get_width() - cut, whole.get_height()))
