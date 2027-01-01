class_name UiScenery
extends Control
## Plain painted sky for title and harbour: sun, islands with pale rims, cloud below. No people in it.

## Draws a wooden deck along the lower edge, for the harbour.
var deck := false


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	if size.x < 100.0:
		return
	var chance := RandomNumberGenerator.new()
	chance.seed = 5
	draw_rect(Rect2(Vector2.ZERO, size), UiLook.SKY)
	var sun := Vector2(size.x * 0.69, size.y * 0.42)
	draw_circle(sun, 150.0, UiLook.SUN, true, -1.0, true)
	for i: int in 26:
		var y := 26.0 + i * 23.0
		var x := chance.randf_range(-80.0, size.x)
		var long := chance.randf_range(120.0, 380.0)
		var wave := PackedVector2Array()
		for step: int in 13:
			wave.append(Vector2(x + long * step / 12.0, y + sin(step * 1.1 + i) * 4.0))
		draw_polyline(wave, UiLook.SKY_LINE, 3.0, true)
	_island(Vector2(size.x * 0.86, size.y * 0.36), 250.0)
	_island(Vector2(size.x * 0.55, size.y * 0.24), 110.0)
	_island(Vector2(size.x * 0.4, size.y * 0.55), 160.0)
	_cloud(chance, size.y * 0.8, UiLook.SKY_LINE.lightened(0.45), 90.0)
	_cloud(chance, size.y * 0.89, UiLook.LIGHT, 120.0)
	if deck:
		var top := size.y - 96.0
		draw_rect(Rect2(0.0, top, size.x, 96.0), UiLook.BOARD)
		draw_line(Vector2(0.0, top), Vector2(size.x, top), UiLook.INK, 5.0)
		for x: int in range(-40, int(size.x), 150):
			draw_line(Vector2(x + 40.0, top), Vector2(x, size.y), Color(UiLook.INK, 0.35), 2.5, true)


## Islands hang under a limewashed rim, as in the world itself.
func _island(at: Vector2, wide: float) -> void:
	var half := wide * 0.5
	var hill := PackedVector2Array([at + Vector2(-half * 0.8, 0), at + Vector2(-half * 0.45, -wide * 0.16), at + Vector2(-half * 0.1, -wide * 0.3), at + Vector2(half * 0.25, -wide * 0.2), at + Vector2(half * 0.75, 0)])
	draw_colored_polygon(hill, UiLook.ISLAND)
	var under := PackedVector2Array([at + Vector2(-half * 0.92, 0), at + Vector2(half * 0.92, 0), at + Vector2(half * 0.5, wide * 0.18), at + Vector2(half * 0.16, wide * 0.3), at + Vector2(-half * 0.04, wide * 0.52), at + Vector2(-half * 0.3, wide * 0.27)])
	draw_colored_polygon(under, UiLook.ISLAND.darkened(0.12))
	draw_colored_polygon(PackedVector2Array([at + Vector2(-half, -2), at + Vector2(half, -4), at + Vector2(half * 0.86, wide * 0.05), at + Vector2(-half * 0.88, wide * 0.055)]), UiLook.LIGHT)


func _cloud(chance: RandomNumberGenerator, top: float, colour: Color, puff: float) -> void:
	draw_rect(Rect2(0.0, top + puff * 0.3, size.x, size.y), colour)
	var x := -puff
	while x < size.x + puff:
		var r := puff * chance.randf_range(0.5, 1.0)
		draw_circle(Vector2(x, top + puff * 0.45), r, colour, true, -1.0, true)
		x += r * 1.25
