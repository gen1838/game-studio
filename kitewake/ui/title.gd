class_name UiTitle
extends UiMenu
## The first screen: the name on cloth, hung from a line, and what there is to do.

signal wants(what: StringName)

const NAME := "KITEWAKE"


func build() -> void:
	add_child(UiScenery.new())
	var cloth := _Name.new()
	cloth.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	cloth.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(cloth)
	var list := VBoxContainer.new()
	list.add_theme_constant_override(&"separation", 13)
	list.anchor_top = 1.0
	list.anchor_bottom = 1.0
	list.grow_vertical = GROW_DIRECTION_BEGIN
	list.offset_left = 92.0
	list.offset_right = 92.0 + 300.0 * lerpf(1.0, UiLook.text_scale, 0.6)
	list.offset_top = -46.0
	list.offset_bottom = -46.0
	add_child(list)
	var some: bool = not Game.progress.get("flights", {}).is_empty()
	first = button(UiText.of("go_on" if some else "begin"), func() -> void: wants.emit(&"begin"))
	list.add_child(first)
	if UiFlights.has_practice():
		list.add_child(button(UiText.of("practice"), func() -> void: wants.emit(&"practice")))
	if some:
		list.add_child(button(UiText.of("flights"), func() -> void: wants.emit(&"flights")))
	for what: String in ["settings", "quit"]:
		list.add_child(button(UiText.of(what), func() -> void: wants.emit(StringName(what))))
	var foot := PanelContainer.new()
	foot.add_theme_stylebox_override(&"panel", UiPaper.tag(UiLook.PLATE, 9))
	foot.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT)
	foot.grow_horizontal = GROW_DIRECTION_BEGIN
	foot.grow_vertical = GROW_DIRECTION_BEGIN
	foot.offset_right = -UiLook.MARGIN
	foot.offset_bottom = -UiLook.MARGIN
	foot.add_child(hints([[&"ui_accept", UiText.of("choose")]]))
	add_child(foot)
	var trouble := _trouble()
	if not trouble.is_empty():
		var note := PanelContainer.new()
		note.position = Vector2(size.x * 0.5, 330.0)
		note.add_child(label(trouble, UiLook.BODY, 420.0))
		add_child(note)


func back() -> void:
	pass


func can_go_back() -> bool:
	return false


static func _trouble() -> String:
	match Game.save_problem:
		"":
			return ""
		"damaged", "newer":
			return UiText.of("save_" + Game.save_problem)
	return UiText.of("save_failed") % Game.save_problem


class _Name:
	extends Control

	func _ready() -> void:
		resized.connect(queue_redraw)

	func _draw() -> void:
		if size.x < 400.0:
			return
		var room := size.x - 150.0
		var step := minf(room / NAME.length(), 138.0)
		var tall := step * 1.12
		var from := 82.0
		var line := PackedVector2Array()
		for i: int in 41:
			var part := i / 40.0
			line.append(Vector2(part * size.x, 46.0 + sin(part * PI) * 34.0))
		draw_polyline(line, UiLook.INK, 6.0, true)
		for i: int in NAME.length():
			var x := from + i * step
			var part := (x + step * 0.45) / size.x
			var y := 46.0 + sin(part * PI) * 34.0
			var paper := UiPaper.new()
			paper.fill = UiLook.PLATE if i % 2 == 0 else UiLook.FOCUS
			paper.stitch = UiLook.STITCH if i % 2 == 0 else UiLook.LIGHT
			paper.cut = 20 + i
			paper.rough = 6.0
			paper.shadow = 7.0
			var box := Rect2(x, y - 5.0, step - 12.0, tall)
			draw_style_box(paper, box)
			var high := tall * 0.6
			var letter := NAME[i]
			UiLook.letters(self, letter, Vector2(box.get_center().x - UiLook.letters_width(letter, high) * 0.5, y + tall * 0.23), high, UiLook.INK)
