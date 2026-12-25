extends Node
## Plays one flight from its file: puts the other kites into the air, takes the steps one after another,
## says the lines when their moment comes, remembers checkpoints and ends the flight.
## The file's fields are explained in flights/README.md. A flight without "steps" is left alone.

## The display shows a goal this long. The hint follows it.
const GOAL_SECONDS := 6.5
## Metres from every named place at which the player is lost, and seconds until he is brought back.
const LOST := 1600.0
const LOST_SECONDS := 10.0

## What the last checkpoint remembers. Static, because a fall builds the world and this node anew.
static var _kept: Dictionary = {}

var flight: Dictionary = {}
var facts: FlightFacts = null
var piece: FlightPiece = null
## Number of the step under way. As many as there are steps: all done.
var step := -1

var _world: World = null
var _lines: Array = []
## For each line: whether the plot needs it.
var _musts: Array[bool] = []
var _groups: Array[String] = []
## How often each line was said, for those with "most". Counted across falls, not across a new start.
var _times: Dictionary = {}
var _voice_free := 0.0
var _hint_at := INF
## Steps whose hint was shown.
var _hinted: Array[String] = []
var _over_at := INF
var _lost := 0.0
var _resume: Dictionary = {}
var _began := false


func _ready() -> void:
	_world = Game.world
	flight = _world.flight
	if not flight.has("steps"):
		set_physics_process(false)
		return
	if flight.has("islands") and not ResourceLoader.exists(World.SKY):
		PlainSky.put_into(_world)
	facts = FlightFacts.new(LaneMap.new(flight))
	facts.player = _world.player
	facts.bout = FlightBout.new(_world.player)
	_lines = flight.get("lines", [])
	for line: Dictionary in _lines:
		_musts.append(_must(line))
	# A fall leaves a checkpoint for the very next start of the same flight, and only for that one.
	if _kept.get("fell_at", -INF) + (Rules.num("sky.restart_time") + 0.5) * Engine.physics_ticks_per_second > Engine.get_physics_frames() \
			and _kept.get("flight", "") == Game.flight:
		_resume = _kept
		_resume.erase("fell_at")
	_kept = {}
	for kite: Dictionary in flight.get("kites", []):
		_add_kite(kite)
	Events.landed.connect(_on_landed)
	Events.kite_stalled.connect(func(kite: Node3D) -> void: facts.stalls += int(kite == facts.player))
	Events.hull_changed.connect(_on_hull_changed)
	Events.kite_fell.connect(_on_kite_fell)


func _physics_process(delta: float) -> void:
	if Game.phase != Game.FLYING:
		return
	if not _began:
		_began = true
		_begin()
	facts.update(delta)
	_watch_race()
	if piece != null:
		match piece.tick(delta):
			FlightPiece.DONE:
				_step_done()
			FlightPiece.FAILED:
				var spilt := facts.spilt + 1
				back_to_checkpoint()
				facts.back_at = -INF
				facts.spilt = spilt
				facts.spilt_at = facts.seconds
	for failed: Dictionary in flight.get("failed", []):
		if facts.is_true(failed["when"]):
			if failed.get("then", "checkpoint") == "end":
				Game.finish_flight(false)
				return
			back_to_checkpoint()
	_speak()
	if _hint_at == INF and piece != null and piece.step.has("hint_when") and facts.step not in _hinted and facts.is_true(piece.step["hint_when"]):
		_hint_at = facts.seconds
	if facts.seconds >= _hint_at:
		_hint_at = INF
		_hinted.append(facts.step)
		_show_hint(flight["steps"][step])
	_keep_near(delta)
	if step >= flight["steps"].size():
		_finish()


## Puts everything back as it was at the last checkpoint, without a fall.
func back_to_checkpoint() -> void:
	_keep_said()
	_restore(_kept)


## Air that begins ("after") or ends ("until") when a step is done.
func _turn_air() -> void:
	for air: Dictionary in facts.map.air():
		if not air.has("after") and not air.has("until"):
			continue
		var on: bool = (not air.has("after") or air["after"] in facts.done) and (not air.has("until") or air["until"] not in facts.done)
		for map: Variant in [facts.map, _world.sky.get(&"map")]:
			if map is LaneMap:
				map.turn(air["id"], on)
		if _world.sky.has_method(&"show_air"):
			_world.sky.call(&"show_air", air["id"], on)


# Steps

