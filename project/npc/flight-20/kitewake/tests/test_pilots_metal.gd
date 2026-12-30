extends RefCounted
## Raiders who ignore you, after somebody who notices nothing: flight 20. Ilka is `guarded`, the raiders `ignores_you`.
## The wave trial flies when asked, KITEWAKE_WHO="perfect,clumsy,beginner,expert,asleep" and KITEWAKE_FIGHTS, 20 for a table.
## Simulated people, npc's guesses.

const Duel := preload("res://tests/pilots_duel.gd")
const HIGH := 1500.0
## s, then a wave counts as not over.
const MOST := 150.0
## The third version of flight 20, tried here alone until it holds.
const AHEAD := {&"warning_time": 4.0, &"attack_distance_max": 312.0, &"metal_gains": 58.0, &"ahead_speed": 36.0, &"ahead_below": 15.0, &"dive_speed": 36.0}
const AHEAD_FROM := 450.0
const AHEAD_LOW := 40.0
const WAVE := 4
const VOLLEYS := 3
## Where the defender keeps, in m ahead of her.
const PLACES: Array[float] = [80.0, 0.0, -80.0]


class Straight:
	extends RefCounted

	func think(kite: Node3D, _delta: float) -> KiteInput:
		return Steering.ask(kite, Vector3.ZERO)


## Flies straight on and can be hit, for the aim check.
class Mark:
	extends Straight

	func bolt_damage() -> float:
		return 0.0


