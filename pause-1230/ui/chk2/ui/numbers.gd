class_name UiNumbers
extends Control
## Speed and height on one low stroke, and the bolts behind them once there is a crossbow.

const BIG := 40.0
const FROM := 46.0

var _stroke := UiStroke.make("low_1")


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_stroke)


func place(foot: float, there: bool, delta: float) -> void:
	size = Vector2(_wide(), 58.0 * lerpf(1.0, UiLook.text_scale, 0.9))
	position = Vector2(0.0, foot - size.y)
	_stroke.lay(size.x + 4.0, 0.0, size.y)
	_stroke.want(there, delta)
	queue_redraw()


func _texts() -> Array:
	var kite := Game.world.player
	return [[str(roundi(UiDisplay.number_of(kite, &"speed"))), UiText.of("speed").to_lower()],
		[str(roundi(kite.global_position.y - Game.world.sea_level)), UiText.of("height").to_lower()]]


## Room for three figures, so that nothing moves while they count.
func _column(word: String, digits: int) -> float:
	return UiStroke.font().get_string_size("0".repeat(digits), HORIZONTAL_ALIGNMENT_LEFT, -1, UiLook.size(BIG)).x + 7.0 + UiStroke.font(true).get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, UiLook.size(20)).x + 20.0


func _wide() -> float:
	var texts := _texts()
	var wide := FROM + _column(texts[0][1], 2) + _column(texts[1][1], 3)
	return wide + (Rules.num("player_arms.spring_size") * 14.0 * UiLook.text_scale if UiDisplay.is_armed() else 0.0)


func _draw() -> void:
	if Game.world == null or not is_instance_valid(Game.world.player) or not _stroke.visible:
		return
	var x := FROM
	var base := size.y * 0.5 + UiLook.size(BIG) * 0.33
	var texts := _texts()
	for i: int in 2:
		var big := UiLook.size(BIG)
		var wide := UiStroke.font().get_string_size(texts[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, big).x
		draw_string(UiStroke.font(), Vector2(x, base), texts[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, big, UiStroke.PAINT["cream"][1])
		draw_string(UiStroke.font(true), Vector2(x + wide + 7.0, base), texts[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, UiLook.size(20), UiStroke.PAINT["cream"][0])
		x += _column(texts[i][1], 2 + i)
	if not UiDisplay.is_armed():
		return
	var marks := UiStroke.texture("bolts")
	var one := Vector2(64.0, 104.0)
	var tall := 40.0 * lerpf(1.0, UiLook.text_scale, 0.9)
	var step := 14.0 * UiLook.text_scale
	var shots := UiDisplay.number_of(Game.world.player, &"shots")
	for i: int in roundi(Rules.num("player_arms.spring_size")):
		var hand := i * 3 % 5
		var full := i < floori(shots)
		var box := Rect2(Vector2(x + i * step - tall * 0.31 + step * 0.5, (size.y - tall) * 0.5), Vector2(tall * one.x / one.y, tall))
		draw_texture_rect_region(marks, box, Rect2(Vector2(hand * one.x, 0.0 if full else one.y), one), Color(1.0, 0.98, 0.92) if full else Color(0.72, 0.78, 0.86))
