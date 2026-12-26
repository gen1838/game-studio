class_name KiteModel
extends Node3D
## The looks of any kite: an imported glTF with named parts, bent and moved here. By art.
##
## Use: `setup("tam")`, then once a tick `pose(...)` or `show_flight(flight_model, delta)`. The parent banks and
## pitches; this adds cloth, weight and life. `set_pennant(up)`, `set_hurt(0..1)`, `ring_bell()`.
##
## Files: `look/models/<person>.glb`. Until one exists, the plain `stand_in.glb` is shown.
## Optional `look/models/<person>_pilot.glb`: a pilot of its own file, who takes the place of the one in the kite's
## file. Parts pilot, head, scarf, bell; empties grip_l and grip_r in the hands, which are put on the kite's bar.
## Its far_pilot, far_head and far_scarf take over beyond FAR_PILOT metres, for a rival beyond FAR_RIVAL.
## Optional `look/models/<person>_far.glb` (same names, under 800 triangles) takes over beyond FAR metres.
## Colours, edges and ink lines: project/kitewake/look-anime.md.
##
## Rules for the file, in metres. In Blender: model the kite looking at you (front view, facing -Y), apply all
## transforms, export glTF +Y up. A model facing the other way is turned round by itself.
##   wing_l, wing_r   Cloth. `wing_l` is the pilot's left. About 12 by 5 faces each. More: wing_l_2 ...
##   pilot            Body, arms, legs in one. Origin at the hips. Hands on the bar.
##   head             Optional, but without it the pilot never looks round. Origin at the neck.
##   scarf, tail      Modelled straight, from the origin at the tied end to the free end. About 14 cuts. scarf_2 ...
##   bell             Origin where it hangs.
##   rope             Thin ropes: finer ink. In the second UV map x is how far that place may hang through, 0 to 1.
##   anything else    Wood and lines. Bends with the wings.
##   Empties          grip (a hand on the bar), mast (foot of the pennant), tip_l, tip_r (wing tips, for streaks).
## Kite under 6,000 triangles, pilot under 20,000, one picture for all parts if possible: each is one draw call.
## Second UV map, if there is one: x counts the bays, whole numbers on a batten; y 0 at the front edge, 1 at the back
## edge. Wood with it bends together with the cloth it lies on. kites.mjs writes all this for kites built like Tam's.
## Custom properties, if exported: loose 0..1, bays (wing); heavy, wave, aside (scarf, tail).

## Cloth of each finished kite: main and second colour. Every new kite adds its line, taken from its picture.
const CLOTHS := {"tam": ["#f9ebd1", "#e7814a"], "stand_in": ["#7e8a96", "#603c2a"]}
const FOLDER := "res://look/models/"
const STAND_IN := "res://look/models/stand_in.glb"
## Over the grey one's colours: everybody but Tam.
const STAND_IN_TINT := Color(0.55, 0.66, 0.82)
const FAR := 60.0
## The same for the `far_` parts of a pilot in its own file.
const FAR_PILOT := 150.0
## The same for a rival, who has only 18,000 triangles to spare beside a street of houses. The mirror, which is small,
## never shows more than the far parts.
const FAR_RIVAL := 150.0
## Metres up to which outline and inner lines are drawn.
const OUTLINE_UNTIL := 300.0
## A rival's wings keep a dark edge far away, at most this many metres thick: 2 pixels at 120 m, 1 at 260 m. Thicker,
## it covers the cloth, and against dark rock the pale cloth is what shows.
const RIVAL_OUTLINE := 0.3
const RIVAL_OUTLINE_UNTIL := 500.0
const LINES_UNTIL := 60.0
## Beyond this the tails are pulled only every fourth tick.
const FAR_LINKS := 120.0

## May be set in the editor instead of calling `setup`.
@export var person := ""

var kite: KiteMesh
var stand_in := false

var _paints: Array[ShaderMaterial] = []
var _shown: Array[MeshInstance3D] = []
var _pennant: MeshInstance3D
var _pennant_paint: ShaderMaterial
var _pennant_up := false
var _raised := 0.0
var _hurt := 0.0