## The defender of project/kitewake/design/flight-20.md: near her and a little above. At the whistle, after his own delay, he
## turns to the raider with his nose a little down and shoots at where the raider will be. "perfect" has no delay and no
## error, and shoots only what passes within 3 m of him by his reckoning; people shoot within their cone.
class Defender:
	extends RefCounted
	const PERFECT := {"react": 0.0, "spread": 0.0, "miss": 0.0, "lag": 0.0, "gain": 8.0, "wander": 0.0, "lead": 1.0, "cone": 0.0}
	const ATTACK: Array[StringName] = [Rival.WARN]
	## m ahead of her where he keeps.
	var place := 0.0
	## m by which a bolt may miss for him to shoot, by his own reckoning.
	const SURE := 3.0
	var skill: Dictionary
	var chance := RandomNumberGenerator.new()
	var raiders: Array[Raider] = []
	var ilka: Node3D
	var doing := ""
	## m by which a bolt that leaves now would miss him, INF out of reach. Without anybody's errors.
	var misses := INF
	var bolt_speed := Rules.num("player_arms.bolt_speed")
	var reach := Rules.num("player_arms.bolt_life")
	var _time := 0.0
	var _heard := -INF
	var _late := 0.0
	var _side := 1.0
	var _wander := Vector2.ZERO
	var _past: PackedVector3Array = []
	var _past_velocity: PackedVector3Array = []
	var _last_aim := Vector3.ZERO
	## Above her, where he wants to be. "holder" is a beginner who only holds the height that a dive has left him.
	var _height := 35.0
	var climbs := true
	var _over := -INF
	var _begins := 0.0

	func _init(who: String) -> void:
		climbs = who != "holder"
		who = "beginner" if who == "holder" else who
		skill = Duel.PEOPLE.get(who, PERFECT)

	func think(kite: Node3D, delta: float) -> KiteInput:
		_time += delta
		var his: Raider = null
		for one in raiders:
			if is_instance_valid(one._kite) and one.state in ATTACK:
				his = one
		_wander += _wander * (-delta / 0.4) + Vector2(chance.randfn(), chance.randfn()) * float(skill["wander"]) * sqrt(2.0 * delta / 0.4)
		if his == null:
			if _heard > 0.0:
				_over = _time
				_begins = maxf(chance.randfn(skill["react"], skill["spread"]), 0.0)
			_heard = -INF
			misses = INF
			doing = "near her"
			return _keep_near(kite)
		if _heard < 0.0:
			_heard = _time
			_late = maxf(chance.randfn(skill["react"], skill["spread"]), 0.0)
			# Whoever misses the whistle hears it a second later.
			_late += 1.0 if chance.randf() < skill["miss"] else 0.0
			forget()
		var asked := at_him(kite, his._kite, delta)
		if _time - _heard < _late:
			doing = "has not noticed"
			return _keep_near(kite)
		doing = "at him"
		return asked

	func forget() -> void:
		_past.clear()
		_past_velocity.clear()
		_last_aim = Vector3.ZERO

	func at_him(kite: Node3D, him: Node3D, delta: float) -> KiteInput:
		var model: FlightModel = kite.get(&"model")
		var ahead := -kite.basis.z
		var velocity: Vector3 = him.get(&"velocity")
		misses = _miss(kite.position, ahead, him.position, velocity)
		_past.append(him.position)
		_past_velocity.append(velocity)
		var lag: float = skill["lag"]
		if lag > 0.0 and rad_to_deg(ahead.angle_to(him.position - kite.position)) > 55.0:
			lag += 0.35
		var back := maxi(0, _past.size() - 1 - roundi(lag / delta))
		var seen := _past[back] + _past_velocity[back] * lag * 0.7
		var aim := (seen + _past_velocity[back] * _bolt_time(kite.position, seen, _past_velocity[back]) * float(skill["lead"]) - kite.position).normalized()
		var right := ahead.cross(Vector3.UP).normalized()
		var wish := (aim + right * deg_to_rad(_wander.x) + right.cross(ahead) * deg_to_rad(_wander.y)).normalized()
		var narrow := maxf(cos(model.pitch), 0.3)
		var turn := Vector2(ahead.x, ahead.z).angle_to(Vector2(wish.x, wish.z))
		var rise := asin(clampf(wish.y, -1.0, 1.0))
		var rate := Vector2(turn * narrow, 0.0) * float(skill["gain"])
		if absf(turn) > deg_to_rad(25.0):
			# In the turn the nose goes a little down, more the slower he is.
			rise = minf(rise, deg_to_rad(-clampf((30.0 - model.speed) * 3.0, 0.0, 20.0)))
		elif model.speed < 20.0:
			rise = minf(rise, 0.0)
		elif skill["wander"] == 0.0 and _last_aim != Vector3.ZERO:
			# He goes along with the raider and does not lag behind him.
			rate.x += Vector2(_last_aim.x, _last_aim.z).angle_to(Vector2(aim.x, aim.z)) / delta * narrow
			rate.y += (asin(clampf(aim.y, -1.0, 1.0)) - asin(clampf(_last_aim.y, -1.0, 1.0))) / delta
		_last_aim = aim
		rate.y += (rise - model.pitch) * float(skill["gain"])
		var asked := KiteInput.new()
		asked.steer = (rate / model.turn_rate(model.speed)).clamp(-Vector2.ONE, Vector2.ONE)
		if skill["wander"] == 0.0:
			asked.fire = misses < SURE
		else:
			asked.fire = seen.distance_to(kite.position) < 220.0 and rad_to_deg(ahead.angle_to(aim)) < float(skill["cone"])
		return asked

	## s until a bolt from here meets somebody who flies on like this.
	func _bolt_time(from: Vector3, at: Vector3, velocity: Vector3) -> float:
		var time := 0.0
		for i in 5:
			time = (at + velocity * time - from).length() / bolt_speed
		return time

	func _miss(from: Vector3, way: Vector3, at: Vector3, velocity: Vector3) -> float:
		var off := at - from
		var closing := velocity - way * bolt_speed
		var when := -off.dot(closing) / closing.length_squared()
		return (off + closing * when).length() if when > 0.0 and when < reach else INF

	## Straight on with her. Below his height he climbs with the nose up at 20 to 22 m/s, and spare speed becomes height
	## too; at his height he keeps his place. People begin late, and their nose and way are as unsteady as their aim.
	func _keep_near(kite: Node3D) -> KiteInput:
		var speed := float(kite.get(&"speed"))
		var hers: Vector3 = ilka.get(&"velocity")
		var along := Vector3(hers.x, 0.0, hers.z).normalized()
		var across := along.cross(Vector3.UP)
		var off := kite.position - ilka.position
		var way := along * 80.0 - across * clampf(off.dot(across), -60.0, 60.0)
		var ahead := -kite.basis.z
		var turn := rad_to_deg(Vector2(ahead.x, ahead.z).angle_to(Vector2(way.x, way.z))) + _wander.x
		var nose := clampf((_height - off.y) * 0.8, -10.0, 8.0)
		var spread := clampf((speed - clampf(22.0 + (place - off.dot(along)) * 0.2, 20.0, 30.0)) * 0.5, 0.0, 1.0)
		if not climbs:
			_height = minf(_height, off.y) if _time - _over < 0.5 else _height
		if climbs and off.y < _height - 4.0:
			spread = 0.0
			nose = clampf(8.5 + (speed - 21.0) * 3.0, -8.0, 25.0) if _time - _over > _begins else 0.0
		return Steering.ask(kite, Vector3(turn / 28.0, nose + _wander.y, spread))


