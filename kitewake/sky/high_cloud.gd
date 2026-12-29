class_name SkyHighCloud
extends Node3D
## The high cloud of flight 26: a ceiling of cloud over the whole world that comes down step by step and then closes.
## In the flight's file: "high_cloud": {"at": [300, 260, 220], "takes": 12, "closes": 8}. `at`: metres of its underside
## for each step, as the rules count it; the last step after them closes it down to the sea. `takes`: seconds for one step.
## By environment. The sky asks `white()` for the rule and calls `follow()` for the picture.
##
## It moves by the flight's own seconds, also without a window, and never jumps: a kite 40 m below a step has all of
## `takes` to get lower. What hangs below `under()` is only seen, thin, and no deeper than HANGS.

## How grey the light on the land is under each height, and seconds in which it changes.
const GREY: Array[float] = [0.35, 0.65, 0.95]
const GREY_TURN := 8.0

## The banks hang so far below the height of the rule at most: there the white is still thin.
const HANGS := 6.0
## From the first haze to thick white, upwards.
const SOFT := 9.0

var heights: PackedFloat32Array
var takes := 12.0
var closes := 8.0
var step := 0

var _sea := 0.0
var _from := 0.0
var _to := 0.0
var _start := -1000.0
var _long := 1.0
var _grey_from := GREY[0]
var _sheet: MeshInstance3D = null
var _veil: MeshInstance3D = null # softens the edge where rock goes into the cloud
var _mist: HighMistLook = null # by effects: how near the ceiling is


func _init(about: Dictionary = {}, sea := 0.0) -> void:
	name = "HighCloud"
	heights = PackedFloat32Array(about.get("at", [300.0]))
	takes = about.get("takes", 12.0)
	closes = about.get("closes", 8.0)
	_sea = sea
	_from = heights[0]
	_to = heights[0]


## To step 0, 1, 2 ... or, after the last height, closed. At once at a start or a restart.
func lower(to: int) -> void:
	var now := under()
	_grey_from = grey()
	step = clampi(to, 0, heights.size())
	_from = now
	_to = heights[step] if step < heights.size() else _sea - 12.0
	_long = takes if step < heights.size() else closes
	_start = Game.seconds()
	if Game.seconds() < 0.1:
		_from = _to
		_grey_from = GREY[mini(step, GREY.size() - 1)]


## The "grey" of SkyLight.set_hour() now.
func grey() -> float:
	return lerpf(_grey_from, GREY[mini(step, GREY.size() - 1)], smoothstep(0.0, 1.0, (Game.seconds() - _start) / minf(GREY_TURN, _long)))


func turning() -> bool:
	return Game.seconds() - _start <= GREY_TURN + 0.1


## Metres of its underside now.
func under() -> float:
	return lerpf(_from, _to, smoothstep(0.0, 1.0, (Game.seconds() - _start) / _long))


## Metres a second, downwards.
func speed() -> float:
	var t := (Game.seconds() - _start) / _long
	return 0.0 if t <= 0.0 or t >= 1.0 else (_from - _to) / _long * 6.0 * t * (1.0 - t)


func closed() -> bool:
	return step >= heights.size() and Game.seconds() - _start >= _long


## How thick the white is at a height: 0 below it, 1 inside.
func white(y: float) -> float:
	var low := under()
	return smoothstep(low - HANGS, low + SOFT - HANGS, y)


## `sheet`: the mesh of the sea, seen from below here.
func dress(sheet: ArrayMesh) -> void:
	_sheet = MeshInstance3D.new()
	_sheet.mesh = sheet
	var paint := ShaderMaterial.new()
	paint.shader = load("res://sky/shaders/high_cloud.gdshader")
	paint.render_priority = -8 # it is clear where rock pierces it: before mist and everything else that is
	_sheet.material_override = paint
	_sheet.custom_aabb = AABB(Vector3(-12000.0, -90.0, -12000.0), Vector3(24000.0, 180.0, 24000.0))
	_sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_sheet)
	var flat := PlaneMesh.new()
	flat.size = Vector2(9000.0, 9000.0)
	_veil = MeshInstance3D.new()
	_veil.mesh = flat
	var thin := paint.duplicate() as ShaderMaterial
	thin.set_shader_parameter("veil", true)
	thin.render_priority = -7
	_veil.material_override = thin
	_veil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_veil)
	_mist = HighMistLook.new()
	add_child(_mist)


func follow(camera: Vector3) -> void:
	if _sheet != null:
		var low := under()
		_sheet.position = Vector3(snappedf(camera.x, 24.0), low, snappedf(camera.z, 24.0))
		for one: MeshInstance3D in [_sheet, _veil]:
			var paint := one.material_override as ShaderMaterial
			paint.set_shader_parameter("under", low)
			paint.set_shader_parameter("gloom", clampf(inverse_lerp(GREY[0], GREY[-1], grey()), 0.0, 1.0))
		_veil.position = Vector3(camera.x, low - 5.0, camera.z)
		_sheet.visible = camera.y < low + SOFT and low > _sea
		_veil.visible = _sheet.visible
		_mist.follow(low)