func _begin() -> void:
	_turn_air()
	if _resume.is_empty():
		_take(0)
	else:
		_restore(_resume)
		_resume = {}


func _take(number: int) -> void:
	step = number
	_hint_at = INF
	facts.in_step = 0.0
	facts.bout.in_step = 0
	piece = null
	if step >= flight["steps"].size():
		facts.step = ""
		return
	var now: Dictionary = flight["steps"][step]
	facts.step = now["id"]
	piece = FlightPiece.make(now, facts)
	if now.has("checkpoint") or step == 0:
		_keep(now.get("checkpoint", flight.get("start", {})))
	if now.has("goal"):
		Events.goal_changed.emit(now["goal"])
	if now.has("hint") and not now.has("hint_when"):
		_hint_at = facts.seconds + (GOAL_SECONDS if now.has("goal") else 0.0)


## "button" is an input action, or "steer". The display shows the right key or gamepad button before the
## words and leaves both until the player has done it.
func _show_hint(now: Dictionary) -> void:
	Events.goal_changed.emit("[%s] %s" % [now["button"], Words.text(now["hint"])] if now.has("button") else str(now["hint"]))


func _step_done() -> void:
	facts.done.append(facts.step)
	_turn_air()
	Events.gate_passed.emit(facts.player, step)
	_take(step + 1)


func _finish() -> void:
	if is_inf(_over_at):
		_over_at = facts.seconds + float(flight.get("linger", 2.0))
	# Everybody may finish what they are saying, within reason.
	if facts.seconds >= _over_at and (facts.seconds >= _voice_free + 0.6 or facts.seconds >= _over_at + 9.0):
		set_physics_process(false)
		if not facts.landed.is_empty() and flight.has("kites"):
			Game.progress["flags"][Game.flight + "_first_down"] = facts.landed[0]
		sign_book(flight.get("signs", []))
		Game.finish_flight(true)


## Writes pilots into the lane book, each once, in the order in which they signed. ui/book.gd shows it.
static func sign_book(who: Array) -> void:
	var signed: Array = Game.progress["flags"].get("signatures", [])
	for pilot: String in who:
		if pilot not in signed:
			signed.append(pilot)
	if not signed.is_empty():
		Game.progress["flags"]["signatures"] = signed


# Checkpoints

func _keep(place: Dictionary) -> void:
	_kept = {"flight": Game.flight, "step": step, "place": place, "facts": facts.remember(), "groups": _groups.duplicate(), "times": _times, "spilt": facts.spilt, "kites": {}}
	for id: String in facts.kites:
		var kite: Node3D = facts.kites[id]
		var ahead := Steering.heading(kite)
		_kept["kites"][id] = {
			"position": [kite.position.x, kite.position.y, kite.position.z],
			"yaw": rad_to_deg(atan2(ahead.x, -ahead.z)), "pitch": rad_to_deg(asin(ahead.y)), "speed": kite.get(&"speed"),
			"index": facts.pilots[id].get(&"index"), "hull": facts.bout.hull(id),
		}
		_kept["kites"][id].merge(place.get("kites", {}).get(id, {}), true)
	_kept["fought"] = facts.bout.over > 0


## Nobody says a thing twice because the player fell. What he had no time to read is said again.
func _keep_said() -> void:
	var before: Dictionary = _kept["facts"]
	for key: String in facts.said:
		if facts.said[key] <= facts.seconds and not before["said"].has(key):
			before["said"][key] = before["seconds"]
	_kept["fought"] = _kept["fought"] or facts.bout.over > 0
	_kept["hinted"] = _hinted


func _restore(kept: Dictionary) -> void:
	facts.recall(kept["facts"])
	facts.back_at = facts.seconds
	_groups.assign(kept["groups"])
	_times = kept["times"]
	facts.spilt = kept["spilt"]
	facts.spilling = 0.0
	_hinted.assign(kept.get("hinted", _hinted))
	_turn_air()
	_voice_free = facts.seconds
	_lost = 0.0
	_over_at = INF
	_world.put(facts.player, kept["place"])
	for id: String in kept["kites"]:
		_world.put(facts.kites[id], kept["kites"][id])
		if kept["kites"][id]["index"] != null:
			facts.pilots[id].set(&"index", kept["kites"][id]["index"])
		if &"start_hull" in facts.pilots[id]:
			facts.pilots[id].set(&"start_hull", kept["kites"][id]["hull"])
			# He shows how it goes only once.
			facts.pilots[id].set(&"introduces_himself", not kept["fought"])
	_take(kept["step"])
	_kept = kept


