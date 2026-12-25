extends "res://tests/test_ui_hands.gd"
## What shows in flight: lines from the air, warnings, prompts and the mirror.


func test_air_line_gives_way_to_a_warning(check: Check) -> void:
	await begin(check)
	use_own_words()
	await fly_high()
	var line := display().air_line
	var rival := Game.world.add_kite(&"rival", null, {"position": [0, 900, 100]})
	Events.line_spoken.emit("barnaby", "must")
	await wait(3)
	t.ok(line.visible, "a line shows")
	Events.attack_warned.emit(rival, Game.world.player)
	await wait(3)
	t.ok(not line.visible, "the whistle takes it away")
	t.ok(display().mirror.in_danger(), "and hangs out the pennant")
	Events.line_spoken.emit("barnaby", "plain")
	await wait(3)
	Events.attack_ended.emit(rival)
	await wait(4)
	t.ok(line.visible and line._now["text"] == WORDS["must"]["text"], "a line that must be heard comes back: %s" % line._now)
	await wait(300)
	t.ok(not line.visible, "it goes, and chatter from the attack is dropped: %s" % line._now)
	Events.attack_warned.emit(rival, Game.world.player)
	await wait(3)
	t.ok(display().mirror.in_danger(), "warned again")
	await wait(600)
	t.ok(display().mirror.in_danger(), "a warning lasts as long as the attack, however long that is")
	Game.pause()
	await wait(3)
	Game.resume()
	t.ok(display().mirror.in_danger(), "a pause does not end it")
	Events.attack_ended.emit(rival)
	t.ok(not display().mirror.in_danger(), "the end of the attack does")
	await finish()


func test_no_warning_is_left_behind(check: Check) -> void:
	await begin(check)
	for leave: Callable in [Game.restart, Game.to_harbour, Game.to_title]:
		await fly_high()
		var mirror := display().mirror
		var rival := Game.world.add_kite(&"rival", null, {"position": [0, 900, 100]})
		var other := Game.world.add_kite(&"rival_2", null, {"position": [50, 900, 100]})
		var friend := Game.world.add_kite(&"jory", null, {"position": [50, 900, 0]})
		Events.attack_warned.emit(rival, Game.world.player)
		Events.attack_warned.emit(other, friend)
		t.ok(mirror.in_danger() and mirror.others.size() == 1, "two attacks")
		leave.call()
		t.ok(not mirror.in_danger() and mirror.others.is_empty(), "%s forgets both" % leave.get_method())
		await wait(3)
	await finish()


func test_prompts_come_and_go(check: Check) -> void:
	await begin(check)
	use_own_words()
	await fly_high()
	var prompt := display().prompt
	Events.goal_changed.emit("goal")
	await wait(3)
	t.ok(prompt.visible, "a goal shows")
	await wait(400)
	t.ok(not prompt.visible, "a goal without a button goes after a while")
	prompt.show_line("Spread your wings", &"spread")
	await wait(400)
	t.ok(prompt.visible, "a button that is being taught stays")
	await stick(JOY_AXIS_RIGHT_Y, 0.9)
	t.equal(prompt._glyph.spoken(), "LT", "named for the gamepad")
	await stick(JOY_AXIS_RIGHT_Y, 0.0)
	await key(KEY_F9)
	t.equal(prompt._glyph.spoken(), "Space", "named for the keys as soon as one is used")
	Events.goal_changed.emit("")
	await wait(3)
	t.ok(prompt._done and prompt.visible, "a tick when it is done")
	await wait(60)
	t.ok(not prompt.visible, "then it is gone")
	await finish()


func test_prompt_ends_when_it_is_done(check: Check) -> void:
	await begin(check)
	await fly_high()
	var prompt := display().prompt
	prompt.show_line("[slip] when he whistles", &"")
	await wait(80)
	t.equal([prompt.action, prompt.words], [&"slip", "When he whistles"], "words can name their button")
	# Only a real kite says what its pilot asks for; the stand-in in core/standin/ does not.
	if &"asked" not in Game.world.player:
		await finish()
		return
	Input.action_press(&"slip")
	Input.action_press(&"slip_left")
	await wait(4)
	t.ok(prompt._done, "slipping ends it")
	Input.action_release(&"slip")
	Input.action_release(&"slip_left")
	await wait(60)
	t.ok(not prompt.visible, "gone after the tick")
	await finish()