## The defender's aim alone, before any fight: somebody flies straight on 60 m ahead, level, then sinking and across.
func test_aim(t: Check) -> void:
	for how: Array in [["straight ahead", 0.0, 0.0], ["40 degrees across", 40.0, 0.0], ["his nose 20 degrees off", 0.0, 20.0]]:
		Game.start_flight("first_flight", 1)
		var world := Game.world
		var defender := Defender.new("perfect")
		var kite := world.add_kite(&"mark", Mark.new(), {"position": [0, HIGH, -60], "yaw": how[1], "speed": 32})
		var aiming := Aiming.new()
		aiming.defender = defender
		aiming.him = kite
		world.player.pilot = aiming
		world.put(world.player, {"position": [0, HIGH, 0], "yaw": how[2], "speed": 32})
		var count := {"fired": 0, "hits": 0}
		var fired := func(by: Node3D, _at: Vector3, _way: Vector3) -> void: count["fired"] += int(by == world.player)
		var hit := func(_mark: Node3D, by: Node3D, _damage: float, _at: Vector3) -> void: count["hits"] += int(by == world.player)
		Events.bolt_fired.connect(fired)
		Events.bolt_hit.connect(hit)
		for i in 60 * 5:
			kite.set(&"hull", 1000.0)
			await t.tree.physics_frame
		aiming.him = null
		await t.ticks(60 * 2)
		Events.bolt_fired.disconnect(fired)
		Events.bolt_hit.disconnect(hit)
		print("METAL AIM %s: %d bolts, %d hit" % [how[0], count["fired"], count["hits"]])
		t.ok(count["fired"] >= 5 and count["hits"] >= 0.9 * count["fired"], "%s: %d of %d bolts hit" % [how[0], count["hits"], count["fired"]])
		Game.to_title()


class Aiming:
	extends RefCounted
	var defender: Defender
	var him: Node3D

	func think(kite: Node3D, delta: float) -> KiteInput:
		return defender.at_him(kite, him, delta) if him != null else KiteInput.new()


## Nobody helps her: each volley that hits costs a quarter, she falls at the fourth, and nobody ever fights the player.
func test_she_falls_at_the_fourth(t: Check) -> void:
	var seen := {"left": [], "at_you": 0, "hits": 0}
	var warned := func(_kite: Node3D, whom: Node3D) -> void: seen["at_you"] += int(whom == Game.world.player)
	Events.attack_warned.connect(warned)
	var world := _world(Straight.new())
	var ilka: Guarded = world["ilka"]
	ilka.volley_hit.connect(func(count: int) -> void: seen["hits"] = count)
	var kite: Node3D = world["kite"]
	_wave(kite)
	var before := 0
	for i in 60 * 240:
		await t.tree.physics_frame
		if seen["hits"] > before and i % 60 == 0:
			before = seen["hits"]
			seen["left"].append(roundi(float(kite.get(&"hull"))))
		if kite.get(&"fallen") == true:
			break
	Events.attack_warned.disconnect(warned)
	t.ok(kite.get(&"fallen") == true, "she falls when nobody helps her")
	t.equal(seen["hits"], 4, "at the fourth volley")
	t.equal(seen["left"].slice(0, 3), [90, 60, 30], "a quarter each")
	t.equal(seen["at_you"], 0, "nobody whistles at the player")
	Game.to_title()


func test_raider_after_metal(t: Check) -> void:
	var world := _world(Straight.new())
	var raider := _wave(world["kite"])[0]
	await t.ticks(2)
	t.near(float(raider._kite.get(&"hull")), Rules.num("fight.metal_raider_hull"), 0.01, "his own hull")
	Game.world.remove_kite(world["kite"])
	await t.ticks(60 * 20)
	t.ok(raider.target == null and raider.state not in Rival.ATTACKING, "she is gone, and he leaves you in peace")
	Game.to_title()