## Nobody gets lost for good: far from everything, the goal shows again, then you are back.
func _keep_near(delta: float) -> void:
	var nearest := INF
	for island: Dictionary in _islands():
		nearest = minf(nearest, facts.player.position.distance_to(island["at"]))
	if nearest < float(flight.get("lost", LOST)):
		_lost = 0.0
		return
	if _lost == 0.0 and step < flight["steps"].size() and flight["steps"][step].has("goal"):
		Events.goal_changed.emit(flight["steps"][step]["goal"])
	_lost += delta
	if _lost > LOST_SECONDS:
		back_to_checkpoint()


var _island_list: Array[Dictionary] = []

func _islands() -> Array[Dictionary]:
	if _island_list.is_empty():
		_island_list.append({"at": facts.player.position})
		for island: Dictionary in facts.map.islands().values():
			if island.has("centre"):
				_island_list.append({"at": LaneMap.point(island["centre"])})
	return _island_list


# Other kites

func _add_kite(data: Dictionary) -> void:
	var pilot: Object = Racer.new(data, facts.map)
	if data.has("pilot") and data["pilot"] != "racer":
		var script := "res://pilots/%s.gd" % data["pilot"]
		if not ResourceLoader.exists(script):
			push_error("Flight: no pilot is called \"%s\"" % data["pilot"])
			return
		pilot = (load(script) as GDScript).new()
		if pilot.has_method(&"setup"):
			pilot.call(&"setup", data)
	facts.pilots[data["id"]] = pilot
	facts.kites[data["id"]] = _world.add_kite(StringName(data["id"]), pilot, data.get("start", {}))


## A racer sees how far ahead he is, as you see him in front of you or in the mirror.
func _watch_race() -> void:
	for id: String in facts.pilots:
		if facts.pilots[id] is Racer:
			var goal := facts.map.place(flight["race_to"])
			(facts.pilots[id] as Racer).lead = facts.player.position.distance_to(goal) - facts.kites[id].position.distance_to(goal)


func _on_landed(kite: Node3D, _speed: float) -> void:
	if str(kite.name) not in facts.landed:
		facts.landed.append(str(kite.name))


func _on_hull_changed(kite: Node3D, _hull: float) -> void:
	if kite == facts.player:
		facts.bumps += int(not facts.bout.by_bolt)
		facts.bout.by_bolt = false


func _on_kite_fell(kite: Node3D, reason: String) -> void:
	if kite == facts.player and not _kept.is_empty():
		_keep_said()
		_kept["fell_at"] = Engine.get_physics_frames()
		facts.fell = reason
		_speak()


# Words

func _speak() -> void:
	for i in _lines.size():
		var line: Dictionary = _lines[i]
		var key: String = line.get("say", "line_%d" % i)
		if facts.said.has(key) and (not line.has("repeat") or facts.seconds < facts.said[key] + float(line["repeat"])):
			continue
		if line.has("group") and line["group"] in _groups or _times.get(key, 0) >= int(line.get("most", 1000)):
			continue
		# Chatter waits for nobody: if somebody is talking, its moment has passed.
		if facts.seconds < _voice_free and (not _musts[i] or facts.said.has(key)):
			continue
		if facts.is_true(line["when"]):
			_say(key, line)


func _say(key: String, line: Dictionary) -> void:
	var who: String = line.get("who", "")
	var words := key
	var text := ""
	if line.has("say"):
		var entry := Words.line(key)
		who = entry["who"]
		text = entry["text"]
	else:
		text = Words.fill(line["words"])
		words = text
	if line.has("button"):
		# Only the key or gamepad button, beside what is said.
		Events.goal_changed.emit("[%s]" % line["button"])
	if line.has("group"):
		_groups.append(line["group"])
	_voice_free = maxf(_voice_free, facts.seconds) + reading_seconds(text)
	facts.said[key] = _voice_free
	_times[key] = _times.get(key, 0) + 1
	Events.line_spoken.emit(who, words)


static func _must(line: Dictionary) -> bool:
	if line.has("must"):
		return line["must"]
	return line.has("say") and str(Words.line(line["say"]).get("note", "")).contains("must")


## How long a line stays on screen, as the display counts it, with the short gap behind it.
static func reading_seconds(text: String) -> float:
	return clampf(1.1 + text.length() / 15.0, 1.8, 6.0) + 0.25
