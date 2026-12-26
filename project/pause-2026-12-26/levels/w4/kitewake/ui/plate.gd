class_name UiPlate
extends Control
## One of the two plates in the lower corners. Left: speed and height. Right: kite and shots. The display puts it in its
## place, thins it out while somebody is behind it, and says what the speed and the height are doing.

const ROW := 30.0
## Speeds shown on the bar, in m/s.
const BAR_FROM := 6.0
const BAR_TO := 66.0

var right := false
## See UiAirSign.
var slowing := 0.0
var climbing := 0.0


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE


func _draw() -> void:
	if Game.world == null or not is_instance_valid(Game.world.player):
		return
	if right:
		_draw_right(Game.world.player)
	else:
		_draw_left(Game.world.player)


func _draw_left(kite: Node3D) -> void:
	var plate := size
	var box := Rect2(Vector2.ZERO, size)
	draw_style_box(UiPaper.tag(UiLook.PLATE, 3), box)
	var step := ROW * UiLook.text_scale
	var speed := UiDisplay.number_of(kite, &"speed")
	var stall := Rules.num("flight.stall_speed")
	var landed: bool = "landed" in (kite.call(&"flags") if kite.has_method(&"flags") else [])
	var slow: bool = not landed and (speed < stall + 3.0 or "stalled" in (kite.call(&"flags") if kite.has_method(&"flags") else []))
	var at := box.position + Vector2(15.0, 9.0)
	var bar := _row(at, step, plate.x, UiText.of("slow" if slow else "speed"), str(roundi(speed)), slow, slowing)
	_bar_line(bar)
	var zone := Rect2(bar.position, Vector2(_on_bar(bar, stall) - bar.position.x, bar.size.y))
	draw_rect(zone, Color(UiLook.DANGER, 0.9))
	for x: float in range(int(zone.position.x) + 2, int(zone.end.x), 7):
		draw_line(Vector2(x, zone.end.y), Vector2(minf(x + 7.0, zone.end.x), zone.position.y), UiLook.PLATE, 2.0, true)
	var asked: Variant = kite.get(&"asked")
	if asked is KiteInput and asked.spread > 0.1:
		# While the wings are open: the fastest speed that still lands.
		var land := _on_bar(bar, Rules.num("flight.landing_speed_max"))
		draw_line(Vector2(land, bar.position.y - 6.0), Vector2(land, bar.end.y + 5.0), UiLook.INK, 3.0, true)
		draw_line(Vector2(land - 14.0, bar.end.y + 5.0), Vector2(land, bar.end.y + 5.0), UiLook.INK, 3.0, true)
	_marker(Vector2(_on_bar(bar, speed), bar.get_center().y), slowing)

	var above := kite.global_position.y - Game.world.sea_level
	var low: bool = above < 30.0 and not landed
	bar = _row(at + Vector2(0.0, step), step, plate.x, UiText.of("low" if low else "height"), str(roundi(above)), low)
	_bar_line(bar)
	# Won or lost right now: one, two or three arrows between the number and its bar.
	var pace := absf(climbing)
	if pace > 0.8 and not landed:
		var arrow := 15.0 * lerpf(1.0, UiLook.text_scale, 0.6)
		UiAirSign.chevrons(self, Vector2(bar.position.x - arrow * 0.5 - 12.0, bar.get_center().y), 1 if pace < 5.0 else 2 if pace < 12.0 else 3, -signf(climbing), arrow, UiLook.INK)
	var puff := bar.size.y * (0.75 if not low else 1.1)
	for i: int in 3:
		var centre := Vector2(bar.position.x + 4.0 + i * puff * 0.95, bar.get_center().y + 1.0)
		UiLook.piece(self, UiLook.ring(centre, Vector2(puff, puff) * (0.85 - i * 0.18), 14), UiLook.LIGHT, 2.0)
	_marker(Vector2(lerpf(bar.position.x, bar.end.x, clampf(above / Rules.num("later.flying_room_start"), 0.0, 1.0)), bar.get_center().y))