var _clock := 0.0
var _ripple_clock := 0.0
var _tick := 0
var _stall := 0.0
var _load := Spring.new(1.0, 15.0, 0.38)
var _bank := Spring.new(0.0, 13.0, 0.75)
var _swing := Spring.new(0.0, 8.0, 0.4)
var _lean := Spring.new(0.0, 7.0, 0.7)
var _roll := Spring.new(0.0, 16.0, 0.6)
var _bell := Spring.new(0.0, 9.0, 0.1)
var _fold := 0.0
var _spread := 0.0
var _last_bank := 0.0

var _bones := PackedVector4Array()
## Down on a deck, set by show_flight. Whoever lies in flight then stands up.
var on_deck := false
var _stands := 0.0
var _links := PackedVector4Array()
var _at := PackedVector3Array()
var _before := PackedVector3Array()
var _fresh := true

static var _grain: Texture2D
static var _white: Texture2D
static var _flag: ArrayMesh


## Follows a value like a weight on a spring.
class Spring:
	var value: float
	var speed := 0.0
	var _quick: float
	var _damping: float

	func _init(start: float, quick: float, damping: float) -> void:
		value = start
		_quick = quick
		_damping = damping

	func follow(target: float, delta: float) -> float:
		speed += ((target - value) * _quick * _quick - speed * 2.0 * _damping * _quick) * delta
		value += speed * delta
		return value


func _ready() -> void:
	if not person.is_empty() and kite == null:
		setup(person)


func setup(person_id: String) -> void:
	person = person_id
	for old in _shown:
		old.queue_free()
	_shown.clear()
	_paints.clear()
	var path := FOLDER + person_id + ".glb"
	stand_in = not ResourceLoader.exists(path)
	var pilot_path := FOLDER + person_id + "_pilot.glb"
	var manned := ResourceLoader.exists(pilot_path) # by a pilot with a file of his own, who keeps his colours
	var tint := STAND_IN_TINT if stand_in and manned else Color.WHITE
	kite = KiteMesh.of(STAND_IN if stand_in else path, pilot_path if manned else "", false, tint)
	for problem in kite.problems:
		push_warning("Kite %s: %s" % [person_id, problem])
	_bones.resize(12)
	_links.resize(48)
	_at.resize(48)
	_before.resize(48)
	_fresh = true
	var far_path := FOLDER + person_id + "_far.glb"
	var far := KiteMesh.of(far_path) if ResourceLoader.exists(far_path) else null
	var from := FAR
	if far == null and kite.has_far:
		far = KiteMesh.of(STAND_IN if stand_in else path, pilot_path, true, tint)
		from = FAR_PILOT if person_id == "tam" else FAR_RIVAL
	var light := far != null and person_id != "tam" # for the mirror; the player's own kite is not in it at all
	_show(kite, 0.0, from if far != null else 0.0, World.MAIN_ONLY if light else 1)
	if far != null:
		_show(far, from, 0.0, World.MAIN_ONLY if light else 1)
	if light:
		_show(far, 0.0, 0.0, World.MIRROR_ONLY)
	if stand_in and not manned and person_id != "tam":
		for paint in _paints:
			paint.set_shader_parameter(&"tint", STAND_IN_TINT)
	_make_pennant()
	set_hurt(_hurt)
	pose(34.0, 0.0, 1.0, false, 0.0, 0.0)


## Main and second colour of the cloth as seen on the screen, for scraps that fly off. People without a kite of
## their own yet give the grey one's.
func cloth_colors() -> Array[Color]:
	var pair: Array = CLOTHS.get(person, CLOTHS["stand_in"])
	return [Color.html(pair[0]), Color.html(pair[1])]


