extends "res://tests/test_ui_hands.gd"
## The sheet before a flight, and the painted sky behind the screens.


func test_the_cover_names_the_flight(check: Check) -> void:
	await begin(check)
	var cover: Control = (load(Preparing.COVER) as GDScript).new()
	ui.add_child(cover)
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var window := t.tree.root.size
	for screen_size: Vector2i in [Vector2i(1280, 720), Vector2i(1024, 768), Vector2i(500, 500)]:
		t.tree.root.size = screen_size
		for text_size: float in [1.0, 1.5]:
			Options.put("text_size", text_size)
			Options.apply(t.tree)
			for flight: Dictionary in UiFlights.all():
				UiCover.flight = flight["name"]
				cover.show_part(0.0)
				await wait(1)
				var where := "%s, text %s, %s" % [screen_size, text_size, flight["name"]]
				var box: Rect2 = cover.box()
				t.equal(cover.words, UiFlights.words(flight, "title"), "%s: its name" % where)
				t.equal(cover.above, "Flight %d" % flight["order"] if fmod(flight["order"], 1.0) == 0.0 else "", "%s: its number" % where)
				t.ok(Rect2(Vector2.ZERO, cover.size).encloses(box), "%s: the card is in the picture" % where)
				t.ok(UiLook.letters_width(cover.words, cover._letter(box.size.x)) <= box.size.x - UiCover.PAD * 2.0, "%s: the name fits" % where)
	UiCover.flight = UiFlights.PRACTICE
	cover.show_part(0.0)
	t.equal([cover.words, cover.above], [UiText.of("practice"), ""], "the practice flight has no number")
	t.tree.root.size = window
	cover.show_part(0.6)
	t.near(cover.kite_share(), 0.6, 0.001, "the kite is as far as the work")
	Options.put("reduce_motion", true)
	t.equal(cover.kite_share(), 0.0, "with less motion it rests, and only its cord grows")
	t.near(cover.part, 0.6, 0.001, "the cord does")
	Options.put("reduce_motion", false)
	cover.queue_free()
	await finish()


func test_the_ui_says_which_flight_comes(check: Check) -> void:
	await begin(check)
	Game.to_title()
	UiCover.flight = ""
	ui.call(&"_do", &"practice")
	await wait(2)
	t.equal([UiCover.flight, Game.flight], [UiFlights.PRACTICE, UiFlights.PRACTICE], "practice")
	var flight := UiFlights.called("first_whistle")
	ui.call(&"_open_flight", flight["name"])
	await wait(2)
	t.equal([UiCover.flight, Game.flight], ["first_whistle", "first_whistle"], "a flight of the story")
	await finish()


## Every screen of title and harbour has the painted sky behind it, the title's own list of flights too.
func test_the_sky_is_behind_every_screen(check: Check) -> void:
	await begin(check)
	Game.to_title()
	var sky: UiScenery = ui.get(&"_scenery")
	var dawn: UiDawn = ui.get(&"_dawn")
	for what: StringName in [&"", &"flights", &"settings", &"book"]:
		if what != &"":
			ui.call(&"_do", what)
		await wait(2)
		t.ok(dawn.is_visible_in_tree() and not sky.is_visible_in_tree(), "title, %s: the brush menu's own morning" % what)
		if what != &"":
			ui.call(&"_close")
	Game.to_harbour()
	await wait(2)
	t.ok(sky.is_visible_in_tree() and sky.deck and not dawn.is_visible_in_tree(), "harbour: the sky and the deck")
	Game.start_flight("first_flight")
	await wait(2)
	t.ok(not sky.is_visible_in_tree() and not dawn.is_visible_in_tree(), "in flight there is the real one")
	await finish()
