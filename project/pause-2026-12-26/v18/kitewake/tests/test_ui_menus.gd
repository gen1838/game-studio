extends "res://tests/test_ui_hands.gd"
## Every menu with the gamepad alone, the keys alone and the mouse alone.


func test_title_and_pause_by_pad(check: Check) -> void:
	await begin(check)
	t.equal(chosen(), "Fly", "the title starts on its first button")
	all_reachable("title")
	await pad(JOY_BUTTON_A)
	await through_talk()
	t.equal(Game.phase, Game.FLYING, "A on Fly starts a flight")
	t.ok(UiDevice.pad, "buttons are named for the gamepad")
	await stick(JOY_AXIS_LEFT_Y, 1.0)
	await wait(20)
	await pad(JOY_BUTTON_START)
	t.equal(Game.phase, Game.PAUSED, "Start pauses")
	await wait(30)
	t.equal(chosen(), "Fly on", "a stick still held from flying does not move the choice")
	await stick(JOY_AXIS_LEFT_Y, 0.0)
	all_reachable("pause")
	await pad(JOY_BUTTON_B)
	t.equal(Game.phase, Game.FLYING, "B resumes")
	await finish()


func test_settings_by_pad(check: Check) -> void:
	await begin(check)
	await fly_high()
	await pad(JOY_BUTTON_START)
	await pad(JOY_BUTTON_DPAD_DOWN)
	await pad(JOY_BUTTON_DPAD_DOWN)
	await pad(JOY_BUTTON_A)
	t.equal(screen(), "UiSettings", "A opens the settings")
	for group: Array in Options.GROUPS:
		all_reachable("settings, %s" % group[0])
		await pad(JOY_BUTTON_RIGHT_SHOULDER)
	await pad(JOY_BUTTON_DPAD_DOWN)
	await pad(JOY_BUTTON_A)
	t.equal(chosen(), "Turn up and down round", "A goes into the rows")
	await pad(JOY_BUTTON_DPAD_RIGHT)
	t.ok(Options.on("invert_y"), "right switches a row on")
	await pad(JOY_BUTTON_DPAD_DOWN)
	await pad(JOY_BUTTON_DPAD_RIGHT)
	t.near(Options.num("stick_speed"), 1.1, 0.001, "right raises an amount by one step")
	await pad(JOY_BUTTON_B)
	t.equal(chosen(), "Flying", "B leaves the rows")
	await pad(JOY_BUTTON_B)
	t.equal([screen(), Game.phase], ["UiPause", Game.PAUSED], "B closes the settings and stays paused")
	await pad(JOY_BUTTON_A)
	t.equal(screen(), "UiSettings", "the choice was still on Settings")
	await pad(JOY_BUTTON_START)
	await wait(3)
	t.equal([screen(), Game.phase], ["UiPause", Game.PAUSED], "Start in the settings goes back one level and does not resume")
	await finish()


func test_other_button_for_slip(check: Check) -> void:
	await begin(check)
	await fly_high()
	await pad(JOY_BUTTON_START)
	ui.call(&"_do", &"settings")
	await wait(2)
	top().call(&"_enter_rows", "buttons")
	await wait(2)
	t.equal(chosen(), "Slip aside", "the first button that can change")
	await pad(JOY_BUTTON_A)
	await wait(6)
	await pad(JOY_BUTTON_X)
	await wait(3)
	t.equal(Options._code(Options.event_of(&"slip", true)), "button:2", "slip is on X now")
	t.equal(button_name(&"line", "pad"), "A", "what was on X took A")
	t.equal(Game.progress["settings"].get("buttons"), {"slip/pad": "button:2", "line/pad": "button:0"}, "both are saved")
	Options.apply(t.tree)
	t.equal(Options._code(Options.event_of(&"slip", true)), "button:2", "it stays after a new start")
	Options.reset_buttons()
	t.equal(Options._code(Options.event_of(&"slip", true)), "button:0", "and can be taken back")
	await finish()


