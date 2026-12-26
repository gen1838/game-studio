class_name UiPause
extends UiMenu
## The pause menu: what to do on the left, the goal and the buttons in use on the right.
## "Gentle" can be switched here, on and off, with one press.

signal wants(what: StringName)

var goal := ""


func build() -> void:
	var shade := ColorRect.new()
	shade.color = UiLook.SHADE
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(shade)
	var across := HBoxContainer.new()
	across.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	across.alignment = BoxContainer.ALIGNMENT_CENTER
	across.add_theme_constant_override(&"separation", 34)
	add_child(across)

	var left := PanelContainer.new()
	left.size_flags_vertical = SIZE_SHRINK_CENTER
	across.add_child(left)
	var list := VBoxContainer.new()
	list.add_theme_constant_override(&"separation", 12)
	list.custom_minimum_size.x = 340.0
	left.add_child(list)
	list.add_child(UiLetters.make(UiText.of("paused"), 34.0))
	list.add_child(gap(8.0))
	first = button(UiText.of("resume"), func() -> void: wants.emit(&"resume"))
	list.add_child(first)
	for what: String in ["again", "settings", "to_harbour"]:
		if what == "to_harbour":
			var gentle := UiRow.setting("gentle")
			gentle.changed.connect(func(_key: String) -> void: Game.save())
			list.add_child(gentle)
		list.add_child(button(UiText.of(what), func() -> void: wants.emit(StringName(what))))

	var right := PanelContainer.new()
	right.size_flags_vertical = SIZE_SHRINK_CENTER
	across.add_child(right)
	var facts := VBoxContainer.new()
	facts.add_theme_constant_override(&"separation", 9)
	right.add_child(facts)
	if not goal.is_empty():
		facts.add_child(label(goal, UiLook.BODY, 330.0 * UiLook.text_scale))
		facts.add_child(gap(6.0))
	facts.add_child(UiLetters.make(UiText.of("controls"), 20.0, UiLook.DANGER))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override(&"h_separation", 18)
	grid.add_theme_constant_override(&"v_separation", 9)
	facts.add_child(grid)
	for action: StringName in [&"steer", &"spread", &"slip", &"fire", &"bell", &"line", &"restart"]:
		# Nothing that this flight has no use for: the first flights know neither crossbow nor line.
		if action == &"fire" and not UiDisplay.is_armed() or action == &"line" and not _has_hooks():
			continue
		var glyph := UiGlyph.make(action, 32.0)
		glyph.size_flags_horizontal = SIZE_SHRINK_END
		grid.add_child(glyph)
		grid.add_child(label(UiText.of("restart_hold" if action == &"restart" else String(action)), UiLook.SMALL))


func _has_hooks() -> bool:
	return Game.world != null and Game.world.flight.get("steps", []).any(func(step: Dictionary) -> bool: return step.get("piece", "") == "hook")


func back() -> void:
	wants.emit(&"resume")


func answers_pause() -> bool:
	return false
