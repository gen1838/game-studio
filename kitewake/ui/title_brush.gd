class_name UiTitleBrush
extends UiTitle
## Main menu A (D73): the name with the brush, its last stroke running out into the wake of a small kite, whose string Tam holds.
## The words stand on the planks; the chosen one grows and stands on a stroke. The picture behind is ui/dawn/.

## All places are shares of the stage, UiDawn.stage(), which holds the whole composition at any shape of window.
const NAME_AT := Rect2(0.0776, 0.1400, 0.5978, 0.2899)
## Where the last stroke begins, in the middle of the last E, and its bends until the kite: shares of the stage.
const WAKE := [Vector2(0.588, 0.2885), Vector2(0.634, 0.258), Vector2(0.688, 0.272), Vector2(0.742, 0.294)]
const KITE_AT := Vector2(0.822, 0.225)
const KITE_WIDE := 0.138
## Where the wake and the string leave the kite, from its middle, as shares of KITE_WIDE.
const TAIL := Vector2(-0.03, 0.10)
## Tam's hand.
const HAND := Vector2(0.7765, 0.697)
const LIST_LEFT := 0.088
const LIST_FOOT := 0.915

var _wake := ArrayMesh.new()
var _clock := 0.0


func build() -> void:
	super()
	if not resized.is_connected(_place):
		resized.connect(_place)
	_place()


## Our own look for the same buttons.
func entry(words: String, pressed: Callable) -> Button:
	return Entry.make(words, pressed)


func list_gap() -> int:
	return 0


func _place() -> void:
	var stage := UiDawn.stage(size)
	if list != null:
		list.anchor_top = 0.0
		list.anchor_bottom = 0.0
		list.offset_left = stage.position.x + stage.size.x * LIST_LEFT
		list.offset_right = list.offset_left + 10.0
		var foot := stage.position.y + stage.size.y * LIST_FOOT
		# Taller screens have more planks below the stage, and large words need them.
		foot = minf(size.y - 24.0, foot + (size.y - stage.end.y) * 0.45 + 52.0 * (UiLook.text_scale - 1.0))
		list.offset_top = foot
		list.offset_bottom = foot
	queue_redraw()


func _process(delta: float) -> void:
	super(delta)
	if is_visible_in_tree() and not Options.on("reduce_motion"):
		_clock += minf(delta, 0.1)
		queue_redraw()


func _draw() -> void:
	if size.x < 100.0:
		return
	var stage := UiDawn.stage(size)
	var ink := UiLook.BRUSH_NAME
	draw_texture_rect(preload("res://ui/dawn/name.png"), Rect2(stage.position + NAME_AT.position * stage.size, NAME_AT.size * stage.size), false, ink)
	# The kite rides the wind, slowly.
	var sway := Vector2(sin(_clock * 0.37) * 0.0045 + sin(_clock * 0.83 + 1.0) * 0.0015, sin(_clock * 0.53 + 0.6) * 0.0070)
	var turn := sin(_clock * 0.47) * 0.035
	var kite := stage.position + (KITE_AT + sway) * stage.size
	var wide := KITE_WIDE * stage.size.x
	var tail := kite + (TAIL * wide).rotated(turn)
	_draw_wake(stage, tail, ink)
	_draw_string(stage.position + HAND * stage.size, tail, stage.size.y)
	draw_set_transform(kite, turn)
	draw_texture_rect(UiDawn.KITE, Rect2(-wide * 0.5, -wide * 0.5 * 400.0 / 560.0, wide, wide * 400.0 / 560.0), false)
	draw_set_transform(Vector2.ZERO)


