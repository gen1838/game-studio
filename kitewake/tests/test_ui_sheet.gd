extends "res://tests/test_ui_hands.gd"
## Letters read on a deck in flight, and flights that are offered only to some.

const LETTERS := {
	"short": {"who": "maud", "text": "I counted twice.", "where": "letter"},
	"early": {"who": "maud", "text": "Tea is on.", "where": "letter"},
}


func test_a_letter_stays(check: Check) -> void:
	await _begin_on_deck(check)
	var sheet := display().sheet
	Events.line_spoken.emit("barnaby", "must")
	Events.line_spoken.emit("maud", "short")
	await wait(3)
	t.ok(sheet.visible and sheet._pages == ["I counted twice."], "the letter shows: %s" % [sheet._pages])
	t.ok(display().air_line.visible and display().air_line._waiting.is_empty(), "speech goes on beside it, and nobody speaks the letter")
	await wait(1200)
	t.ok(sheet.visible, "after twenty seconds it is still there")
	Game.pause()
	await wait(3)
	Game.resume()
	await wait(3)
	t.ok(sheet.visible, "and after a pause")
	var rival := Game.world.add_kite(&"rival", null, {"position": [0, 900, 100]})
	Events.attack_warned.emit(rival, Game.world.player)
	await wait(3)
	t.ok(not sheet.visible, "a whistle needs the eye")
	Events.attack_ended.emit(rival)
	await wait(3)
	t.ok(sheet.visible, "then it comes back")
	Game.world.player.model.landed = false
	await wait(6)
	t.ok(sheet.visible, "a hop does not take it")
	await wait(40)
	t.ok(not sheet.visible, "leaving the deck does")
	Game.world.player.model.landed = true
	await wait(3)
	t.ok(not sheet.visible, "and it does not come again")
	Events.line_spoken.emit("maud", "short")
	await wait(3)
	Game.restart()
	Game.world.player.set_physics_process(false)
	Game.world.player.model.landed = true
	await wait(3)
	t.ok(not sheet.visible, "a new start begins without it")
	await finish()


func test_a_letter_waits_for_the_landing(check: Check) -> void:
	await _begin_on_deck(check)
	Game.world.player.model.landed = false
	Events.line_spoken.emit("maud", "early")
	await wait(90)
	t.ok(not display().sheet.visible, "nobody reads in the air")
	Game.world.player.model.landed = true
	await wait(3)
	t.ok(display().sheet.visible, "on the deck she does")
	await finish()


## Put away by keyboard and by gamepad. The kite, standing on a real deck, does nothing with that button.
func test_a_letter_is_put_away(check: Check) -> void:
	await _begin_on_deck(check)
	var me := Game.world.player
	await _land()
	me.pilot = PlayerPilot.new()
	me.add_child(me.pilot)
	var did: Array[String] = []
	var thrown := func(_kite: Node3D) -> void: did.append("line")
	var rung := func(_kite: Node3D, _at: Vector3) -> void: did.append("bell")
	Events.line_thrown.connect(thrown)
	Events.bell_rung.connect(rung)
	for device: String in ["keys", "pad"]:
		Events.line_spoken.emit("maud", "short")
		await wait(40)
		t.ok(display().sheet.visible, "%s: it shows" % device)
		var stood := me.global_position
		if device == "keys":
			await key(KEY_E)
		else:
			await pad(JOY_BUTTON_X)
		t.ok(not display().sheet.visible, "%s: it is put away" % device)
		await wait(60)
		t.ok(did.is_empty() and me.model.landed and me.global_position.distance_to(stood) < 0.1, "%s: the kite does nothing: %s, moved %.2f m" % [device, did, me.global_position.distance_to(stood)])
	Events.line_thrown.disconnect(thrown)
	Events.bell_rung.disconnect(rung)
	await finish()


