extends "res://tests/test_ui_hands.gd"
## The two main menus (D73): whose turn it is, and the brush menu with every hand, text size and shape of window.

const WORDS_IN_ORDER := ["Fly on", "Choose a flight", "Settings", "Leave the game"]
const SHAPES := [Vector2i(1280, 720), Vector2i(1280, 800), Vector2i(1024, 768), Vector2i(1720, 720), Vector2i(2560, 720)]


## Stands in for menu B until it is built.
class StandIn:
	extends UiTitle


func test_the_menus_take_turns(check: Check) -> void:
	await begin(check)
	var turn: UiTitleTurn = ui.get(&"title_turn")
	var real := turn.menus
	t.ok(UiTitleTurn.new().next() is UiTitleBrush, "a start of the game begins with A")
	# Before B is there its turn shows A.
	var alone := UiTitleTurn.new()
	alone.menus = [UiTitleBrush]
	for i: int in 3:
		t.ok(alone.next() is UiTitleBrush, "without B, time %d" % i)
		alone._flew = true
	var fresh := UiTitleTurn.new()
	fresh.menus = [UiTitleBrush, StandIn]
	ui.set(&"title_turn", fresh)
	Game.to_harbour()
	Game.to_title()
	await wait(2)
	var seen := [_which()]
	# To the harbour and back is no flight.
	Game.to_harbour()
	Game.to_title()
	await wait(2)
	seen.append(_which())
	# Left from the pause menu, by way of the harbour.
	Game.start_flight("first_flight")
	await wait(2)
	Game.pause()
	ui.call(&"_do", &"to_harbour")
	await wait(2)
	ui.call(&"_do", &"to_title")
	await wait(2)
	seen.append(_which())
	# Settings opened from a menu lead back to that same menu.
	var here := top()
	ui.call(&"_do", &"settings")
	await wait(2)
	await pad(JOY_BUTTON_B)
	t.ok(top() == here, "Settings lead back to the menu they were opened from")
	# And straight to the title.
	Game.start_flight("first_flight")
	await wait(2)
	Game.to_title()
	await wait(2)
	seen.append(_which())
	t.equal(seen, ["A", "A", "B", "A"], "start, harbour and back, fly and leave, fly and leave")
	t.ok((ui.get(&"_dawn") as UiDawn).is_visible_in_tree(), "A brings its picture back")
	turn.menus = real
	ui.set(&"title_turn", turn)
	await finish()


func _which() -> String:
	return "A" if top() is UiTitleBrush else "B" if top() is StandIn else str(top())


func test_same_things_in_the_same_order(check: Check) -> void:
	await begin(check)
	Game.progress["flights"] = {"the_letter": {"won": true}}
	for kind: Script in [UiTitleBrush, StandIn]:
		var menu := kind.new() as UiTitle
		(ui.get(&"_root") as Control).add_child(menu)
		t.equal(menu.list.get_children().map(func(one: Button) -> String: return one.text), WORDS_IN_ORDER, "the words of a main menu")
		var asked: Array[StringName] = []
		menu.wants.connect(func(what: StringName) -> void: asked.append(what))
		for one: Button in menu.list.get_children():
			one.pressed.emit()
		t.equal(asked, [&"begin", &"flights", &"settings", &"quit"] as Array[StringName], "and what they ask for")
		menu.free()
	await finish()


func test_brush_menu_by_every_hand(check: Check) -> void:
	await begin(check)
	all_reachable("brush menu")
	t.equal(chosen(), "Fly", "it starts on the first")
	await pad(JOY_BUTTON_DPAD_DOWN)
	t.equal(chosen(), "Choose a flight", "the gamepad goes down")
	await key(KEY_DOWN)
	t.equal(chosen(), "Settings", "so do the keys")
	await key(KEY_ENTER)
	t.equal(screen(), "UiSettings", "Enter opens it")
	await key(KEY_ESCAPE)
	t.equal([screen(), chosen()], ["UiTitleBrush", "Settings"], "Escape closes it, and the choice has stayed")
	await click(button("Choose a flight"))
	t.equal(screen(), "UiHarbour", "a click opens the list")
	t.ok(button(UiText.of("practice")) != null or not UiFlights.has_practice(), "practising stands in that list")
	await pad(JOY_BUTTON_B)
	t.equal(screen(), "UiTitleBrush", "B goes back")
	await pad(JOY_BUTTON_B)
	t.equal(screen(), "UiTitleBrush", "and further back is nothing")
	await finish()


