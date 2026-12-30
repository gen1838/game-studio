class_name UiFaces
extends RefCounted
## Portraits, names and box colours of the people, from faces/faces.json and story/names.json.
## People with a small part are in neither: they have a name and no portrait, and nothing may leave a hole
## where a portrait would be. Ask `has_picture(who)` before making room for one.

const FILE := "res://faces/faces.json"
## The part of a portrait that holds the head, for small pictures, as shares of its width and height.
## faces.json may give a person's own: "head": [x, y, width, height].
const HEAD := [0.19, 0.08, 0.65, 0.52]
## Whose head is somewhere else in the present pictures: Jory's is under the glider he carries.
const HEADS := {"jory": [0.21, 0.28, 0.58, 0.48]}

## So much of a portrait shows in a talk, from the top. The second pictures are finished only down to here.
## faces.json may give a person's own: "shown".
const SHOWN := 0.625

static var _people: Dictionary = {}
static var _names: Dictionary = {}
## Heads at the size in which they are drawn.
static var _heads: Dictionary[String, Texture2D] = {}
## Kept, because a picture that nobody holds is gone before it is drawn.
static var _pictures: Dictionary[String, Texture2D] = {}


func _init() -> void:
	if _people.is_empty() and FileAccess.file_exists(FILE):
		_people = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	if _names.is_empty() and FileAccess.file_exists(Words.NAMES):
		_names = JSON.parse_string(FileAccess.get_file_as_string(Words.NAMES))


func has(who: String) -> bool:
	return _people.has(who)


## "book" is a page and not a person, so it has no name.
func name_of(who: String) -> String:
	if who == "book":
		return ""
	return Words.fill("{%s}" % who) if _names.has(who) else who.capitalize()


## Whose kite it is: its meta "who", else one of the people whose name is in the kite's name, as in sound/.
## Empty for a stranger.
func who_flies(kite: Node3D) -> String:
	if not is_instance_valid(kite):
		return ""
	if kite.has_meta(&"who"):
		return str(kite.get_meta(&"who"))
	var called := String(kite.name).to_lower()
	for who: String in _people:
		if who in called:
			return who
	return ""


## Whether he has a portrait, without loading it.
func has_picture(who: String) -> bool:
	return has(who) and ResourceLoader.exists("res://faces/%s" % _people[who]["plain"])


func colour_of(who: String) -> Color:
	return Color(str(_people[who]["box"])) if has(who) else UiLook.PLATE


func picture(who: String, second := false) -> Texture2D:
	if not has(who):
		return null
	var path := "res://faces/%s" % _people[who]["second" if second else "plain"]
	if not _pictures.has(path) and ResourceLoader.exists(path):
		_pictures[path] = load(path)
	return _pictures.get(path)


func shown(who: String) -> float:
	return _people.get(who, {}).get("shown", SHOWN)


func draw_head(on: CanvasItem, who: String, frame: Rect2) -> void:
	# Made before the flight, so the large picture is not loaded for it again.
	var made: Texture2D = _heads.get(_key(who, _real(on, frame.size)))
	if made != null:
		on.draw_texture_rect(made, frame, false)
		return
	var drawn := picture(who)
	if drawn == null:
		return
	var part := _head_part(who, drawn, frame.size)
	var small := _head(who, drawn, part, _real(on, frame.size))
	if small != null:
		on.draw_texture_rect(small, frame, false)
	else:
		on.draw_texture_rect_region(drawn, frame, part)


## The part of a portrait from the hair to the chest, with both shoulders.
func _bust_part(who: String, drawn: Texture2D) -> Rect2:
	var at: Array = _people[who].get("head", HEADS.get(who, HEAD))
	var full := drawn.get_size()
	return Rect2(0.0, at[1] * full.y, full.x, minf(at[3] * full.y * 1.32, full.y))


func bust_size(who: String, tall: float) -> Vector2:
	var part := _bust_part(who, picture(who))
	return Vector2(tall * part.size.x / part.size.y, tall)