## Every letter of the story, on every shape of screen and in every size of text: whole, on its paper, beside Tam.
func test_every_letter_fits(check: Check) -> void:
	await _begin_on_deck(check, false)
	await _land()
	var window := t.tree.root.size
	var sheet := display().sheet
	# "Start again" is held all the time, without its end.
	display().set_physics_process(false)
	display()._again = 0.1
	for screen_size: Vector2i in [Vector2i(1280, 720), Vector2i(1024, 768), Vector2i(2560, 1080)]:
		t.tree.root.size = screen_size
		for text_size: float in [1.0, 1.25, 1.5]:
			Options.put("text_size", text_size)
			Options.apply(t.tree)
			for each: String in Words.keys():
				if not (each.begins_with("a3_post_") or each == "a2_f9_310") or not UiSheet.is_letter(each):
					continue
				var where := "%s, %s, text %s" % [each, screen_size, text_size]
				display().air_line.clear()
				Events.line_spoken.emit("barnaby", "a1_f3_150")
				Events.line_spoken.emit("maud", each)
				await t.tree.process_frame
				await t.tree.process_frame
				# Speech stays for as long as this check takes.
				display().air_line._until = INF
				t.ok(sheet.visible, "%s: it shows" % where)
				t.ok(sheet._pages.size() < 2 or sheet._pages[0].length() > 30, "%s: more than a greeting on the first page: %s" % [where, sheet._pages[0]])
				t.equal(_bare("".join(sheet._pages)), _bare(Words.text(each)), "%s: nothing is missing" % where)
				for i: int in sheet._pages.size():
					sheet.page = i
					await t.tree.process_frame
					await t.tree.process_frame
					_apart("%s, page %d" % [where, i + 1])
					var high := UiLook.size(UiLook.BODY)
					var room := sheet._button.position.y - UiSheet.PAD
					t.ok(UiLook.font().get_multiline_string_size(sheet._pages[i], HORIZONTAL_ALIGNMENT_LEFT, sheet.size.x - UiSheet.PAD * 2.0, high).y <= room, "%s, page %d: the words end above the button" % [where, i + 1])
					var foot := UiLook.size(UiLook.SMALL)
					var end := UiSheet.PAD * 2.0 + sheet._button.size.x + 12.0 + UiLook.font().get_string_size(sheet._button_words(), HORIZONTAL_ALIGNMENT_LEFT, -1, foot).x
					t.ok(end <= sheet.size.x, "%s: the button's words fit" % where)
					t.equal(sheet._button_words(), "Put away" if i + 1 == sheet._pages.size() else "Turn over", "%s, page %d: what the button does" % [where, i + 1])
	t.tree.root.size = window
	display()._again = 0.0
	display().set_physics_process(true)
	await finish()


func _apart(where: String) -> void:
	var parts := display().parts
	var sheet: Rect2 = parts.get("letter", Rect2())
	t.ok(sheet.has_area() and Rect2(Vector2.ZERO, display().size).encloses(sheet), "%s: on the screen: %s" % [where, sheet])
	for wanted: String in ["again", "speed", "talk"]:
		t.ok(parts.has(wanted), "%s: with %s, only %s" % [where, wanted, parts.keys()])
	for other: String in parts:
		t.ok(other == "letter" or not sheet.intersects(parts[other]), "%s: %s is covered" % [where, other])
	# Her legs and body as the display keeps clear of them, and the wings at their real tips.
	var camera := display().get_viewport().get_camera_3d()
	var me := Game.world.player
	var tip := Rect2(display()._to_screen(camera, me.global_transform * (Vector3(3.6, 1.5, 0.0) * UiDisplay.kite_size())), Vector2.ZERO)
	tip = tip.expand(display()._to_screen(camera, me.global_transform * (Vector3(0.0, 0.3, 0.0) * UiDisplay.kite_size()))).grow(2.0)
	for own: Rect2 in [display()._own_kite(camera, me)[0], tip]:
		t.ok(not sheet.intersects(own), "%s: Tam or her wings at %s, the letter at %s" % [where, own, sheet])


func _bare(text: String) -> String:
	return text.replace("\n", "").replace(" ", "")