## Whatever the window and the text size: all words on the near planks, under the name, none over another.
func test_brush_menu_fits(check: Check) -> void:
	await begin(check)
	Game.progress["flights"] = {"the_letter": {"won": true}}
	var window := t.tree.root.size
	for shape: Vector2i in SHAPES:
		t.tree.root.size = shape
		for size: float in [1.0, 1.25, 1.5]:
			Options.put("text_size", size)
			Options.apply(t.tree)
			Game.to_harbour()
			Game.to_title()
			await wait(3)
			var where := "%s at %d %%" % [shape, size * 100.0]
			var menu := top() as UiTitleBrush
			var stage := UiDawn.stage(menu.size)
			var above := stage.position.y + stage.size.y * (UiTitleBrush.NAME_AT.end.y)
			for one: Button in menu.list.get_children():
				var box := one.get_global_rect()
				t.ok(menu.get_global_rect().encloses(box), "%s: %s is on the screen, %s" % [where, one.text, box])
				t.ok(box.position.y >= above, "%s: %s stands under the name" % [where, one.text])
				# The rail's inner edge, which runs down to the right.
				var v := (box.get_center().y - stage.position.y) / stage.size.y
				var high: int = roundi(UiTitleBrush.Entry.TALL * UiTitleBrush.Entry.grown())
				var end := box.position.x + UiStroke.font().get_string_size(one.text, HORIZONTAL_ALIGNMENT_LEFT, -1, high).x
				t.ok(v > 0.645 and (end - stage.position.x) / stage.size.x < lerpf(0.226, 0.336, (v - 0.640) / 0.290), "%s: %s stays on the near planks (%.3f down)" % [where, one.text, v])
				t.ok(high >= UiLook.size(UiLook.BODY), "%s: large enough" % where)
			for i: int in 3:
				t.ok((menu.list.get_child(i) as Control).get_global_rect().end.y <= (menu.list.get_child(i + 1) as Control).get_global_rect().position.y + 0.5, "%s: lines apart" % where)
	t.tree.root.size = window
	Options.put("text_size", 1.0)
	await finish()


func test_brush_menu_is_still_with_less_motion(check: Check) -> void:
	await begin(check)
	var menu := top() as UiTitleBrush
	var dawn: UiDawn = ui.get(&"_dawn")
	menu._process(0.05)
	t.ok(menu._clock > 0.0, "it moves by itself")
	Options.put("reduce_motion", true)
	var before := [menu._clock, dawn.clock]
	await wait(20)
	t.equal([menu._clock, dawn.clock], before, "and not with Less motion")
	var second := menu.list.get_child(1) as UiTitleBrush.Entry
	second.grab_focus()
	second._process(0.001)
	t.equal(second._share, 1.0, "the stroke is there at once")
	Options.put("reduce_motion", false)
	await finish()


## The words against what they stand on, as in ui/look.gd.
func test_brush_menu_contrast(check: Check) -> void:
	t = check
	t.ok(_contrast(UiLook.BRUSH_ON, UiLook.BRUSH_CHOSEN) >= 4.5, "the chosen words on their stroke: %.1f" % _contrast(UiLook.BRUSH_ON, UiLook.BRUSH_CHOSEN))


## The finished picture: what it costs, that the words can be read on the planks, and that it is still with Less motion.
func test_drawn_brush_menu(check: Check) -> void:
	await begin(check)
	Options.put("reduce_motion", true)
	await wait(3)
	await RenderingServer.frame_post_draw
	var root := t.tree.root
	var draws := 0
	var triangles := 0
	for kind: Viewport.RenderInfoType in [Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_TYPE_SHADOW, Viewport.RENDER_INFO_TYPE_CANVAS]:
		draws += root.get_render_info(kind, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
		triangles += root.get_render_info(kind, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
	print("Brush menu: %d draws and %d triangles" % [draws, triangles])
	t.ok(draws > 5 and draws <= 200, "%d draws" % draws)
	t.ok(triangles > 10 and triangles <= 800000, "%d triangles" % triangles)
	var picture := t.tree.root.get_texture().get_image()
	var words := top().get(&"list").get_child(2).get_global_rect() as Rect2
	# Between the words "Settings" and the rail: the planks they stand on.
	var least := 99.0
	var scale := Vector2(picture.get_size()) / (top() as Control).size
	for i: int in 40:
		var at := Vector2(words.position.x - 20.0 + (i % 8) * 2.0, words.position.y + 4.0 + i * 0.9) * scale
		least = minf(least, _contrast(UiLook.BRUSH_WORDS, picture.get_pixelv(Vector2i(at))))
	t.ok(least >= 4.5, "words on the planks: at least %.1f to 1" % least)
	await wait(10)
	await RenderingServer.frame_post_draw
	t.ok(picture.compute_image_metrics(root.get_texture().get_image(), false)["max"] == 0.0, "Less motion: two pictures are the same")
	Options.put("reduce_motion", false)
	await wait(20)
	await RenderingServer.frame_post_draw
	t.ok(picture.compute_image_metrics(root.get_texture().get_image(), false)["max"] > 0.0, "without it something moves")
	await finish()


func _contrast(one: Color, other: Color) -> float:
	var a := one.srgb_to_linear()
	var b := other.srgb_to_linear()
	var la := 0.2126 * a.r + 0.7152 * a.g + 0.0722 * a.b + 0.05
	var lb := 0.2126 * b.r + 0.7152 * b.g + 0.0722 * b.b + 0.05
	return maxf(la, lb) / minf(la, lb)
