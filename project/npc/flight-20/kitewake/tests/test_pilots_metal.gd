extends RefCounted
## Raiders who ignore you, after somebody who notices nothing: flight 20. Ilka is `guarded`, the raiders `ignores_you`.
## The wave trial flies when asked, KITEWAKE_WHO="perfect,clumsy,beginner,expert,asleep" and KITEWAKE_FIGHTS, 20 for a table.
## Simulated people, npc's guesses.

const Duel := preload("res://tests/pilots_duel.gd")
const HIGH := 1500.0
## s, then a wave counts as not over.
const MOST := 150.0


class Straight:
	extends RefCounted

	func think(kite: Node3D, _delta: float) -> KiteInput:
		return Steering.ask(kite, Vector3.ZERO)


## The good defender of project/kitewake/design/flight-20.md: 200 m behind her and 50 above, in S-bends. When a raider dives he
## flies straight at her beside his line, lets him pass, and shoots him from behind. "perfect" has no delay and no error.
class Defender:
	extends RefCounted
	const PERFECT := {"react": 0.0, "spread": 0.0, "miss": 0.0, "lag": 0.0, "gain": 8.0, "wander": 0.0, "lead": 1.0, "cone": 3.0, "nose": 20.0, "spend": 15.2, "cruise": 31.0}
	## Seconds from being passed to the first bolt.
	const FIRST := {"clumsy": 1.5, "beginner": 1.0, "expert": 0.5, "perfect": 0.0}
	const ATTACK: Array[StringName] = [Rival.DIVE, Rival.WARN, Rival.VOLLEY, Rival.PASS]
	var person := Duel.Person.new()
	var raiders: Array[Raider] = []
	var ilka: Node3D
	var first := 0.0
	var doing := ""
	var _time := 0.0
	var _in_front := 0.0

	func _init(who: String) -> void:
		person.skill = PERFECT if who == "perfect" else Duel.PEOPLE.get(who, PERFECT)
		first = FIRST.get(who, 0.0)
		person.plan = Duel.CHASE
		person.slips = false
		person.keeps_speed = true
		person.bystander = true

	func think(kite: Node3D, delta: float) -> KiteInput:
		_time += delta
		var his: Raider = null
		for one in raiders:
			if is_instance_valid(one._kite) and one.state in ATTACK:
				his = one
		if his == null:
			_in_front = 0.0
			doing = "post"
			return _keep_post(kite)
		if person.rival != his:
			person.rival = his
			person._past.clear()
			person._past_velocity.clear()
		# Always, so that he has seen him coming.
		var asked := person.think(kite, delta)
		if (his._kite.position - kite.position).dot(-kite.basis.z) > 0.0:
			_in_front += delta
			doing = "shoots" if _in_front >= first else "sees him"
			asked.fire = asked.fire and _in_front >= first
			return asked
		_in_front = 0.0
		doing = "lets him pass"
		var line: Vector3 = Rival._flat(ilka.position - his._kite.position)
		var wish := Steering.toward(kite, ilka.position + line.cross(Vector3.UP) * 15.0 + Vector3.UP * 20.0)
		if his.state == Rival.WARN and float(kite.get(&"speed")) < 32.0:
			wish.y = minf(wish.y, -6.0)
		return Steering.ask(kite, wish)

	func _keep_post(kite: Node3D) -> KiteInput:
		var her: Vector3 = Rival._flat(-ilka.basis.z)
		var post := ilka.position - her * 200.0 + Vector3.UP * 50.0
		var off := post - kite.position
		var ahead := -off.dot(her)
		var level := Vector2(off.x, off.z).length()
		if level > 120.0 and ahead < 60.0:
			return Steering.ask(kite, Steering.toward(kite, post + her * 60.0))
		# As much of a bend as he is too fast for her.
		var bend := deg_to_rad(clampf(30.0 + ahead * 0.5, 0.0, 45.0)) * signf(sin(_time * TAU / 8.0))
		var wish := Steering.toward(kite, kite.position + (her * 100.0 + Vector3(off.x, 0.0, off.z) * 0.3).rotated(Vector3.UP, bend) + Vector3.UP * off.y)
		var speed := float(kite.get(&"speed"))
		if speed < 28.0:
			wish.y = minf(wish.y, -4.0)
		wish.z = clampf((speed - 30.0) * 0.4, 0.0, 1.0)
		return Steering.ask(kite, wish)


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
		var attacks := 0
		var stopped := 0
		var lost: Array = []
		for number in fights:
			var how := await _fight(t, who, number + 1)
			clean += int(how["home"] and how["lost"].is_empty())
			home += int(how["home"])
			if how["home"]:
				times.append(how["time"])
			attacks += how["attacks"]
			stopped += how["stopped"]
			lost.append_array(how["lost"])
			print("METAL FIGHT %s %d: %s after %d s, lost [wave, s] %s, waves %s s, attacks %d, stopped before a bolt hit her %d" % [who, number + 1, "home" if how["home"] else "not home", how["time"], how["lost"], how["waves"], how["attacks"], how["stopped"]])
		times.sort()
		print("METAL %s: home without losing a wave %d, home within 6 minutes %d of %d, median %d s, attacks stopped %d of %d, lost %s" % [who, clean, home, fights,
				times[times.size() / 2] if not times.is_empty() else -1, stopped, attacks, lost])
	t.ok(true, "flown")


