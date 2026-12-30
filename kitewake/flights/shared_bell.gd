class_name FlightSharedBell
extends Node3D
## Flight 21: the great bell between the player and Barnaby. Takes the shared load, draws the bell, sends the
## gusts and keeps in `facts.shared` what lines and steps ask for. The piece "share" makes it.

const MODEL := "res://props/soft/great_bell_tied.glb"
## Metres: no difference in height that anybody would call one, and way ahead or behind that is worth a word.
const LEVEL := 1.5
## Radians the bell may hang to the side and still be called still.
const STILL := 0.12
## Seconds in which it is lowered into its tower.
const LOWERS := 3.0
## Half the width of the tower's rail with a little room for the rope, and its height.
const RAIL := Vector2(0.47, 0.95)

var facts: FlightFacts = null
var load_: SharedLoad = null
var hands: Afraid = null
var other: Kite = null

var _bell: Node3D = null
## Ropes and the signs of the gusts, by effects. Null without them.
var _look: SharedLook = null
var _gone_at := -INF
var _from := Vector3.ZERO
var _to := Vector3.ZERO
## The legs of its way in the last picture, see `come_to_rest`.
var _legs: Array = []
var _sling: MeshInstance3D = null
var _rail := INF


## Barnaby as a partner who is afraid of cloud: in it, or just before it, he comes along only while the player rings.
class Afraid:
	extends Partner
	## Seconds that one ring gives him courage, and metres before the cloud at which he needs it.
	const COURAGE := 5.0
	const SEES := 35.0
	## Metres behind his place from which on he hurries, once he dares, and m/s he hurries to.
	const BEHIND := 3.0
	const HURRY := 32.0
	## Degrees by which he turns away from the player when he does not dare.
	const AWAY := 45.0
	## Metres he keeps below the player on the way down.
	const LOWER := 0.5
	var facts: FlightFacts = null
	var state: StringName = &"with"
	var _answer_at := INF

	## Partner alone comes down one to three metres after the player: whoever keeps level with him is held up, and the two never
	## get down. So when the player sinks, he takes the same nose at once and stays a little below.
	func _sink_along(asked: KiteInput, own: FlightModel) -> void:
		var share := clampf((-you.model.velocity.y - 0.3) / 1.2, 0.0, 1.0)
		if share == 0.0:
			return
		var nose := rad_to_deg(you.model.pitch) + (you.model.position.y - LOWER - own.position.y) * 3.0 + (you.model.velocity.y - own.velocity.y) * 1.5
		nose = clampf(nose, -30.0, 10.0)
		asked.steer.y = lerpf(asked.steer.y, clampf((deg_to_rad(nose) - own.pitch) * 5.0, -1.0, 1.0), share)

	func hear() -> void:
		_answer_at = facts.seconds + 0.35 + (facts.kites["barnaby"] as Node3D).position.distance_to(you.position) / Rules.num("later.bell_sound_speed")

	func think(kite: Node3D, delta: float) -> KiteInput:
		var asked := super(kite, delta)
		if facts == null or not is_instance_valid(you):
			return asked
		if facts.seconds >= _answer_at:
			_answer_at = INF
			Events.bell_answered.emit(kite, kite.position, false)
		var ahead := Steering.heading(kite)
		var white := Air.sample(kite.position).cloud > 0.5 or Air.sample(kite.position + ahead * SEES).cloud > 0.5
		state = &"afraid" if white and facts.seconds - facts.bells.rang_at > COURAGE else &"with"
		if state == &"afraid":
			# He brakes and turns away, out of the white: the line has to give before he goes in.
			var away := angle_difference(you.model.yaw - side * deg_to_rad(AWAY), (kite as Kite).model.yaw)
			asked.steer.x = clampf(away * 2.5, -1.0, 1.0)
			asked.spread = 1.0
			return asked
		var model: FlightModel = (kite as Kite).model
		if not helpless:
			_sink_along(asked, model)
		if white and (you.position - kite.position).dot(ahead) > BEHIND and model.speed < HURRY:
			model.speed += 4.0 * delta
		return asked


func _init() -> void:
	name = "SharedBell"
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func _ready() -> void:
	_bell = (load(MODEL) as PackedScene).instantiate()
	for part: MeshInstance3D in _bell.find_children("*", "MeshInstance3D", true, false):
		part.mesh = AnimeLook.painted(part.mesh, {})
		part.layers = SkyLight.LAND_LAYER
	add_child(_bell)
	Events.bell_rung.connect(_on_bell_rung)