## A real landing on the practice flight's deck.
func _land() -> void:
	var me := Game.world.player
	var deck: Vector3 = Game.world.sky.get(&"deck")
	var way: Vector3 = Game.world.sky.get(&"deck_way")
	var from := deck + way * 26.0 + Vector3.UP * 3.0
	me.pilot = Open.new()
	me.set_physics_process(true)
	Game.world.put(me, {"position": [from.x, from.y, from.z], "yaw": rad_to_deg(atan2(-way.x, way.z)), "pitch": -10.0, "speed": 21.0})
	await wait(240)
	t.ok(me.model.landed and me.model.speed <= 0.0, "she stands on the deck")


class Open:
	extends RefCounted

	func think(_kite: Node3D, _delta: float) -> KiteInput:
		var input := KiteInput.new()
		input.spread = 1.0
		return input


func _begin_on_deck(check: Check, own_words := true) -> void:
	await begin(check)
	if own_words:
		var words := WORDS.duplicate()
		words.merge(LETTERS)
		Words.use(words, JSON.parse_string(FileAccess.get_file_as_string(Words.NAMES)))
	await fly_high()
	Game.world.player.set_physics_process(false)
	Game.world.player.model.landed = true


## Lines in red ink are the ones the story names, on whatever page they come, and take no more room than others.
func test_red_ink(check: Check) -> void:
	await begin(check)
	var entry := {"text": "Dear Gran,\n\nFairwell.\nDot\n\n\nFarewell. Two Ls.\nF.", "red_lines": [6, 7]}
	t.equal(UiSheet.red_of(entry), ["Farewell. Two Ls.", "F."] as Array[String], "the last two")
	entry["red_lines"] = [6, 99]
	t.equal(UiSheet.red_of(entry).size(), 2, "more lines than there are")
	entry.erase("red_lines")
	t.equal(UiSheet.red_of(entry), [] as Array[String], "without the field nothing is red")
	for words: String in ["Farewell. Two Ls. And 'knows'.", "F."]:
		t.near(UiLook.other_hand().get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 31).x, UiLook.font().get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 31).x, 0.5, "as wide as in the first hand")
	for each: String in Words.keys():
		if Words.line(each).has("red_lines"):
			t.ok(UiSheet.is_letter(each) and UiSheet.red_of(Words.line(each)).any(func(line: String) -> bool: return "F." in line), "%s: signed by Fergus: %s" % [each, UiSheet.red_of(Words.line(each))])
	await finish()


# Flights that are offered only to some

func test_a_flight_only_for_some(check: Check) -> void:
	await begin(check)
	var flights: Array[Dictionary] = [{"name": "before", "order": 22}, {"name": "answers", "order": 22.5, "only_with": {"post_sent": ["nell", "ada"]}}, {"name": "after", "order": 23}, {"name": "last", "order": 24}]
	var offered := func() -> Array[Dictionary]: return flights.filter(UiFlights.is_offered)
	var names := func() -> Array: return offered.call().map(func(flight: Dictionary) -> String: return flight["name"])
	Game.progress["flights"]["before"] = {"won": true}
	t.equal(names.call(), ["before", "after", "last"], "no letter was ever sent")
	t.equal(UiFlights.next(offered.call())["name"], "after", "the story goes on without it")
	Game.progress["flags"]["post_sent"] = ["hob"]
	t.equal(names.call(), ["before", "after", "last"], "only somebody else's letter")
	Game.progress["flags"]["post_sent"] = ["hob", "ada"]
	t.equal(names.call(), ["before", "answers", "after", "last"], "one of them is enough")
	t.equal(UiFlights.next(offered.call())["name"], "answers", "and it comes next")
	Game.progress["flights"]["after"] = {"won": true}
	t.equal(UiFlights.next(offered.call())["name"], "last", "sent later: the story does not go back")
	t.ok(UiFlights.is_late(flights[1], offered.call()) and not UiFlights.is_late(flights[3], offered.call()), "but the list offers it")
	Game.progress["flights"]["answers"] = {"won": true}
	Game.progress["flags"].erase("post_sent")
	t.ok("answers" in names.call(), "whoever has flown it may fly it again")
	t.ok(not UiFlights.is_late(flights[1], offered.call()), "and it is late no more")
	await finish()