func _draw_wake(stage: Rect2, tail: Vector2, ink: Color) -> void:
	var knots := PackedVector2Array()
	for i: int in WAKE.size():
		var wave := Vector2(0.0, sin(_clock * 0.6 - i * 1.1) * 0.0030 * i / 3.0)
		knots.append(stage.position + (WAKE[i] + wave) * stage.size)
	knots.append(tail)
	var line := Curve2D.new()
	for i: int in knots.size():
		var before := knots[maxi(i - 1, 0)]
		var after := knots[mini(i + 1, knots.size() - 1)]
		var way := (after - before) / 6.0
		line.add_point(knots[i], -way, way)
	var long := line.get_baked_length()
	var points := PackedVector2Array()
	var spots := PackedVector2Array()
	var order := PackedInt32Array()
	const STEPS := 48
	for i: int in STEPS + 1:
		var part := float(i) / STEPS
		var at := line.sample_baked(long * part, true)
		var side := (line.sample_baked(minf(long * part + 2.0, long), true) - line.sample_baked(maxf(long * part - 2.0, 0.0), true)).normalized().orthogonal()
		var half := stage.size.y * (0.0205 if part < 0.12 else lerpf(0.0205, 0.0055, pow((part - 0.12) / 0.88, 0.75)))
		points.append_array([at + side * half, at - side * half])
		spots.append_array([Vector2(part, 0.0), Vector2(part, 1.0)])
		if i < STEPS:
			order.append_array([i * 2, i * 2 + 1, i * 2 + 2, i * 2 + 1, i * 2 + 3, i * 2 + 2])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), order, points, PackedColorArray([ink]), spots, PackedInt32Array(), PackedFloat32Array(), (preload("res://ui/dawn/trail.png") as Texture2D).get_rid())


func _draw_string(hand: Vector2, tail: Vector2, tall: float) -> void:
	var line := PackedVector2Array()
	var slack := Vector2(tall * (0.075 + 0.004 * sin(_clock * 0.5)), tall * 0.10)
	for i: int in 25:
		var part := i / 24.0
		line.append(hand.lerp(tail, part) + slack * sin(part * PI) * (1.0 - part * 0.3))
	draw_polyline(line, UiLook.BRUSH_STRING, maxf(tall * 0.0014, 0.9), true)


## One thing to do. The chosen one is larger and stands on a stroke of paint.
class Entry:
	extends Button

	const TALL := 28.0
	const TALL_CHOSEN := 35.0
	var _share := 0.0

	static func make(words: String, pressed_: Callable) -> Entry:
		var made := Entry.new()
		made.text = words
		made.pressed.connect(pressed_)
		made.mouse_entered.connect(func() -> void: made.grab_focus())
		for state: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
			made.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		for state: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
			made.add_theme_color_override(state, Color.TRANSPARENT) # drawn below, in the brush's own letters
		made.add_theme_font_override(&"font", UiStroke.font())
		made.add_theme_font_size_override(&"font_size", roundi(chosen_tall()))
		made.custom_minimum_size.y = roundf(42.0 * grown())
		made.size_flags_horizontal = SIZE_SHRINK_BEGIN
		made.focus_entered.connect(made.queue_redraw)
		made.focus_exited.connect(made.queue_redraw)
		return made

	## These words start a third larger than ordinary ones, so they grow by half as much: at 150 % they are still larger than any
	## other words at 150 %, and all four still stand on the planks.
	static func grown() -> float:
		return lerpf(1.0, UiLook.text_scale, 0.5)

	static func chosen_tall() -> float:
		return TALL_CHOSEN * lerpf(1.0, UiLook.text_scale, 0.35)

	func _process(delta: float) -> void:
		var wanted := 1.0 if has_focus() else 0.0
		if _share != wanted:
			_share = wanted if Options.on("reduce_motion") else move_toward(_share, wanted, delta / 0.14)
			queue_redraw()

	func _draw() -> void:
		var font := UiStroke.font()
		var high := roundi(lerpf(TALL * grown(), chosen_tall(), _share))
		var base := (size.y + font.get_ascent(high) - font.get_descent(high)) * 0.5
		if _share > 0.0:
			var wide := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, high).x
			var paint := preload("res://ui/dawn/chosen.png")
			var box := Rect2(-34.0 * grown(), size.y * 0.02, (wide + 68.0 * grown()), size.y * 0.98)
			var part := 0.15 + 0.85 * _share
			draw_texture_rect_region(paint, Rect2(box.position, Vector2(box.size.x * part, box.size.y)), Rect2(Vector2.ZERO, Vector2(paint.get_width() * part, paint.get_height())), UiLook.BRUSH_CHOSEN)
		draw_string(font, Vector2(0.0, base), text, HORIZONTAL_ALIGNMENT_LEFT, -1, high, UiLook.BRUSH_WORDS.lerp(UiLook.BRUSH_ON, _share))