## All waves, a lost one again from its beginning, at most six minutes. Nobody there: until she falls.
func _fight(t: Check, who: String, number: int) -> Dictionary:
	var how := {"home": false, "time": 0, "lost": [], "waves": [], "attacks": 0, "stopped": 0}
	var trace := OS.has_environment("KITEWAKE_TRACE")
	var defender := Defender.new(who)
	defender.person.chance.seed = hash("metal %s %d" % [who, number])
	var seconds := 0.0
	var wave := 0
	var waves := int(Rules.num("fight.waves"))
	var world := {}
	while wave < waves and seconds < 360.0:
		if world.is_empty():
			world = _world(Straight.new() if who == "asleep" else defender)
		var ilka: Guarded = world["ilka"]
		var kite: Node3D = world["kite"]
		defender.ilka = kite
		ilka.mend()
		var raiders := _wave(kite, wave, int(Rules.num("fight.wave_size" if wave < waves - 1 else "fight.last_wave_size")))
		defender.raiders.assign(raiders)
		var warned := [0]
		for one in raiders:
			one.state_changed.connect(func(_from: StringName, to: StringName, _why: String) -> void: warned[0] += int(to == Rival.WARN))
		var ticks := 0
		while ticks < 60 * MOST and kite.get(&"fallen") != true and raiders.any(func(one: Raider) -> bool: return one.state not in [Rival.FALL, Raider.HOME]):
			await t.tree.physics_frame
			ticks += 1
			if trace and ticks % 30 == 0:
				var you := Game.world.player
				print("NOTE w%d %5.1f %s, %.0f m from her, up %.0f, %.0f m/s, shots %.0f; %s; volleys %d" % [wave + 1, ticks / 60.0, defender.doing, you.position.distance_to(kite.position), you.position.y - kite.position.y, you.get(&"speed"), you.get(&"shots"), raiders.map(func(one: Raider) -> String: return "%s %.0f m, nose %.0f, up %.0f, %.0f from her" % [one.state, one._kite.position.distance_to(you.position), rad_to_deg((-you.basis.z).angle_to(one._kite.position - you.position)), one._kite.position.y - you.position.y, one._kite.position.distance_to(kite.position)] if one.state not in [Rival.FALL, Raider.HOME] else String(one.state)), ilka.volleys])
		seconds += ticks / 60.0
		how["attacks"] += warned[0]
		how["stopped"] += maxi(warned[0] - ilka.volleys, 0)
		if kite.get(&"fallen") == true or ticks >= 60 * MOST:
			how["lost"].append([wave + 1, roundi(ticks / 60.0)])
			Game.to_title()
			world = {}
			if who == "asleep":
				break
			continue
		how["waves"].append(roundi(ticks / 60.0))
		wave += 1
		defender.raiders.clear()
		if wave < waves:
			await t.ticks(60 * int(Rules.num("fight.wave_gap")))
			seconds += Rules.num("fight.wave_gap")
		for one in raiders:
			if is_instance_valid(one._kite):
				Game.world.remove_kite(one._kite)
	how["home"] = wave >= waves and seconds <= 360.0
	how["time"] = roundi(seconds)
	Game.to_title()
	return how


func _world(pilot: RefCounted) -> Dictionary:
	Game.start_flight("first_flight", 1)
	var world := Game.world
	world.player.pilot = pilot
	world.put(world.player, {"position": [30, HIGH + 50, 200], "yaw": 0, "speed": 32})
	var ilka := Guarded.new()
	# Round and round, far above all rock.
	ilka.setup({"path": [[0, HIGH, -300], [250, HIGH, -550], [500, HIGH, -300], [250, HIGH, 0]], "loop": true})
	return {"ilka": ilka, "kite": world.add_kite(&"ilka", ilka, {"position": [0, HIGH, 0], "yaw": 0, "speed": 24})}


func _wave(ilka: Node3D, wave := 0, many := 2) -> Array[Raider]:
	var out: Array[Raider] = []
	for i in many:
		var raider := Raider.new()
		raider.setup({"bird": "gannet", "target": "ilka", "ignores_you": true, "busy_is_open": true})
		var way := Vector3.BACK.rotated(Vector3.UP, wave * 1.7 + i * 0.5) * 330.0
		var at := ilka.position + way + Vector3.UP * 60.0
		raider._kite = Game.world.add_kite(StringName("metal_%d_%d" % [wave, i]), raider, {"position": [at.x, at.y, at.z], "yaw": rad_to_deg(atan2(way.x, way.z)), "speed": 32})
		out.append(raider)
	return out
