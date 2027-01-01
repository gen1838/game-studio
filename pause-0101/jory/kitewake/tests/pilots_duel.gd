extends RefCounted
## Whole fights without a screen, on the real FlightModel, as fast as the computer can. A paper kite has no
## body and no world; its crossbow here is a stand-in with the rules of rules/numbers.json. The simulated
## people see late, aim with a wandering hand, sometimes miss the pennant, and can stall. They are guesses,
## not measured players: the same three as in project/npc/sim, so that the results can be compared.

const DT := 1.0 / 60.0
## react: seconds to answer the pennant, mean and spread. miss: chance of not noticing. lag: seconds behind in
## following him. wander: aim error in degrees. lead: share of the right lead. cone: degrees within which they
## shoot. nose, spend, cruise: speeds below which they stop climbing: normally, in an opening, when chasing.
const PEOPLE := {
	"clumsy": {"react": 1.1, "spread": 0.3, "miss": 0.3, "lag": 0.4, "gain": 2.0, "wander": 6.0, "lead": 0.3, "cone": 9.0, "nose": 16.0, "spend": 16.0, "cruise": 22.0},
	"beginner": {"react": 0.8, "spread": 0.25, "miss": 0.15, "lag": 0.3, "gain": 2.5, "wander": 4.0, "lead": 0.5, "cone": 7.0, "nose": 16.0, "spend": 16.0, "cruise": 24.0},
	"expert": {"react": 0.5, "spread": 0.12, "miss": 0.02, "lag": 0.17, "gain": 5.0, "wander": 1.2, "lead": 0.9, "cone": 3.0, "nose": 20.0, "spend": 15.2, "cruise": 31.0},
}
const WAIT := &"wait"
const CLIMB := &"climb"
const CHASE := &"chase"
## Flies to the warm air between attacks and circles up in it. Needs a WarmSky.
const WARM := &"warm"
## As CHASE, but climbs first and comes down on him. For Vesna, whom nobody catches on the level.
const FROM_ABOVE := &"from_above"
## Holds "up" from the first second to the last, turns towards him and shoots. No plan at all, and it must not win.
const HOLDS_UP := &"holds_up"
## m/s. A dive ends here: who dives longer cannot be passed, and gets no opening.
const FAST_ENOUGH := 42.0


## One column of warm air, as in flight 3, beside the way of a player who flies straight on.
class WarmSky:
	extends Node
	const MIDDLE := Vector3(130.0, 0.0, -150.0)
	const RADIUS := 80.0
	## As far above the players' start as in flight 3.
	const TOP := 315.0
	## As a flight's file says it.
	const AIR := [{"kind": "sink", "at": [0, 0]}, {"kind": "warm", "at": [900, 900], "top": 900}, {"kind": "warm", "at": [130, -150], "top": 315}]
	var _lift := Rules.num("sky.column_lift")

	func sample_air(at: Vector3, out: Air) -> void:
		out.lift = _lift if at.y < TOP and Vector2(at.x - MIDDLE.x, at.z - MIDDLE.z).length() < RADIUS else 0.0


## What World gives a pilot, without a scene.
class PaperKite:
	extends Node3D
	var model: FlightModel
	var pilot: Object = null
	var hull := 0.0
	var shots := 0.0
	var fallen := false
	var asked := KiteInput.new()
	var speed: float:
		get:
			return model.speed
	var velocity: Vector3:
		get:
			return model.velocity
	var stalls := 0
	var next_shot := 0.0
	var _wind := Vector3(Feel.num("spring.wind_from"), Feel.num("spring.wind_per_shot"), Feel.num("spring.wind_most"))
	var _spring := Rules.num("player_arms.spring_size")

	func put(at: Vector3, yaw: float, at_speed: float) -> void:
		model = FlightModel.new(at, yaw, 0.0, at_speed)
		hull = Rules.num("player_kite.hull")
		shots = _spring
		position = at
		basis = model.basis

	func tick(delta: float) -> void:
		asked = (pilot.call(&"think", self, delta) as KiteInput).clamped()
		model.step(asked, Air.sample(model.position), delta)
		position = model.position
		basis = model.basis
		if FlightModel.STALLED in model.happened:
			stalls += 1
		shots = minf(shots + clampf((model.speed - _wind.x) / _wind.y, 0.0, _wind.z) * delta, _spring)