func _show(from: KiteMesh, begin: float, end: float, seen_by: int) -> void:
	var first := _shown.size()
	var shown := MeshInstance3D.new()
	shown.mesh = from.mesh
	shown.visibility_range_begin = begin
	shown.visibility_range_end = end
	for i in from.textures.size():
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://look/kite.gdshader")
		paint.set_shader_parameter(&"paint", from.textures[i] if from.textures[i] != null else _white_picture())
		paint.set_shader_parameter(&"grain", _grain_picture())
		paint.set_shader_parameter(&"half_span", from.half_span)
		paint.set_shader_parameter(&"size", KiteMesh.SIZE)
		paint.set_shader_parameter(&"joints", from.joints)
		shown.set_surface_override_material(i, paint)
		_paints.append(paint)
	add_child(shown)
	_shown.append(shown)
	var rival := person != "tam"
	_ink(from.outline, preload("res://look/kite_ink.gdshader"), RIVAL_OUTLINE_UNTIL if rival else OUTLINE_UNTIL, from, begin, end)
	if rival and from.outline != null:
		_paints.back().set_shader_parameter(&"cap_wing", RIVAL_OUTLINE)
	if from.lines != null and (rival or begin < LINES_UNTIL):
		_ink(from.lines, preload("res://look/kite_line.gdshader"), RIVAL_OUTLINE_UNTIL if rival else LINES_UNTIL, from, begin, end)
		if rival:
			_paints.back().set_shader_parameter(&"until", LINES_UNTIL)
			_paints.back().set_shader_parameter(&"until_wing", RIVAL_OUTLINE_UNTIL)
			_paints.back().set_shader_parameter(&"cap_wing", RIVAL_OUTLINE)
	for i in range(first, _shown.size()):
		_shown[i].layers = seen_by


func _ink(mesh: ArrayMesh, shader: Shader, until: float, from: KiteMesh, begin: float, end: float) -> void:
	var paint := ShaderMaterial.new()
	paint.shader = shader
	paint.set_shader_parameter(&"until", until)
	paint.set_shader_parameter(&"grain", _grain_picture())
	paint.set_shader_parameter(&"half_span", from.half_span)
	paint.set_shader_parameter(&"size", KiteMesh.SIZE)
	paint.set_shader_parameter(&"joints", from.joints)
	var shown := MeshInstance3D.new()
	shown.mesh = mesh
	shown.material_override = paint
	shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shown.visibility_range_begin = begin
	shown.visibility_range_end = minf(end, until) if end > 0.0 else until
	add_child(shown)
	_shown.append(shown)
	_paints.append(paint)


## Colours are mixed for the screen, so they have to know the scene's film curve and how bright its shade is.
func _see_scene() -> void:
	var scene := get_world_3d().environment if is_inside_tree() else null
	if scene == null:
		return
	var white := scene.tonemap_white if scene.tonemap_mode == Environment.TONE_MAPPER_FILMIC else 0.0
	# 0.193 is the light from all sides on a clear morning, sky/light.gd at 7.5 hours.
	var around := scene.ambient_light_color.srgb_to_linear() * Color(0.3, 0.6, 0.1)
	var bright := pow(maxf((around.r + around.g + around.b) * scene.ambient_light_energy, 0.0001) / 0.193, 0.35)
	if _pennant_paint != null:
		_pennant_paint.set_shader_parameter(&"white", white)
	for paint in _paints:
		paint.set_shader_parameter(&"white", white)
		paint.set_shader_parameter(&"day", Vector3.ONE * minf(bright, 1.05))