func test_pause_keeps_the_goal(check: Check) -> void:
	await begin(check)
	use_own_words()
	await fly_high()
	Events.goal_changed.emit("goal")
	Events.goal_changed.emit("[spread] Slow down first")
	await wait(2)
	t.equal(display().prompt.goal, WORDS["goal"]["text"], "a hint about a button does not replace the goal")
	Game.pause()
	await wait(2)
	t.equal((top() as UiPause).goal, WORDS["goal"]["text"], "the pause menu says the goal")
	Game.resume()
	await fly_high()
	t.equal(display().prompt.goal, "", "a new flight starts without the old goal")
	await finish()


func test_mirror_only_with_somebody_behind(check: Check) -> void:
	await begin(check)
	await fly_high()
	var mirror := display().mirror
	var me := Game.world.player
	t.ok(not mirror.is_out(), "alone: no mirror")
	var rival := Game.world.add_kite(&"rival", null, {"position": [0, 900, -300]})
	await _hold(rival, Vector3(0, 0, -150), 70)
	t.ok(not mirror.is_out(), "somebody ahead: the way ahead stays free")
	await _hold(rival, Vector3(10, 0, 100), 5)
	t.ok(mirror.is_out(), "somebody behind: it comes out")
	await _hold(rival, Vector3(0, 0, -150), 20)
	t.ok(mirror.is_out(), "it stays for a moment, so that it does not flicker")
	await _hold(rival, Vector3(0, 0, -150), 60)
	t.ok(not mirror.is_out(), "then it goes")
	await _hold(rival, Vector3(0, 0, 900), 5)
	t.ok(not mirror.is_out(), "too far behind to matter")
	Events.attack_warned.emit(rival, me)
	await _hold(rival, Vector3(0, 0, 900), 5)
	t.ok(mirror.is_out(), "a whistle always brings it out")
	Events.attack_ended.emit(rival)
	await _hold(rival, Vector3(0, 0, -150), 70)
	t.ok(not mirror.is_out(), "gone again")
	Options.put("mirror", "off")
	await _hold(rival, Vector3(0, 0, 100), 5)
	t.ok(not mirror.is_out(), "switched off it stays away")
	Events.bell_answered.emit(rival, me.global_position + me.global_basis.z * 200.0, false)
	await wait(50)
	t.ok(mirror.is_out(), "but a bell behind has no other place")
	await finish()


## Keeps a kite at a place as the player sees it, for some ticks.
func _hold(kite: Node3D, away: Vector3, ticks: int) -> void:
	for i: int in ticks:
		var at := Game.world.player.global_transform * away
		Game.world.put(kite, {"position": [at.x, at.y, at.z]})
		await t.ticks(1)
	await t.tree.process_frame


func test_names_without_a_portrait(check: Check) -> void:
	await begin(check)
	use_own_words()
	await fly_high()
	var line := display().air_line
	var faces := UiFaces.new()
	t.ok(faces.picture("otto") == null and faces.picture("barnaby") != null, "who has a portrait")
	t.equal(faces.name_of("otto"), "Otto", "a name without an entry in names.json")
	t.equal(faces.name_of("book"), "", "the lane book is a page and has no name")
	line.say("otto", "Mind the goat.")
	await wait(3)
	var narrow := line.size.x
	t.ok(line.visible and line._face_room() < 10.0, "no room is kept for a portrait that does not exist")
	line.clear()
	line.say("barnaby", "Mind the goat.")
	await wait(3)
	t.ok(line._face_room() > 60.0 and line.size.x > narrow + 50.0, "and it is kept for one that does")
	await finish()
