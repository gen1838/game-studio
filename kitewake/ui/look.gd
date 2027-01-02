class_name UiLook
extends RefCounted

## The one file that holds the look: colours, borders, textures, letters, text sizes. No other file in ui/ names a colour
## or a border of its own, so new character designs need a change here and nowhere else.
## All sizes are in units of a picture 720 units high; at 1080p one unit is 1.5 pixels.

# Colours by their job. Contrast that must hold: INK on PLATE, FOCUS and METAL; LIGHT on DANGER, CALM and INK: 4.5 to 1.
const INK := Color("1c2433")
const PLATE := Color("f4e7cc")
const LIGHT := Color("fdf9ef")
const DANGER := Color("a92a1c")
const FOCUS := Color("ee8236")
const METAL := Color("dfa03a")
const CALM := Color("2b3f66")
const BOARD := Color("e8c88c")
const OFF := Color("d8cfbd")
const OFF_TEXT := Color("4f4f4f")
const SHADE := Color(0.11, 0.14, 0.2, 0.5)
const SKY := Color("8cc4cb")
const SKY_LINE := Color("acd7d8")
const ISLAND := Color("6fa3a0")
const SUN := Color("f0d798")
## Tint of whoever listens in a harbour talk.
const LISTENER := Color(0.72, 0.76, 0.8)
## The brush menu, ui/title_brush.gd: the name, the string, the words on the planks, and the chosen one on its stroke. The
## words need 4.5 to 1 on the shaded planks, BRUSH_ON the same on BRUSH_CHOSEN.
const BRUSH_NAME := Color("252a5a")
const BRUSH_STRING := Color(0.24, 0.19, 0.26, 0.75)
const BRUSH_WORDS := Color("fbeacb")
const BRUSH_CHOSEN := Color("ec8a4c")
const BRUSH_ON := Color("1b1f3a")

# Borders and texture.
const BORDER := 3.0
const BORDER_FOCUS := 5.0
## How unevenly edges are cut: small pieces, large pieces. 0 gives straight edges.
const ROUGH_SMALL := 2.5
const ROUGH_LARGE := 5.0
const SHADOW := 4.0
## The row of stitches along the top of large pieces. A colour with no opacity leaves it out.
const STITCH := Color("b98330")
## False: headings use the ordinary font instead of the wood-block letters.
const BLOCK_LETTERS := true

## 19 units are 28.5 pixels at 1080p, the smallest text allowed anywhere.
const SMALL := 19
const BODY := 21
const TALK := 25
const MARGIN := 28.0