## Puts Barnaby beside the player and hangs the bell between them.
func take(who: String) -> void:
	var you: Kite = facts.player
	other = facts.kites[who]
	var right := you.global_basis.x
	var at := you.position + Vector3(right.x, 0.0, right.z).normalized() * Rules.num("carry.share_side")
	var way := Steering.heading(you)
	Game.world.put(other, {"position": [at.x, you.position.y, at.z], "yaw": rad_to_deg(atan2(way.x, -way.z)), "speed": you.get(&"speed")})
	load_ = SharedLoad.take(you, other)
	_look = Effects.share(load_, you, other)
	hands = Afraid.new()
	hands.facts = facts
	hands.you = you
	hands.side = load_.partner.side
	load_.partner = hands
	other.pilot = hands
	facts.pilots[who] = hands
	load_.gust_seen.connect(func(_who: int, _lift: float) -> void: facts.shared["gust_at"] = facts.seconds)
	facts.shared = {"level": 0.0, "still": 0.0, "ahead": 0.0, "strain": 0.0, "gust_at": -INF, "gusts": 0}
	_gone_at = -INF


func lost() -> bool:
	return load_ == null or not is_instance_valid(load_) or not is_instance_valid(other) or load_.line.slipped()


## Lets go: the bell sinks into its tower, both kites are light.
func set_down(to: Vector3) -> void:
	_from = load_.bell
	_to = to
	_gone_at = facts.seconds
	load_.set_down()
	load_ = null


## In the last picture it is seen from its first point on, and goes from one to the next, resting a moment at each.
func come_to_rest(legs: Array, rail := INF) -> void:
	_legs = legs
	_rail = rail
	if is_finite(rail):
		_make_sling()
	_gone_at = facts.seconds
	if load_ != null:
		load_.set_down()
		load_ = null


## The same rope that held it between the kites, now once round the rail.
func _make_sling() -> void:
	_sling = MeshInstance3D.new()
	_sling.mesh = LineLook._build()
	var paint := EffectShapes.paint(SharedLook.ROPE)
	paint.render_priority = 1
	paint.set_shader_parameter(&"hooked", false)
	paint.set_shader_parameter(&"cord", SharedLook.CORD)
	_sling.material_override = paint
	_sling.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sling.custom_aabb = AABB(Vector3.ONE * -9e4, Vector3.ONE * 18e4)
	add_child(_sling)


func _hang_from_rail(crown: Vector3) -> void:
	var under := _rail - crown.y
	var round_it: Array[Vector2] = [Vector2.ZERO, Vector2(-RAIL.x, under), Vector2(-RAIL.x, under + RAIL.y), Vector2(RAIL.x, under + RAIL.y), Vector2(RAIL.x, under), Vector2.ZERO]
	var rope := PackedVector3Array()
	for k in LineLook.PLACES:
		var along := k / float(LineLook.PLACES - 1) * (round_it.size() - 1)
		var from := mini(int(along), round_it.size() - 2)
		var at := round_it[from].lerp(round_it[from + 1], along - from)
		rope.append(crown + Vector3(at.x, at.y, 0.0))
	(_sling.material_override as ShaderMaterial).set_shader_parameter(&"rope", rope)


func _on_its_way() -> Vector3:
	var spent := facts.seconds - _gone_at
	if _legs.is_empty():
		return _from.lerp(_to, smoothstep(0.0, 1.0, spent / LOWERS))
	var at := LaneMap.point(_legs[0]["to"])
	for i in range(1, _legs.size()):
		at = at.lerp(LaneMap.point(_legs[i]["to"]), smoothstep(0.0, 1.0, spent / float(_legs[i]["in"])))
		spent -= float(_legs[i]["in"])
		if spent <= 0.0:
			break
	return at


func _physics_process(delta: float) -> void:
	if facts == null:
		return
	if load_ == null or not is_instance_valid(load_) or not is_instance_valid(other):
		return
	var shared := facts.shared
	var way := Steering.heading(facts.player)
	shared["ahead"] = (facts.player.position - other.position).dot(way)
	shared["strain"] = load_.line.strain
	shared["level"] = shared["level"] + delta if absf(load_.line.higher) < LEVEL and absf(shared["ahead"]) < 6.0 else 0.0
	shared["still"] = shared["still"] + delta if load_.lean.length() < STILL else 0.0


## Every frame, between the kites as they are drawn, or the bell would tremble against its ropes.
func _process(_delta: float) -> void:
	if facts == null:
		return
	if load_ == null:
		if _gone_at > -INF:
			_bell.global_transform = Transform3D(Basis.IDENTITY, _on_its_way())
			if _sling != null:
				_hang_from_rail(_bell.global_position)
		return
	if not is_instance_valid(load_) or not is_instance_valid(other):
		return
	var way := Steering.heading(facts.player)
	_bell.global_transform = Transform3D(Basis(Vector3.UP, atan2(-way.x, -way.z)) * Basis(Vector3.RIGHT, load_.lean.x) * Basis(Vector3.BACK, load_.lean.y),
			_look.bell_at() if _look != null else load_.bell)


func _on_bell_rung(kite: Node3D, _at: Vector3) -> void:
	if facts != null and kite == facts.player and load_ != null and hands != null and is_instance_valid(other):
		hands.hear()
