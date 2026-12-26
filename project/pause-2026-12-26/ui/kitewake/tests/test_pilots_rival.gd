extends RefCounted
## The first rival. Most checks are fights without a screen (pilots_duel.gd), the last two are the real game.
## node kitewake/tests/pilots_duels.mjs prints the table of plans and skills.

const Duel := preload("res://tests/pilots_duel.gd")
## Waits as he did at first, and climbs in warm air once two attacks are over.
const LATE := &"late"


func test_table(t: Check) -> void:
	var fights := maxi(1, int(OS.get_environment("KITEWAKE_DUELS")))
	var only := OS.get_environment("KITEWAKE_DUELS_ONLY")
	var start := Time.get_ticks_msec()
	print("     %d fights each, 240 s at most. lost, dealt: hull per attack" % fights)
	var plans := [[Duel.WAIT, false], [Duel.WAIT, true], [Duel.CLIMB, true], [Duel.CHASE, true], [Duel.HOLDS_UP, false], [Duel.HOLDS_UP, true]]
	var before := Air.source
	var sky: Node = null
	if OS.get_environment("KITEWAKE_DUELS_PILOT") == "waits_above":
		plans = [[Duel.WAIT, true], [Duel.CHASE, true], [Duel.CLIMB, true], [Duel.WARM, true], [LATE, true]]
		sky = Duel.WarmSky.new()
		Air.source = sky
	for who: String in Duel.PEOPLE:
		for how: Array in plans:
			var line := "%s %s %s" % [who, how[0], "slip" if how[1] else "no slip"]
			if only.is_empty() or only in line:
				print("     %-24s %s" % [line, _row(t, line, who, how[0], how[1], fights)])
	Air.source = before
	if sky != null:
		sky.free()
	print("     in %.0f s" % ((Time.get_ticks_msec() - start) / 1000.0))


func _row(t: Check, line: String, who: String, plan: StringName, slips: bool, fights: int) -> String:
	var won := 0
	var fell := 0
	var times: Array[float] = []
	var gaps: Array[float] = []
	var lost: Array[float] = []
	var dealt: Array[float] = []
	var head_on := 0
	var sank := 0
	var quiet: Array[float] = []
	var stalls := 0
	var his_stalls := 0
	var openings: Array[float] = []
	var spent: Dictionary[StringName, float] = {}
	var first := INF
	var warned: Array[float] = []
	for i in fights:
		var pilot: Rival = null
		if OS.get_environment("KITEWAKE_DUELS_PILOT") == "barnaby":
			pilot = Barnaby.new()
			pilot.introduces_himself = false
			pilot.set(&"sun", Vector3(0.3, 0.7, 0.7).normalized())
		elif OS.get_environment("KITEWAKE_DUELS_PILOT") == "waits_above":
			pilot = Rival.new()
			pilot.introduces_himself = false
			pilot.setup({"habit": "waits_above", "start_hull": 0.5})
			pilot.warm_air = Duel.WarmSky.AIR
		var duel := Duel.new(who, Duel.WAIT if plan == LATE else plan, slips, i + 1, pilot)
		if plan == LATE:
			duel.person.next_plan = Duel.WARM
			duel.person.change_after = 2
		duel.fight()
		won += int(duel.won())
		fell += int(duel.you.hull <= 0.0)
		times.append(duel.time)
		for k in range(1, duel.attacks.size()):
			gaps.append(duel.attacks[k] - duel.attacks[k - 1])
		if not duel.attacks.is_empty():
			warned.append(duel.attacks[0])
		lost.append_array(duel.lost)
		dealt.append_array(duel.dealt)
		head_on += duel.head_on
		sank += int(duel.sank)
		quiet.append(duel.quiet)
		stalls += duel.you.stalls
		his_stalls += duel.him.stalls
		openings.append_array(duel.openings)
		for state: StringName in duel.states:
			spent[state] = spent.get(state, 0.0) + duel.states[state] / fights
		first = minf(first, duel.first_hit)
		t.ok(duel.trouble.is_empty(), "%s, fight %d: %s" % [line, i + 1, ", ".join(duel.trouble.slice(0, 3))])
		duel.done()
	if not gaps.is_empty():
		t.ok(gaps.min() >= 10.0, "%s: two pennants within %.1f s" % [line, gaps.min()])
	# A rival who waits above may use his waiting time on top.
	var longest := 90.0 if OS.get_environment("KITEWAKE_DUELS_PILOT") == "waits_above" else 60.0
	t.ok(quiet.max() < longest, "%s: %.0f s without a pennant" % [line, quiet.max()])
	t.ok(first > 1.0, "%s: a bolt hit %.2f s after the pennant" % [line, first])
	if not OS.get_environment("KITEWAKE_DUELS_STATES").is_empty():
		print("     he stalled %.1f, %s" % [float(his_stalls) / fights, ", ".join(spent.keys().map(func(state: StringName) -> String: return "%s %.0f s" % [state, spent[state]]))])
	return "won %3d%% fell %3d%% median %3.0f s | attacks %.1f head-on %.1f first at %.0f s gap %.0f | lost %3.0f dealt %3.0f | first hit %.2f s | stalls %.1f his %.2f, sank %d%% | open %.1f s | quiet %.0f s at most" % [100 * won / fights, 100 * fell / fights, _middle(times), float(lost.size()) / fights, float(head_on) / fights, _middle(warned), _middle(gaps), _mean(lost), _mean(dealt), first, float(stalls) / fights, float(his_stalls) / fights, 100 * sank / fights, _middle(openings), quiet.max()]