func _draw_right(kite: Node3D) -> void:
	var plate := size
	var box := Rect2(Vector2.ZERO, size)
	draw_style_box(UiPaper.tag(UiLook.PLATE, 4), box)
	var step := ROW * UiLook.text_scale
	var at := box.position + Vector2(15.0, 9.0)
	var full := Rules.num("player_kite.hull")
	var hull := UiDisplay.number_of(kite, &"hull")
	var bar := _row(at, step, plate.x, UiText.of("kite"), str(ceili(maxf(hull, 0.0))), hull <= full * 0.34)
	# Five patches of cloth. A lost one leaves an empty, stitched place.
	var gap := 5.0
	var wide := (bar.size.x - gap * 4.0) / 5.0
	for i: int in 5:
		var patch := Rect2(bar.position.x + i * (wide + gap), bar.position.y - 2.0, wide, bar.size.y + 4.0)
		var part := clampf(hull / full * 5.0 - i, 0.0, 1.0)
		draw_rect(patch, Color(UiLook.INK, 0.16))
		if part > 0.02:
			draw_rect(Rect2(patch.position, Vector2(patch.size.x * part, patch.size.y)), UiLook.DANGER if hull <= full * 0.34 else UiLook.FOCUS)
		draw_rect(patch, UiLook.INK, false, 2.0)
	if not UiDisplay.is_armed():
		return
	var most := roundi(Rules.num("player_arms.spring_size"))
	var shots := UiDisplay.number_of(kite, &"shots")
	bar = _row(at + Vector2(0.0, step), step, plate.x, UiText.of("shots"), str(floori(shots)), shots < 1.0)
	var pace := bar.size.x / most
	for i: int in most:
		var x := bar.position.x + (i + 0.5) * pace
		var part := clampf(shots - i, 0.0, 1.0)
		var top := Vector2(x, bar.position.y - 5.0)
		var foot := Vector2(x, bar.end.y + 5.0)
		draw_line(top, foot, Color(UiLook.INK, 0.3), 2.0, true)
		if part > 0.02:
			draw_line(foot, foot.lerp(top, part), UiLook.INK if part >= 1.0 else UiLook.METAL.darkened(0.25), 5.0, true)
		if part >= 1.0:
			draw_colored_polygon(PackedVector2Array([top + Vector2(-4.5, 3.0), top + Vector2(0, -4.0), top + Vector2(4.5, 3.0)]), UiLook.INK)


## One row of a plate: name, number, and the space that is left for its picture.
func _row(at: Vector2, step: float, wide: float, called: String, number: String, urgent: bool, warns := 0.0) -> Rect2:
	var font := UiLook.font()
	var high := UiLook.size(UiLook.SMALL)
	var base := at.y + (step + font.get_ascent(high) - font.get_descent(high)) * 0.5
	var name_wide := 62.0 * UiLook.text_scale
	if warns > 0.1:
		# The whole row stands out as a dark flag whose tip sinks, before anything happens.
		var low := step * 0.28 * warns
		var flag := PackedVector2Array([Vector2(at.x - 8.0, at.y + 1.0), Vector2(at.x + name_wide - 1.0, at.y + 1.0 + low * 0.5), Vector2(at.x + name_wide - 1.0, at.y + step - 1.0 + low), Vector2(at.x - 8.0, at.y + step - 1.0)])
		draw_colored_polygon(flag, UiLook.INK)
	if urgent:
		draw_rect(Rect2(at.x - 5.0, at.y + 2.0, name_wide + 4.0, step - 4.0), UiLook.DANGER)
	draw_string(font, Vector2(at.x, base), called, HORIZONTAL_ALIGNMENT_LEFT, -1, high, UiLook.LIGHT if urgent or warns > 0.1 else UiLook.INK)
	var digits := step * 0.62
	var number_wide := 52.0 * UiLook.text_scale
	UiLook.letters(self, number, Vector2(at.x + name_wide + number_wide - UiLook.letters_width(number, digits) - 4.0, at.y + (step - digits) * 0.5), digits, UiLook.INK)
	var from := at.x + name_wide + number_wide + 12.0 + 20.0 * lerpf(1.0, UiLook.text_scale, 0.6)
	return Rect2(from, at.y + step * 0.5 - 5.0, at.x + wide - 32.0 - from, 10.0)


func _bar_line(bar: Rect2) -> void:
	var y := bar.get_center().y
	draw_line(Vector2(bar.position.x, y), Vector2(bar.end.x, y), UiLook.INK, 3.0, true)
	draw_line(Vector2(bar.end.x, y - 5.0), Vector2(bar.end.x, y + 5.0), UiLook.INK, 3.0, true)


func _on_bar(bar: Rect2, speed: float) -> float:
	return lerpf(bar.position.x, bar.end.x, clampf(inverse_lerp(BAR_FROM, BAR_TO, speed), 0.0, 1.0))


## A small kite. While speed runs out it turns into an arrow that points down: nose down.
func _marker(at: Vector2, warns := 0.0) -> void:
	var shape := PackedVector2Array()
	for each: Array in [[Vector2(0, -11), Vector2(0, -7)], [Vector2(8, -2), Vector2(14, -13)], [Vector2(0, 11), Vector2(0, 15)], [Vector2(-8, -2), Vector2(-14, -13)]]:
		shape.append(at + (each[0] as Vector2).lerp(each[1], warns))
	UiLook.piece(self, shape, UiLook.FOCUS, 2.5)
