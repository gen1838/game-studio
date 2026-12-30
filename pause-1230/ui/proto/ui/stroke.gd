class_name UiStroke
extends Control
## One sweep of paint. It paints itself on in a few pictures and is wiped away as quickly; with "Less motion" it is simply
## there or not. The pictures are ours: project/kitewake/ui/sources/brush.py makes them, 2.5 pixels for one unit.

const DOT := 2.5
## Share of a calm stroke, from its start, that is closed enough to write on.
const CLOSED := 0.57
const START := 0.3
const SECONDS := 0.16
## Dark, body and light of each paint.
const PAINT := {
	"blue": [Color("142036"), Color("213554"), Color("546c8e")],
	"red": [Color("681416"), Color("9a2020"), Color("ca564a")],
	"cream": [Color("cdbb96"), Color("f0e6cc"), Color("fffaec")],
}

static var _pictures := {}

var picture := "low_1"
var paint := "blue"
var box := Rect2()

var _shown := 0.0
var _longer := 0.0
var _gone := 0.0
var _wanted := false
var _look: ShaderMaterial = null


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


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_look = ShaderMaterial.new()
	_look.shader = load("res://ui/brush/stroke.gdshader")
	for i: int in 3:
		_look.set_shader_parameter([&"dark", &"body", &"light"][i], PAINT[paint][i])
	material = _look
	_tell()


## True while any paint is on the screen.
func is_on() -> bool:
	return _shown > 0.0 and _gone < 1.0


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


func _tell() -> void:
	_look.set_shader_parameter(&"shown", _shown)
	_look.set_shader_parameter(&"gone", _gone)


## A calm stroke from the left edge of the screen: writing ends at `to`, and stands between `top` and `foot`.
func lay(to: float, top: float, foot: float) -> void:
	var tall := foot - top
	picture = ("low" if tall < 74.0 else "talk" if tall < 128.0 else "tall") + picture.right(2)
	var wide := texture(picture).get_size().x / DOT
	_longer = maxf(to - wide * CLOSED, 0.0)
	box = Rect2(to - wide * CLOSED, top - tall * 0.10, wide, tall * 1.20)
	queue_redraw()


func _draw() -> void:
	var whole := texture(picture)
	if _longer <= 0.0:
		draw_texture_rect(whole, box, false)
		return
	# A long stroke: only its closed beginning is drawn out, the dry end stays as short as ever.
	var cut := START * whole.get_width()
	var near := START * box.size.x
	draw_texture_rect_region(whole, Rect2(0.0, box.position.y, near + _longer, box.size.y), Rect2(0.0, 0.0, cut, whole.get_height()))
	draw_texture_rect_region(whole, Rect2(near + _longer, box.position.y, box.size.x - near, box.size.y), Rect2(cut, 0.0, whole.get_width() - cut, whole.get_height()))