## One hit while he dives, and he is gone for good.
func test_flies_home(t: Check) -> void:
	var world := _world(Straight.new())
	var raider := _wave(world["kite"], 0, 1)[0]
	for i in 60 * 60:
		await t.tree.physics_frame
		if raider.state == Rival.WARN:
			break
	t.equal(raider.state, Rival.WARN, "he whistles")
	var gone := [0]
	raider.flew_home.connect(func() -> void: gone[0] += 1)
	Events.bolt_hit.emit(raider._kite, Game.world.player, 7.0, raider._kite.position)
	t.equal(raider.state, Raider.HOME, "one hit sends him home")
	t.equal(gone[0], 1, "and he says so")
	var far := raider._kite.position.distance_to(world["kite"].position)
	await t.ticks(60 * 15)
	t.equal(raider.state, Raider.HOME, "for good")
	t.ok(raider._kite.position.distance_to(world["kite"].position) > far + 200.0, "away from her")
	t.equal(world["ilka"].volleys, 0, "no volley came")
	Game.to_title()


func test_waves(t: Check) -> void:
	var people := OS.get_environment("KITEWAKE_WHO").split(",", false)
	if people.is_empty():
		t.ok(true, "only when asked")
		return
	var fights := maxi(int(OS.get_environment("KITEWAKE_FIGHTS")), 1)
	for who: String in people:
		var clean := 0
		var home := 0
		var times: Array[int] = []
		var lost: Array = []
		var all := [0, 0]
		var up: Array = []
		for number in fights:
			var how := await _fight(who, number)
			clean += int(how["home"] and how["lost"].is_empty())
			home += int(how["home"])
			times.append(how["time"])
			lost.append_array(how["lost"])
			all[0] += how["stopped"]
			all[1] += how["attacks"]
			up.append_array(how["up"])
			print("METAL FIGHT %s %d, %.0f m ahead of her: %s after %d s, lost [wave, s] %s, waves %s s, stopped %d of %d" % [who, number + 1, PLACES[number % 3], "home" if how["home"] else "not home", how["time"], how["lost"], how["waves"], how["stopped"], how["attacks"]])
		times.sort()
		up.sort()
		print("METAL %s: height at the whistle median %d, lowest %d; home without losing a wave %d, home within 6 minutes %d of %d, median %d s, attacks stopped %d of %d, lost %s" % [who, up[up.size() / 2], up[0], clean, home, fights, times[times.size() / 2], all[0], all[1], lost])
	t.ok(true, "flown")


