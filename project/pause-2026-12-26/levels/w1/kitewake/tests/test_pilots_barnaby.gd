extends RefCounted
## Barnaby: the first rival's fight with his own habits. Fights without a screen: see pilots_duel.gd.

const Duel := preload("res://tests/pilots_duel.gd")


## Round clouds in a row beside the player's way.
class Clouds:
	extends Node
	var radius := 45.0

	func sample_air(at: Vector3, out: Air) -> void:
		var middle := Vector3(60.0 * signf(sin(roundf(at.z / 160.0) * 2.0)), clampf(at.y, 100.0, 260.0), roundf(at.z / 160.0) * 160.0)
		out.cloud = clampf((radius - at.distance_to(middle)) / 10.0, 0.0, 1.0)


func test_out_of_the_sun(t: Check) -> void:
	# The sun is behind the player, 35 degrees up and 20 to the side.
	var warned := 0
	var in_sun := 0
	for i in 4:
		var duel := _duel(i + 1, Vector3(sin(deg_to_rad(20.0)), tan(deg_to_rad(35.0)), cos(deg_to_rad(20.0))))
		var him: Barnaby = duel.rival
		var seen := [false]
		him.state_changed.connect(func(_from: StringName, to: StringName, _why: String) -> void:
			if to == Rival.DIVE:
				seen[0] = him.in_sun())
		for tick in 60 * 80:
			var before := duel.attacks.size()
			duel.him.hull = him.number(&"hull")
			duel.tick()
			if duel.attacks.size() > before:
				warned += 1
				in_sun += int(seen[0])
		duel.done()
	t.ok(warned >= 4, "%d attacks" % warned)
	t.ok(in_sun * 4 >= warned * 3, "%d of %d dives began in the sun" % [in_sun, warned])


## After every pass, hit or miss, he rolls and is open for as long as the rules say.
func test_victory_roll(t: Check) -> void:
	for slips: bool in [false, true]:
		var duel := _duel(2, Vector3.ZERO)
		duel.person.slips = slips
		duel.person.slip_at = 0.6
		var him: Barnaby = duel.rival
		var below := INF
		var open_for := 0.0
		var rolling := 0.0
		while duel.time < 90.0 and (duel.attacks.is_empty() or him.state != Rival.GAIN):
			duel.tick()
			if him.state == Rival.PASS:
				below = him._at.y - him._you.y
			open_for += Duel.DT * int(him.open)
			rolling += Duel.DT * int(him.roll > 0.0)
		t.near(rolling, Rules.num("barnaby.mistake_time"), 0.1, "seconds of rolling")
		t.ok(open_for >= rolling - 0.05, "open during the whole roll: %.1f of %.1f s" % [open_for, rolling])
		if slips:
			t.ok(open_for > rolling + 1.0, "after a clean dodge he stays open longer than his roll")
		t.ok(below < 0.0, "he passes %.0f m above the player, not below" % below)
		duel.done()


func test_never_in_cloud(t: Check) -> void:
	var before := Air.source
	var sky := Clouds.new()
	Air.source = sky
	var inside := 0
	var attacks := 0
	var rounds := 0
	for i in 4:
		var duel := _duel(i + 1, Vector3(0.3, 0.7, 0.6))
		for tick in 60 * 60:
			duel.tick()
			inside += int(Air.sample(duel.him.position).cloud > 0.5)
			rounds += int(duel.rival.avoiding)
			if duel.you.hull <= 0.0:
				break
		attacks += duel.attacks.size()
		duel.done()
	Air.source = before
	sky.free()
	t.ok(rounds > 0, "he goes round clouds")
	t.equal(inside, 0, "ticks in cloud")
	t.ok(attacks > 0, "and still attacks")


func test_below_half_hull(t: Check) -> void:
	var duel := _duel(3, Vector3(0.0, 1.0, 1.0))
	_run_to(duel, Rival.GET_BEHIND)
	duel.him.hull = Rules.num("barnaby.hull") * 0.4
	var him: Barnaby = duel.rival
	var rolls := [0]
	him.rolled.connect(func() -> void: rolls[0] += 1)
	duel.person.slips = true
	duel.person.slip_at = 0.6
	var highest := 0.0
	while duel.time < 90.0 and duel.attacks.size() < 3:
		duel.him.hull = Rules.num("barnaby.hull") * 0.4
		duel.tick()
		if him.state == Rival.DIVE:
			highest = maxf(highest, him._at.y - him._you.y)
	t.equal(rolls[0], 0, "no more rolls")
	t.ok(duel.attacks.size() >= 3, "%d attacks in %.0f s" % [duel.attacks.size(), duel.time])
	t.ok(highest < 100.0, "he dives from %.0f m above" % highest)
	duel.done()


func _duel(seed_value: int, sun: Vector3) -> Duel:
	var him := Barnaby.new()
	him.introduces_himself = false
	him.sun = sun.normalized()
	var duel := Duel.new("beginner", Duel.WAIT, false, seed_value, him)
	duel.person.skill = duel.person.skill.duplicate()
	duel.person.skill["wander"] = 0.5
	return duel


func _run_to(duel: Duel, state: StringName) -> void:
	while duel.time < 90.0 and duel.rival.state != state:
		duel.tick()
