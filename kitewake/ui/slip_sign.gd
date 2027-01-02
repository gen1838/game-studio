class_name UiSlipSign
extends Control
## The attack: one red sweep from the side it comes from, towards Tam, with the word and, while it is being learned, the button.
## The lower edge means from behind, the upper one from ahead; left and right as he comes. Straight from behind it rises
## below Tam, beside the numbers. It points at her and never says to which side to slip. It keeps its place from the
## whistle until the attack has ended; the next one chooses anew.

const LONG := 540.0
const TALL := 150.0
## The anchor of the paint lies so far inside the screen: what hangs from a point outside is not drawn at all.
const INSIDE := 70.0
const OUTSIDE := 34.0
## Across, only this share of the picture is closed paint.
const CLOSED := 0.68
## From the left it keeps so far off the middle, for the height of the screen: there Tam and her wings begin.
const KEEPS_OFF := 0.32

## The box round word and button, for the display: nothing else may stand there.
var where := Rect2()

var _stroke := UiStroke.make("red_1", "red")
var _word := UiStroke.make("slip", "cream")
var _button := UiGlyph.new()
var _way := ""


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_button.action = &"slip"
	_button.whole = false
	_button.on_paint = true
	for part: Control in [_stroke, _word, _button]:
		part.show_behind_parent = false
		add_child(part)
	clear()


func clear() -> void:
	_way = ""
	where = Rect2()
	_stroke.clear()
	_word.clear()
	_button.visible = false


func is_on() -> bool:
	return _stroke.is_on()


## "slip" with the button, or "whistle".
func says() -> String:
	return _word.picture


func is_right() -> bool:
	return _way.ends_with("right")


## `from`: the attacker, or null. `slip`: a slip helps now and is still being taught. `pile`: the upper edge of what may stand
## in the lower left corner, and `beside`: how far it reaches.
func place(from: Node3D, slip: bool, pile: float, beside: float, delta: float) -> void:
	if from != null and _way.is_empty():
		_way = way_of(Game.world.player.global_transform.affine_inverse() * from.global_position)
		_button.tall = 38.0 * lerpf(1.0, UiLook.text_scale, 0.4)
	# The load may change in the middle of an attack, and with it whether a slip helps.
	if from != null:
		_word.picture = "slip" if slip else "whistle"
	_stroke.want(from != null, delta, 0.12)
	# The word comes after the paint, and is gone before it.
	_word.want(from != null, delta, 0.16 if from != null else 0.07)
	if not _stroke.is_on():
		_way = ""
	_button.visible = _word.picture == "slip" and from != null and _stroke.is_on()
	if _way.is_empty():
		where = Rect2()
		return
	var paint := UiStroke.texture(_word.picture).get_size()
	var tall := 82.0 * lerpf(1.0, UiLook.text_scale, 0.4)
	var wide := tall * paint.x / paint.y
	var button := _button.custom_minimum_size.x + 6.0 if _word.picture == "slip" else 0.0
	var both := wide + button
	# With large words on a narrow screen the whole sign is smaller, rather than on her wing.
	var least := size.x * 0.5 - size.y * KEEPS_OFF - 34.0
	var fits := minf(1.0, least / both) if _way == "behind left" else 1.0
	tall *= fits
	wide *= fits
	both *= fits
	var lean := 0.0
	var turn := 0.0
	var edge := Vector2.ZERO
	var start := Vector2.ZERO
	var long := maxf(LONG, both + 280.0)
	var thick := TALL * tall / 82.0
	var inside := INSIDE
	if _way == "below":
		thick = (both + 84.0) / CLOSED
		long = tall + 150.0
		var middle := maxf(size.x * 0.5, beside + both * 0.5 + 64.0)
		# A little to the right: the S is taller than the key, and the paint is ragged up there.
		start = Vector2(middle - both * 0.5 + tall * 0.14, size.y - 18.0 - tall * 0.5)
		# Where it has to stand aside it still points up at her. It leans about the word, or its foot would lie on the numbers.
		var aside := clampf((middle - size.x * 0.5) / size.y, 0.0, 0.3)
		turn = -PI * 0.5 - aside
		edge = Vector2(middle + tan(aside) * (size.y + OUTSIDE - start.y), size.y + OUTSIDE)
		# Leaning lifts one corner of its foot, which must stay below the screen.
		var lower := thick * 0.5 * tan(aside)
		inside += lower
		long += lower
	else:
		var right := is_right()
		if _way.begins_with("behind"):
			edge.y = size.y * 0.965 if right else pile - thick * 0.5 - 16.0
			lean = deg_to_rad(24.0 if right else -13.0)
		else:
			edge.y = size.y * 0.075
			lean = deg_to_rad(-14.0 if right else 14.0)
		edge.x = size.x + OUTSIDE if right else -OUTSIDE
		turn = lean + (PI if right else 0.0)
		start = edge + Vector2.from_angle(lean) * (-both - OUTSIDE - 24.0 if right else OUTSIDE + 34.0)
	_stroke.rotation = turn
	_stroke.position = edge + Vector2.from_angle(turn) * INSIDE
	_stroke.put(Rect2(-inside, -thick * 0.5, long, thick))
	var along := Vector2.from_angle(lean)
	_word.position = start
	_word.rotation = lean
	_word.put(Rect2(0.0, -tall * 0.5, wide, tall))
	_button.size = _button.custom_minimum_size
	_button.scale = Vector2.ONE * fits
	_button.rotation = lean
	_button.position = start + along * (wide + 2.0) + along.orthogonal() * _button.tall * fits * 0.5
	where = Rect2(start, Vector2.ZERO)
	for corner: Vector2 in [Vector2(0.0, -0.42), Vector2(0.0, 0.42), Vector2(1.0, -0.42), Vector2(1.0, 0.42)]:
		where = where.expand(start + along * both * corner.x - along.orthogonal() * tall * corner.y)


## From where he comes, as Tam sees it: "behind right", "ahead left", or "below" for straight behind.
static func way_of(seen: Vector3) -> String:
	if seen.z > 0.0 and absf(atan2(seen.x, seen.z)) < deg_to_rad(9.0):
		return "below"
	return ("behind" if seen.z > 0.0 else "ahead") + (" right" if seen.x >= 0.0 else " left")