## What a volley costs whoever flies on evenly: slow must not be safer than fast.
func test_slow_is_dangerous(t: Check) -> void:
	var lost := {}
	for speed: float in [20.0, 34.0]:
		var hull := 0.0
		var attacks := 0
		for k in 8:
			var duel := Duel.new("beginner", Duel.WAIT, false, k + 1)
			var you := Even.new()
			you.speed = speed
			duel.you.pilot = you
			duel.you.put(Vector3(0.0, 300.0, 0.0), k * 0.8, speed)
			while duel.time < 90.0:
				duel.you.hull = 1000.0
				duel.tick()
			attacks += duel.attacks.size()
			for one: float in duel.lost:
				hull += one
			duel.done()
		lost[speed] = hull / maxf(attacks, 1.0)
		print("NOTE at %.0f m/s a volley costs %.1f hull, %d attacks" % [speed, lost[speed], attacks])
	t.ok(lost[20.0] >= lost[34.0] * 0.95, "at 20 m/s %.1f, at 34 %.1f" % [lost[20.0], lost[34.0]])


## Open, he stays within reach of somebody who has only flown level. Closed, he climbs away steeply.
func test_level_players_can_hit_him(t: Check) -> void:
	var dealt := 0.0
	var won := 0
	for i in 6:
		var duel := Duel.new("beginner", Duel.WAIT, true, i + 1)
		duel.fight()
		won += int(duel.won())
		for one: float in duel.dealt:
			dealt += one / duel.dealt.size() / 6.0
		duel.done()
	t.ok(won >= 5 and dealt > 25.0, "a beginner who flies level and slips wins %d of 6, %.0f hull in each opening" % [won, dealt])


## Straight on at one speed, held with wings and nose.
class Even:
	extends RefCounted
	var speed := 34.0

	func think(kite: Node3D, _delta: float) -> KiteInput:
		return Steering.ask(kite, Vector3(0.0, clampf(float(kite.get(&"speed")) - speed, -6.0, 10.0), 0.0))


