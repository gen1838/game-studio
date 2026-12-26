extends RefCounted
## Effects of a flight that has ended hear nothing more. A signal that ends the flight still goes on to the
## old effects in the same tick, before they are freed.

class Level:
	extends RefCounted
	func think(_kite: Node3D, _delta: float) -> KiteInput:
		return KiteInput.new()


## Everything a fight says, from one kite to another.
func _tell_all(me: Node3D, other: Node3D) -> void:
	Events.attack_warned.emit(other, me)
	Events.bolt_fired.emit(other, Vector3(0, 300, 0), Vector3(0, 0, 90))
	Events.bolt_hit.emit(me, other, 1.0, Vector3(0, 300, 0))
	Events.hull_changed.emit(me, 40.0)
	Events.kite_slipped.emit(me, Vector2.RIGHT)
	Events.bell_rung.emit(other, Vector3(0, 300, 0))
	Events.bell_answered.emit(other, Vector3(0, 300, 0), false)
	Events.attack_ended.emit(other)


## Only the effects are judged here: sound speaks up about kites outside the tree as well.
func _no_error(t: Check, when: String) -> void:
	for error: String in t.errors():
		t.ok("look/effects" not in error, "%s: %s" % [when, error])


func _begin(t: Check) -> Array[Node3D]:
	# Real steam, seeds and wakes.
	Game.start_flight("pascos_stairs", 1)
	Game.world.flight["wake"] = true
	var other := Game.world.add_kite(&"check_other", Level.new(), {"position": [0, 330, -40]})
	await t.ticks(20)
	_tell_all(Game.world.player, other)
	await t.ticks(5)
	return [Game.world.player, other]


## Still in the tick in which the flight ends.
func test_signals_after_the_end(t: Check) -> void:
	for way: String in ["restart", "harbour", "title"]:
		var kites := await _begin(t)
		var old := Game.world.get_node(^"Effects")
		match way:
			"harbour": Game.to_harbour()
			"title": Game.to_title()
			"restart": Game.restart()
		t.ok(not old.is_inside_tree(), "%s: the old effects have left the tree" % way)
		_tell_all(kites[0], kites[1])
		_no_error(t, way)
		await t.ticks(3)
		t.ok(not is_instance_valid(old), "%s: the old effects are gone" % way)
	Game.to_harbour()


## The signal itself ends the flight: whoever listens after that still gets it.
func test_a_signal_ends_the_flight(t: Check) -> void:
	for called: String in ["bolt_fired", "bolt_hit", "hull_changed", "bell_rung", "attack_warned", "kite_slipped"]:
		var end := func(..._values: Array) -> void: Game.to_harbour()
		# Connected before the flight, so it is asked before the effects.
		Events.connect(called, end, CONNECT_ONE_SHOT)
		Game.start_flight("pascos_stairs", 1)
		await t.ticks(3)
		var me := Game.world.player
		var other := Game.world.add_kite(&"check_other", Level.new(), {"position": [0, 330, -40]})
		_tell_all(me, other)
		_no_error(t, called)
		await t.ticks(3)
		t.ok(Game.world.get_node_or_null(^"Effects") == null, "%s ended the flight" % called)
	Game.to_harbour()


class Friend:
	extends Level
	var friend := true