## The studio's own wood-block letters: strokes on a field 3 wide and 6 high. First made for the cast picture.
const LETTERS := {
	"0": [[1, 0, 2.1, 0, 3.1, 1.2, 3.1, 4.8, 2.1, 6, 1, 6, 0, 4.8, 0, 1.2, 1, 0]],
	"1": [[0, 1.3, 1.4, 0, 1.4, 6]],
	"2": [[0, 1.2, 1, 0, 2, 0, 3, 1, 3, 2.2, 0, 6, 3.1, 6]],
	"3": [[0, 0, 3, 0, 1.3, 2.5, 2.2, 2.5, 3.1, 3.5, 3.1, 4.9, 2.1, 6, 0.9, 6, 0, 5.1]],
	"4": [[2.3, 6, 2.3, 0, 0, 4.2, 3.2, 4.2]],
	"5": [[2.9, 0, 0.2, 0, 0.1, 2.6, 2.1, 2.5, 3.1, 3.5, 3.1, 4.9, 2.1, 6, 0.9, 6, 0, 5.2]],
	"6": [[2.6, 0, 1.4, 0.3, 0, 2.6, 0, 4.9, 1, 6, 2.1, 6, 3.1, 5, 3.1, 3.7, 2.1, 2.8, 0.9, 2.9, 0, 3.9]],
	"7": [[0, 0, 3.1, 0, 1.2, 6]],
	"8": [[1, 0, 2.1, 0, 3, 0.8, 3, 2, 2.1, 2.8, 1, 2.8, 0.1, 2, 0.1, 0.8, 1, 0], [1, 2.8, 0, 3.8, 0, 5.1, 1, 6, 2.1, 6, 3.1, 5.1, 3.1, 3.8, 2.1, 2.8]],
	"9": [[0.5, 6, 1.7, 5.7, 3.1, 3.4, 3.1, 1.1, 2.1, 0, 1, 0, 0, 1, 0, 2.3, 1, 3.2, 2.2, 3.1, 3.1, 2.1]],
	"-": [[0.2, 3.1, 1.9, 3.1]],
	"!": [[0, 0, 0, 3.7], [0, 5.9, 0, 6.05]],
	"'": [[0, 0, 0, 1.2]],
	"A": [[0, 6, 0, 2, 1.5, 0, 3, 2, 3, 6], [0, 3.8, 3, 3.8]],
	"B": [[0, 0, 2.3, 0, 3, 0.8, 3, 2.1, 2.2, 2.9, 0, 2.9], [2.2, 2.9, 3.1, 3.8, 3.1, 5.2, 2.3, 6, 0, 6, 0, 0]],
	"C": [[3, 1.1, 2, 0, 1, 0, 0, 1.2, 0, 4.8, 1, 6, 2, 6, 3, 4.9]],
	"D": [[0, 0, 1.9, 0, 3, 1.3, 3, 4.7, 1.9, 6, 0, 6, 0, 0]],
	"E": [[2.7, 0, 0, 0, 0, 6, 2.7, 6], [0, 3, 2.2, 3]],
	"F": [[2.7, 0, 0, 0, 0, 6], [0, 3, 2.2, 3]],
	"G": [[3, 1.1, 2, 0, 1, 0, 0, 1.2, 0, 4.8, 1, 6, 2, 6, 3, 4.9, 3, 3.3, 1.8, 3.3]],
	"H": [[0, 0, 0, 6], [3, 0, 3, 6], [0, 3, 3, 3]],
	"I": [[0, 0, 0, 6]],
	"J": [[2.5, 0, 2.5, 4.8, 1.6, 6, 0.8, 6, 0, 4.8]],
	"K": [[0, 0, 0, 6], [2.9, 0, 0, 3.4], [1, 2.6, 3, 6]],
	"L": [[0, 0, 0, 6, 2.6, 6]],
	"M": [[0, 6, 0, 0, 1.9, 3.2, 3.8, 0, 3.8, 6]],
	"N": [[0, 6, 0, 0, 3, 6, 3, 0]],
	"O": [[1, 0, 2.1, 0, 3.1, 1.2, 3.1, 4.8, 2.1, 6, 1, 6, 0, 4.8, 0, 1.2, 1, 0]],
	"P": [[0, 6, 0, 0, 2.2, 0, 3, 0.9, 3, 2.5, 2.2, 3.4, 0, 3.4]],
	"Q": [[1, 0, 2.1, 0, 3.1, 1.2, 3.1, 4.8, 2.1, 6, 1, 6, 0, 4.8, 0, 1.2, 1, 0], [2, 4.6, 3.3, 6.4]],
	"R": [[0, 6, 0, 0, 2.2, 0, 3, 0.9, 3, 2.3, 2.2, 3.2, 0, 3.2], [1.5, 3.2, 3, 6]],
	"S": [[2.9, 1, 2, 0, 0.9, 0, 0, 0.9, 0, 2, 0.8, 2.8, 2.1, 3.2, 3, 4, 3, 5.1, 2.1, 6, 0.9, 6, 0, 5]],
	"T": [[0, 0, 3.2, 0], [1.6, 0, 1.6, 6]],
	"U": [[0, 0, 0, 4.8, 1, 6, 2.1, 6, 3.1, 4.8, 3.1, 0]],
	"V": [[0, 0, 1.6, 6, 3.2, 0]],
	"W": [[0, 0, 1, 6, 2.2, 1.8, 3.4, 6, 4.4, 0]],
	"X": [[0, 0, 3, 6], [3, 0, 0, 6]],
	"Y": [[0, 0, 1.6, 3, 3.2, 0], [1.6, 3, 1.6, 6]],
	"Z": [[0, 0, 3, 0, 0, 6, 3, 6]],
}



## How thick the strokes are, as a share of the height. Small letters are thinner, or they close up.
static func _bold(height: float) -> float:
	return clampf(remap(height, 16.0, 32.0, 0.145, 0.23), 0.145, 0.23)


## Text size chosen by the player: 1 to 1.5. Only Options changes it.
static var text_scale := 1.0


static var _other_hand: FontVariation = null


static func size(base: float) -> int:
	return roundi(base * text_scale)


static func font() -> Font:
	return ThemeDB.fallback_font


## Another hand in a letter: the same letters, slanted. They stay as wide, so lines break in the same places.
static func other_hand() -> Font:
	if _other_hand == null:
		_other_hand = FontVariation.new()
		_other_hand.base_font = font()
		_other_hand.variation_transform = Transform2D(Vector2(1.0, 0.24), Vector2(0.0, 1.0), Vector2.ZERO)
	return _other_hand


