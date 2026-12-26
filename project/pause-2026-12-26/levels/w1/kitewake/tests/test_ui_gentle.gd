extends "res://tests/test_ui_hands.gd"
## "Gentle": the setting that moves three others, and the offer after two losses in the same fight.

const THREE: Array[String] = ["help_warning", "help_damage", "help_aim"]


func _three() -> Array:
	return THREE.map(func(each: String) -> Variant: return Options.value(each))


func _asks() -> void:
	await begin(t)
	ui.set(&"_gentle", UiGentle.new())
	# Only while somebody plays; other checks lose fights without being asked.
	Game.pause_without_focus = true


func _done() -> void:
	Game.pause_without_focus = false
	await finish()


## The player falls in a step of this kind, and the flight begins again.
func _lose(against: Variant = "barnaby", piece := "fight", reason := "bolt") -> void:
	var step: int = Game.world.runner.get(&"step")
	Game.world.flight["steps"][step] = {"id": "here", "piece": piece, "against": against}
	Events.kite_fell.emit(Game.world.player, reason)
	await wait(int(Rules.num("sky.restart_time") * 60.0) + 12)


func _start(flight := "the_letter") -> void:
	Game.start_flight(flight)
	await wait(6)


func test_gentle_is_three_settings(check: Check) -> void:
	await begin(check)
	var usual := _three()
	t.ok(not Options.on("gentle"), "off at first")
	Options.put("gentle", true)
	t.equal(_three(), [1.5, 0.5, true], "longer, half, kinder")
	for key: String in ["help_warning", "help_damage"]:
		t.ok(Options.ALL[key][3].any(func(each: Array) -> bool: return each[0] == Options.value(key)), "%s has a word for it" % key)
	Options.put("gentle", false)
	t.equal(_three(), usual, "off again")
	t.equal(Game.progress["settings"], {}, "and nothing is left behind")
	Options.put("help_damage", 0.0)
	Options.put("help_warning", 2.0)
	Options.put("gentle", true)
	t.equal(_three(), [2.0, 0.0, true], "nobody loses help they had")
	Game.progress["settings"] = JSON.parse_string(JSON.stringify(Game.progress["settings"]))
	Options.put("gentle", false)
	t.equal(_three(), [2.0, 0.0, false], "off gives back what was there, also from a save")
	Options.put("help_aim", true)
	t.ok(Options.on("gentle"), "all three by hand is the same thing")
	await finish()


func test_gentle_in_pause_and_settings(check: Check) -> void:
	await begin(check)
	await fly_high()
	await pad(JOY_BUTTON_START)
	for i: int in 3:
		await pad(JOY_BUTTON_DPAD_DOWN)
	t.equal(chosen(), "Gentle", "it stands in the pause menu")
	all_reachable("pause")
	await pad(JOY_BUTTON_A)
	t.ok(Options.on("gentle"), "one press on")
	await pad(JOY_BUTTON_A)
	t.ok(not Options.on("gentle"), "one press off")
	ui.call(&"_do", &"settings")
	await wait(2)
	top().call(&"_enter_rows", "help")
	await wait(2)
	t.equal(chosen(), "Gentle", "and first under Help")
	await pad(JOY_BUTTON_DPAD_RIGHT)
	t.equal(_named("Damage to you"), "Damage to you: Half", "the other rows follow")
	await pad(JOY_BUTTON_B)
	await pad(JOY_BUTTON_B)
	t.equal(screen(), "UiPause", "back")
	t.equal(_named("Gentle"), "Gentle: On", "the pause menu knows")
	await finish()


func _named(title: String) -> String:
	for each: Node in top().find_children("*", "Control", true, false):
		if each is UiRow and (each as UiRow).title() == title:
			return (each as UiRow).accessibility_name
	return ""


func test_offer_after_two_losses(check: Check) -> void:
	t = check
	await _asks()
	await _start()
	await _lose()
	t.equal([screen(), Game.phase], ["", Game.FLYING], "one loss is nothing")
	await _lose()
	t.equal([screen(), Game.phase], ["UiOffer", Game.PAUSED], "after two the fight stands still and it asks")
	var said := top().find_children("*", "Label", true, false).map(func(each: Label) -> String: return each.text)
	for each: String in ["gentle_asks", "gentle_note", "gentle_yes_hint", "gentle_no_hint"]:
		t.ok(UiText.of(each) in said, "it says %s" % each)
	await wait(40)
	await pad(JOY_BUTTON_A)
	t.equal([screen(), Options.on("gentle")], ["UiOffer", false], "A alone decides nothing")
	await pad(JOY_BUTTON_DPAD_LEFT)
	t.equal(chosen(), "Gentle", "left")
	all_reachable("offer")
	await pad(JOY_BUTTON_A)
	t.equal([screen(), Game.phase, Options.on("gentle")], ["", Game.FLYING, true], "taken, and on it goes")
	Options.put("gentle", false)
	await _lose()
	await _lose()
	t.equal(screen(), "", "once for a flight, also when it was taken and switched off")
	await _done()


func test_offer_refused(check: Check) -> void:
	t = check
	await _asks()
	await _start()
	await _lose()
	await _lose()
	await pad(JOY_BUTTON_START)
	t.equal([screen(), Game.phase], ["UiOffer", Game.PAUSED], "a press meant for the fight does not send it away")
	await wait(40)
	await key(KEY_ESCAPE)
	await wait(3)
	t.equal([screen(), Game.phase, Options.on("gentle")], ["", Game.FLYING, false], "Escape: as it was")
	ui.set(&"_gentle", UiGentle.new())
	await _lose()
	await _lose()
	t.equal(screen(), "", "never again for this flight, not even after a new start of the game")
	await _start("pascos_stairs")
	await _lose()
	await _lose()
	t.equal(screen(), "UiOffer", "another flight may ask")
	await wait(40)
	await pad(JOY_BUTTON_B)
	await wait(3)
	t.equal([screen(), Game.phase, Options.on("gentle")], ["", Game.FLYING, false], "B: as it was")
	await _done()


func test_no_offer(check: Check) -> void:
	t = check
	await _asks()
	await _start()
	await _lose("barnaby")
	await _lose("vesna")
	t.equal(screen(), "", "two different fights")
	await _lose("", "climb", "rock")
	await _lose("", "climb", "rock")
	t.equal(screen(), "", "no fight at all")
	await _start("pascos_stairs")
	Options.put("gentle", true)
	await _lose()
	await _lose()
	t.equal(screen(), "", "it is gentle already")
	Options.put("gentle", false)
	Game.pause_without_focus = false
	ui.set(&"_gentle", UiGentle.new())
	await _lose()
	await _lose()
	t.equal(screen(), "", "simulated pilots are not asked")
	await _done()
