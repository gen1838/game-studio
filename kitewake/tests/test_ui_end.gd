extends "res://tests/test_ui_hands.gd"
## A kite that has left belongs to a flight that is over. World takes it out of the tree at once and frees it
## at the end of the tick, so signals about it still come. The interface shows nothing of them, keeps nothing
## for the next flight, and makes no error when the kite is freed. As in tests/test_sound_end.gd.

const FLIGHT := "pascos_stairs"


## Every signal about a kite that the interface listens to, except the ends (attack_ended, kite_removed).
func _all(me: Node3D, other: Node3D, friend: Node3D) -> Array[Array]:
	var at := other.position
	var all: Array[Array] = [["attack_warned", other, me], ["attack_warned", other, friend], ["attack_warned", me, other],
		["attack_dodged", me, other], ["bolt_hit", me, other, 1.0, at], ["bell_answered", other, at, true]]
	for kite: Node3D in [me, other]:
		all.append_array([["kite_stalled", kite], ["kite_recovered", kite], ["kite_opened", kite, 2.0], ["kite_closed", kite],
			["bell_rung", kite, at], ["bell_answered", kite, at, false], ["kite_fell", kite, "check"]])
	return all


func _begin_flight() -> Array[Node3D]:
	Game.start_flight(FLIGHT, 1)
	var other := Game.world.add_kite(&"rival", null, {"position": [0, 330, -40]})
	var friend := Game.world.add_kite(&"jory", null, {"position": [40, 330, -60]})
	await wait(5)
	return [Game.world.player, other, friend]


func _say(what: Array) -> void:
	Events.callv(&"emit_signal", what)


## What the display keeps of somebody.
func _left() -> String:
	var found: Array[String] = []
	var shown := display()
	if not shown.mirror._warnings.is_empty(): found.append("warning")
	if not shown.mirror.others.is_empty(): found.append("friend's attacker")
	if not shown.mirror.helpers.is_empty(): found.append("helper")
	if not shown._open_rivals.is_empty(): found.append("open rival")
	if not shown._rings.is_empty(): found.append("bell")
	if shown.air_sign._ease_until > 0.0: found.append("stall")
	if (ui.get(&"_gentle") as UiGentle)._earned: found.append("loss")
	return ", ".join(found)


## Only the interface is judged here. The other listeners have checks of their own.
func _no_errors(when: String) -> void:
	for error: String in t.errors().filter(func(each: String) -> bool: return "res://ui/" in each):
		t.ok(false, "%s: %s" % [when, error])


## Still in the tick in which the flight ends, then on into the next pictures, when the kites are freed.
func test_signals_after_the_end(check: Check) -> void:
	await begin(check)
	for way: String in ["restart", "another flight", "harbour", "title", "taken out"]:
		var kites := await _begin_flight()
		match way:
			"restart": Game.restart()
			"another flight": Game.start_flight("the_letter", 1)
			"harbour": Game.to_harbour()
			"title": Game.to_title()
			"taken out": Game.world.remove_kite(kites[1])
		for what: Array in _all(kites[0], kites[1], kites[2]):
			# Only the rival is gone; what is said about the player counts.
			if way == "taken out" and what[1] != kites[1]:
				continue
			_say(what)
			t.equal(_left(), "", "%s, %s of %s" % [way, what[0], what[1].name])
			display().clear()
			(ui.get(&"_gentle") as UiGentle)._earned = false
		await wait(3)
		_no_errors(way)
	await finish()


## The same without cleaning up between: nothing may break in the pictures that follow.
func test_pictures_after_a_late_signal(check: Check) -> void:
	await begin(check)
	for called: String in ["attack_warned", "kite_opened", "bell_answered"]:
		var kites := await _begin_flight()
		Game.restart()
		for what: Array in _all(kites[0], kites[1], kites[2]):
			if what[0] == called:
				_say(what)
		await wait(6)
		_no_errors(called)
		t.equal(_left(), "", called)
	await finish()


## A kite that goes in any way, in the middle of its attack or while it is open, takes its marks along.
func test_marks_go_with_their_kite(check: Check) -> void:
	await begin(check)
	for way: String in ["removed", "freed"]:
		for what: String in ["me", "friend", "open"]:
			var kites := await _begin_flight()
			match what:
				"me": Events.attack_warned.emit(kites[1], kites[0])
				"friend": Events.attack_warned.emit(kites[1], kites[2])
				"open": Events.kite_opened.emit(kites[1], 5.0)
			t.ok(not _left().is_empty(), "%s: it shows" % what)
			await wait(3)
			if way == "removed":
				Game.world.remove_kite(kites[1])
			else:
				Game.world._kites.erase(kites[1])
				Game.world.remove_child(kites[1])
				kites[1].free()
			t.equal(_left(), "", "%s, %s" % [way, what])
			await wait(3)
			t.equal(_left(), "", "%s, %s, later" % [way, what])
			_no_errors("%s, %s" % [way, what])
	await finish()


## Somebody who listens before the interface ends the flight; the interface still gets the signal.
func test_a_signal_ends_the_flight(check: Check) -> void:
	await begin(check)
	var end := func(..._values: Array) -> void: Game.restart()
	for called: String in ["attack_warned", "kite_opened", "bell_answered", "kite_stalled"]:
		var kites := await _begin_flight()
		var ours := Events.get_signal_connection_list(called).filter(func(one: Dictionary) -> bool:
			var object: Object = one["callable"].get_object()
			return object != null and object.get_script() != null and (object.get_script() as Script).resource_path.begins_with("res://ui/"))
		t.ok(not ours.is_empty(), "the interface listens to " + called)
		for one: Dictionary in ours:
			Events.disconnect(called, one["callable"])
		Events.connect(called, end, CONNECT_ONE_SHOT)
		for one: Dictionary in ours:
			Events.connect(called, one["callable"])
		for what: Array in _all(kites[0], kites[1], kites[2]):
			if what[0] == called:
				_say(what)
				break
		t.ok(not kites[1].is_inside_tree(), called + " ended the flight")
		t.equal(_left(), "", called)
		await wait(4)
		_no_errors(called)
	await finish()


## Kites that are here show as before, also those that come after a restart with the same names.
func test_the_new_kites_show(check: Check) -> void:
	await begin(check)
	await _begin_flight()
	var kites := await _begin_flight()
	for what: Array in [["attack_warned", kites[1], kites[0]], ["attack_warned", kites[1], kites[2]], ["kite_opened", kites[1], 2.0],
			["kite_stalled", kites[0]], ["bell_answered", kites[1], kites[1].position, false], ["bell_answered", null, kites[1].position, true]]:
		_say(what)
		t.ok(not _left().is_empty(), "%s shows" % what[0])
		if what[0] == "attack_warned":
			# A second whistle of the same kite, and its end.
			_say(what)
			Events.attack_ended.emit(kites[1])
			t.equal(_left(), "", "and ends")
		display().clear()
		await wait(1)
	_no_errors("here")
	await finish()
