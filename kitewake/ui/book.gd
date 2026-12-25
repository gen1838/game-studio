class_name UiBook
extends UiMenu
## The lane book: five lines, a signature on each that is won. Reads Game.progress["flags"]["signatures"],
## a list of people's keys in the order in which they signed.

const NEEDED := 5
const WIDE := 940.0


static func signatures() -> Array:
	var found: Variant = Game.progress.get("flags", {}).get("signatures", [])
	return found if found is Array else []


func build() -> void:
	var shade := ColorRect.new()
	shade.color = UiLook.SHADE
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(shade)
	var middle := CenterContainer.new()
	middle.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(middle)
	var cover := PanelContainer.new()
	var skin := UiPaper.panel(UiLook.CALM, 13)
	skin.set_margins(16.0, 16.0)
	skin.stitch = Color.TRANSPARENT
	cover.add_theme_stylebox_override(&"panel", skin)
	middle.add_child(cover)
	var page := PanelContainer.new()
	page.add_theme_stylebox_override(&"panel", _page())
	cover.add_child(page)
	var list := VBoxContainer.new()
	list.add_theme_constant_override(&"separation", 8)
	list.custom_minimum_size.x = WIDE
	page.add_child(list)
	list.add_child(UiLetters.make(UiText.of("book_title"), 30.0))
	list.add_child(label(UiText.of("book_lane"), UiLook.BODY))
	var signed := signatures()
	var faces := UiFaces.new()
	for i: int in NEEDED:
		var line := _Line.new()
		line.number = i + 1
		line.who = str(signed[i]) if i < signed.size() else ""
		line.faces = faces
		line.custom_minimum_size.y = 58.0 * lerpf(1.0, UiLook.text_scale, 0.25)
		list.add_child(line)
	var left := NEEDED - signed.size()
	list.add_child(label(UiText.of("book_full") if left <= 0 else "%s %s" % [UiText.of("book_rule"), UiText.of("book_left") % left], UiLook.SMALL, WIDE))
	list.add_child(gap(4.0))
	first = button(UiText.of("back"), back)
	first.size_flags_horizontal = SIZE_SHRINK_BEGIN
	list.add_child(first)


static func _page() -> UiPaper:
	var made := UiPaper.panel(UiLook.LIGHT, 14)
	made.set_margins(30.0, 20.0)
	return made


class _Line:
	extends Control

	var number := 1
	var who := ""
	var faces: UiFaces = null

	func _draw() -> void:
		var font := UiLook.font()
		var small := UiLook.size(UiLook.SMALL)
		var foot := size.y - 8.0
		draw_string(font, Vector2(0.0, foot - 8.0), "%d" % number, HORIZONTAL_ALIGNMENT_LEFT, -1, small, UiLook.INK)
		draw_line(Vector2(34.0, foot), Vector2(size.x, foot), Color(UiLook.INK, 0.6), 2.0, true)
		if who.is_empty():
			draw_string(font, Vector2(48.0, foot - 8.0), UiText.of("book_empty"), HORIZONTAL_ALIGNMENT_LEFT, -1, small, UiLook.OFF_TEXT)
			return
		# Everybody signs a little differently: slope and size come from the name.
		var chance := RandomNumberGenerator.new()
		chance.seed = who.hash()
		var high := size.y * chance.randf_range(0.5, 0.62)
		draw_set_transform(Vector2(52.0 + chance.randf_range(0.0, 60.0), foot - high - 7.0), chance.randf_range(-0.045, 0.02), Vector2(1.0, 1.0))
		var wide := UiLook.letters(self, faces.name_of(who), Vector2.ZERO, high, UiLook.CALM)
		var under := PackedVector2Array()
		for i: int in 9:
			under.append(Vector2(wide * i / 8.0, high + 4.0 + sin(i * 1.7) * 2.5))
		draw_polyline(under, UiLook.CALM, 2.5, true)
		draw_set_transform(Vector2.ZERO)
		if faces.picture(who) == null:
			return
		var frame := Rect2(size.x - 52.0, foot - size.y + 12.0, 46.0, size.y - 16.0)
		draw_rect(frame, faces.colour_of(who))
		faces.draw_head(self, who, frame)
		draw_rect(frame, UiLook.INK, false, 2.5)