func test_first_volley_is_wide(t: Check) -> void:
	var duel := _calm_duel(Rival.new())
	var first: Array[StringName] = []
	duel.rival.state_changed.connect(func(_from: StringName, to: StringName, _why: String) -> void: first.append(to))
	while duel.time < 90.0 and duel.attacks.size() < 2:
		duel.tick()
	t.equal(first.slice(0, 2), [Rival.FLY_BY, Rival.GAIN] as Array[StringName], "he shows himself first")
	t.ok(duel.attacks[0] < 30.0, "the first pennant after %.0f s" % duel.attacks[0])
	t.equal(duel.lost[0], 0.0, "the first volley misses a kite that flies straight on")
	duel.done()


func test_straight_flight_is_hit(t: Check) -> void:
	for i in 5:
		var duel := _calm_duel(null, i + 1)
		duel.one_attack()
		t.ok(duel.lost[0] >= 4.0 * duel.rival.bolt_damage(), "fight %d: only %.0f hull lost" % [i + 1, duel.lost[0]])
		t.ok(duel.first_hit > duel.rival.warning_seconds(), "a bolt hit %.2f s after the pennant" % duel.first_hit)
		duel.done()


func test_a_slip_is_a_clean_dodge(t: Check) -> void:
	_check_slips(t, [0.3, 0.6, 0.9, 1.2, 1.5])


## The setting "Time to dodge": the whole warning is longer, and so is the time in which a slip works.
func test_longer_warning(t: Check) -> void:
	var usual := Rival.new().warning_seconds()
	for longer: float in [1.5, 2.0]:
		Options.put("help_warning", longer)
		var duel := _calm_duel(null)
		var volley: Array[float] = []
		duel.rival.volley_begun.connect(func() -> void: volley.append(duel.time - duel.attacks[-1]))
		duel.one_attack()
		t.near(volley[0], usual * longer, 0.03, "seconds from pennant to first bolt")
		t.ok(duel.first_hit > usual * longer, "a bolt hit after %.2f s" % duel.first_hit)
		duel.done()
	_check_slips(t, [0.3, 1.5, 2.4])
	Options.put("help_warning", 1.0)
	t.near(Rival.new().warning_seconds(), usual, 0.001, "the usual warning again")


func _check_slips(t: Check, times: Array) -> void:
	for after: float in times:
		for i in 3:
			var duel := _calm_duel(null, i + 1)
			duel.person.slips = true
			duel.person.slip_at = after
			var opened := [false]
			duel.rival.state_changed.connect(func(_from: StringName, to: StringName, _why: String) -> void: opened[0] = opened[0] or duel.rival.open)
			duel.one_attack()
			t.ok(duel.lost[0] <= duel.rival.bolt_damage(), "slip after %.1f s, fight %d: %.0f hull lost" % [after, i + 1, duel.lost[0]])
			t.ok(opened[0], "slip after %.1f s, fight %d: he never opened" % [after, i + 1])
			duel.done()


func test_same_seed_same_fight(t: Check) -> void:
	var ends: Array[String] = []
	for seed_value: int in [4, 4, 5]:
		var duel := Duel.new("beginner", Duel.CLIMB, true, seed_value)
		duel.fight(40.0)
		ends.append("%s %s %s" % [duel.time, duel.him.position, duel.him.hull])
		duel.done()
	t.equal(ends[1], ends[0], "the same seed")
	t.ok(ends[2] != ends[0], "another seed gives another fight")


func test_stall_opens_him(t: Check) -> void:
	var duel := _calm_duel(null)
	_run(duel, 3.0)
	duel.him.model.speed = 10.0
	_run(duel, 0.1)
	t.equal(duel.rival.state, Rival.STALLED, "stalled")
	t.ok(duel.rival.open, "open while stalled")
	_run(duel, 6.0)
	t.ok(duel.rival.state != Rival.STALLED and not duel.rival.open, "he flies again and is closed")
	duel.done()