## A simulated player. `plan`: what he does between attacks. `slips`, `dives`: his answer to the pennant.
class Person:
	extends RefCounted
	var plan := WAIT
	## After so many attacks he changes to this plan.
	var next_plan := &""
	var change_after := 0
	var slips := true
	var dives := false
	var rival: Rival
	var chance := RandomNumberGenerator.new()
	var skill: Dictionary
	## Lets the nose down and turns softly when he gets slow, as whoever feels the kite getting weak does. Off, a
	## long hard turn after somebody ends at 16 m/s and never stops. Flight 18 asks for it; the others were measured without.
	var keeps_speed := false
	## The whistle is for somebody else: he goes on chasing and shooting. Flight 20.
	var bystander := false
	## Set to a time after the pennant to slip exactly then.
	var slip_at := -1.0

	var _time := 0.0
	var _attack := -INF
	var _notices := 0.0
	var _seen := false
	var _count := 0
	var _answered := false
	var _side := 1.0
	var _calm := 0.0
	var _coming_down := false
	var _late := 0.0
	var _slow := false
	var _wander := Vector2.ZERO
	var _past: PackedVector3Array = []
	var _past_velocity: PackedVector3Array = []

	func think(kite: Node3D, delta: float) -> KiteInput:
		_time += delta
		var model: FlightModel = kite.get(&"model")
		var his: Node3D = rival._kite
		var asked := KiteInput.new()
		if his == null:
			return asked
		var ahead := -kite.basis.z
		var off := his.position - kite.position
		var in_view := rad_to_deg(ahead.angle_to(off)) < 55.0
		_past.append(his.position)
		_past_velocity.append(his.get(&"velocity"))
		_late += ((skill["lag"] if in_view else skill["lag"] + 0.35) - _late) * delta / 0.2
		var back := maxi(0, _past.size() - 1 - roundi(_late / delta))
		var old := _past_velocity[back]
		var there: Vector3 = _past[back] + old * _late * 0.7
		_wander += _wander * (-delta / 0.4) + Vector2(chance.randfn(), chance.randfn()) * skill["wander"] * sqrt(2.0 * delta / 0.4)

		if rival._warned_at != _attack and rival.state == Rival.WARN and not bystander:
			_attack = rival._warned_at
			_answered = false
			_count += 1
			_side = -_side
			_seen = chance.randf() > skill["miss"] or slip_at >= 0.0
			_notices = _time + (slip_at if slip_at >= 0.0 else maxf(0.25, chance.randfn(skill["react"], skill["spread"])))
		var under_fire := rival.state in Rival.ATTACKING and not bystander
		if next_plan != &"" and _count >= change_after and rival.state in Rival.REPOSITIONING:
			plan = next_plan
			dives = plan in [CLIMB, WARM]
			next_plan = &""
		if rival.state in [Rival.WARN, Rival.VOLLEY] and not bystander and _seen and not _answered and _time >= _notices:
			_answered = true
			if slips:
				asked.slip = Vector2(_side, 0.0)

		var passed := off.dot(ahead) > 0.0
		var distance := there.distance_to(kite.position)
		var lead: float = distance / Rules.num("player_arms.bolt_speed") * float(skill["lead"])
		var target: Vector3 = (there + old * lead - kite.position).normalized()
		var right := Vector3.UP.cross(-ahead).normalized()
		var shaken: Vector3 = (target + right * deg_to_rad(_wander.x) + ahead.cross(-right) * deg_to_rad(_wander.y)).normalized()
		var calm := rival.state in Rival.REPOSITIONING
		_calm = _calm + delta if calm else 0.0
		if kite.position.y - his.position.y > 80.0:
			_coming_down = true
		elif kite.position.y - his.position.y < 10.0 and distance > 150.0:
			_coming_down = false
		var climbs := plan == FROM_ABOVE and not _coming_down
		var chases := rival.state == Rival.LEAVE or rival.state == Rival.PASS and (passed or rival.head_on) \
				or plan in [CHASE, FROM_ABOVE] and (not under_fire or rival.head_on and rival.state != Rival.PASS)
		chases = chases or bystander
		var wish: Vector3 = Rival._pitched(ahead, 0.0)
		var gain := 1.5
		if climbs and (distance > 130.0 or not chases):
			wish = Rival._pitched(shaken, 8.0 if model.speed > 26.0 else (5.0 if model.speed > 22.0 else -3.0))
		elif chases:
			wish = shaken
			gain = skill["gain"]
			if plan == CHASE and calm and distance > 150.0 and model.speed < skill["cruise"] and wish.y > 0.03:
				wish = Rival._pitched(wish, 2.0)
		else:
			wish = (wish + right * deg_to_rad(_wander.x * 0.4) + Vector3.UP * deg_to_rad(_wander.y * 0.4)).normalized()
			if plan == CLIMB and calm and kite.position.y < 290.0:
				wish = Rival._pitched(wish, 12.0 if model.speed > 23.0 else (8.0 if model.speed > 20.0 else 2.0))
			if plan == WARM and rival.state in [Rival.GAIN, Rival.WAIT] and kite.position.y < 400.0:
				var off_middle := Vector3(WarmSky.MIDDLE.x - kite.position.x, 0.0, WarmSky.MIDDLE.z - kite.position.z)
				var away := maxf(off_middle.length(), 1.0)
				var inwards := asin(35.0 / away) if away > 35.0 else PI / 2.0 + (35.0 - away) / 35.0
				wish = Rival._pitched((off_middle / away).rotated(Vector3.UP, inwards), 0.0 if model.speed > 22.0 else -6.0)
				gain = 3.0
			if dives and _answered and under_fire and not passed and not rival.head_on and kite.position.y > 60.0 \
					and model.speed < FAST_ENOUGH:
				wish = Rival._pitched(wish, -35.0)
				gain = 4.0
		if wish.y > 0.0 and model.speed < (skill["spend"] if rival.state == Rival.LEAVE else skill["nose"]):
			wish = Rival._pitched(wish, -12.0)
		if kite.position.y < 40.0 and wish.y < 0.0:
			wish = Rival._pitched(wish, 3.0)
		var turn := Vector2(ahead.x, ahead.z).angle_to(Vector2(wish.x, wish.z))
		asked.steer = Vector2(turn * maxf(cos(model.pitch), 0.3), asin(clampf(wish.y, -1.0, 1.0)) - model.pitch) * gain / model.turn_rate(model.speed)
		if keeps_speed:
			_ease(model, asked)
		if plan == HOLDS_UP:
			var to_him := Vector2(ahead.x, ahead.z).angle_to(Vector2(shaken.x, shaken.z))
			asked.steer = Vector2(clampf(to_him * float(skill["gain"]) / model.turn_rate(model.speed), -1.0, 1.0), 1.0)
			chases = true
		asked.fire = chases and not model.stalled and in_view and distance < 220.0 and rad_to_deg(ahead.angle_to(target)) < skill["cone"]
		return asked

	func _ease(model: FlightModel, asked: KiteInput) -> void:
		_slow = model.speed < (28.0 if _slow else 23.0)
		if _slow:
			asked.steer = Vector2(clampf(asked.steer.x, -0.5, 0.5), clampf((deg_to_rad(-10.0 if model.position.y > 180.0 else 0.0) - model.pitch) * 4.0, -1.0, 1.0))