## The theme for every ordinary control.
static func theme() -> Theme:
	var made := Theme.new()
	made.default_font = font()
	made.default_font_size = size(BODY)
	made.set_color(&"font_color", &"Label", INK)
	made.set_constant(&"line_spacing", &"Label", 2)
	for state: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		made.set_color(state, &"Button", INK)
	made.set_color(&"font_disabled_color", &"Button", OFF_TEXT)
	made.set_stylebox(&"normal", &"Button", UiPaper.tag(PLATE, 1))
	made.set_stylebox(&"hover", &"Button", UiPaper.tag(PLATE, 1))
	made.set_stylebox(&"pressed", &"Button", UiPaper.tag(METAL, 1))
	made.set_stylebox(&"disabled", &"Button", UiPaper.tag(OFF, 1))
	var focus := UiPaper.tag(FOCUS, 1)
	focus.outline = BORDER_FOCUS
	focus.stitch = LIGHT
	focus.flag = true
	made.set_stylebox(&"focus", &"Button", focus)
	made.set_stylebox(&"panel", &"PanelContainer", UiPaper.panel(PLATE, 2))
	made.set_stylebox(&"panel", &"ScrollContainer", StyleBoxEmpty.new())
	var groove := StyleBoxFlat.new()
	groove.bg_color = Color(INK, 0.18)
	groove.set_corner_radius_all(4)
	groove.content_margin_left = 6.0
	groove.content_margin_right = 6.0
	var grip := StyleBoxFlat.new()
	grip.bg_color = INK
	grip.set_corner_radius_all(4)
	made.set_stylebox(&"scroll", &"VScrollBar", groove)
	for state: String in ["grabber", "grabber_highlight", "grabber_pressed"]:
		made.set_stylebox(state, &"VScrollBar", grip)
	return made


## Draws wood-block letters with their top left corner at `at`. Returns the width used.
static func letters(on: CanvasItem, text: String, at: Vector2, height: float, colour: Color) -> float:
	if not BLOCK_LETTERS:
		on.draw_string(font(), at + Vector2(0.0, height), text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(height * 1.35), colour)
		return letters_width(text, height)
	var unit := height * (1.0 - _bold(height)) / 6.0
	var wide := height * _bold(height)
	var x := wide * 0.5
	for sign: String in text.to_upper():
		if not LETTERS.has(sign):
			x += 2.2 * unit
			continue
		for stroke: Array in LETTERS[sign]:
			var points := PackedVector2Array()
			for i: int in range(0, stroke.size(), 2):
				points.append(at + Vector2(x + stroke[i] * unit, wide * 0.5 + stroke[i + 1] * unit))
			_stroke(on, points, wide, colour)
		x += _sign_width(sign) * unit + wide + height * 0.075
	return x - wide * 0.5 - height * 0.075


## One thick stroke. It is cut in two at sharp corners, which would otherwise grow long spikes.
## `joined`: 1 its start, 2 its end meets another piece.
static func _stroke(on: CanvasItem, points: PackedVector2Array, wide: float, colour: Color, joined := 0) -> void:
	var last := points.size() - 1
	for i: int in range(1, last):
		if points[i - 1].direction_to(points[i]).dot(points[i].direction_to(points[i + 1])) < -0.25:
			_stroke(on, points.slice(0, i + 1), wide, colour, joined | 2)
			_stroke(on, points.slice(i), wide, colour, 1)
			on.draw_circle(points[i], wide * 0.5, colour, true, -1.0, true)
			return
	if points[0].is_equal_approx(points[last]):
		points.append(points[1])
	else:
		if joined & 1 == 0:
			points[0] -= points[0].direction_to(points[1]) * wide * 0.5
		if joined & 2 == 0:
			points[last] += points[last - 1].direction_to(points[last]) * wide * 0.5
	on.draw_polyline(points, colour, wide, true)


## The width that `letters` will use.
static func letters_width(text: String, height: float) -> float:
	if not BLOCK_LETTERS:
		return font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(height * 1.35)).x
	var unit := height * (1.0 - _bold(height)) / 6.0
	var wide := height * _bold(height)
	var x := wide * 0.5
	for sign: String in text.to_upper():
		x += 2.2 * unit if not LETTERS.has(sign) else _sign_width(sign) * unit + wide + height * 0.075
	return x - wide * 0.5 - height * 0.075


## A filled shape with an ink outline that is smooth on both sides.
static func piece(on: CanvasItem, points: PackedVector2Array, fill: Color, outline := BORDER, ink := INK) -> void:
	if fill.a > 0.0:
		on.draw_colored_polygon(points, fill)
	if outline > 0.0:
		var line := points.duplicate()
		line.append(points[0])
		line.append(points[1])
		on.draw_polyline(line, ink, outline, true)