## Cloud where the check wants it.
class CloudSky:
	extends Node
	var place := Vector3.INF
	var radius := 0.0

	func sample_air(at: Vector3, out: Air) -> void:
		out.cloud = 1.0 if at.distance_to(place) < radius else 0.0


func test_loses_you_in_cloud(t: Check) -> void:
	var before := Air.source
	var sky := CloudSky.new()
	Air.source = sky
	var duel := _calm_duel(null)
	_run(duel, 5.0)
	# A cloud that goes with the player.
	sky.radius = 30.0
	var seen := duel.attacks.size()
	for i in 480:
		sky.place = duel.you.position
		duel.tick()
	t.equal(duel.rival.state, Rival.LOST_YOU, "he has lost the player")
	t.equal(duel.attacks.size(), seen, "no pennant for a player in cloud")
	sky.radius = 0.0
	_run(duel, 0.5)
	t.ok(duel.rival.state != Rival.LOST_YOU, "he sees the player again")
	_run(duel, 60.0)
	t.ok(duel.attacks.size() > seen, "and attacks again")
	duel.done()
	Air.source = before
	sky.free()


func test_your_fall_ends_the_attack(t: Check) -> void:
	var duel := _calm_duel(null)
	var ended := [0]
	duel.rival.warning_ended.connect(func() -> void: ended[0] += 1)
	while duel.rival.state != Rival.VOLLEY:
		duel.tick()
	duel.you.fallen = true
	duel.tick()
	t.equal(duel.rival.state, Rival.WON, "he stops")
	t.equal(ended[0], 1, "the pennant comes down once")
	var shots := duel.him.shots
	_run(duel, 20.0)
	t.ok(duel.him.shots >= shots, "no more bolts")
	t.ok(duel.him.position.distance_to(duel.you.position) < 1200.0, "he stays near")
	duel.done()


func test_steers_round_rock(t: Check) -> void:
	var nearest := INF
	var attacks := 0
	for i in 3:
		var duel := _calm_duel(null, i + 1)
		duel.person.skill["wander"] = 4.0
		# A round tower beside the player that goes with him: every way to his tail leads past it.
		var tower := func() -> Vector3: return duel.you.position + Vector3(-70.0 + 70.0 * i, 0.0, 170.0)
		duel.rival.clear_way = func(from: Vector3, way: Vector3, far: float) -> bool:
			var middle: Vector3 = tower.call()
			var near := Geometry2D.get_closest_point_to_segment(Vector2(middle.x, middle.z), Vector2(from.x, from.z), Vector2(from.x + way.x * far, from.z + way.z * far))
			return near.distance_to(Vector2(middle.x, middle.z)) > 40.0
		for tick in 3600:
			duel.tick()
			var off: Vector3 = duel.him.position - tower.call()
			nearest = minf(nearest, Vector2(off.x, off.z).length())
			if duel.you.hull <= 0.0:
				break
		attacks += duel.attacks.size()
		duel.done()
	t.ok(nearest > 25.0, "he came within %.0f m of the middle of a tower that is 40 m wide on each side" % nearest)
	t.ok(attacks > 0, "and he still attacks")


## Flies straight, or slips when asked.
class Straight:
	extends RefCounted
	var slip := false

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var asked := KiteInput.new()
		var model: FlightModel = kite.get(&"model")
		asked.steer.y = -model.pitch * 3.0
		asked.slip = Vector2.RIGHT if slip else Vector2.ZERO
		slip = false
		return asked