var time := 0.0
var you := PaperKite.new()
var him := PaperKite.new()
var person := Person.new()
var rival: Rival
var attacks: Array[float] = []
var head_on := 0
## Seconds from the pennant to the first bolt that hit, the least of all.
var first_hit := INF
var lost: Array[float] = []
var dealt: Array[float] = []
## The longest time without a pennant.
var quiet := 0.0
## The player fell into the cloud sea.
var sank := false
var states: Dictionary = {}
var trouble: Array[String] = []
## Seconds of each opening, whole ones only.
var openings: Array[float] = []
var _open_for := 0.0

var _bolts: Array[Dictionary] = []
var _damage := Rules.num("player_arms.bolt_damage")
var _force := Vector2(Rules.num("player_arms.force_low"), Rules.num("player_arms.force_high"))
var _open_times := Rules.num("player_arms.open_multiplier")
var _level := Rules.num("flight.level_speed")
var _bolt_speed := Rules.num("player_arms.bolt_speed")
var _bolt_life := Rules.num("player_arms.bolt_life")
var _gap := Rules.num("player_arms.shot_gap")
var _your_radius := Rules.num("first_rival.hit_radius_on_you")
var _his_radius := Rules.num("player_arms.hit_radius_on_rival")


func _init(who: String, plan: StringName, slips: bool, seed_value: int, pilot: Rival = null) -> void:
	person.skill = PEOPLE[who]
	person.plan = plan
	person.slips = slips
	person.dives = plan in [CLIMB, WARM]
	person.chance.seed = hash("person %d" % seed_value)
	rival = pilot if pilot != null else Rival.new()
	rival.chance = RandomNumberGenerator.new()
	rival.chance.seed = hash("rival %d" % seed_value)
	rival.target = you
	if pilot == null:
		rival.introduces_himself = false
	person.rival = rival
	you.pilot = person
	him.pilot = rival
	you.put(Vector3(0.0, 150.0, 0.0), 0.0, _level)
	him.put(Vector3(40.0, 230.0, -120.0), 0.0, _level)
	rival.state_changed.connect(_on_state)