func test_menus_by_keys(check: Check) -> void:
	await begin(check)
	await fly_high()
	await key(KEY_ESCAPE)
	t.equal(Game.phase, Game.PAUSED, "Escape pauses")
	t.ok(not UiDevice.pad, "buttons are named for the keys")
	await key(KEY_ESCAPE)
	await wait(2)
	t.equal(Game.phase, Game.FLYING, "Escape resumes")
	await key(KEY_ESCAPE)
	await key(KEY_S)
	await key(KEY_DOWN)
	await key(KEY_ENTER)
	t.equal(screen(), "UiSettings", "S, down and Enter open the settings")
	await key(KEY_ENTER)
	await key(KEY_ESCAPE)
	await wait(3)
	t.equal([screen(), chosen()], ["UiSettings", "Help"], "Escape in the rows leaves only the rows")
	await key(KEY_ESCAPE)
	await wait(3)
	t.equal([screen(), Game.phase], ["UiPause", Game.PAUSED], "Escape closes the settings and stays paused")
	await finish()


func test_menus_by_mouse(check: Check) -> void:
	await begin(check)
	await fly_high()
	Game.pause()
	await wait(2)
	await click(button("Settings"))
	t.equal(screen(), "UiSettings", "a click opens the settings")
	await click(button("Hearing"))
	await wait(2)
	var amount := row(1)
	var bar := amount._bar()
	await click(amount, Vector2(bar.position.x + bar.size.x * 0.25, amount.size.y * 0.5))
	t.near(Options.num("volume_music"), 0.25, 0.001, "a click on the bar sets the amount")
	await click(button("Seeing"))
	await wait(2)
	await click(row(0), Vector2(row(0)._area().end.x - 14.0, row(0).size.y * 0.5))
	await wait(4)
	t.equal(UiLook.text_scale, 1.25, "larger text comes at once")
	t.equal(chosen(), "Text size", "and the choice stays where it was")
	await click(button("Back"))
	if screen() == "UiSettings":
		await click(button("Back"))
	t.equal(screen(), "UiPause", "Back closes the settings")
	await click(button("Stop and go to the harbour"))
	await wait(2)
	t.equal([screen(), Game.phase], ["UiHarbour", Game.HARBOUR], "a click ends the flight")
	await finish()


func test_harbour_and_book(check: Check) -> void:
	await begin(check)
	Game.to_harbour()
	await wait(2)
	all_reachable("harbour")
	await click(button("The lane book"))
	t.equal(screen(), "UiBook", "a click opens the book")
	all_reachable("book")
	await key(KEY_ESCAPE)
	t.equal(screen(), "UiHarbour", "Escape closes it")
	await key(KEY_ESCAPE)
	t.equal([screen(), Game.phase], ["UiHarbour", Game.HARBOUR], "Escape at the harbour does nothing")
	await click(button("Fly on"))
	await through_talk()
	await wait(2)
	t.equal(Game.phase, Game.FLYING, "a click on Fly on starts the next flight")
	await finish()


func test_talk(check: Check) -> void:
	await begin(check)
	var first := UiFlights.all()[0]
	var has_talk := not UiFlights.talk(first, true).is_empty()
	Game.start_flight(first["name"])
	Game.finish_flight(true)
	await wait(3)
	t.equal(screen(), "UiTalk" if has_talk else "UiHarbour", "a won flight brings the talk that belongs behind it")
	Game.to_title()
	await wait(2)
	use_own_words()
	Game.to_harbour()
	await wait(2)
	var ended := [false]
	var keys: Array[String] = ["talk_1", "talk_2"]
	ui.call(&"_talk", keys, func() -> void: ended[0] = true)
	await wait(2)
	t.equal(screen(), "UiTalk", "a talk opens")
	all_reachable("talk")
	var presses := 0
	while screen() == "UiTalk" and presses < 12:
		await pad(JOY_BUTTON_A)
		presses += 1
	t.ok(ended[0] and screen() == "UiHarbour", "A alone goes through a talk: %s after %d presses" % [screen(), presses])
	t.ok(presses >= 2, "every line waits for a press, found %d" % presses)
	await finish()


## Opens the harbour and the scene with our own question, up to the two buttons.
func _to_question(ended: Array) -> void:
	use_own_words()
	Game.to_harbour()
	await wait(2)
	ui.call(&"_ask", QUESTION, func() -> void: ended.append(true))
	await wait(2)
	t.equal(screen(), "UiTalk", "the question starts with its talk")
	await through_talk()
	t.equal(screen(), "UiChoice", "and then asks")