## With kites in the world: what sound, looks and interface hear.
func test_events_in_the_game(t: Check) -> void:
	Game.start_flight("first_flight", 1)
	var world := Game.world
	world.put(world.player, {"position": [0, 1500, 0]})
	var you := Straight.new()
	world.player.pilot = you
	var pilot := Rival.new()
	pilot.introduces_himself = false
	var rival := world.add_kite(&"rival", pilot, {"position": [40, 1580, -120]})
	var heard: Array[String] = []
	var kites: Array[bool] = []
	var warned := func(kite: Node3D, target: Node3D) -> void:
		heard.append("warned")
		kites.append(kite == rival and target == world.player)
	var dodged := func(kite: Node3D, by: Node3D) -> void:
		heard.append("dodged")
		kites.append(kite == world.player and by == rival)
	var opened := func(kite: Node3D, seconds: float) -> void:
		heard.append("opened")
		kites.append(kite == rival and seconds > 0.0)
	var ended := func(kite: Node3D) -> void:
		heard.append("ended")
		kites.append(kite == rival)
	Events.attack_ended.connect(ended)
	var closed := func(kite: Node3D) -> void:
		heard.append("closed")
		kites.append(kite == rival)
	var hits: Array[float] = []
	var hit := func(kite: Node3D, by: Node3D, damage: float, _at: Vector3) -> void:
		hits.append(damage)
		kites.append(kite == world.player and by == rival and is_equal_approx(damage, pilot.bolt_damage()))
	var rung := [0]
	var bell := func(kite: Node3D, _at: Vector3) -> void: rung[0] += int(kite == rival)
	Events.bolt_hit.connect(hit)
	Events.bell_rung.connect(bell)
	Events.attack_warned.connect(warned)
	Events.attack_dodged.connect(dodged)
	Events.kite_opened.connect(opened)
	Events.kite_closed.connect(closed)
	await t.ticks(5)
	t.near(rival.hull, Rules.num("first_rival.hull"), 0.0, "his own hull")
	await _until(t, func() -> bool: return pilot.state == Rival.WARN, "wait 1")
	you.slip = true
	await _until(t, func() -> bool: return pilot.state == Rival.LEAVE, "wait 2")
	await _until(t, func() -> bool: return pilot.state == Rival.GAIN, "wait 3")
	t.equal(heard, ["warned", "ended", "dodged", "opened", "closed"] as Array[String], "a clean dodge")
	t.ok(hits.size() <= 1, "%d bolts hit in spite of the slip" % hits.size())
	heard.clear()
	hits.clear()
	await _until(t, func() -> bool: return pilot.state == Rival.VOLLEY, "wait 4")
	await _until(t, func() -> bool: return pilot.state == Rival.GAIN, "wait 5")
	t.ok(hits.size() >= 4, "only %d of 5 bolts hit a kite that flies straight on" % hits.size())
	t.equal(pilot.hits, hits.size(), "he counts his hits")
	t.equal(heard, ["warned", "ended"] as Array[String], "so many hits are no clean dodge")
	t.ok(false not in kites, "every event names the right kites")

	# A restart from a checkpoint in the middle of an attack.
	await _until(t, func() -> bool: return pilot.state == Rival.VOLLEY, "wait 6")
	rival.lose_hull(50.0, "bolt")
	world.put(world.player, {"position": [0, 1500, 0]})
	world.put(rival, {"position": [0, 1600, 200]})
	await t.ticks(2)
	t.near(rival.hull, Rules.num("first_rival.hull"), 0.0, "his hull after a restart")
	t.ok(pilot.state in Rival.REPOSITIONING and not pilot.open, "a restart ends the attack")
	await _until(t, func() -> bool: return pilot.state == Rival.WARN, "wait 7")
	heard.clear()
	rival.lose_hull(1000.0, "bolt")
	t.equal(heard, ["ended"] as Array[String], "his fall ends his attack")
	t.equal(pilot.state, Rival.FALL, "shot down")
	var height := rival.position.y
	await t.ticks(360)
	t.ok(rival.position.y < height - 30.0, "he sinks")
	t.ok(rung[0] >= 2, "and rings: %d times in 6 s" % rung[0])
	Events.bolt_hit.disconnect(hit)
	Events.bell_rung.disconnect(bell)
	Events.attack_ended.disconnect(ended)
	Events.attack_warned.disconnect(warned)
	Events.attack_dodged.disconnect(dodged)
	Events.kite_opened.disconnect(opened)
	Events.kite_closed.disconnect(closed)
	Game.to_title()


