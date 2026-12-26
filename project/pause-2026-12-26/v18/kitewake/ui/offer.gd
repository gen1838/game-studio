class_name UiOffer
extends UiChoice
## The offer of "Gentle", over the fight that stands still at its checkpoint. Both answers weigh the same.
## B, Escape and Start mean "as it was".

func _init() -> void:
	way_back = false
	question = {"asks": "gentle_asks", "note": "gentle_note", "answers": [
		{"value": true, "button": "gentle_yes"},
		{"value": false, "button": "gentle_no"}]}


func build() -> void:
	var shade := ColorRect.new()
	shade.color = UiLook.SHADE
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(shade)
	super()


func words(key: String) -> String:
	return UiText.of(key)


func can_go_back() -> bool:
	return not is_deaf()


func back() -> void:
	if not is_deaf():
		chosen.emit(question["answers"][1])


## Start and Escape resume by themselves, through Game, as over the pause menu.
func answers_pause() -> bool:
	return false
