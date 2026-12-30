class_name UiWingSign
extends Control
## Tam's wing, painted small: five bays of cloth. A lost one shows bare ribs and a rag. It comes when the kite is hurt and
## stays until it is whole. The wing on the kite itself shows the same; this is for whoever misses it.

const ROW := 110.0
const BAYS := 5
## In which order the bays go, from the left: 0 to 4. The middle one, over Tam's head, goes last.
const ORDER := [3, 0, 4, 1, 2]

var _stroke := UiStroke.make("low_2")


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_stroke)


## How many bays are gone. One goes with the first hit already, and the last only with the kite.
static func lost(hull: float, full: float) -> int:
	if hull >= full:
		return 0
	return BAYS if hull <= 0.0 else clampi(ceili((1.0 - hull / full) * BAYS), 1, BAYS - 1)


func place(foot: float, there: bool, delta: float) -> void:
	var scale_by := lerpf(1.0, UiLook.text_scale, 0.9)
	size = Vector2(UiNumbers.FROM + 136.0 * scale_by, 54.0 * scale_by)
	position = Vector2(0.0, foot - size.y)
	_stroke.lay(size.x + 2.0, 0.0, size.y)
	_stroke.want(there, delta)
	visible = _stroke.is_on()
	queue_redraw()


func _draw() -> void:
	if Game.world == null or not is_instance_valid(Game.world.player):
		return
	var gone: Array = ORDER.slice(0, lost(UiDisplay.number_of(Game.world.player, &"hull"), Rules.num("player_kite.hull")))
	var marks := UiStroke.texture("wing")
	var wide := size.x - UiNumbers.FROM
	var box := Rect2(UiNumbers.FROM - 2.0, 5.0, wide, wide * ROW / marks.get_width())
	draw_texture_rect_region(marks, box, Rect2(0.0, 0.0, marks.get_width(), ROW), UiStroke.PAINT["cream"][1])
	for bay: int in BAYS:
		draw_texture_rect_region(marks, box, Rect2(0.0, ROW * (bay + (6 if bay in gone else 1)), marks.get_width(), ROW), UiStroke.PAINT["cream"][1])
