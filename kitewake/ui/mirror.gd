class_name UiMirror
extends Control
## The round brass mirror at the top. A second, small and slow camera looks back; signs drawn over it show
## each kite behind you, because a rival 110 m away is only ten units wide.
## It comes out only while somebody or a bell is behind you: in a climb it hangs over the way ahead.
## An attack hangs the rival's red pennant under it, with a word and, if he can slip, the button. That works without the
## picture too, and without the mirror.

const WIDE := 132.0
const RIM := 9.0
const VIEW := 62.0
const FAR := 700.0
## A picture every so many frames.
const EVERY := 3
## How far from straight back still counts as behind, in degrees, and how long the mirror stays after that,
## in seconds, so that it does not flicker beside somebody who flies level with you.
const BEHIND := 70.0
const STAY := 1.0

## Bells that sound behind the player: {"at": Vector3, "called": name or ""}. The display fills it.
var bells: Array[Dictionary] = []
## Attackers whose whistle is meant for a friend, with the words for their mark: "Chasing Jory".
var others: Dictionary[Node3D, String] = {}
## Friends who aim at somebody for the player, with their words: "Vesna is helping". No danger, so no pennant.
var helpers: Dictionary[Node3D, String] = {}

## Where its parts were drawn last, in its own space: "mirror", "warning", "name 1" and so on. The display
## keeps everything else off them.
var parts: Dictionary[String, Rect2] = {}

## Who still follows you, on the rim. A ring asks; see lamps.gd.
var lamps := UiLamps.new()

var _view := SubViewport.new()
var _camera := Camera3D.new()
## Attackers whose whistle is meant for the player.
var _warnings: Dictionary[Node3D, bool] = {}
var _frame := 0
var _slip := UiGlyph.new()
var _faces := UiFaces.new()
var _stays_until := -1.0
## Clean dodges ever, to stop reminding somebody who knows.
var _dodges := 0


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	size = Vector2(WIDE, WIDE)
	_view.size = Vector2i(200, 200)
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_view.positional_shadow_atlas_size = 0
	_view.mesh_lod_threshold = 6.0
	_view.gui_disable_input = true
	add_child(_view)
	_camera.fov = VIEW
	_camera.far = FAR
	# Kites, sky and the light far land made for it: not the real land, its shadows or the near clouds.
	_camera.cull_mask = 1 | World.MIRROR_ONLY
	_camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_view.add_child(_camera)
	_slip.action = &"slip"
	_slip.tall = 32.0
	_slip.visible = false
	add_child(_slip)
	lamps.size = size
	add_child(lamps)
	Events.attack_warned.connect(_warn)
	Events.attack_ended.connect(_forget)
	# Whoever has fallen is in no danger any more, and hears what is said about it.
	Events.kite_fell.connect(func(kite: Node3D, _reason: String) -> void:
		if Game.world != null and kite == Game.world.player:
			_warnings.clear())
	Events.attack_dodged.connect(func(kite: Node3D, _by: Node3D) -> void:
		if Game.world != null and kite == Game.world.player:
			_dodges += 1)


## False for a kite whose flight is over. World takes it out of the tree at once, or marks it, and frees it at
## the end of the tick, so signals about it still come. Ask before keeping or showing anything.
static func is_here(kite: Node3D) -> bool:
	return is_instance_valid(kite) and kite.is_inside_tree() and not kite.is_queued_for_deletion()


## Calls `forget` when this kite leaves, however it leaves, while it can still be named.
static func when_gone(kite: Node3D, forget: Callable) -> void:
	var gone := forget.bind(kite)
	if not kite.tree_exiting.is_connected(gone):
		kite.tree_exiting.connect(gone, CONNECT_ONE_SHOT)


func _forget(kite: Node3D) -> void:
	_warnings.erase(kite)
	others.erase(kite)
	helpers.erase(kite)


## Shows until attack_ended, which comes exactly once for each attack, or until the attacker is gone: a
## restart, the harbour and the title take kites away without it.
func _warn(kite: Node3D, target: Node3D) -> void:
	if Game.world == null or kite == Game.world.player or not is_here(kite) or not is_here(target):
		return
	when_gone(kite, _forget)
	if kite.has_method(&"is_friend") and kite.call(&"is_friend"):
		if target != Game.world.player and Options.on("sound_signs"):
			var who := _faces.who_flies(kite)
			var words := UiText.of("helping") % (UiText.of("a_friend") if who.is_empty() else _faces.name_of(who))
			helpers[kite] = words.left(1).to_upper() + words.substr(1)
	elif target == Game.world.player:
		if target.get(&"fallen") == true or Game.phase == Game.DOWN:
			return
		_warnings[kite] = true
	elif Options.on("sound_signs"):
		var whom := _faces.who_flies(target)
		others[kite] = UiText.of("chasing") % (UiText.of("a_friend") if whom.is_empty() else _faces.name_of(whom))


func clear() -> void:
	_warnings.clear()
	others.clear()
	helpers.clear()
	bells.clear()
	lamps.clear()
	_stays_until = -1.0