func _answer() -> Variant:
	return Game.progress["flags"].get("test_answer")


func test_choice_by_pad(check: Check) -> void:
	await begin(check)
	var ended: Array = []
	await _to_question(ended)
	var none := ui.get_viewport().gui_get_focus_owner()
	t.ok(none == null, "no button is chosen beforehand")
	await wait(60)
	for i: int in 3:
		await pad(JOY_BUTTON_A)
	t.equal([screen(), _answer()], ["UiChoice", null], "A alone decides nothing")
	await wait(1200)
	t.equal([screen(), _answer()], ["UiChoice", null], "nothing happens after twenty seconds: no timer")
	t.ok(button("Here") != null and button("There") != null, "both buttons")
	var words := top().find_children("*", "Label", true, false).map(func(each: Label) -> String: return each.text)
	for each: String in ["scene_2", "scene_here_hint", "scene_there_hint"]:
		t.ok(WORDS[each]["text"] in words, "it says \"%s\"" % WORDS[each]["text"])
	await pad(JOY_BUTTON_B)
	t.equal(screen(), "UiTalk", "B leads back into the talk")
	await through_talk()
	await wait(30)
	await pad(JOY_BUTTON_DPAD_RIGHT)
	t.equal(chosen(), "There", "right chooses the right one")
	all_reachable("choice")
	await pad(JOY_BUTTON_A)
	t.equal(_answer(), "there", "A saves the answer")
	t.equal([screen(), (top() as UiTalk).now()["text"]], ["UiTalk", WORDS["end_there_1"]["text"]], "the talk that belongs to it follows")
	await through_talk()
	t.equal([screen(), ended.size()], ["UiHarbour", 1], "then the harbour, once")
	await finish()


func test_choice_by_keys(check: Check) -> void:
	await begin(check)
	await _to_question([])
	await wait(30)
	await key(KEY_ENTER)
	t.equal([screen(), _answer()], ["UiChoice", null], "Enter alone decides nothing")
	await key(KEY_LEFT)
	t.equal(chosen(), "Here", "left chooses the left one")
	await key(KEY_RIGHT)
	t.equal(chosen(), "There", "right goes over to the other")
	await key(KEY_LEFT)
	await key(KEY_ENTER)
	t.equal(_answer(), "here", "Enter saves the answer")
	await finish()


func test_choice_by_mouse(check: Check) -> void:
	await begin(check)
	await _to_question([])
	await click(button("There"))
	t.equal([screen(), _answer()], ["UiChoice", null], "a click that was meant for the talk before does not decide")
	await wait(30)
	await click(button("There"))
	t.equal(_answer(), "there", "a click saves the answer")
	await finish()


func test_open_question_comes_before_the_next_flight(check: Check) -> void:
	await begin(check)
	var asks := {"name": "asks", "order": 27, "choice": QUESTION}
	var next := {"name": "next", "order": 28}
	var flights: Array[Dictionary] = [asks, next]
	t.equal(UiFlights.open_question(next, flights), {}, "nothing is open while the flight before is not won")
	Game.progress["flights"]["asks"] = {"won": true}
	t.equal(UiFlights.open_question(next, flights), QUESTION, "won, but the player left before the answer: asked before the next flight")
	t.equal(UiFlights.open_question(asks, flights), {}, "not before the flight that asks it")
	Game.progress["flags"]["test_answer"] = "here"
	t.equal(UiFlights.open_question(next, flights), {}, "answered: not asked again")
	use_own_words()
	t.equal(UiFlights.scene("scene"), ["scene_1", "scene_2"] as Array[String], "the buttons are no part of the talk")
	await finish()


## The real words of the story's one choice are there, whoever changes them.
func test_the_bell_has_its_words(check: Check) -> void:
	await begin(check)
	for start: String in ["a3_bell", "a3_belld", "a3_bells"]:
		t.ok(UiFlights.scene(start).size() >= 4, "the talk %s is there" % start)
	for each: String in ["a3_bell_door", "a3_bell_sunday"]:
		t.ok(Words.has(each) and Words.has(each + "_hint"), "%s and its price" % each)
	await finish()