## `speed` m/s. `bank` radians, right wing down is positive. `load` how hard the air carries the wings: 1 level,
## about 2.5 in a full turn, 0 falling. `spread` 0 to 1. `delta` seconds; 0 only shows the present state.
func pose(speed: float, bank: float, load: float, stalled: bool, spread: float, delta: float) -> void:
	if kite == null:
		return
	if _tick % 30 == 0:
		_see_scene()
	_tick += 1
	_clock = fmod(_clock + delta, 600.0)
	_ripple_clock = fmod(_ripple_clock + delta * clampf(speed / 34.0, 0.4, 1.8), 600.0)
	var slow := clampf(inverse_lerp(20.0, 14.0, speed), 0.0, 1.0)
	_stall = lerpf(_stall, 1.0 if stalled else slow * 0.35, 1.0 - exp(-delta * (14.0 if stalled else 6.0)))
	_fold = lerpf(_fold, smoothstep(38.0, 58.0, speed), 1.0 - exp(-delta * 4.0))
	_spread = lerpf(_spread, spread, 1.0 - exp(-delta * 9.0))
	_stands = lerpf(_stands, 1.0 if on_deck and kite.lies > 0.0 else 0.0, 1.0 - exp(-delta * 7.0))
	var turning := clampf(bank / 1.08, -1.0, 1.0)
	_load.follow(clampf(load, -0.5, 3.0), delta)
	_bank.follow(turning, delta)
	_swing.follow(turning, delta)
	_lean.follow(_fold * 0.3 - _spread * 0.45 * (1.0 - _stands) - _stall * 0.2, delta)
	if delta > 0.0:
		_bell.speed -= clampf((bank - _last_bank) / delta, -6.0, 6.0) * delta * 9.0
	_bell.speed += sin(_clock * 37.0) * _stall * 0.5
	_last_bank = bank
	_bell.follow(0.0, delta)

	_move_pilot()
	if _tick % 4 == 0 or _fresh or _near_camera():
		_pull_links(speed, delta if _near_camera() else delta * 4.0)
	_raised = move_toward(_raised, 1.0 if _pennant_up else 0.0, delta / 0.18)
	_pennant.visible = _raised > 0.01
	if _pennant.visible:
		_pennant_paint.set_shader_parameter(&"raised", _raised)
		_pennant_paint.set_shader_parameter(&"clock", _clock)
	var kick := _stall * sin(_clock * 13.0) * 0.28 + 0.05 * sin(_clock * 2.3)
	# Legs that lie already come down with the body and would only get longer.
	var drop := 0.2 if kite.lies > 0.0 else 0.45
	for paint in _paints:
		paint.set_shader_parameter(&"air", Vector4(_load.value + 0.05 * sin(_clock * 3.1), _bank.value, _fold, _spread))
		paint.set_shader_parameter(&"state", Vector4(_stall, _ripple_clock, 0.012 + 0.03 * _fold + 0.05 * _hurt, _hurt))
		paint.set_shader_parameter(&"legs", Vector4((_bank.value - _swing.value) * 0.9 + 0.05 * sin(_clock * 1.7), _spread * drop * (1.0 - _stands) + _stall * 0.2 - _fold * 0.1, (_spread * 0.18 + _stall * 0.22 - _fold * 0.04) * (1.0 - _stands * 0.7), kick * (1.0 - _stands)))
		paint.set_shader_parameter(&"turns", kite.turns * _stands)
		paint.set_shader_parameter(&"bones", _bones)
		paint.set_shader_parameter(&"chain", _links)


## What gameplay calls: takes everything from a FlightModel.
func show_flight(model: Object, delta: float) -> void:
	var speed: float = model.get(&"speed")
	var steer: Vector2 = model.get(&"steer")
	var bank: float = model.get(&"bank")
	var stalled: bool = model.get(&"stalled")
	var landed: bool = model.get(&"landed")
	var load := 1.0 + 1.6 * absf(steer.x) + 0.9 * steer.y
	# The flight model does not lean in a slip, but a jump sideways has to be seen.
	var slip: Vector2 = model.get(&"slip_asked") if float(model.get(&"slip_left")) > 0.0 else Vector2.ZERO
	rotation.z = -_roll.follow(slip.x * 0.9, delta)
	on_deck = landed
	pose(maxf(speed, 21.0) if landed else speed, bank, 0.1 if stalled else load, stalled, 1.0 if landed else float(model.get(&"spread")), delta)


## The red warning. It stands up in 0.18 s.
func set_pennant(up: bool) -> void:
	_pennant_up = up


## 0 whole, 1 in rags.
func set_hurt(hurt: float) -> void:
	_hurt = clampf(hurt, 0.0, 1.0)


func ring_bell() -> void:
	_bell.speed += 9.0


## Wing tips in world space: left, right. For streaks and wakes.
func tip_points() -> Array[Vector3]:
	return [global_transform * kite.tips[0], global_transform * kite.tips[1]]


func _near_camera() -> bool:
	var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
	return camera == null or camera.global_position.distance_squared_to(global_position) < FAR_LINKS * FAR_LINKS