## Red says "this one attacks you": the pennant and the bolts of a rival, never those of a friend who helps you.
func test_a_friend_is_never_red(t: Check) -> void:
	Game.start_flight("first_flight", 7)
	var rival := Game.world.add_kite(&"check_rival", Level.new(), {"position": [0, 300, -80]})
	var friend := Game.world.add_kite(&"check_friend", Friend.new(), {"position": [40, 300, -80]})
	await t.ticks(3)
	t.ok(friend.is_friend() and not rival.is_friend(), "one is a friend, the other is not")
	var bolts: BoltsLook = Game.world.get_node(^"Effects").bolts
	for kite: Node3D in [rival, friend, Game.world.player]:
		bolts.clear()
		Events.attack_warned.emit(kite, rival if kite == friend else Game.world.player)
		Events.bolt_fired.emit(kite, kite.position, Vector3(0, 90, 0))
		t.ok(bolts._flying.size() == 1 and bolts._flying[0]["hostile"] == (kite == rival), "%s: his bolt is red only if he is the rival" % kite.name)
		var look := kite.get_node_or_null(^"Look")
		if kite != Game.world.player:
			t.ok(look != null and look.has_method(&"set_pennant"), "%s has a look" % kite.name)
			t.ok(look != null and look.get(&"_pennant_up") == (kite == rival), "%s: his pennant is up only if he is the rival" % kite.name)
		Events.attack_ended.emit(kite)
	# He aims at your friend and not at you: no pennant, but his bolt is still one to keep away from.
	bolts.clear()
	Events.attack_warned.emit(rival, friend)
	Events.bolt_fired.emit(rival, rival.position, Vector3(0, 90, 0))
	t.ok(rival.get_node(^"Look").get(&"_pennant_up") == false, "a rival who aims at a friend raises no pennant")
	t.ok(bolts._flying[0]["hostile"] == true, "his bolt is red all the same")
	Game.to_harbour()


## The line goes out at a throw and comes in by itself; a caught crate hangs on it until its node is gone.
func test_the_line_holds_a_crate(t: Check) -> void:
	Game.start_flight("first_flight", 7)
	var me := Game.world.player
	me.pilot = Level.new()
	await t.ticks(3)
	var line: LineLook = Game.world.get_node(^"Effects").line
	t.ok(not line.visible, "no line before a throw")
	Events.line_thrown.emit(me)
	await t.ticks(10)
	t.ok(line.visible, "it is out after a throw")
	await t.ticks(60)
	t.ok(not line.visible, "it is in again a second later")
	var crate := Node3D.new()
	Game.world.add_child(crate)
	crate.add_to_group(LineLook.CRATES)
	crate.position = me.position + Vector3(0, -3, -5)
	Events.line_caught.emit(me, "crate")
	await t.ticks(90)
	t.ok(line.visible, "it holds the crate")
	var second := Node3D.new()
	Game.world.add_child(second)
	second.add_to_group(LineLook.CRATES)
	second.position = me.position + Vector3(0, -6, -9)
	Events.line_thrown.emit(me)
	Events.line_caught.emit(me, "crate")
	await t.ticks(3)
	var other: LineLook = Game.world.get_node(^"Effects").line
	t.ok(other != line and line._held == crate and other._held == second, "a second crate gets a line of its own")
	Options.put("reduce_motion", true)
	Game.pause()
	Game.resume()
	t.ok(line._calm and other._calm, "both lines hear of less motion")
	Options.put("reduce_motion", false)
	crate.free()
	await t.ticks(3)
	t.ok(not line.visible, "no crate, no line")
	Game.to_harbour()


class Mirror:
	extends Patrol
	func think(_kite: Node3D, _delta: float) -> KiteInput:
		return KiteInput.new()


## One glint for each signal, seen only from the side the mirror faces.
func test_a_mirror_glints(t: Check) -> void:
	Game.start_flight("first_flight", 7)
	var her := Game.world.add_kite(&"check_vesna", null, {"position": [0, 300, -80]})
	var patrol := Mirror.new()
	patrol.lamp = false
	her.pilot = patrol
	await t.ticks(5)
	var marks: MarksLook = Game.world.get_node(^"Effects").marks
	var glints := func() -> int: return marks._marks.filter(func(mark: MarksLook.Mark) -> bool: return mark.kind == MarksLook.GLINT).size()
	var to := Game.get_viewport().get_camera_3d().global_position - her.position
	patrol.lamp_way = -to.normalized()
	patrol.mirror_glints.emit()
	t.equal(glints.call(), 0, "turned away: nothing to see")
	patrol.lamp_way = to.normalized()
	patrol.mirror_glints.emit()
	t.equal(glints.call(), 1, "turned to you: one glint")
	Game.to_harbour()


