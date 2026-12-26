extends RefCounted
## "First one's wide. I'm a gentleman." The first volley never hits, whatever the player does: slipping to any side
## at any moment, turning after him, or throwing himself at the bolts on purpose.
## Without a screen, on the real FlightModel. More of them: KITEWAKE_SEEDS=100.

const Duel := preload("res://tests/pilots_duel.gd")
const SLIPS: Dictionary[String, Vector2] = {"left": Vector2.LEFT, "right": Vector2.RIGHT, "up": Vector2.DOWN, "down": Vector2.UP}
const THEN: Array[String] = ["flies on", "turns at him", "turns left", "turns right", "up", "down", "into the bolts"]
## Half of what the camera shows from side to side, in degrees, a little less than it is.
const IN_VIEW := 40.0


## Flies as he did until his moment after the whistle, then slips, again as soon as he can, and turns.
class Hand:
	extends Duel.Person
	var way := Vector2.ZERO
	var press_at := 0.0
	var then := ""
	## The stick before his moment.
	var before := Vector2.ZERO
	var bolts: Array[Dictionary] = []

	func think(kite: Node3D, delta: float) -> KiteInput:
		var asked := KiteInput.new()
		var model: FlightModel = kite.get(&"model")
		_time += delta
		asked.steer = before
		if _time < press_at:
			return asked
		var to_him := kite.basis.z if rival._kite == null else rival._kite.position - kite.position
		asked.slip = way if model.slip_wait <= 0.0 else Vector2.ZERO
		match then:
			"flies on": asked.steer = Vector2(0.0, clampf(-model.pitch * 3.0, -1.0, 1.0))
			"turns at him": asked.steer = Vector2(signf(model.basis.x.dot(to_him)), 0.0)
			"turns left": asked.steer = Vector2(-1.0, 0.0)
			"turns right": asked.steer = Vector2(1.0, 0.0)
			"up": asked.steer = Vector2(0.0, 1.0)
			"down": asked.steer = Vector2(0.0, -1.0)
			"into the bolts": _hunt(kite.position, model, asked)
		return asked

	## The best that somebody could do who wants to be hit: towards the line of the next bolt, and the slip so late
	## that it ends when the bolt is there.
	func _hunt(at: Vector3, model: FlightModel, asked: KiteInput) -> void:
		var next := rival.bolt_direction()
		var from := rival._kite.position
		var left := INF
		for bolt: Dictionary in bolts:
			var seconds: float = (at - bolt["at"]).dot(bolt["way"]) / Rules.num("player_arms.bolt_speed")
			if seconds > 0.0 and seconds < left:
				left = seconds
				next = bolt["way"]
				from = bolt["at"]
		var off := from + next * (at - from).dot(next) - at
		var side := Vector2(model.basis.x.dot(off), model.basis.y.dot(off))
		asked.steer = side.normalized()
		asked.slip = Vector2(side.x, side.y).normalized() if left < 0.45 and model.slip_wait <= 0.0 else Vector2.ZERO


## One first volley until its last bolt is gone, from a place as he takes it for an attack.
func _first(number: int, way: Vector2, press_at: float, then: String, pilot: Rival) -> Dictionary:
	var duel := Duel.new("beginner", Duel.WAIT, true, number, pilot)
	var hand := Hand.new()
	hand.rival = pilot
	hand.way = way
	hand.press_at = press_at
	hand.then = then
	hand.bolts = duel._bolts
	duel.person = hand
	duel.you.pilot = hand
	var chance := RandomNumberGenerator.new()
	chance.seed = hash("place %d" % number)
	var front := number % 5 == 4
	hand.before = Vector2([0.0, 0.0, 0.5, -0.5, 1.0, -1.0, 0.0][number % 7], 0.0)
	duel.you.put(Vector3(0.0, 250.0, 0.0), 0.0, chance.randf_range(24.0, 44.0))
	var far := chance.randf_range(105.0, 120.0) + (60.0 if front else 0.0)
	var from := Vector3(0.0, 0.0, -far if front else far).rotated(Vector3.UP, deg_to_rad(chance.randf_range(-40.0, 40.0)))
	from.y = far * sin(deg_to_rad(chance.randf_range(-5.0, 25.0)))
	duel.him.put(Vector3(0.0, 250.0, 0.0) + from, atan2(from.x, from.z), chance.randf_range(40.0, 55.0))
	hand._time = -INF
	duel.tick()
	hand._time = 0.0
	pilot._raise_pennant(front)
	var near: Dictionary = {}
	var seen: Dictionary = {}
	var hit := false
	while duel.time < 6.0 and (pilot.state in Rival.ATTACKING or not duel._bolts.is_empty()):
		duel.tick()
		hand.bolts = duel._bolts
		hit = hit or duel.you.hull < Rules.num("player_kite.hull")
		for bolt: Dictionary in duel._bolts:
			if bolt["by"] == duel.him:
				var to: Vector3 = bolt["at"] - duel.you.position
				near[bolt["born"]] = minf(near.get(bolt["born"], INF), to.length())
				seen[bolt["born"]] = seen.get(bolt["born"], 0.0) + (Duel.DT if (-duel.you.basis.z).angle_to(to) < deg_to_rad(IN_VIEW) else 0.0)
	duel.done()
	return {"hit": hit, "near": near.values(), "seen": seen.values(), "bolts": near.size() + int(hit)}


