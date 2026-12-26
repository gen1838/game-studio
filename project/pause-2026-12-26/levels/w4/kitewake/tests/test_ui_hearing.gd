extends "res://tests/test_ui_hands.gd"
## What the interface asks of sound/, and what it shows to players who cannot hear.

const LINES := {
	"say_1": {"who": "ilka", "text": "Thirty letters are said in here.", "where": "harbour"},
	"say_2": {"who": "tam", "text": "Yes.", "where": "harbour"},
	"post": {"who": "maud", "text": "To Tam.\n\nI counted twice.", "where": "letter"},
	"book": {"who": "book", "text": "1. Tam\n2. Barnaby", "where": "letter"},
}


class Ear:
	extends Node
	var heard: Array[String] = []

	func play(cue: String, _db := 0.0, _pitch := 1.0) -> void:
		heard.append(cue)

	func speaker(who: String) -> void:
		heard.append("speaker " + who)

	func text_tick() -> void:
		heard.append("tick")

	func harbour(island: String) -> void:
		heard.append("harbour " + island)


## Opens a talk of our own at the harbour.
func _talk(keys: Array[String], new_name := false) -> UiTalk:
	var words := LINES.duplicate()
	words.merge(WORDS)
	Words.use(words, JSON.parse_string(FileAccess.get_file_as_string(Words.NAMES)))
	Game.to_harbour()
	await wait(2)
	ui.call(&"_talk", keys, func() -> void: pass, new_name)
	return top() as UiTalk


func test_talk_sounds(check: Check) -> void:
	await begin(check)
	var ear := Ear.new()
	replace_sound(ear)
	var talk := await _talk(["say_1", "say_2", "post", "book"])
	t.ok("speaker ilka" in ear.heard and not talk.is_complete(), "her sound, when her line starts: %s" % [ear.heard])
	await wait(60)
	t.ok(talk.is_complete(), "the whole line is there after a second")
	t.equal(ear.heard.count("tick"), LINES["say_1"]["text"].length() / 3, "a tick for every third letter")
	await pad(JOY_BUTTON_A)
	t.ok("speaker tam" in ear.heard, "the next speaker")
	await wait(20)
	ear.heard.clear()
	await pad(JOY_BUTTON_B)
	t.equal(talk.now()["text"], LINES["say_1"]["text"], "B goes back a line")
	t.ok("ui_back" in ear.heard, "with its sound")
	t.ok(talk.is_complete() and "speaker ilka" not in ear.heard, "a line that was heard comes back at once and silently: %s" % [ear.heard])
	ear.heard.clear()
	await pad(JOY_BUTTON_B)
	t.equal(ear.heard, [] as Array[String], "nowhere to go back to: no sound")
	await pad(JOY_BUTTON_A)
	await pad(JOY_BUTTON_A)
	t.equal(ear.heard, ["letter"] as Array[String], "a letter is opened and not spoken")
	await pad(JOY_BUTTON_A)
	t.equal(ear.heard, ["letter", "page"] as Array[String], "the lane book is a page")
	sound_back()
	await finish()


func test_a_press_shows_the_whole_line_first(check: Check) -> void:
	await begin(check)
	var talk := await _talk(["say_1", "say_2"])
	await pad(JOY_BUTTON_A)
	t.ok(talk.is_complete() and talk.now()["text"] == LINES["say_1"]["text"], "the first press shows the rest of the line")
	await pad(JOY_BUTTON_A)
	t.equal(talk.now()["text"], LINES["say_2"]["text"], "the second goes on")
	Options.put("talk_words", "once")
	talk = await _talk(["say_1", "say_2"])
	t.ok(talk.is_complete(), "by the setting a line is there at once")
	await finish()


func test_a_new_name_in_the_book_sounds(check: Check) -> void:
	await begin(check)
	var ear := Ear.new()
	replace_sound(ear)
	await _talk(["book", "say_2"], true)
	await wait(5)
	t.equal(ear.heard, ["sign"] as Array[String], "the pencil")
	await wait(100)
	t.equal(ear.heard, ["sign", "name_signed"] as Array[String], "then the tune of a signed name, once")
	Game.to_title()
	Game.to_harbour()
	await wait(2)
	ear.heard.clear()
	await click(button(UiText.of("book")))
	t.ok("page" in ear.heard, "the lane book opens like a page")
	sound_back()
	await finish()


func test_signing_is_noticed_after_the_flight(check: Check) -> void:
	await begin(check)
	Game.progress["flags"]["signatures"] = ["tam"]
	await fly_high()
	t.equal(ui.get(&"_names_before"), 1, "one name before the flight")
	Game.progress["flags"]["signatures"] = ["tam", "barnaby"]
	t.ok(UiBook.signatures().size() > int(ui.get(&"_names_before")), "one more after it")
	await finish()