## The great bell draws one stroke of its own and steam from its chimney, and all of it ends by itself.
func test_the_great_bell_ends(t: Check) -> void:
	Game.start_flight("first_flight", 7)
	await t.ticks(3)
	var effects := Game.world.get_node(^"Effects")
	var at := Game.world.player.position + Vector3(20, 0, -60)
	Effects.great_bell(at)
	Effects.steam_puff(at, 1.0)
	await t.ticks(3)
	var bells: BellGlow = effects.bells
	var marks: MarksLook = effects.marks
	t.equal(bells._ringing.size(), 1, "one stroke of the bell")
	t.ok(marks._marks.size() > 0, "steam from the chimney")
	await t.ticks(340)
	t.equal(bells._ringing.size(), 0, "the bell is over after its time")
	t.equal(marks._marks.size(), 0, "the steam is gone")
	Game.to_harbour()


## The cloud takes somebody: a ring all the way round, with "Less motion" as well, where it stands above the cloud.
func test_a_splash_goes_all_round(t: Check) -> void:
	Game.start_flight("first_flight", 7)
	await t.ticks(3)
	var marks: MarksLook = Game.world.get_node(^"Effects").marks
	for calm: bool in [false, true]:
		marks.clear()
		marks.be_calm(calm)
		var at := Vector3(0, 100, 0)
		marks.splash(at)
		var turns: Array = marks._marks.map(func(mark: MarksLook.Mark) -> float: return fposmod(atan2(mark.at.z - at.z, mark.at.x - at.x), TAU))
		turns.sort()
		var widest: float = turns[0] + TAU - turns[-1]
		for i in range(1, turns.size()):
			widest = maxf(widest, turns[i] - turns[i - 1])
		t.ok(widest < PI * 0.5, "calm %s: a gap of %.0f degrees" % [calm, rad_to_deg(widest)])
		if calm:
			for mark: MarksLook.Mark in marks._marks:
				t.ok(mark.speed == Vector3.ZERO and mark.at.y > at.y + 2.0, "it stands, above the cloud")
	Game.to_harbour()


## Whoever rings and then falls takes the light with him. In cloud, and for a false bell, it stays where it was struck.
func test_the_bell_light_stays_with_a_kite_in_sight(t: Check) -> void:
	for calm: bool in [false, true]:
		Game.load_progress("")
		Options.put("reduce_motion", calm)
		Game.start_flight("first_flight", 7)
		var me := Game.world.player
		me.pilot = Level.new()
		var other := Game.world.add_kite(&"check_other", Level.new(), {"position": [0, 330, -40]})
		other.set_physics_process(false)
		var bells: BellGlow = Game.world.get_node(^"Effects").bells
		for called: String in ["in sight", "in cloud", "false"]:
			var words := "%s, %s: " % ["less motion" if calm else "normal", called]
			bells.clear()
			var struck := me.global_position + Vector3(-20, 0, -60)
			_put(other, struck)
			if called == "false":
				Events.bell_answered.emit(other, struck, true)
			else:
				Events.bell_rung.emit(other, struck)
			await t.ticks(3)
			_put(other, struck + Vector3(45, -25, 0))
			other.set(&"_in_cloud", called == "in cloud")
			await t.ticks(2)
			await _as_drawn(t)
			t.equal(bells._ringing.size(), 1, words + "one light")
			var now := _beside(bells, other.global_position)
			var then := _beside(bells, struck)
			if called == "in sight":
				t.ok(now < 0.5 and then > 10.0, words + "with him: %.1f degrees from him, %.1f from there" % [now, then])
			else:
				t.ok(then < 0.5 and now > 10.0, words + "where it was struck: %.1f degrees from there, %.1f from him" % [then, now])
		other.set(&"_in_cloud", false)
		Events.bell_rung.emit(other, other.global_position)
		await t.ticks(2)
		Game.world.remove_kite(other)
		await t.ticks(3)
		_no_error(t, "he is gone while his bell rings")
		Game.to_harbour()
	Game.load_progress("")


func _put(kite: Node3D, at: Vector3) -> void:
	kite.global_position = at
	kite.reset_physics_interpolation()