## Whom he attacks falls, or is taken out of the world, in the middle of the attack.
func test_attack_ends_with_its_target(t: Check) -> void:
	for removed: bool in [false, true]:
		Game.start_flight("first_flight", 1)
		var world := Game.world
		world.put(world.player, {"position": [0, 1500, 0]})
		world.player.pilot = Straight.new()
		var friend := world.add_kite(&"friend", Straight.new(), {"position": [300, 1500, 0]})
		var pilot := Rival.new()
		pilot.introduces_himself = false
		pilot.target = friend
		var rival := world.add_kite(&"rival", pilot, {"position": [340, 1580, -120]})
		var warned := [0]
		var ended := [0]
		var on_warned := func(kite: Node3D, target: Node3D) -> void: warned[0] += int(kite == rival and target == friend)
		var on_ended := func(kite: Node3D) -> void: ended[0] += int(kite == rival)
		Events.attack_warned.connect(on_warned)
		Events.attack_ended.connect(on_ended)
		await _until(t, func() -> bool: return pilot.state == Rival.VOLLEY, "wait for the volley")
		t.equal([warned[0], ended[0]], [1, 0], "one attack, under way")
		if removed:
			world.remove_kite(friend)
		else:
			friend.lose_hull(1000.0, "bolt")
		await t.ticks(4)
		t.equal(ended[0], 1, "removed: %s, ends of the attack" % removed)
		t.ok(pilot.state not in Rival.ATTACKING, "he stops")
		await t.ticks(120)
		t.equal(ended[0], warned[0], "removed: %s, one end for each attack" % removed)
		Events.attack_warned.disconnect(on_warned)
		Events.attack_ended.disconnect(on_ended)
		Game.to_title()


## Real rock, felt with rays: a wall across his way to the player.
func test_real_rock(t: Check) -> void:
	Game.start_flight("first_flight", 1)
	var world := Game.world
	world.put(world.player, {"position": [0, 1500, 0], "speed": 34})
	world.player.pilot = Straight.new()
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = Vector3(160.0, 400.0, 20.0)
	wall.add_child(shape)
	world.add_child(wall)
	wall.position = Vector3(0.0, 1500.0, 200.0)
	var pilot := Rival.new()
	pilot.introduces_himself = false
	var rival := world.add_kite(&"rival", pilot, {"position": [10, 1500, 420]})
	var rounds := [0]
	for i in 900:
		await t.tree.physics_frame
		rounds[0] += int(pilot.avoiding)
	t.ok(rounds[0] > 0, "he saw the wall")
	t.near(rival.hull, Rules.num("first_rival.hull"), 0.0, "and did not touch it")
	t.ok(rival.position.z < 180.0, "he is past the wall")
	Game.to_title()


func _until(t: Check, done: Callable, what: String) -> void:
	for i in 60 * 70:
		if done.call():
			return
		await t.tree.physics_frame
	t.ok(false, "%s: nothing for 70 s" % what)


## A player who flies straight on, and does nothing about the pennant.
func _calm_duel(pilot: Rival, seed_value := 1) -> Duel:
	var duel := Duel.new("beginner", Duel.WAIT, false, seed_value, pilot)
	duel.person.skill = duel.person.skill.duplicate()
	duel.person.skill["wander"] = 0.0
	return duel


func _run(duel: Duel, seconds: float) -> void:
	for i in roundi(seconds / Duel.DT):
		duel.tick()


static func _mean(of: Array[float]) -> float:
	var sum := 0.0
	for value: float in of:
		sum += value
	return sum / maxi(of.size(), 1)


static func _middle(of: Array[float]) -> float:
	if of.is_empty():
		return NAN
	of.sort()
	return of[of.size() / 2]