## Three waves, a lost one again from its beginning, at most six minutes. Nobody there: until she falls.
func _fight(who: String, number: int) -> Dictionary:
	var how := {"home": false, "time": 0, "lost": [], "waves": [], "attacks": 0, "stopped": 0, "up": []}
	var trace := OS.has_environment("KITEWAKE_TRACE")
	var defender := Defender.new(who)
	defender.chance.seed = hash("metal %s %d" % [who, number])
	defender.place = PLACES[number % 3]
	var dice := RandomNumberGenerator.new()
	dice.seed = hash("start %d" % number)
	var count := {"fired": 0}
	var fired := func(by: Node3D, _at: Vector3, _way: Vector3) -> void: count["fired"] += int(by == Game.world.player)
	Events.bolt_fired.connect(fired)
	var tree: SceneTree = Engine.get_main_loop()
	var seconds := 0.0
	var wave := 0
	var world := {}
	while wave < 3 and seconds < 360.0:
		if world.is_empty():
			world = _world(Straight.new() if who == "asleep" else defender)
			(world["ilka"] as Guarded).volleys_most = VOLLEYS
			_leg(world, 0.0)
			var she: Node3D = world["kite"]
			defender._height = 35.0
			Game.world.put(Game.world.player, {"position": [she.position.x + dice.randf_range(-20.0, 20.0), she.position.y + 35.0, she.position.z - defender.place], "yaw": 0, "speed": 30})
		var ilka: Guarded = world["ilka"]
		var kite: Node3D = world["kite"]
		var me: Node3D = Game.world.player
		defender.ilka = kite
		ilka.mend()
		var raiders: Array[Raider] = []
		defender.raiders = raiders
		var next := 0.0
		var side := 1.0 if dice.randf() < 0.5 else -1.0
		var now: Dictionary = {}
		var ticks := 0
		while kite.get(&"fallen") != true and ticks < 60 * MOST:
			if raiders.size() < WAVE and ticks >= next * 60.0:
				raiders.append(_from_ahead(kite, "%d_%d" % [wave, raiders.size()], side * dice.randf_range(0.0, 20.0)))
				side = -side
				next += dice.randf_range(12.0, 15.0)
			elif raiders.size() == WAVE and raiders.all(func(one: Raider) -> bool: return one.state in [Rival.FALL, Raider.HOME]):
				break
			await tree.physics_frame
			ticks += 1
			for one in raiders:
				if one.state == Rival.WARN and now.is_empty():
					var off := me.position - kite.position
					now = {"by": one, "at": ticks, "could": -1.0, "along": off.dot(-kite.basis.z), "up": off.y, "speed": float(me.get(&"speed")), "fired": count["fired"], "volleys": ilka.volleys,
							"far": one._kite.position.distance_to(me.position), "nose": rad_to_deg((-me.basis.z).angle_to(one._kite.position - me.position))}
			if not now.is_empty():
				var his: Raider = now["by"]
				if now["could"] < 0.0 and his.state == Rival.WARN and defender.misses < Defender.SURE:
					now["could"] = (ticks - now["at"]) / 60.0
				if his.state in [Raider.HOME, Rival.FALL] or kite.get(&"fallen") == true:
					var stopped: bool = his._bolts == 0
					how["attacks"] += 1
					how["up"].append(roundi(now["up"]))
					how["stopped"] += int(stopped)
					print("METAL ATTACK %s %d wave %d: he is %.0f m ahead of her, %.0f above, %.0f m/s, raider %.0f m away, %.0f degrees off his nose; %s; bolts %d; %s, volleys that hit her %d" % [who, number + 1, wave + 1, now["along"], now["up"], now["speed"], now["far"], now["nose"],
							"could hit %.1f s before the first bolt" % (his.warning_seconds() - now["could"]) if now["could"] >= 0.0 else "could never hit", count["fired"] - now["fired"], "stopped" if stopped else "NOT stopped", ilka.volleys - now["volleys"]])
					now = {}
			if trace and ticks % 30 == 0:
				print("NOTE w%d %5.1f %s, %.0f m ahead of her, up %.0f, %.0f m/s, shots %.0f; %s; volleys %d" % [wave + 1, ticks / 60.0, defender.doing, (me.position - kite.position).dot(-kite.basis.z), me.position.y - kite.position.y, me.get(&"speed"), me.get(&"shots"),
						raiders.filter(func(one: Raider) -> bool: return one.state not in [Rival.FALL, Raider.HOME]).map(func(one: Raider) -> String: return "%s %.0f m, nose %.0f, up %.0f, %.0f from her, %.0f m/s" % [one.state, one._kite.position.distance_to(me.position), rad_to_deg((-me.basis.z).angle_to(one._kite.position - me.position)), one._kite.position.y - me.position.y, one._kite.position.distance_to(kite.position), one._kite.get(&"speed")]), ilka.volleys])
		seconds += ticks / 60.0
		if kite.get(&"fallen") == true or ticks >= 60 * MOST:
			how["lost"].append([wave + 1, roundi(ticks / 60.0)])
			Game.to_title()
			world = {}
			if who == "asleep":
				break
			continue
		how["waves"].append(roundi(ticks / 60.0))
		wave += 1
		defender.raiders = []
		if wave < 3:
			# A wide bend between two waves, then straight on again.
			_leg(world, 90.0 if dice.randf() < 0.5 else -90.0)
			for i in 60 * 25:
				await tree.physics_frame
			seconds += 25.0
		for one in raiders:
			if is_instance_valid(one._kite):
				Game.world.remove_kite(one._kite)
	Events.bolt_fired.disconnect(fired)
	how["home"] = wave >= 3 and seconds <= 360.0
	how["time"] = roundi(seconds)
	Game.to_title()
	return how


