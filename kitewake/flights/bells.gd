class_name FlightBells
extends RefCounted
## Bells that answer the player's own. A flight names them: "bells": [{"id": "ladle", "place": [x, y, z]}].
## A ring travels to the bell with the speed of sound, the bell is struck, and its sound travels back: how
## long it takes says how far it is. "false": true is a bell that lies, "until" and "after" name a step.
## "tells": farther than so many metres a cracked bell sounds whole. "wanders": [x, y, z]: it hangs from a kite, and
## after each ring it has moved by that much, and next time back again.
## "own": somebody rings it himself every so many seconds, as long as you are near enough to hear it.
## "silent": it does not answer the player. A piece rings it.
## What the player heard is kept here for the conditions of lines.

var player: Node3D = null
## Seconds the last answer took, when it was heard, and whether it came from behind.
var took := INF
var heard_at := -INF
var behind := false
var rang_at := 0.0
## When the ring was sent off that was answered last.
var heard_rang := -INF
## Pressed again while an answer was still on its way.
var early_at := -INF
## How often each kite has answered the player's bell. Kites answer by themselves, the places in this file do not.
var answers: Dictionary[String, int] = {}

## By id: {"at": Vector3, "false": bool, "node": Node3D, "data": Dictionary}
var _bells: Dictionary[String, Dictionary] = {}
## Under way: {"bell": id, "rang": s, "struck": s, "heard": s or INF}
var _coming: Array[Dictionary] = []
var _seconds := 0.0
var _done: Array[String] = []
var _pressed := false


func _init(of_flight: Array, world: Node, of_player: Node3D) -> void:
	player = of_player
	for data: Dictionary in of_flight:
		# Sound and display ask a node whose bell it is.
		var node := Node3D.new()
		node.name = "bell_" + str(data["id"])
		node.set_meta(&"who", data.get("who", data["id"]))
		world.add_child(node)
		node.position = LaneMap.point(data["place"])
		_bells[data["id"]] = {"at": node.position, "false": data.get("false", false), "node": node, "data": data}
	Events.bell_rung.connect(_on_bell_rung)
	Events.bell_answered.connect(_on_bell_answered)


func place(id: String) -> Vector3:
	return _bells[id]["at"]


## It rings once by itself, so that nobody is lost for good.
func ring_alone(id: String) -> void:
	_strike(id)


func update(seconds: float, done: Array[String]) -> void:
	_seconds = seconds
	_done = done
	for one: Dictionary in _coming.duplicate():
		if is_inf(one["heard"]) and _seconds >= one["struck"]:
			one["heard"] = _seconds + _travel(one["bell"])
			_strike(one["bell"])
		elif _seconds >= one["heard"]:
			_coming.erase(one)
			took = _seconds - one["rang"]
			heard_rang = one["rang"]
			heard_at = _seconds
			behind = Steering.heading(player).dot(place(one["bell"]) - player.position) < 0.0
	for id: String in _bells:
		var every: float = _bells[id]["data"].get("own", 0.0)
		if every > 0.0 and _is_there(id) and _seconds >= _bells[id].get("next", 0.0) and player.position.distance_to(place(id)) <= Rules.num("later.bell_reach"):
			_bells[id]["next"] = _seconds + every
			_strike(id)
	# The kite refuses a second ring too soon after the first, but the player has pressed.
	var asked: KiteInput = player.get(&"asked")
	var pressed := asked != null and asked.bell
	if pressed and not _pressed and not _coming.is_empty() and _seconds - rang_at > 0.3:
		early_at = _seconds
	_pressed = pressed


func waiting() -> bool:
	return not _coming.is_empty()


func _on_bell_rung(kite: Node3D, _at: Vector3) -> void:
	if kite != player:
		return
	rang_at = _seconds
	for id: String in _bells:
		if _is_there(id) and player.position.distance_to(place(id)) <= Rules.num("later.bell_reach"):
			_coming.append({"bell": id, "rang": rang_at, "struck": _seconds + _travel(id), "heard": INF})


func _on_bell_answered(kite: Node3D, _at: Vector3, _false_bell: bool) -> void:
	if kite is Kite:
		answers[str(kite.name)] = answers.get(str(kite.name), 0) + 1


func _is_there(id: String) -> bool:
	var data: Dictionary = _bells[id]["data"]
	return not data.get("silent", false) and (not data.has("after") or data["after"] in _done) and (not data.has("until") or data["until"] not in _done)


func _strike(id: String) -> void:
	var bell := _bells[id]
	var tells: bool = player.position.distance_to(place(id)) <= float(bell["data"].get("tells", INF))
	Events.bell_answered.emit(bell["node"], place(id), bell["false"] and tells)
	if bell["data"].has("wanders"):
		var home := LaneMap.point(bell["data"]["place"])
		bell["at"] = home if bell["at"] != home else home + LaneMap.point(bell["data"]["wanders"])
		(bell["node"] as Node3D).position = bell["at"]


func _travel(id: String) -> float:
	return player.position.distance_to(place(id)) / Rules.num("later.bell_sound_speed")
