class_name UiLetters
extends Control
## A heading in the studio's wood-block letters.

var text := "":
	set(value):
		text = value
		accessibility_name = value
		_fit()
var height := 30.0:
	set(value):
		height = value
		_fit()
var colour := UiLook.INK
## 0 left, 0.5 middle, 1 right.
var align := 0.0


static func make(words: String, high: float, paint := UiLook.INK, place := 0.0) -> UiLetters:
	var made := UiLetters.new()
	made.height = high
	made.colour = paint
	made.align = place
	made.text = words
	made.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return made


func _fit() -> void:
	custom_minimum_size = Vector2(UiLook.letters_width(text, height), height)
	queue_redraw()


func _draw() -> void:
	var spare := size.x - UiLook.letters_width(text, height)
	UiLook.letters(self, text, Vector2(maxf(0.0, spare * align), 0.0), height, colour)
