class_name UiSlipSign
extends Control
## The attack: one red sweep from the side it comes from, towards Tam, with the word and, while it is being learned, the button.

const LONG := 540.0
const TALL := 150.0
const INSIDE := 70.0

var _stroke := UiStroke.make("red_1", "red")
var _word := UiStroke.make("slip", "cream")
var _button := UiGlyph.new()
## Kept from the whistle to the end, so that the paint does not jump.
var _way := ""


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_button.action = &"slip"
	_button.whole = false
	_button.tall = 38.0
	for part: Control in [_stroke, _word, _button]:
		part.show_behind_parent = false
		add_child(part)


## `from`: the attacker, or null. `slip`: a slip helps now and is still being taught.
## The rule: the lower edge means from behind, the upper one from ahead; left and right as he comes. Straight from behind
## it rises in the middle, below Tam. It points at her and never says to which side to slip.
func place(from: Node3D, slip: bool, delta: float) -> void:
	if from != null and _way == "":
		_way = way_of(Game.world.player.global_transform.affine_inverse() * from.global_position)
	_word.picture = "slip" if slip else "whistle"
	var paint := UiStroke.texture(_word.picture).get_size()
	var tall := 82.0 * lerpf(1.0, UiLook.text_scale, 0.4)
	var wide := tall * paint.x / paint.y
	var with_button := wide + (_button.custom_minimum_size.x if slip else 0.0)
	var lean := 0.0
	var edge := Vector2(size.x * 0.5, size.y + 24.0)
	var start := Vector2(size.x * 0.5 - with_button * 0.5 - 6.0, size.y - 50.0 - tall * 0.12)
	_stroke.box = Rect2(0.0, -TALL * 0.5, LONG, TALL)
	if _way == "below":
		_stroke.rotation = -PI * 0.5
		_stroke.box = Rect2(0.0, -with_button * 0.72, 190.0, with_button * 1.44)
	elif _way != "":
		var right := _way.ends_with("right")
		var behind := _way.begins_with("behind")
		edge = Vector2(size.x + 34.0 if right else -34.0, size.y * ((0.965 if right else 0.79) if behind else 0.075))
		lean = deg_to_rad((24.0 if right else -13.0) if behind else (-14.0 if right else 14.0))
		_stroke.rotation = lean + (PI if right else 0.0)
		start = edge + Vector2.from_angle(lean) * (-346.0 if right else 62.0)
	# The anchor has to lie on the screen: what hangs from a point outside is not drawn at all.
	_stroke.position = edge + Vector2.from_angle(_stroke.rotation) * INSIDE
	_stroke.box.position.x = -INSIDE
	_stroke.queue_redraw()
	_stroke.want(from != null, delta, 0.12)
	var along := Vector2.from_angle(lean)
	_word.position = start
	_word.rotation = lean
	_word.box = Rect2(0.0, -tall * 0.5, wide, tall)
	_word.queue_redraw()
	_word.want(from != null, delta, 0.16)
	_button.visible = slip and from != null and _stroke.is_on()
	_button.rotation = lean
	_button.position = start + along * (wide - 2.0) + along.orthogonal() * _button.tall * 0.5
	if from == null and not _stroke.is_on():
		_way = ""


## From where he comes, as Tam sees it: "behind right", "ahead left", or "below" for straight behind.
static func way_of(seen: Vector3) -> String:
	if seen.z > 0.0 and absf(atan2(seen.x, seen.z)) < deg_to_rad(9.0):
		return "below"
	return ("behind" if seen.z > 0.0 else "ahead") + (" right" if seen.x >= 0.0 else " left")