## What a picture shows stands only after every _process. `process_frame` comes before them: read there, the light
## is still the one of the picture before, and without a window there may be several ticks between two pictures.
func _as_drawn(t: Check) -> void:
	var last := Last.new()
	last.process_priority = 1000
	t.tree.root.add_child(last)
	await last.done
	last.queue_free()


class Last:
	extends Node
	signal done
	func _process(_delta: float) -> void:
		done.emit()


## Degrees between the light and a place, seen from the camera.
func _beside(bells: BellGlow, place: Vector3) -> float:
	var camera := bells.get_viewport().get_camera_3d().get_global_transform_interpolated().origin
	var light: Node3D = bells._ringing[-1]["shown"]
	return rad_to_deg((light.global_position - camera).angle_to(place - camera))


## What hangs beside him from the start, marked "tied", has its rope without a throw, and leaves the thrown line free.
func test_a_tied_load_has_a_rope(t: Check) -> void:
	Game.start_flight("first_flight", 7)
	var me := Game.world.player
	me.pilot = Level.new()
	var bell := Node3D.new()
	bell.set_meta(LineLook.TIED, Vector3(0.0, 0.1, 0.0))
	Game.world.add_child(bell)
	bell.add_to_group(LineLook.CRATES)
	bell.position = me.position + Vector3(2.3, 0.2, 0.0)
	await t.ticks(5)
	await _as_drawn(t)
	var effects := Game.world.get_node(^"Effects")
	var rope: LineLook = effects.line
	t.ok(rope.visible and rope._held == bell, "the rope is there by itself")
	Events.line_thrown.emit(me)
	await t.ticks(3)
	await _as_drawn(t)
	t.ok(effects.line != rope and effects.line.visible and rope.visible, "a throw takes another line")
	bell.free()
	await t.ticks(3)
	await _as_drawn(t)
	t.ok(not rope.visible, "no bell, no rope")
	Game.to_harbour()


## Scraps of cloud only inside a cloud; "Less motion" reaches what already falls and what comes later.
func test_scraps_only_in_cloud(t: Check) -> void:
	Game.load_progress("")
	Options.put("reduce_motion", true)
	Game.start_flight("the_letter", 1)
	var me := Game.world.player
	me.pilot = Level.new()
	var mist: WeatherLook = Game.world.get_node(^"Effects").mist
	var clear := Vector3(0, 262, 200)
	var inside := Vector3(10, 205, 690)
	t.ok(Air.sample(clear).cloud < 0.05 and Air.sample(inside).cloud > 0.9, "the two places are clear and in cloud")
	for place: Vector3 in [clear, inside, clear]:
		Game.world.put(me, {"position": [place.x, place.y, place.z], "yaw": 0, "speed": 26})
		await t.ticks(5)
		await _as_drawn(t)
		var there := Air.sample(mist.get_viewport().get_camera_3d().get_global_transform_interpolated().origin).cloud
		t.equal(mist.visible, there > 0.5, "scraps where the cloud is %.2f" % there)
	var snow := WeatherLook.snow()
	Game.world.add_child(snow)
	t.equal((snow.material_override as ShaderMaterial).get_shader_parameter(&"calm"), 1.0, "less motion: snow that comes later")
	WeatherLook.be_calm(false)
	t.equal((snow.material_override as ShaderMaterial).get_shader_parameter(&"calm"), 0.0, "and back, while it falls")
	Game.to_harbour()
	Game.load_progress("")


## Whoever carries a lamp gets no pale edge at night; whoever has none keeps it.
func test_a_lamp_takes_the_night_edge(t: Check) -> void:
	Game.start_flight("first_flight", 7)
	Game.world.player.pilot = Level.new()
	var looks: Array[KiteModel] = []
	for lamp: bool in [true, false]:
		var pilot := Patrol.new()
		pilot.lamp = lamp
		var kite := Game.world.add_kite(StringName("check_%s" % lamp), pilot, {"position": [0, 330, -60]})
		looks.append(kite.get_node(^"Look") as KiteModel)
	await t.ticks(5)
	await _as_drawn(t)
	t.equal([looks[0].lamp, looks[1].lamp], [true, false], "only the one with a lamp")
	Game.to_harbour()