## The pilot leans into the turn, lies flat in a dive, sits up to brake, breathes, and looks where the kite goes.
func _move_pilot() -> void:
	# On a deck a pilot who lies in flight gets her feet down.
	var rise := _stands * kite.lies
	var body := Basis.from_euler(Vector3(rise - _lean.value + 0.02 * sin(_clock * 1.9), -_swing.value * 0.22, -_swing.value * 0.16))
	var shift := Vector3(_swing.value * 0.3, (0.02 * sin(_clock * 1.9) - _spread * 0.1) * (1.0 - _stands) + _stands * kite.stands, _spread * 0.12 * (1.0 - _stands))
	var body_bone := Transform3D(body, kite.pilot_at + shift - body * kite.pilot_at)
	# Every 11 seconds, in calm air, a glance over the shoulder.
	var glance := 0.0
	var when := fmod(_clock + 4.0, 11.0)
	if when < 1.5:
		glance = sin(when / 1.5 * PI) * (1.0 - absf(_bank.value)) * (1.0 - _stall) * (1.0 - _fold)
	var look := Basis.from_euler(Vector3(-rise + _lean.value * 0.8 + _load.value * 0.05 - 0.05 + 0.02 * sin(_clock * 1.3), -_bank.value * 0.75 + glance * 1.25 + _stall * 0.3 * sin(_clock * 9.0), _swing.value * 0.2))
	var neck := body_bone * kite.head_at
	var turned := body * look
	var head_bone := Transform3D(turned, neck - turned * kite.head_at)
	var hang := Basis(Vector3.BACK, clampf(_bell.value + _bank.value * 0.35, -1.2, 1.2))
	_bone(KiteMesh.Bone.FRAME, Transform3D.IDENTITY)
	_bone(KiteMesh.Bone.BODY, body_bone)
	_bone(KiteMesh.Bone.HEAD, head_bone)
	_bone(KiteMesh.Bone.BELL, Transform3D(hang, kite.bell_at - hang * kite.bell_at))


func _bone(number: int, t: Transform3D) -> void:
	_bones[number * 3] = Vector4(t.basis.x.x, t.basis.y.x, t.basis.z.x, t.origin.x)
	_bones[number * 3 + 1] = Vector4(t.basis.x.y, t.basis.y.y, t.basis.z.y, t.origin.y)
	_bones[number * 3 + 2] = Vector4(t.basis.x.z, t.basis.y.z, t.basis.z.z, t.origin.z)


## Scarves and tails: each link follows the one before it. Kept in world directions but relative to the kite,
## so a turn makes them trail while speed does not tear them off.
func _pull_links(speed: float, delta: float) -> void:
	var here := global_basis.orthonormalized() if is_inside_tree() else Basis.IDENTITY
	var back := here.inverse()
	var body := _bone_of(KiteMesh.Bone.BODY)
	var pull := clampf(speed / 34.0, 0.25, 1.6)
	for data in kite.chains:
		var first: int = data["first"]
		var count: int = data["count"]
		var step := float(data["length"]) / (count - 1)
		var anchor: Vector3 = data["at"]
		if data["bone"] == KiteMesh.Bone.BODY:
			anchor = body * anchor
		var wave: float = data["wave"]
		# In a dive the wind would lift the scarf into the middle of the picture and hide the goal. It stays low.
		var stream := here.z * pull + here.x * float(data["aside"]) + Vector3.DOWN * (float(data["heavy"]) + maxf(here.z.y, 0.0) * pull * 0.85)
		stream = stream.normalized() if stream.length() > 0.05 else here.z
		_at[first] = here * anchor
		for i in range(1, count):
			var k := first + i
			if _fresh:
				_at[k] = _at[k - 1] + stream * step
				_before[k] = _at[k]
			var drift := (_at[k] - _before[k]) * 0.86
			_before[k] = _at[k]
			_at[k] += drift + (_at[k - 1] + stream * step - _at[k]) * (1.0 - exp(-delta * 9.0 * pull)) + Vector3.DOWN * _stall * 2.0 * delta
			_at[k] = _at[k - 1] + (_at[k] - _at[k - 1]).normalized() * step
		for i in count:
			var k := first + i
			var t := float(i) / (count - 1)
			var beat := _ripple_clock * 10.5 - t * 6.5 + first
			var flap := Vector3(0.45 * sin(beat * 0.73 + 1.0), sin(beat), 0.0) * wave * smoothstep(0.0, 0.7, t) * (1.0 + _stall * 0.6)
			var p := back * _at[k] + flap
			_links[k] = Vector4(p.x, p.y, p.z, 0.75 * sin(beat * 0.61 + 0.8) * smoothstep(0.0, 0.5, t))
	_fresh = false


func _bone_of(number: int) -> Transform3D:
	var x := _bones[number * 3]
	var y := _bones[number * 3 + 1]
	var z := _bones[number * 3 + 2]
	return Transform3D(Vector3(x.x, y.x, z.x), Vector3(x.y, y.y, z.y), Vector3(x.z, y.z, z.z), Vector3(x.w, y.w, z.w))


