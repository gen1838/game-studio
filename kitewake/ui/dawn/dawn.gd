class_name UiDawn
extends Control
## The picture behind the brush menu (D73, menu A): Tam on the planks, the kite beside him, one small island in cloud, sunrise.
## tools/dawn/bake.gd makes it from the game's own models, in two layers that reach far beyond the stage, so that every shape of
## window is filled. What moves is moved in them: cloud, scarf, and the small kite, which the title hangs on its name. So the
## menu costs a few flat pictures and opens at once. With "Less motion" the clock stands still.

const FAR := preload("res://ui/dawn/far.png")
const NEAR_BY := preload("res://ui/dawn/near.png")
const KITE := preload("res://ui/dawn/kite.png")
## What the far picture shows, in shares of the stage: windows from 5:4 to 32:9. The near one is empty above its part.
const WHOLE := Rect2(-0.5, -0.2118056, 2.0, 1.4236111)
const NEAR := Rect2(-0.5, 0.3993056, 2.0, 0.8125)

var clock := 0.0

var _moving: Array[ShaderMaterial] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	for nearby: bool in [false, true]:
		for moves: bool in [false, true]:
			var layer := Layer.new()
			layer.nearby = nearby
			layer.moves = moves
			add_child(layer)
			if not moves:
				continue
			var shows := NEAR if nearby else WHOLE
			var paint := ShaderMaterial.new()
			paint.shader = preload("res://ui/dawn/drift.gdshader")
			paint.set_shader_parameter(&"nearby", nearby)
			paint.set_shader_parameter(&"stage", Vector4(-shows.position.x / shows.size.x, -shows.position.y / shows.size.y, 1.0 / shows.size.x, 1.0 / shows.size.y))
			layer.material = paint
			_moving.append(paint)


## The part of the screen that holds the whole composition: 16 to 9, as large as fits, in the middle. What is beside it shows more sky, cloud and planks.
static func stage(all: Vector2) -> Rect2:
	var wide := minf(all.x, all.y * 16.0 / 9.0)
	var box := Vector2(wide, wide * 9.0 / 16.0)
	return Rect2((all - box) * 0.5, box)


func _process(delta: float) -> void:
	if is_visible_in_tree() and not Options.on("reduce_motion"):
		clock += minf(delta, 0.1)
		for paint in _moving:
			paint.set_shader_parameter(&"clock", clock)


## One layer on the screen. Only the part where something moves goes through a shader, the rest is a plain copy, and what is
## empty is not drawn.
class Layer:
	extends Control

	## In shares of the stage: between which heights cloud drifts, and where the scarf waves.
	const DRIFTS := Vector2(0.30, 0.90)
	const WAVES := Rect2(0.635, 0.54, 0.125, 0.185)

	var nearby := false
	var moves := false

	func _init() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		resized.connect(queue_redraw)

	func _draw() -> void:
		var stage := UiDawn.stage(size)
		var all := Rect2(-stage.position / stage.size, size / stage.size)
		if nearby:
			if moves:
				_part(stage, WAVES)
				return
			_part(stage, Rect2(all.position.x, NEAR.position.y, all.size.x, WAVES.position.y - NEAR.position.y))
			_part(stage, Rect2(all.position.x, WAVES.position.y, WAVES.position.x - all.position.x, WAVES.size.y))
			_part(stage, Rect2(WAVES.end.x, WAVES.position.y, all.end.x - WAVES.end.x, WAVES.size.y))
			_part(stage, Rect2(all.position.x, WAVES.end.y, all.size.x, all.end.y - WAVES.end.y))
		elif moves:
			_part(stage, Rect2(all.position.x, DRIFTS.x, all.size.x, DRIFTS.y - DRIFTS.x))
		else:
			_part(stage, Rect2(all.position, Vector2(all.size.x, DRIFTS.x - all.position.y)))
			_part(stage, Rect2(all.position.x, DRIFTS.y, all.size.x, all.end.y - DRIFTS.y))

	func _part(stage: Rect2, share: Rect2) -> void:
		var picture: Texture2D = NEAR_BY if nearby else FAR
		var shows := NEAR if nearby else WHOLE
		var points := picture.get_size() / shows.size
		draw_texture_rect_region(picture, Rect2(stage.position + share.position * stage.size, share.size * stage.size), Rect2((share.position - shows.position) * points, share.size * points))
