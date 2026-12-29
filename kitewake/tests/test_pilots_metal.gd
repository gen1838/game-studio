extends RefCounted
## Raiders who ignore you, after somebody who notices nothing: flight 20. Ilka is `guarded`, the raiders `ignores_you`.
## The wave trial flies when asked, KITEWAKE_WHO="clumsy,beginner,expert,hunts beginner,asleep" and KITEWAKE_FIGHTS, 20 for a table.
## Simulated people, npc's guesses.

const Duel := preload("res://tests/pilots_duel.gd")
const HIGH := 1500.0
## s, then a wave counts as not over.
const MOST := 120.0


class Straight:
	extends RefCounted

	func think(kite: Node3D, _delta: float) -> KiteInput:
		return Steering.ask(kite, Vector3.ZERO)


## "guards": stays above and behind her, where the raiders come from, lets them dive past and shoots them from behind.
## "hunts": flies out at the nearest raider, as in any other fight.
class Defender:
	extends RefCounted
	var person := Duel.Person.new()
	var raiders: Array[Raider] = []
	var ilka: Node3D
	var way := "guards"

	func think(kite: Node3D, delta: float) -> KiteInput:
		var best: Raider = null
		for one in raiders:
			if is_instance_valid(one._kite) and one.state != Rival.FALL and (best == null or _worth(one, kite) < _worth(best, kite)):
				best = one
		if best == null:
			return _keep_post(kite)
		if person.rival != best:
			person.rival = best
			# What he remembers of the other one.
			person._past.clear()
			person._past_velocity.clear()
		var asked := person.think(kite, delta)
		if way == "hunts" or _is_mine(best, kite):
			return asked
		# He saves his shots for whoever is attacking her.
		return _keep_post(kite)

	func _worth(one: Raider, kite: Node3D) -> float:
		return one._kite.position.distance_to(ilka.position) - (1000.0 if one.open and (way == "hunts" or _is_mine(one, kite)) else 0.0)

	## Attacking her, and in front of him.
	func _is_mine(one: Raider, kite: Node3D) -> bool:
		var off := one._kite.position - kite.position
		return one.state in [Rival.DIVE, Rival.WARN, Rival.VOLLEY] and off.length() < 220.0 and rad_to_deg((-kite.basis.z).angle_to(off)) < 75.0

	func _keep_post(kite: Node3D) -> KiteInput:
		var her: Vector3 = Rival._flat(-ilka.basis.z)
		var post := ilka.position - her * 170.0 + Vector3.UP * 45.0
		var ahead := (kite.position - post).dot(her)
		var wish := Steering.toward(kite, post + her * maxf(120.0, ahead + 120.0) if post.distance_to(kite.position) < 90.0 else post)
		wish.z = clampf((float(kite.get(&"speed")) - (22.0 if ahead > 0.0 else 30.0)) * 0.3, 0.0, 1.0)
		return Steering.ask(kite, wish)


## Nobody helps her: each volley that hits costs a third, she falls at the third, and nobody ever fights the player.
func test_she_falls_at_the_third(t: Check) -> void:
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
	t.equal(seen["hits"], 3, "at the third volley")
	t.equal(seen["left"].slice(0, 2), [80, 40], "a third each")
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


func test_waves(t: Check) -> void:
	var people := OS.get_environment("KITEWAKE_WHO").split(",", false)
	if people.is_empty():
		t.ok(true, "only when asked")
		return
	var fights := maxi(int(OS.get_environment("KITEWAKE_FIGHTS")), 1)
	for who: String in people:
		var saved := 0
		var lost_at: Array[int] = []
		var times: Array[int] = []
		var hits: Array[int] = []
		var off := 0
		for number in fights:
			var how := await _fight(t, who, number + 1)
			saved += int(how["saved"])
			if not how["saved"]:
				lost_at.append(how["wave"])
			times.append_array(how["times"])
			hits.append_array(how["hits"])
			off += how["driven_off"]
			print("METAL FIGHT %s %d: %s, wave %d, seconds a wave %s, volleys that hit her in each %s, driven off %d" % [who, number + 1, "saved" if how["saved"] else "lost", how["wave"], how["times"], how["hits"], how["driven_off"]])
		times.sort()
		print("METAL %s: saved her in %d of %d, lost in waves %s, median wave %d s, longest %d s, volleys that hit her a wave %.1f, driven off %d" % [who, saved, fights, lost_at,
				times[times.size() / 2] if not times.is_empty() else -1, times.max() if not times.is_empty() else -1, hits.reduce(func(a: int, b: int) -> int: return a + b, 0) / maxf(hits.size(), 1.0), off])
	t.ok(true, "flown")