func _make_pennant() -> void:
	if _pennant != null:
		_pennant.position = kite.mast_at
		return
	if _flag == null:
		_flag = _sew_pennant()
	_pennant_paint = ShaderMaterial.new()
	_pennant_paint.shader = preload("res://look/pennant.gdshader")
	_pennant = MeshInstance3D.new()
	_pennant.mesh = _flag
	_pennant.material_override = _pennant_paint
	_pennant.position = kite.mast_at
	_pennant.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pennant.visible = false
	add_child(_pennant)


## A banner across the kite, for whoever is in front or behind, and two streamers for whoever is at the side.
## UV holds the distance to the edge, so that the shader can draw the white and the dark line.
static func _sew_pennant() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var corner := func(at: Vector3, inside: Vector2, loose: float, border: float) -> void:
		st.set_color(Color(loose, 0, 0))
		st.set_uv(inside)
		st.set_uv2(Vector2(border, 0))
		st.add_vertex(at)
	for stick: Array in [[Vector3(0, 0, 0), Vector3(0, 2.3, 0), Vector3(0.06, 0, 0)], [Vector3(-1.6, 3.5, 0), Vector3(1.6, 3.5, 0), Vector3(0, 0.07, 0)]]:
		var from: Vector3 = stick[0]
		var to: Vector3 = stick[1]
		var wide: Vector3 = stick[2]
		for at: Vector3 in [from - wide, from + wide, to - wide, from + wide, to + wide, to - wide]:
			corner.call(at, Vector2.ZERO, 0.0, 0.05)
	# The banner: two halves, forked at the bottom. Rows from the yard down.
	const ROWS := 7
	const TALL := 2.9
	const WIDE := 1.42
	for half: float in [-1.0, 1.0]:
		var grid: Array = []
		for i in ROWS + 1:
			var t := float(i) / ROWS
			var fork := maxf(0.0, t - 0.55) / 0.45
			var row: Array = []
			for j in 5:
				var x := lerpf(fork * WIDE * 0.86, WIDE, j / 4.0)
				var inside := Vector2(WIDE - x, minf(t, 1.0 - t) * TALL)
				if t > 0.5:
					inside.y = minf((1.0 - t) * TALL, (x - fork * WIDE * 0.86) * 0.73 + maxf(0.55 - t, 0.0) * TALL)
				row.append([Vector3(half * x, 3.5 - t * TALL, 0.03), inside, t])
			grid.append(row)
		for i in ROWS:
			for j in 4:
				for pick: Array in [grid[i][j], grid[i][j + 1], grid[i + 1][j], grid[i][j + 1], grid[i + 1][j + 1], grid[i + 1][j]]:
					corner.call(pick[0], pick[1], pick[2], 0.3)
	# Streamers from both ends of the yard, standing upright so that they show from the side.
	for half: float in [-1.0, 1.0]:
		for i in 9:
			var a := i / 9.0
			var b := (i + 1) / 9.0
			for pick: Array in [[a, -1.0], [a, 0.0], [b, -1.0], [a, 0.0], [b, 0.0], [b, -1.0], [a, 0.0], [a, 1.0], [b, 0.0], [a, 1.0], [b, 1.0], [b, 0.0]]:
				var t: float = pick[0]
				var side: float = pick[1]
				var width := lerpf(0.52, 0.1, t)
				corner.call(Vector3(half * 1.6, 3.5 + t * 0.2 + side * width, t * 5.2), Vector2((1.0 - absf(side)) * width, 1.0), t, 0.13)
	var mesh := st.commit()
	mesh.custom_aabb = AABB(Vector3(-8, -2, -4), Vector3(16, 14, 22))
	return mesh


static func _grain_picture() -> Texture2D:
	if _grain == null:
		var noise := FastNoiseLite.new()
		noise.seed = 11
		noise.frequency = 0.035
		noise.fractal_octaves = 3
		var picture := noise.get_seamless_image(128, 128)
		picture.generate_mipmaps()
		_grain = ImageTexture.create_from_image(picture)
	return _grain


static func _white_picture() -> Texture2D:
	if _white == null:
		var picture := Image.create(4, 4, false, Image.FORMAT_RGB8)
		picture.fill(Color.WHITE)
		_white = ImageTexture.create_from_image(picture)
	return _white
