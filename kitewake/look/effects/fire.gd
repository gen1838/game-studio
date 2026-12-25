class_name FireLook
extends Node3D
## The fire in a furnace, one draw call. Stands where the furnace stands and turned the same way: its middle is the
## middle of the mouth, +Z looks out of it. Sizes fit props/furnace.glb: a mouth 4.8 m wide, 5.5 m high.
##
## `add_child(FireLook.new())` burns. `be(&"dying")` lets the flames sink while the coals still glow, `be(&"out")` makes
## it cold and grey, `be(&"burning")` brings it back; `seconds` 0 shows it at once.
## Every fire in the world: `get_tree().call_group(&"fires", &"be", &"dying")`.
## It breathes with the bellows, two puffs in 5 seconds, until it dies.

const SHADER := preload("res://look/effects/fire.gdshader")
## State: [flames, glow of the coals, usual seconds to get there]
const STATES := {&"burning": [1.0, 1.0, 3.0], &"dying": [0.40, 0.8, 7.0], &"out": [0.0, 0.0, 9.0]}
const HIGH := 4.9
const WIDE := 2.35
## The front of the mouth, metres before the furnace's middle.
const FRONT := 7.0

static var _mesh: ArrayMesh = null
static var _small: ArrayMesh = null

var state := &"burning"
var _paint: ShaderMaterial
var _shown := MeshInstance3D.new()
var _from := Vector2.ONE
var _now := Vector2.ONE
var _age := 0.0
var _takes := 0.0


func _init() -> void:
	add_to_group(&"fires")
	if _mesh == null:
		_mesh = _build()
	_paint = EffectShapes.paint(SHADER)
	_shown.mesh = _mesh
	_shown.material_override = _paint
	_shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shown.visibility_range_end = 900.0
	add_child(_shown)
	set_process(false)


## The flame in the hearth of a house, without coals: .5 m wide, .45 m high, seen up to 70 m. Its foot is where it
## stands, +Z looks out of the hearth. Not in the group "fires": it burns on when the furnace goes out.
static func hearth() -> FireLook:
	var fire := FireLook.new()
	fire.remove_from_group(&"fires")
	if _small == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_card(st, -0.25, 0.0)
		_small = st.commit()
	fire._shown.mesh = _small
	fire._shown.scale = Vector3.ONE * 0.106
	fire._shown.visibility_range_end = 70.0
	return fire


func _ready() -> void:
	_paint.set_shader_parameter(&"calm", 1.0 if Options.on("reduce_motion") else 0.0)


func be(next: StringName, seconds := -1.0) -> void:
	if not STATES.has(next):
		push_error("FireLook: a fire cannot be \"%s\"" % next)
		return
	state = next
	_from = _now
	_age = 0.0
	_takes = STATES[next][2] if seconds < 0.0 else seconds
	set_process(true)
	_process(0.0)


func _process(delta: float) -> void:
	_age += delta
	var share := 1.0 if _takes <= 0.0 else minf(_age / _takes, 1.0)
	var to := Vector2(STATES[state][0], STATES[state][1])
	# The flames go first, the coals follow slowly.
	_now = Vector2(lerpf(_from.x, to.x, smoothstep(0.0, 0.7, share)), lerpf(_from.y, to.y, smoothstep(0.2, 1.0, share)))
	_paint.set_shader_parameter(&"flames", _now.x)
	_paint.set_shader_parameter(&"glow", _now.y)
	if share >= 1.0:
		set_process(false)


static func _build() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var chance := RandomNumberGenerator.new()
	chance.seed = 6
	for i in 15:
		var row := i / 5
		var middle := Vector3(-1.62 + (i % 5) * 0.81 + chance.randf_range(-0.12, 0.12) + (0.1 if row == 1 else 0.0), 0.56 + row * 0.17, FRONT - 0.45 - row * 0.6)
		var turn := Basis.from_euler(Vector3(chance.randf_range(-0.25, 0.25), chance.randf_range(-0.5, 0.5), chance.randf_range(-0.25, 0.25)))
		_lump(st, middle, turn, Vector3(chance.randf_range(0.36, 0.46), chance.randf_range(0.26, 0.34), chance.randf_range(0.34, 0.44)), i)
	_card(st, 0.35, FRONT - 1.35)
	return st.commit()


## The card with the flames.
static func _card(st: SurfaceTool, foot: float, before: float) -> void:
	st.set_normal(Vector3.BACK)
	st.set_uv2(Vector2(1.0, 0.0))
	for corner: Vector2 in [Vector2(-1, 0), Vector2(-1, 1), Vector2(1, 0), Vector2(1, 0), Vector2(-1, 1), Vector2(1, 1)]:
		st.set_uv(corner)
		st.add_vertex(Vector3(corner.x * WIDE, foot + corner.y * HIGH, before))


## A rough block, smaller at the top. UV runs -1..1 on every face, so that the shader finds its edges.
static func _lump(st: SurfaceTool, middle: Vector3, turn: Basis, half: Vector3, number: int) -> void:
	for side: Array in [[Vector3.UP, Vector3.RIGHT, Vector3.BACK], [Vector3.RIGHT, Vector3.BACK, Vector3.UP], [Vector3.LEFT, Vector3.FORWARD, Vector3.UP],
			[Vector3.BACK, Vector3.LEFT, Vector3.UP], [Vector3.FORWARD, Vector3.RIGHT, Vector3.UP]]:
		st.set_normal((turn * (side[0] as Vector3)).normalized())
		st.set_uv2(Vector2(0.0, number))
		for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var at: Vector3 = side[0] + side[1] * corner.x + side[2] * corner.y
			if at.y > 0.0:
				at *= Vector3(0.74, 1.0, 0.74)
			st.set_uv(corner)
			st.add_vertex(middle + turn * (at * half))