func _fight(t: Check, who: String, number: int) -> Dictionary:
	var how := {"saved": false, "wave": 1, "times": [], "hits": [], "driven_off": 0}
	var defender := Defender.new()
	var world := _world(Straight.new() if who == "asleep" else defender)
	var ilka: Guarded = world["ilka"]
	var kite: Node3D = world["kite"]
	defender.ilka = kite
	defender.way = "hunts" if who.begins_with("hunts") else "guards"
	if who != "asleep":
		defender.person.skill = Duel.PEOPLE[who.get_slice(" ", who.get_slice_count(" ") - 1)]
	defender.person.plan = Duel.CHASE
	defender.person.slips = false
	defender.person.bystander = true
	defender.person.set(&"keeps_speed", true)
	defender.person.chance.seed = hash("metal %s %d" % [who, number])
	for wave in int(Rules.num("fight.waves")):
		how["wave"] = wave + 1
		ilka.mend()
		var raiders := _wave(kite, wave)
		for one in raiders:
			one.state_changed.connect(func(_from: StringName, _to: StringName, why: String) -> void: how["driven_off"] += int(why == "driven off"))
		defender.raiders.assign(raiders)
		var ticks := 0
		while ticks < 60 * MOST and kite.get(&"fallen") != true and raiders.any(func(one: Raider) -> bool: return one.state != Rival.FALL):
			await t.tree.physics_frame
			ticks += 1
			if OS.has_environment("KITEWAKE_TRACE") and ticks % 60 == 0:
				var you := Game.world.player
				print("NOTE wave %d %3d s, you %.0f m from her, up %.0f, %.0f m/s, shots %.0f; %s; volleys %d" % [wave + 1, ticks / 60, you.position.distance_to(kite.position), you.position.y - kite.position.y, you.get(&"speed"), you.get(&"shots"), raiders.map(func(one: Raider) -> String: return "%s%s %.0f m from you, %.0f from her, off your nose %.0f, hull %.0f" % [one.state, " OPEN" if one.open else "", one._kite.position.distance_to(you.position), one._kite.position.distance_to(kite.position), rad_to_deg((-you.basis.z).angle_to(one._kite.position - you.position)), one._kite.get(&"hull")]), ilka.volleys])
		how["times"].append(roundi(ticks / 60.0))
		how["hits"].append(ilka.volleys)
		if kite.get(&"fallen") == true or ticks >= 60 * MOST:
			Game.to_title()
			return how
		defender.raiders.clear()
		await t.ticks(60 * 4)
		for one in raiders:
			if is_instance_valid(one._kite):
				Game.world.remove_kite(one._kite)
	how["saved"] = true
	Game.to_title()
	return how


func _world(pilot: RefCounted) -> Dictionary:
	Game.start_flight("first_flight", 1)
	var world := Game.world
	world.player.pilot = pilot
	world.put(world.player, {"position": [30, HIGH + 45, 170], "yaw": 0, "speed": 32})
	var ilka := Guarded.new()
	# Round and round, far above all rock.
	ilka.setup({"path": [[0, HIGH, -300], [250, HIGH, -550], [500, HIGH, -300], [250, HIGH, 0]], "loop": true})
	return {"ilka": ilka, "kite": world.add_kite(&"ilka", ilka, {"position": [0, HIGH, 0], "yaw": 0, "speed": 24})}


func _wave(ilka: Node3D, wave := 0) -> Array[Raider]:
	var out: Array[Raider] = []
	for i in int(Rules.num("fight.wave_size")):
		var raider := Raider.new()
		raider.setup({"bird": "gannet", "target": "ilka", "ignores_you": true, "busy_is_open": true})
		if OS.get_environment("KITEWAKE_METAL") == "usual":
			# As the raiders of other flights whistle, to compare.
			raider._known.merge({&"warning_time": Rules.num("first_rival.warning_time"), &"attack_distance_max": 100.0, &"metal_pause": 0.0}, true)
		var way := Vector3.BACK.rotated(Vector3.UP, wave * 1.7 + i * 0.5) * 330.0
		var at := ilka.position + way + Vector3.UP * 60.0
		raider._kite = Game.world.add_kite(StringName("metal_%d_%d" % [wave, i]), raider, {"position": [at.x, at.y, at.z], "yaw": rad_to_deg(atan2(way.x, way.z)), "speed": 32})
		out.append(raider)
	return out