## Her way from here: a bend of so many degrees with a radius of 330 m, about 23 s, then straight on.
func _leg(world: Dictionary, bend: float) -> void:
	var ilka: Guarded = world["ilka"]
	var kite: Node3D = world["kite"]
	var way := -kite.basis.z
	way = Vector3(way.x, 0.0, way.z).normalized()
	var at := Vector3(kite.position.x, HIGH, kite.position.z)
	var path := PackedVector3Array()
	for i in 9 if bend != 0.0 else 0:
		way = way.rotated(Vector3.UP, deg_to_rad(bend / 9.0))
		at += way * 330.0 * absf(deg_to_rad(bend / 9.0))
		path.append(at)
	for i in 8:
		at += way * 400.0
		path.append(at)
	ilka.path.assign(Array(path))
	ilka._next = 0


func _from_ahead(ilka: Node3D, named: String, aside: float) -> Raider:
	var raider := Raider.new()
	raider.setup({"bird": "gannet", "target": "ilka", "ignores_you": true, "from_ahead": true, "busy_is_open": true})
	for key: StringName in AHEAD:
		raider._known[key] = AHEAD[key]
	var hers: Vector3 = ilka.get(&"velocity")
	var way := Vector3(hers.x, 0.0, hers.z).normalized().rotated(Vector3.UP, deg_to_rad(aside)) * AHEAD_FROM
	var at := ilka.position + way + Vector3.DOWN * AHEAD_LOW
	raider._kite = Game.world.add_kite(StringName("metal_%s" % named), raider, {"position": [at.x, at.y, at.z], "yaw": rad_to_deg(atan2(way.x, way.z)), "speed": AHEAD[&"ahead_speed"]})
	return raider


## From ahead: he shoots once and is gone; hit before his first bolt he never shoots.
func test_from_ahead(t: Check) -> void:
	for hit: bool in [false, true]:
		var world := _world(Straight.new())
		var ilka: Guarded = world["ilka"]
		ilka.volleys_most = VOLLEYS
		_leg(world, 0.0)
		var raider := _from_ahead(world["kite"], "one", 15.0)
		var from := 0.0
		var since := 0
		for i in 60 * 30:
			await t.tree.physics_frame
			if raider.state == Rival.WARN and from == 0.0:
				from = raider._distance
				since = i
				if hit:
					Events.bolt_hit.emit(raider._kite, Game.world.player, 7.0, raider._kite.position)
			if raider.state == Rival.VOLLEY and since > 0:
				t.near((i - since) / 60.0, 4.0, 0.1, "s from whistle to volley")
				t.near(raider._distance, 80.0, 25.0, "m, there he shoots")
				since = 0
			if raider.state == Raider.HOME:
				break
		t.near(from, 310.0, 10.0, "m, there he whistles")
		t.equal(raider.state, Raider.HOME, "he comes only once")
		await t.ticks(60 * 5)
		t.equal(ilka.volleys, 0 if hit else 1, "volleys that hit her")
		t.equal(raider.state, Raider.HOME, "for good")
		Game.to_title()


func _world(pilot: RefCounted) -> Dictionary:
	Game.start_flight("first_flight", 1)
	var world := Game.world
	world.player.pilot = pilot
	world.put(world.player, {"position": [30, HIGH + 50, 200], "yaw": 0, "speed": 32})
	var ilka := Guarded.new()
	# Round and round, far above all rock.
	ilka.setup({"path": [[0, HIGH, -300], [250, HIGH, -550], [500, HIGH, -300], [250, HIGH, 0]], "loop": true})
	return {"ilka": ilka, "kite": world.add_kite(&"ilka", ilka, {"position": [0, HIGH, 0], "yaw": 0, "speed": 24})}


func _wave(ilka: Node3D, wave := 0, many := 2, from := 0.0) -> Array[Raider]:
	var out: Array[Raider] = []
	for i in many:
		var raider := Raider.new()
		raider.setup({"bird": "gannet", "target": "ilka", "ignores_you": true, "busy_is_open": true})
		var way := Vector3.BACK.rotated(Vector3.UP, from + wave * 1.7 + i * 0.5) * 330.0
		var at := ilka.position + way + Vector3.UP * 60.0
		raider._kite = Game.world.add_kite(StringName("metal_%d_%d" % [wave, i]), raider, {"position": [at.x, at.y, at.z], "yaw": rad_to_deg(atan2(way.x, way.z)), "speed": 32})
		out.append(raider)
	return out