## True from the whistle until the attack has passed.
func in_danger() -> bool:
	return not _warnings.is_empty()


## True while the glass itself shows. A bell, a friend's attacker, a helper behind you or the lamps bring it out even when the
## setting is off: they have no other place.
func is_out() -> bool:
	return not bells.is_empty() or lamps.are_on() or others.keys().any(_is_behind) or helpers.keys().any(_is_behind) or Options.word("mirror") != "off" and Game.seconds() < _stays_until


func _is_somebody_behind() -> bool:
	return in_danger() or Game.world.kites().any(_is_behind)


func _is_behind(kite: Node3D) -> bool:
	if not is_instance_valid(kite) or kite == Game.world.player:
		return false
	var eye := _eye()
	var way := kite.global_position - eye.origin
	return way.length() < FAR and way.angle_to(-eye.basis.z) < deg_to_rad(BEHIND)


func _process(_delta: float) -> void:
	if not is_visible_in_tree() or Game.world == null or not is_instance_valid(Game.world.player):
		return
	if _is_somebody_behind():
		_stays_until = Game.seconds() + STAY
	lamps.look_at_flight()
	if not is_out():
		# The next time it starts with a fresh picture.
		_frame = 0
	elif Options.word("mirror") == "picture":
		var pose := Game.world.player.get_global_transform_interpolated()
		var back := pose.basis.z
		back = Vector3(back.x, back.y * 0.5, back.z).normalized()
		_camera.look_at_from_position(pose.origin + back * 2.5 + Vector3.UP * 1.2, pose.origin + back * 20.0 + Vector3.UP * 1.2)
		_frame += 1
		if _frame % EVERY == 0 and Game.phase == Game.FLYING or _frame < EVERY:
			# As smooth as the main picture, whatever its quality, so that nothing must be compiled a second time.
			var smooth := get_tree().root.msaa_3d
			if _view.msaa_3d != smooth:
				_view.msaa_3d = smooth
			_view.render_target_update_mode = SubViewport.UPDATE_ONCE
	_slip.visible = in_danger() and _can_slip() and _teaches()
	queue_redraw()


## Under a heavy load a slip does nothing, so nobody is told to. The load may change in flight: ask each time.
func _can_slip() -> bool:
	return Game.world.player.get(&"weight") != FlightModel.HEAVY or Rules.num("carry.heavy_slip") > 0.0


func _teaches() -> bool:
	match Options.word("help_slip"):
		"always":
			return true
		"never":
			return false
	return _dodges < 3


func _draw() -> void:
	parts.clear()
	if Game.world == null or not is_instance_valid(Game.world.player):
		return
	var kind := Options.word("mirror")
	var middle := Vector2(WIDE, WIDE) * 0.5
	var hang := 0.0
	if is_out():
		hang = WIDE - 6.0
		parts["mirror"] = Rect2(0.0, 0.0, WIDE, WIDE).grow(maxf(12.0 if in_danger() else 0.0, 8.0 if lamps.are_on() else 0.0))
		var glass := WIDE * 0.5 - RIM
		if in_danger():
			# The rim grows teeth: a change of shape, not only of colour.
			var teeth := PackedVector2Array()
			for i: int in 48:
				teeth.append(middle + Vector2.from_angle(TAU * i / 48.0) * (WIDE * 0.5 + (9.0 if i % 2 == 0 else -1.0)))
			UiLook.halo(self, teeth, 3.0)
			UiLook.piece(self, teeth, UiLook.DANGER, 3.0)
		if kind == "picture":
			_draw_glass(middle, glass)
		else:
			draw_circle(middle, glass, UiLook.SKY, true, -1.0, true)
		_draw_signs(middle, glass)
		draw_arc(middle, glass + RIM * 0.5, 0.0, TAU, 64, UiLook.INK, RIM + 5.0, true)
		draw_arc(middle, glass + RIM * 0.5, 0.0, TAU, 64, UiLook.METAL, RIM, true)
		draw_arc(middle, glass + RIM * 0.62, PI * 1.1, PI * 1.6, 24, UiLook.PLATE, 2.0, true)
	if in_danger():
		_draw_warning(hang)


## The picture, turned over left and right as in any mirror.
func _draw_glass(middle: Vector2, radius: float) -> void:
	var points := UiLook.ring(middle, Vector2(radius, radius) + Vector2.ONE, 40)
	var places := PackedVector2Array()
	for point: Vector2 in points:
		var part := (point - middle) / (radius * 2.0)
		places.append(Vector2(0.5 - part.x, 0.5 + part.y))
	draw_colored_polygon(points, Color.WHITE, places, _view.get_texture())


