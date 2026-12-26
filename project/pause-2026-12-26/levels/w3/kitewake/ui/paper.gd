class_name UiPaper
extends StyleBox
## A piece of paper or cloth cut by hand: uneven edges, ink outline, a row of stitches, a small shadow.
## The cuts come from `cut`, so the same piece always has the same shape.

var fill := UiLook.PLATE
var ink := UiLook.INK
var outline := UiLook.BORDER
var stitch := UiLook.STITCH
var rough := UiLook.ROUGH_SMALL
var shadow := UiLook.SHADOW
## Four small nails in the corners, for boards.
var nails := false
## A red pennant at the left edge: "you are here" without relying on colour.
var flag := false
var cut := 1


static func tag(colour: Color, number: int) -> UiPaper:
	var made := UiPaper.new()
	made.fill = colour
	made.cut = number
	made.stitch = Color.TRANSPARENT
	made.set_margins(18.0, 8.0)
	return made


static func panel(colour: Color, number: int) -> UiPaper:
	var made := UiPaper.new()
	made.fill = colour
	made.cut = number
	made.rough = UiLook.ROUGH_LARGE
	made.set_margins(28.0, 24.0)
	return made


func set_margins(across: float, down: float) -> void:
	content_margin_left = across
	content_margin_right = across
	content_margin_top = down
	content_margin_bottom = down


func _draw(to: RID, rect: Rect2) -> void:
	var shape := outline_of(rect)
	if shadow > 0.0:
		var under := PackedVector2Array()
		for point: Vector2 in shape:
			under.append(point + Vector2(shadow * 0.6, shadow + 1.0))
		RenderingServer.canvas_item_add_polygon(to, under, PackedColorArray([Color(ink, 0.38)]))
	RenderingServer.canvas_item_add_polygon(to, shape, PackedColorArray([fill]))
	if stitch.a > 0.0:
		var inside := 9.0
		_stitch(to, rect.position + Vector2(inside * 1.6, inside), Vector2(rect.end.x - inside * 1.6, rect.position.y + inside))
	var line := shape.duplicate()
	line.append(shape[0])
	line.append(shape[1])
	RenderingServer.canvas_item_add_polyline(to, line, PackedColorArray([ink]), outline, true)
	if nails:
		for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
			var at := rect.position + Vector2(10, 10) + corner * (rect.size - Vector2(20, 20))
			RenderingServer.canvas_item_add_circle(to, at, 2.6, ink, true)
	if flag:
		var y := rect.get_center().y
		var x := rect.position.x - 4.0
		var pennant := PackedVector2Array([Vector2(x - 24, y - 13), Vector2(x + 6, y), Vector2(x - 24, y + 13), Vector2(x - 16, y)])
		RenderingServer.canvas_item_add_polygon(to, pennant, PackedColorArray([UiLook.DANGER]))
		pennant.append(pennant[0])
		pennant.append(pennant[1])
		RenderingServer.canvas_item_add_polyline(to, pennant, PackedColorArray([ink]), 3.0, true)


func outline_of(rect: Rect2) -> PackedVector2Array:
	var chance := RandomNumberGenerator.new()
	chance.seed = cut * 7919
	var amount := minf(rough, minf(rect.size.x, rect.size.y) * 0.12)
	var shape := PackedVector2Array()
	var corners: Array[Vector2] = [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]
	for i: int in 4:
		var from := corners[i]
		var to := corners[(i + 1) % 4]
		shape.append(from + Vector2(chance.randf_range(-amount, amount), chance.randf_range(-amount, amount)))
		var out := (to - from).normalized().rotated(-PI * 0.5)
		for part: float in [0.35, 0.68]:
			shape.append(from.lerp(to, part + chance.randf_range(-0.06, 0.06)) + out * chance.randf_range(-amount, amount) * 0.45)
	return shape


func _stitch(to: RID, from: Vector2, till: Vector2) -> void:
	var at := from.x
	while at < till.x:
		RenderingServer.canvas_item_add_line(to, Vector2(at, from.y), Vector2(minf(at + 10.0, till.x), from.y), stitch, 2.0, true)
		at += 18.0
