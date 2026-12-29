extends RefCounted
## The clock of the warm puffs, and what a kite gets from one.

const TICK := 1.0 / 60.0


func test_puffs_come_and_go(t: Check) -> void:
	var puff := AirPuff.new(2.0)
	var lasts := Rules.num("sky.puff_time")
	var starts := _starts(puff, 0.0, 30.0)
	t.near(starts[0], 2.0, 0.02, "the first one starts when it is told to")
	for i in range(1, starts.size()):
		t.near(starts[i] - starts[i - 1], Rules.num("sky.puff_every"), 0.02, "seconds from puff %d to the next" % i)
	var gained := 0.0
	var steepest := 0.0
	for i in 60 * 5:
		gained += puff.lift(2.0 + i * TICK) * TICK
		steepest = maxf(steepest, absf(puff.strength(2.0 + (i + 1) * TICK) - puff.strength(2.0 + i * TICK)))
	t.near(gained, Rules.num("sky.puff_lift") * lasts, 0.3, "metres from one puff")
	t.ok(steepest < 0.15, "it comes softly, at most %.2f in one tick" % steepest)
	t.ok(puff.lift(0.0) == 0.0 and not puff.blowing(1.9), "nothing before the first")
	t.ok(puff.blowing(2.0 + lasts * 0.5) and not puff.blowing(2.0 + lasts + 1.0), "blowing says so")


## A sign can count down to the next one, and is never wrong.
func test_the_next_one_is_known(t: Check) -> void:
	var puff := AirPuff.new(1.5)
	puff.beat(9.0, 10.0)
	var starts := _starts(puff, 0.0, 60.0)
	var wrong := 0
	for i in 60 * 45:
		var time := i * TICK + 0.001
		var next := time + puff.until_next(time)
		if not starts.any(func(start: float) -> bool: return absf(start - next) < 0.03):
			wrong += 1
	t.equal(wrong, 0, "moments with a false countdown")


## The story may change the beat. The puff somebody is waiting for still comes when it was due.
func test_a_new_beat(t: Check) -> void:
	for when: float in [0.0, 1.0, 2.0, 3.0, 7.9, 9.0, 13.99]:
		var puff := AirPuff.new(2.0, 6.0)
		var due := when + puff.until_next(when)
		var now := puff.strength(when)
		puff.beat(8.0, when)
		t.near(puff.strength(when), now, 0.0001, "changed at %.2f s: no jump" % when)
		t.near(when + puff.until_next(when), due, 0.0001, "changed at %.2f s: the next one comes as it was due" % when)
		t.near(due + puff.until_next(due + 0.001), due + 8.0, 0.01, "changed at %.2f s: and then the new beat" % when)
	var twice := AirPuff.new(2.0, 6.0)
	twice.beat(8.0, 9.0)
	twice.beat(7.0, 10.0)
	t.near(10.0 + twice.until_next(10.0), 14.0, 0.0001, "changed twice: still as it was due")
	t.near(14.001 + twice.until_next(14.001), 21.0, 0.0001, "changed twice: the last beat counts")
	t.ok(AirPuff.new(0.0, 0.5).every > Rules.num("sky.puff_time"), "puffs never run into each other")


## Through one puff at level speed: a real lift, more than climbing alone gives.
func test_one_puff_lifts(t: Check) -> void:
	for weight: StringName in [FlightModel.NOTHING, FlightModel.HEAVY]:
		var puff := AirPuff.new(1.0)
		var air := Air.new()
		var model := FlightModel.new()
		model.weight = weight
		var highest := 0.0
		for i in 60 * 5:
			air.lift = puff.lift(i * TICK)
			model.step(KiteInput.new(), air, TICK)
			highest = maxf(highest, model.position.y)
		t.near(highest, Rules.num("sky.puff_lift") * Rules.num("sky.puff_time"), 1.5, "metres up, hands off, carrying '%s'" % weight)


## In the air of a flight: lift only while a puff blows and only inside the column, one clock for all maps, and a
## fresh start with begin_puffs.
func test_puffs_in_the_air(t: Check) -> void:
	var flight := {"air": [{"id": "breath", "kind": "puff", "at": [100, 200], "top": 160, "radius": 45, "first": 2, "every": 7}]}
	var map := LaneMap.new(flight)
	var sky := LaneMap.new(flight)
	var air: Dictionary = map.air()[0]
	t.ok(map.puff("breath") == sky.puff("breath"), "all maps of a flight share the clock")
	var before := Game.tick
	var wrong := 0
	var most := 0.0
	for i in 60 * 30:
		Game.tick = i
		var lift := LaneMap.lift(air)
		most = maxf(most, lift)
		if lift != map.puff("breath").lift(Game.seconds()) or (lift > 0.0) != (map.puff("breath").strength(Game.seconds()) > 0.0):
			wrong += 1
	Game.tick = before
	t.equal(wrong, 0, "moments in which the air and the clock differ")
	t.near(most, Rules.num("sky.puff_lift"), 0.01, "m/s at the most")
	t.ok(map.inside("breath", Vector3(100, 80, 200)) == 1.0 and map.inside("breath", Vector3(150, 80, 200)) == 0.0 and map.inside("breath", Vector3(100, 170, 200)) == 0.0, "a round column with a top")
	map.puff("breath").beat(9.0, 3.0)
	sky.puff("breath").beat(9.0, 3.0)
	t.near(3.0 + map.puff("breath").until_next(3.0), 9.0, 0.0001, "told twice: the due puff still comes")
	t.near(9.001 + map.puff("breath").until_next(9.001), 18.0, 0.0001, "told twice: then the new beat")
	map.begin_puffs()
	t.near(map.puff("breath").until_next(0.0), 2.0, 0.0001, "begun again: the first one as written")
	t.near(map.puff("breath").every, 7.0, 0.0001, "begun again: the beat as written")


func _starts(puff: AirPuff, from: float, to: float) -> Array[float]:
	var found: Array[float] = []
	var before := puff.strength(from)
	for i in int((to - from) / TICK):
		var time := from + i * TICK
		var now := puff.strength(time)
		if before == 0.0 and now > 0.0:
			found.append(time)
		before = now
	return found
