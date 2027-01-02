class_name UiHarbour
extends UiMenu
## Between flights: the next flight, the lane book, settings, and every flight already open.

signal wants(what: StringName)
signal flight_chosen(flight: Dictionary)

## False: harbour menu. True: the list of flights.
var listing := false


func build() -> void:
	var panel := PanelContainer.new()
	panel.anchor_top = 0.0
	panel.anchor_bottom = 1.0
	panel.offset_left = 60.0
	# Large text needs the whole height.
	var large := UiLook.text_scale > 1.2
	var wide := 470.0 * lerpf(1.0, UiLook.text_scale, 0.8)
	panel.offset_top = 48.0 if not large else 16.0
	panel.offset_bottom = -panel.offset_top
	panel.custom_minimum_size.x = wide
	add_child(panel)
	var list := VBoxContainer.new()
	list.add_theme_constant_override(&"separation", 12 if not large else 7)
	panel.add_child(list)
	list.add_child(UiLetters.make(UiText.of("harbour" if not listing else "flights"), 30.0))
	list.add_child(gap(4.0))
	if listing:
		_list_flights(list)
		return
	var next := UiFlights.next()
	list.add_child(label(UiText.of("next_flight"), UiLook.SMALL, 0.0, UiLook.DANGER))
	list.add_child(UiLetters.make(UiFlights.words(next, "title"), 22.0 if UiFlights.words(next, "title").length() < 20 else 17.0))
	var about := UiFlights.words(next, "about")
	if not about.is_empty():
		list.add_child(label(about, UiLook.BODY, wide - 60.0))
	first = button(UiText.of("go_on"), func() -> void: flight_chosen.emit(next))
	list.add_child(first)
	var push := gap(0.0)
	push.size_flags_vertical = SIZE_EXPAND_FILL
	list.add_child(push)
	for what: String in ["book", "flights", "practice", "settings", "to_title"]:
		if what == "practice" and not UiFlights.has_practice():
			continue
		list.add_child(button(UiText.of(what), func() -> void: wants.emit(StringName(what))))


func _list_flights(list: VBoxContainer) -> void:
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	list.add_child(scroll)
	var inset := MarginContainer.new()
	inset.size_flags_horizontal = SIZE_EXPAND_FILL
	inset.add_theme_constant_override(&"margin_left", 34)
	inset.add_theme_constant_override(&"margin_right", 16)
	inset.add_theme_constant_override(&"margin_top", 5)
	inset.add_theme_constant_override(&"margin_bottom", 8)
	scroll.add_child(inset)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override(&"separation", 10)
	inset.add_child(rows)
	var next := UiFlights.next()
	var offered := UiFlights.all()
	for flight: Dictionary in offered:
		var done := UiFlights.won(flight)
		if not done and flight["name"] != next["name"] and not UiFlights.is_late(flight, offered):
			continue
		var made := button("%s  %s" % [UiFlights.words(flight, "title"), "" if not done else "(%s)" % UiText.of("flown").to_lower()], func() -> void: flight_chosen.emit(flight))
		rows.add_child(made)
		if flight["name"] == next["name"] or first == null:
			first = made
	# The main menu has no line of its own for it.
	if UiFlights.has_practice():
		rows.add_child(button(UiText.of("practice"), func() -> void: wants.emit(&"practice")))
	list.add_child(button(UiText.of("back"), back))


func back() -> void:
	if listing:
		closed.emit()


func can_go_back() -> bool:
	return listing