func test_a_harbour_has_its_machine(check: Check) -> void:
	await begin(check)
	var deck := {"name": "a", "order": 1, "steps": [{"place": "ladle.harbour"}, {"on": "doorstep.harbour"}]}
	var air := {"name": "b", "order": 2, "steps": [{"place": "ladle.harbour"}, {"place": "jory"}]}
	var told := {"name": "c", "order": 3, "steps": [{"on": "doorstep.harbour"}], "harbour": "long_breath"}
	t.equal([deck, air, told, {}].map(UiFlights.island), ["doorstep", "", "long_breath", ""], "from the last step or the field")
	t.equal(UiFlights.island_now([deck, air, told]), "", "nothing won yet")
	Game.progress["flights"] = {"a": {"won": true}, "b": {"won": true}}
	t.equal(UiFlights.island_now([deck, air, told]), "doorstep", "a flight that does not say changes nothing")
	Game.progress["flights"] = {}
	var ear := Ear.new()
	replace_sound(ear)
	Game.to_harbour()
	t.equal(ear.heard.filter(_is_harbour), [], "before the first flight sound/ decides")
	Game.start_flight("the_letter")
	Game.finish_flight(true)
	await wait(2)
	t.equal(ear.heard.filter(_is_harbour), ["harbour doorstep"], "after a flight its own island, once")
	Game.to_title()
	ear.heard.clear()
	Game.to_harbour()
	t.equal(ear.heard.filter(_is_harbour), ["harbour doorstep"], "and again from the title")
	sound_back()
	await finish()


func _is_harbour(sound: String) -> bool:
	return sound.begins_with("harbour ")


func test_everything_works_without_sound(check: Check) -> void:
	await begin(check)
	replace_sound(null)
	await _talk(["say_1", "post", "book"], true)
	await wait(60)
	await through_talk()
	t.equal(screen(), "UiHarbour", "a talk goes through")
	await click(button(UiText.of("book")))
	await key(KEY_ESCAPE)
	t.equal(screen(), "UiHarbour", "and back out of the book")
	await _whose_bell()
	await _whose_attacker()
	Words.reload()
	Game.start_flight("the_letter")
	Game.finish_flight(true)
	await wait(2)
	t.equal(Game.phase, Game.HARBOUR, "a harbour opens")
	sound_back()
	await finish()


func test_whose_bell_and_whose_attacker(check: Check) -> void:
	await begin(check)
	await _whose_bell()
	await _whose_attacker()
	await finish()


func _whose_bell() -> void:
	await fly_high()
	var me := Game.world.player
	var rings: Array[Dictionary] = display()._rings
	var friend := Game.world.add_kite(&"barnaby", null, {"position": [0, 900, -340]})
	var ahead := me.global_position - me.global_basis.z * 340.0
	Events.bell_rung.emit(friend, ahead)
	Events.bell_answered.emit(friend, ahead, false)
	t.equal(rings.size(), 1, "one stroke rings once, however it is told")
	t.equal(rings[0]["who"], "barnaby", "it says whose bell it was")
	t.near(rings[0]["from"] - Game.seconds(), 1.0, 0.1, "it shows when the sound arrives, not before")
	await wait(150)
	t.equal(rings.size(), 0, "and goes")
	friend.set_meta(&"who", "nell")
	Events.bell_answered.emit(friend, ahead, false)
	t.equal(rings[0]["who"], "nell", "a kite can say who flies it")
	Events.bell_answered.emit(friend, ahead + Vector3.UP, true)
	t.equal(rings.size(), 1, "still the same stroke")
	rings.clear()
	Events.bell_answered.emit(friend, ahead, true)
	t.equal(rings[0]["who"], "", "a false bell has no name")
	rings.clear()
	Events.bell_answered.emit(null, ahead, false)
	t.equal(rings[0]["who"], "", "nor has a bell without a kite")
	Events.bell_rung.emit(me, me.global_position)
	Events.bell_rung.emit(friend, ahead * 3.0)
	t.equal(rings.size(), 1, "nothing for the player's own bell, nor for one too far to hear")
	rings.clear()
	var stranger := Game.world.add_kite(&"rival_3", null, {"position": [0, 900, -300]})
	Events.bell_answered.emit(stranger, ahead, false)
	t.equal(rings[0]["who"], "", "a stranger stays one")
	await wait(80)
	Options.put("sound_signs", false)
	rings.clear()
	Events.bell_answered.emit(friend, ahead, false)
	t.equal(rings.size(), 0, "the setting switches it off")
	Options.put("sound_signs", true)


func _whose_attacker() -> void:
	await fly_high()
	var mirror := display().mirror
	var friend := Game.world.add_kite(&"jory", null, {"position": [30, 900, -120]})
	var rival := Game.world.add_kite(&"rival", null, {"position": [30, 900, -60]})
	Events.attack_warned.emit(rival, friend)
	await wait(3)
	t.equal(mirror.others[rival], "Chasing Jory", "the attacker is marked with the friend's name")
	t.ok(not mirror.in_danger(), "nobody tells the player to slip")
	var second := Game.world.add_kite(&"rival_2", null, {"position": [0, 900, 60]})
	Events.attack_warned.emit(second, Game.world.player)
	Events.attack_ended.emit(rival)
	t.ok(mirror.others.is_empty(), "the mark goes when the attack is over")
	t.ok(mirror.in_danger(), "which does not end somebody else's attack on the player")
	Game.world.remove_kite(second)
	t.ok(not mirror.in_danger(), "an attacker who is taken out warns no more")