func done() -> void:
	rival.state_changed.disconnect(_on_state)
	person.rival = null
	rival.target = null
	you.free()
	him.free()


## One tick, in the order of the game: you, he, bolts.
func tick() -> void:
	you.tick(DT)
	if you.asked.fire:
		_shoot(you, -you.basis.z)
	him.tick(DT)
	states[rival.state] = states.get(rival.state, 0.0) + DT
	if him.asked.fire:
		_shoot(him, rival.bolt_direction())
		if rival.state != Rival.VOLLEY and rival.state != Rival.PASS:
			trouble.append("a bolt left in %s" % rival.state)
	_fly_bolts()
	if rival.open:
		_open_for += DT
	elif _open_for > 0.0:
		openings.append(_open_for)
		_open_for = 0.0
	time += DT
	quiet = maxf(quiet, time - (attacks[-1] if not attacks.is_empty() else 0.0))
	if you.position.y < -Rules.num("later.cloud_sea_lost_depth"):
		you.hull = 0.0
		sank = true


func fight(most := 240.0) -> void:
	while time < most and you.hull > 0.0 and him.hull > 0.0:
		tick()


## Only the first attack, until its opening is over.
func one_attack() -> void:
	while time < 60.0 and (attacks.is_empty() or rival.state in Rival.ATTACKING or rival.state == Rival.LEAVE or rival.state == Rival.WARN):
		him.hull = maxf(him.hull, 1000.0)
		tick()


func won() -> bool:
	return him.hull <= 0.0


func _on_state(_from: StringName, to: StringName, _why: String) -> void:
	if to == Rival.WARN:
		attacks.append(time)
		lost.append(0.0)
		dealt.append(0.0)
		head_on += int(rival.head_on)


func _shoot(kite: PaperKite, way: Vector3) -> void:
	if time < kite.next_shot - 0.001 or kite.shots < 1.0:
		if kite == him:
			trouble.append("he asked for a bolt he did not have")
		return
	kite.next_shot = time + _gap
	kite.shots -= 1.0
	_bolts.append({"at": kite.position, "way": way, "by": kite, "born": time, "speed": kite.speed})


func _fly_bolts() -> void:
	var left: Array[Dictionary] = []
	for bolt: Dictionary in _bolts:
		var from: Vector3 = bolt["at"]
		bolt["at"] = from + bolt["way"] * _bolt_speed * DT
		var mine: bool = bolt["by"] == you
		var mark := him if mine else you
		var radius := _his_radius if mine else _your_radius
		if Geometry3D.get_closest_point_to_segment(mark.position, from, bolt["at"]).distance_to(mark.position) < radius:
			if mine:
				var hurt: float = _damage * clampf(bolt["speed"] / _level, _force.x, _force.y) * (_open_times if rival.open else 1.0)
				if rival.has_method(&"before_hit"):
					rival.call(&"before_hit", hurt)
				him.hull = maxf(him.hull - hurt, minf(him.hull, rival.hull_floor))
				if not dealt.is_empty():
					dealt[-1] += hurt
				rival.struck_from(you.position)
			else:
				you.hull -= rival.bolt_damage()
				lost[-1] += rival.bolt_damage()
				first_hit = minf(first_hit, time - attacks[-1])
				rival.bolt_landed()
		elif time - bolt["born"] < _bolt_life:
			left.append(bolt)
	_bolts = left
