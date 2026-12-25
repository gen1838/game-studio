class_name UiFaces
extends RefCounted
## Portraits, names and box colours of the people, from faces/faces.json and story/names.json.
## People with a small part are in neither: they have a name and no portrait, and nothing may leave a hole
## where a portrait would be. Ask `picture(who) != null` before making room for one.

const FILE := "res://faces/faces.json"
## The part of a portrait that holds the head, for small pictures, as shares of its width and height.
## faces.json may give a person's own: "head": [x, y, width, height].
const HEAD := [0.19, 0.08, 0.65, 0.52]
## Whose head is somewhere else in the present pictures: Jory's is under the glider he carries.
const HEADS := {"jory": [0.21, 0.28, 0.58, 0.48]}

static var _people: Dictionary = {}
static var _names: Dictionary = {}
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


func colour_of(who: String) -> Color:
	return Color(str(_people[who]["box"])) if has(who) else UiLook.PLATE


func picture(who: String, second := false) -> Texture2D:
	if not has(who):
		return null
	var path := "res://faces/%s" % _people[who]["second" if second else "plain"]
	if not _pictures.has(path) and ResourceLoader.exists(path):
		_pictures[path] = load(path)
	return _pictures.get(path)


func draw_head(on: CanvasItem, who: String, frame: Rect2) -> void:
	var drawn := picture(who)
	if drawn == null:
		return
	var at: Array = _people[who].get("head", HEADS.get(who, HEAD))
	var full := drawn.get_size()
	var head := Rect2(at[0] * full.x, at[1] * full.y, at[2] * full.x, at[3] * full.y)
	var part := head
	var shape := frame.size.x / frame.size.y
	if shape < 1.0:
		part.size.x = head.size.y * shape
		part.position.x += (head.size.x - part.size.x) * 0.5
	else:
		part.size.y = head.size.x / shape
	on.draw_texture_rect_region(drawn, frame, part)


static func forget() -> void:
	_pictures.clear()
	_people.clear()
	_names.clear()
