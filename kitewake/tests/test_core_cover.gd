extends RefCounted
## What the player sees while a flight is prepared (core/preparing.gd): the cover and nothing else, whatever the
## size of the window. Measured on the cover and in the picture itself.

## Shares of the picture to look at, all beside the card. Behind (0.1, 0.9) stands the speed plate.
const SPOTS := [Vector2(0.01, 0.02), Vector2(0.99, 0.02), Vector2(0.01, 0.98), Vector2(0.99, 0.98), Vector2(0.5, 0.25), Vector2(0.5, 0.75), Vector2(0.1, 0.9), Vector2(0.15, 0.5)]


## What the cover paints with beside its card (ui/scenery.gd). The plates of the display have other colours. Title and
## harbour have the same sky, so there only the size tells them apart.
var _paints: Array[Color] = [UiLook.SKY, UiLook.SKY_LINE, UiLook.SKY_LINE.lightened(0.45), UiLook.LIGHT, UiLook.SUN, UiLook.ISLAND, UiLook.ISLAND.darkened(0.12)]


func test_drawn_cover_fills_the_window(t: Check) -> void:
	var before := t.tree.root.size
	t.ok(DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED, "a check runs in a small window, not in mode %d" % DisplayServer.window_get_mode())
	Preparing.on = true
	Preparing._done.clear()
	Game.to_title()
	Game.open_flight("first_flight", 1)
	var pictures := 0
	var sizes := {}
	var on_screen := PackedStringArray()
	while Game.preparing and pictures < 300:
		await RenderingServer.frame_post_draw
		if not Game.preparing:
			break
		pictures += 1
		# The picture after a change may still have the old size.
		if pictures % 4 != 1 or pictures == 1:
			_look(t, "picture %d" % pictures)
			sizes[t.tree.root.size] = true
		if pictures % 4 == 0:
			t.equal(DisplayServer.window_get_size(), t.tree.root.size, "picture %d: the real window and the picture in it" % pictures)
			if on_screen.size() < 6:
				on_screen.append("%s %s" % [t.tree.root.size, _on_screen()])
			t.tree.root.size = [Vector2i(500, 500), Vector2i(900, 300), before][pictures / 4 % 3]
	t.ok(pictures > 12 and sizes.size() >= 3, "only %d pictures in %d sizes of the window" % [pictures, sizes.size()])
	print("PICTURE cover as the screen itself shows it, places with its colours: %s" % ", ".join(on_screen))
	t.tree.root.size = before
	t.ok(not _layer().visible, "the cover goes away")

	# Now everything has been drawn once. The next flight shows no progress, not even while its world is built.
	Game.to_harbour()
	Game.open_flight("first_flight", 1)
	pictures = 0
	while Game.preparing and pictures < 300:
		await RenderingServer.frame_post_draw
		if Game.preparing:
			pictures += 1
			_look(t, "second flight, picture %d" % pictures)
			t.equal(_layer()._cover.get(&"part"), 0.0, "second flight: progress with nothing to prepare")
	t.ok(pictures <= 3, "second flight: %d pictures of cover" % pictures)
	Game.to_harbour()
	Preparing.on = false


func _layer() -> Preparing:
	return Game._preparing


func _look(t: Check, when: String) -> void:
	var window := t.tree.root.get_visible_rect()
	t.ok(_layer().visible, when + ": no cover")
	t.equal(_layer()._cover.get_global_rect(), window, when + ": place of the cover")
	var picture := t.tree.root.get_texture().get_image()
	for spot: Vector2 in SPOTS:
		var at := Vector2i(spot * Vector2(picture.get_size() - Vector2i.ONE))
		var seen := picture.get_pixelv(at)
		# The harbour's deck along the lower edge, and its seams.
		var deck: bool = _layer()._cover._scenery.deck and spot.y * window.size.y > window.size.y - 96.0
		if not (_paints + ([UiLook.BOARD, UiLook.BOARD.lerp(UiLook.INK, 0.35)] as Array[Color]) if deck else _paints).any(_near.bind(seen)):
			t.ok(false, "%s: at %s of %s one sees %s and not the cover" % [when, at, picture.get_size(), seen])
			return


## Only told and not judged: another window may lie over this one.
func _on_screen() -> String:
	var picture := DisplayServer.screen_get_image_rect(Rect2i(DisplayServer.window_get_position(), DisplayServer.window_get_size()))
	if picture == null or picture.is_empty():
		return "no picture"
	var good := 0
	for spot: Vector2 in SPOTS:
		good += int(_paints.any(_near.bind(picture.get_pixelv(Vector2i(spot * Vector2(picture.get_size() - Vector2i.ONE))))))
	return "%d of %d" % [good, SPOTS.size()]


func _near(one: Color, other: Color) -> bool:
	return absf(one.r - other.r) + absf(one.g - other.g) + absf(one.b - other.b) < 0.03