## A light edge outside the ink one, for shapes that must also stand out against dark rock.
static func halo(on: CanvasItem, points: PackedVector2Array, outline := BORDER) -> void:
	var line := points.duplicate()
	line.append(points[0])
	line.append(points[1])
	on.draw_polyline(line, LIGHT, outline + 5.0, true)


static func ring(centre: Vector2, radius: Vector2, count := 28) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i: int in count:
		points.append(centre + Vector2.from_angle(TAU * i / count) * radius)
	return points


## A row of stitches from one point to another.
static func stitches(on: CanvasItem, from: Vector2, to: Vector2, colour: Color, thick := 2.0, long := 8.0, gap := 6.0) -> void:
	var way := from.direction_to(to)
	var far := from.distance_to(to)
	var at := gap * 0.5
	while at < far:
		on.draw_line(from + way * at, from + way * minf(at + long, far), colour, thick, true)
		at += long + gap


## The rival's red pennant with two tails, hanging from `top`. The same shape everywhere it means danger.
static func pennant(on: CanvasItem, top: Vector2, wide: float, tall: float, fill := DANGER) -> void:
	var half := wide * 0.5
	var shape := PackedVector2Array([
		top + Vector2(-half, 0), top + Vector2(half, 0), top + Vector2(half * 0.92, tall),
		top + Vector2(0, tall * 0.7), top + Vector2(-half * 0.92, tall)])
	halo(on, shape, maxf(2.0, wide * 0.09))
	piece(on, shape, fill, maxf(2.0, wide * 0.09))
	stitches(on, top + Vector2(-half * 0.7, tall * 0.16), top + Vector2(half * 0.7, tall * 0.16), PLATE, maxf(1.5, wide * 0.06), wide * 0.14, wide * 0.1)


## A friend who aims for you: a round, calm disc with a tick, as unlike the pointed red pennant as can be.
static func badge(on: CanvasItem, middle: Vector2, radius: float) -> void:
	var line := maxf(2.0, radius * 0.18)
	var disc := ring(middle, Vector2(radius, radius), 28)
	halo(on, disc, line)
	piece(on, disc, CALM, line)
	on.draw_polyline(PackedVector2Array([middle + Vector2(-0.48, 0.02) * radius, middle + Vector2(-0.12, 0.4) * radius, middle + Vector2(0.5, -0.36) * radius]), LIGHT, maxf(2.0, radius * 0.26), true)


## A few words on a dab of paint, for marks in the sky. `at` is the middle of its upper edge, or its left end.
## It stays inside `room` and beside everything in `taken`. Returns where it is.
static func name_tag(on: CanvasItem, words: String, at: Vector2, room: Rect2, taken: Array[Rect2], left := false, colour := "blue") -> Rect2:
	var high := size(SMALL)
	var hand := UiStroke.font()
	var wide := hand.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, high).x
	var box := Rect2(at - Vector2(0.0 if left else wide * 0.5 + 9.0, 0.0), Vector2(wide + 18.0, high + 10.0))
	box = free_place(box, room, taken)
	UiStroke.dab(on, colour, box.grow(-3.0))
	on.draw_string(hand, box.position + Vector2(9.0, 2.0 + high), words, HORIZONTAL_ALIGNMENT_LEFT, -1, high, INK if colour == "cream" else UiStroke.PAINT["cream"][2])
	return box


## The nearest place inside `room` where a box covers nothing in `taken`. Where it is, if there is none.
static func free_place(box: Rect2, room: Rect2, taken: Array[Rect2]) -> Rect2:
	const GAP := 4.0
	var last := (room.end - box.size).max(room.position)
	box.position = box.position.clamp(room.position, last)
	var across: Array[float] = [box.position.x]
	var down: Array[float] = [box.position.y]
	for other: Rect2 in taken:
		across.append_array([other.position.x - box.size.x - GAP, other.end.x + GAP])
		down.append_array([other.position.y - box.size.y - GAP, other.end.y + GAP])
	var best := box
	var nearest := INF
	for x: float in across:
		for y: float in down:
			var tried := Rect2(Vector2(x, y).clamp(room.position, last), box.size)
			var far := tried.position.distance_squared_to(box.position)
			if far < nearest and not taken.any(func(other: Rect2) -> bool: return tried.intersects(other)):
				nearest = far
				best = tried
	return best


static func _sign_width(sign: String) -> float:
	var wide := 0.0
	for stroke: Array in LETTERS[sign]:
		for i: int in range(0, stroke.size(), 2):
			wide = maxf(wide, stroke[i])
	return wide
