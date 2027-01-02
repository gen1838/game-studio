class_name UiTitle
extends UiMenu
## What both main menus share (D73): the same things to do in the same order, whatever they look like. Which one shows is
## decided in ui/title_turn.gd. A menu of its own look extends this and changes `entry`, `list_gap` and where `list` stands.

signal wants(what: StringName)

var list: VBoxContainer = null


func build() -> void:
	list = VBoxContainer.new()
	list.add_theme_constant_override(&"separation", list_gap())
	list.grow_vertical = GROW_DIRECTION_BEGIN
	add_child(list)
	var some: bool = not Game.progress.get("flights", {}).is_empty()
	for what: Array in [["go_on" if some else "begin", &"begin"], ["flights", &"flights"], ["settings", &"settings"], ["quit", &"quit"]]:
		var made := entry(UiText.of(what[0]), func() -> void: wants.emit(what[1]))
		list.add_child(made)
		if first == null:
			first = made
	var trouble := _trouble()
	if not trouble.is_empty():
		var note := PanelContainer.new()
		note.anchor_left = 0.5
		note.anchor_right = 0.5
		note.anchor_top = 0.47
		note.add_child(label(trouble, UiLook.BODY, 420.0))
		add_child(note)


## One line of the list.
func entry(words: String, pressed: Callable) -> Button:
	return button(words, pressed)


func list_gap() -> int:
	return 13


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