func test_never_hits(t: Check) -> void:
	var seeds := maxi(int(OS.get_environment("KITEWAKE_SEEDS")), 10)
	# Tenths of a second between his moments. When asked for more, finer too.
	var step := 8 if seeds == 10 else 4
	for kind: String in ["rival", "barnaby"]:
		for side: String in SLIPS:
			var hits: Array[String] = []
			var volleys := 0
			var near: Array[float] = []
			var on: Array[float] = []
			var seen := 0
			for number in seeds:
				for then: String in THEN:
					for tenth in range(number % step, 24, step):
						var pilot: Rival = Rival.new() if kind == "rival" else Barnaby.new()
						var found := _first(number, SLIPS[side], tenth * 0.1, then, pilot)
						volleys += 1
						if found["hit"]:
							hits.append("seed %d, slips %s after %.1f s, %s" % [number, side, tenth * 0.1, then])
						if then != "into the bolts":
							near.append_array(found["near"])
							seen += found["seen"].filter(func(s: float) -> bool: return s > 0.15).size()
						if then == "flies on":
							on.append_array(found["near"])
						t.ok(found["bolts"] >= 3, "he shoots his whole volley: %d" % found["bolts"])
			near.sort()
			on.sort()
			print("NOTE first volley, %s, slips %s: %d of %d volleys hit | metres beside you, a tenth, half, nine tenths: %.0f %.0f %.0f, flying on %.0f %.0f %.0f | seen in front %d%%" \
					% [kind, side, hits.size(), volleys, near[near.size() / 10], near[near.size() / 2], near[near.size() * 9 / 10],
					on[on.size() / 10], on[on.size() / 2], on[on.size() * 9 / 10], seen * 100 / near.size()])
			t.equal(hits, [] as Array[String], "%s, slips %s: the first volley is wide" % [kind, side])


## The first volley of flight 3 itself, with its warm air: [slip, then], as QA flew it.
func test_in_flight_3(t: Check) -> void:
	const Pilots := preload("res://tests/flights_pilots.gd")
	for side: String in SLIPS:
		# QA was hit by flying on after a slip to the right, and by turning after him after one to the left.
		for then: String in ["flies on", "turns at him"] if side in ["left", "right"] else ["flies on"]:
			var trace := Volley.new()
			Events.bolt_hit.connect(trace.on_hit)
			Events.bolt_fired.connect(trace.on_fired)
			var hand := func(_map: LaneMap, _step: int) -> Object: return InFlight.new(SLIPS[side], then)
			await Pilots.fly(t, "first_whistle", hand, 60.0, 1000, trace.look)
			Events.bolt_hit.disconnect(trace.on_hit)
			Events.bolt_fired.disconnect(trace.on_fired)
			print("NOTE flight 3, slips %s, %s: %d bolts, %d hits, metres beside you %s" % [side, then, trace.bolts.size(), trace.hits, trace.bolts.map(func(b: Dictionary) -> int: return roundi(b["near"]))])
			t.equal(trace.bolts.size(), 5, "his whole first volley")
			t.equal(trace.hits, 0, "slips %s, %s: wide" % [side, then])


class InFlight:
	extends RefCounted
	var _hand := Hand.new()

	func _init(way: Vector2, then: String) -> void:
		_hand.way = way
		_hand.then = then
		_hand.press_at = 0.65
		_hand._time = -INF

	func think(kite: Node3D, delta: float) -> KiteInput:
		for other: Node3D in Game.world.kites():
			if other.get(&"pilot") is Rival:
				_hand.rival = other.get(&"pilot")
		if _hand.rival != null and _hand.rival.state == Rival.WARN and _hand._time < 0.0:
			_hand._time = 0.0
		return _hand.think(kite, delta)


## The first five bolts, how near each came, and how many of them hit.
class Volley:
	extends RefCounted
	var bolts: Array[Dictionary] = []
	var hits := 0
	var _since := 0.0

	func on_fired(kite: Node3D, at: Vector3, velocity: Vector3) -> void:
		if kite != Game.world.player and bolts.size() < 5:
			bolts.append({"at": at, "velocity": velocity, "near": INF, "age": 0.0})

	func on_hit(kite: Node3D, _by: Node3D, _damage: float, _at: Vector3) -> void:
		if kite == Game.world.player and _since < 4.0:
			hits += 1

	func look() -> void:
		_since += Duel.DT if not bolts.is_empty() else 0.0
		for bolt: Dictionary in bolts:
			if bolt["age"] < Rules.num("player_arms.bolt_life"):
				bolt["age"] += Duel.DT
				bolt["at"] += bolt["velocity"] * Duel.DT
				bolt["near"] = minf(bolt["near"], (bolt["at"] as Vector3).distance_to(Game.world.player.position))