func _draw_signs(middle: Vector2, radius: float) -> void:
	var eye := _eye()
	var tags: Array[Rect2] = []
	if in_danger():
		tags.append(_warning_box(WIDE - 6.0))
	for bell: Dictionary in bells:
		var place: Vector3 = bell["at"]
		var at: Variant = _in_glass(eye, place, radius)
		if not bell["called"].is_empty():
			tags.append(_name_beside(bell["called"], tags))
		if at is Vector2:
			var wide := remap(clampf(eye.origin.distance_to(place), 40.0, 400.0), 40.0, 400.0, 9.0, 30.0)
			for part: float in [0.55, 1.0]:
				draw_arc(middle + at, wide * part, 0.0, TAU, 24, UiLook.INK, 5.0, true)
				draw_arc(middle + at, wide * part, 0.0, TAU, 24, UiLook.METAL.lightened(0.25), 2.5, true)
	# Who attacks is drawn last, over everybody else.
	var kites := Game.world.kites().filter(func(kite: Node3D) -> bool: return not _warnings.has(kite))
	for kite: Node3D in kites + _warnings.keys():
		if not is_here(kite) or kite == Game.world.player:
			continue
		var at: Variant = _in_glass(eye, kite.get_global_transform_interpolated().origin, radius)
		if not at is Vector2:
			continue
		var spot: Vector2 = middle + at
		if _warnings.has(kite) or others.has(kite):
			UiLook.pennant(self, spot + Vector2(0, 5), 20.0, 30.0)
		if others.has(kite) and _is_behind(kite):
			tags.append(_name_beside(others[kite], tags))
		if helpers.has(kite):
			UiLook.badge(self, spot + Vector2(0, 19), 10.0)
			# An attack on you is the only message while it lasts.
			if _is_behind(kite) and not in_danger():
				tags.append(_name_beside(helpers[kite], tags))
		UiLook.piece(self, PackedVector2Array([spot + Vector2(-11, 0), spot + Vector2(0, -7), spot + Vector2(11, 0), spot + Vector2(0, 4)]), UiLook.PLATE, 2.5)


## Names stand beside the glass, one under the other: under it hangs the warning.
func _name_beside(words: String, tags: Array[Rect2]) -> Rect2:
	var box := UiLook.name_tag(self, words, Vector2(WIDE + 16.0, WIDE * 0.1), Rect2(WIDE + 14.0, 0.0, 600.0, 400.0), tags, true)
	parts["name %d" % (parts.size() + 1)] = box
	return box


## The whistle for the eye: the pennant, the word, and the button while it is being learned.
func _draw_warning(top: float) -> void:
	var middle := WIDE * 0.5
	var letter := _warning_letter()
	var word := _warning_word()
	var wide := UiLook.letters_width(word, letter)
	var glyph := _slip.custom_minimum_size.x + 14.0 if _slip.visible else 0.0
	var box := _warning_box(top)
	var half := box.size.x * 0.5 - 6.0
	var tall := box.size.y - 12.0
	var shape := PackedVector2Array([
		Vector2(middle - half, top), Vector2(middle + half, top - 2.0), Vector2(middle + half - 5.0, top + tall),
		Vector2(middle, top + tall - 20.0), Vector2(middle - half + 4.0, top + tall + 1.0)])
	parts["warning"] = box
	UiLook.halo(self, shape, 4.0)
	UiLook.piece(self, shape, UiLook.DANGER, 4.0)
	UiLook.stitches(self, Vector2(middle - half + 12.0, top + 8.0), Vector2(middle + half - 12.0, top + 7.0), UiLook.PLATE)
	var left := middle - (wide + glyph) * 0.5
	if _slip.visible:
		var plate := Rect2(left - 5.0, top + 14.0, glyph - 4.0, 40.0)
		draw_rect(plate, UiLook.PLATE)
		draw_rect(plate, UiLook.INK, false, 2.0)
		_slip.position = Vector2(left, top + 18.0)
	UiLook.letters(self, word, Vector2(left + glyph, top + 34.0 - letter * 0.5), letter, UiLook.LIGHT)


func _warning_word() -> String:
	return UiText.of("slip_now" if _slip.visible else "whistle")


func _warning_letter() -> float:
	return 24.0 * lerpf(1.0, UiLook.text_scale, 0.6)


func _warning_box(top: float) -> Rect2:
	var letter := _warning_letter()
	var glyph := _slip.custom_minimum_size.x + 14.0 if _slip.visible else 0.0
	var half := (UiLook.letters_width(_warning_word(), letter) + glyph) * 0.5 + 26.0
	return Rect2(WIDE * 0.5 - half, top, half * 2.0, letter + 56.0).grow(6.0)


func _eye() -> Transform3D:
	var pose := Game.world.player.get_global_transform_interpolated()
	var back := Vector3(pose.basis.z.x, pose.basis.z.y * 0.5, pose.basis.z.z).normalized()
	return Transform3D(Basis.looking_at(back), pose.origin + back * 2.5 + Vector3.UP * 1.2)


## Where a place appears in the glass, from its middle; null when it is not behind the player.
func _in_glass(eye: Transform3D, place: Vector3, radius: float) -> Variant:
	var seen := eye.affine_inverse() * place
	if seen.z > -1.0:
		return null
	var share := tan(deg_to_rad(VIEW * 0.5))
	var at := Vector2(-seen.x / -seen.z / share, -seen.y / -seen.z / share) * radius
	# Beside the glass it stays at the rim, so that a warning always has a place.
	return at.limit_length(radius - 6.0)