## `tall` is what stands above the paint; the picture goes on for a tenth below it.
func draw_bust(on: CanvasItem, who: String, at: Vector2, tall: float) -> void:
	var made := _bust(on, who, tall)
	if made != null:
		on.draw_texture_rect(made, Rect2(at, bust_size(who, tall)), false)


func _bust(on: CanvasItem, who: String, tall: float) -> Texture2D:
	var real := _real(on, bust_size(who, tall))
	var key := "bust " + _key(who, real)
	if not _heads.has(key):
		var whole := picture(who).get_image()
		if whole == null or whole.is_empty():
			return null
		if whole.is_compressed():
			whole.decompress()
		whole.convert(Image.FORMAT_RGBA8)
		var made := whole.get_region(Rect2i(_bust_part(who, picture(who))))
		made.premultiply_alpha()
		made.resize(real.x, real.y, Image.INTERPOLATE_LANCZOS)
		for y: int in real.y:
			for x: int in real.x:
				var c := made.get_pixel(x, y)
				if c.a > 0.0:
					made.set_pixel(x, y, Color(minf(c.r / c.a, 1.0), minf(c.g / c.a, 1.0), minf(c.b / c.a, 1.0), c.a))
		_heads[key] = ImageTexture.create_from_image(made)
	return _heads[key]


func prepare_busts(on: CanvasItem, whom: Array, tall: float) -> void:
	for who: String in whom:
		if has(who) and picture(who) != null:
			_bust(on, who, tall)


## Loads portraits and makes their heads at this size, before the flight: in flight it would stop the picture.
## The large pictures are not kept for it; a flight needs the heads alone.
func prepare(on: CanvasItem, whom: Array, frame: Vector2) -> void:
	for who: String in whom:
		if not has(who) or _heads.has(_key(who, _real(on, frame))):
			continue
		var before := _pictures.duplicate()
		var drawn := picture(who)
		if drawn != null:
			_head(who, drawn, _head_part(who, drawn, frame), _real(on, frame))
		_pictures = before


static func _key(who: String, real: Vector2i) -> String:
	return "%s %s" % [who, real]


## A size in real pixels.
func _real(on: CanvasItem, wanted: Vector2) -> Vector2i:
	return Vector2i((wanted * on.get_viewport().get_screen_transform().get_scale().x).round())


## The part of the portrait that fills a frame of this shape.
func _head_part(who: String, drawn: Texture2D, frame: Vector2) -> Rect2:
	var at: Array = _people[who].get("head", HEADS.get(who, HEAD))
	var full := drawn.get_size()
	var head := Rect2(at[0] * full.x, at[1] * full.y, at[2] * full.x, at[3] * full.y)
	var part := head
	var shape := frame.x / frame.y
	if shape < 1.0:
		part.size.x = head.size.y * shape
		part.position.x += (head.size.x - part.size.x) * 0.5
	else:
		part.size.y = head.size.x / shape
	return part


## A head made small once and well, on its box colour. Drawn small from the large picture, its fine lines
## would break up.
func _head(who: String, drawn: Texture2D, part: Rect2, real: Vector2i) -> Texture2D:
	var key := _key(who, real)
	if not _heads.has(key):
		var whole := drawn.get_image()
		if whole == null or whole.is_empty() or real.x < 1 or real.y < 1:
			return null
		if whole.is_compressed():
			whole.decompress()
		whole.convert(Image.FORMAT_RGBA8)
		var cut := Rect2i(part)
		var made := Image.create_empty(cut.size.x, cut.size.y, false, Image.FORMAT_RGBA8)
		made.fill(colour_of(who))
		made.blend_rect(whole, cut, Vector2i.ZERO)
		made.resize(real.x, real.y, Image.INTERPOLATE_LANCZOS)
		_heads[key] = ImageTexture.create_from_image(made)
	return _heads[key]


static func forget() -> void:
	_pictures.clear()
	_heads.clear()
	_people.clear()
	_names.clear()
