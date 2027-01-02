extends "res://tests/test_ui_hands.gd"
## The lamps on the mirror's rim: who still follows after a ring.


class Asked:
	extends RefCounted
	var roll: Array = ["a", "b", "c", "d"]
	var lit: Array[String] = []
	var rolled_at := -INF
	var seconds := 0.0


func test_lamps_answer_front_to_back(check: Check) -> void:
	await begin(check)
	var takes := Rules.num("lead.roll_call_time")
	var lamps := UiLamps.new()
	t.tree.root.add_child(lamps)
	var roll := ["a", "b", "c", "d"]
	lamps.follow(roll, ["a", "c", "d"], 100.0, 100.0)
	t.equal(lamps.says, [UiLamps.WAITING, UiLamps.WAITING, UiLamps.WAITING, UiLamps.WAITING] as Array[int], "the ring: all wait")
	lamps.follow(roll, ["a", "c", "d"], 100.0, 100.0 + takes * 0.55)
	t.equal(lamps.says, [UiLamps.THERE, UiLamps.LOST, UiLamps.WAITING, UiLamps.WAITING] as Array[int], "front to back")
	# He rings again and again: no lamp may go dark for that.
	lamps.follow(roll, ["a", "c", "d"], 100.0 + takes * 0.6, 100.0 + takes * 0.6)
	t.equal(lamps.says.slice(0, 2), [UiLamps.THERE, UiLamps.LOST] as Array[int], "a second ring leaves the answers")
	lamps.follow(roll, ["a", "c", "d"], 100.0 + takes * 0.6, 100.0 + takes)
	t.equal(lamps.says, [UiLamps.THERE, UiLamps.LOST, UiLamps.THERE, UiLamps.THERE] as Array[int], "all have answered in time")
	lamps.follow(roll, ["a", "b"], 100.0 + takes + 1.0, 100.0 + takes + 1.0)
	t.ok(UiLamps.WAITING not in lamps.says, "a later ring asks anew, but nothing goes dark before its turn")
	lamps.follow(roll, ["a", "b"], 100.0 + takes + 1.0, 100.0 + takes * 2.0 + 1.0)
	t.equal(lamps.says, [UiLamps.THERE, UiLamps.THERE, UiLamps.LOST, UiLamps.LOST] as Array[int], "and then they say who is there now")
	lamps.follow(roll, ["a", "b"], 100.0 + takes + 1.0, 101.1 + takes * 2.0 + UiLamps.STAY)
	t.ok(not lamps.are_on(), "a while after the last answer they go")
	lamps.queue_free()
	await finish()


func test_lamps_bring_the_mirror_out(check: Check) -> void:
	await begin(check)
	await fly_high()
	var mirror := display().mirror
	for kind: String in ["picture", "off"]:
		Options.put("mirror", kind)
		var asked := Asked.new()
		mirror.lamps.asks = asked
		await wait(3)
		t.ok(not mirror.is_out() and not mirror.lamps.are_on(), "%s: no ring, no lamps" % kind)
		asked.seconds = 10.0
		asked.rolled_at = 10.0
		asked.lit = ["a", "b", "c"]
		await wait(3)
		t.ok(mirror.is_out() and mirror.lamps.are_on(), "%s: a ring brings it out with nobody behind" % kind)
		var box: Rect2 = mirror.parts["mirror"]
		for i: int in 4:
			var at := mirror.lamps.size * 0.5 + Vector2.from_angle(TAU * i / 4.0) * (UiMirror.WIDE - UiMirror.RIM) * 0.5
			t.ok(box.grow(0.6).encloses(Rect2(at, Vector2.ZERO).grow(UiLamps.ACROSS * 0.5)), "the display keeps lamp %d free" % i)
		asked.seconds = 10.0 + Rules.num("lead.roll_call_time") + UiLamps.STAY + 0.1
		await wait(3)
		t.ok(not mirror.is_out(), "%s: then it goes" % kind)
		asked.roll = []
		asked.seconds = 20.0
		asked.rolled_at = 20.0
		await wait(3)
		t.ok(not mirror.lamps.are_on(), "%s: a flight without followers has none" % kind)
	await finish()
