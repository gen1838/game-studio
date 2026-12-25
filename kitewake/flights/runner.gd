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
var _sun: DirectionalLight3D = null
var _sun_moves := false
## Steps whose hint was shown.
var _hinted: Array[String] = []
var _over_at := INF
var _lost := 0.0
var _resume: Dictionary = {}
var _began := false
## Seconds in the air since the flight began, falls and what was flown twice included. Pauses are not.
var _spent := 0.0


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
	facts.bells = FlightBells.new(flight.get("bells", []), _world, _world.player)
	if flight["steps"].any(func(one: Dictionary) -> bool: return one["piece"] == "hook"):
		var loads := FlightLoads.new()
		loads.facts = facts
		_world.add_child.call_deferred(loads)
		tree_exiting.connect(loads.queue_free)
	_lines = flight.get("lines", [])
	for line: Dictionary in _lines:
		_musts.append(_must(line))
	# A fall leaves a checkpoint for the very next start of the same flight, and only for that one.
	if _kept.get("fell_at", -INF) + (Rules.num("sky.restart_time") + 0.5) * Engine.physics_ticks_per_second > Engine.get_physics_frames() \
			and _kept.get("flight", "") == Game.flight:
		_resume = _kept
		_resume.erase("fell_at")
		_spent = _resume.get("spent", 0.0)
	_kept = {}
	_bring_kites("")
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
	_spent += delta
	facts.update(delta)
	_watch_race()
	_tell_sun()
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


## For checks and for trying a flight out: goes straight to a step with a checkpoint, as if all before were done.
func skip_to(id: String) -> void:
	for one: Dictionary in flight["steps"]:
		if one["id"] == id:
			break
		if one["id"] not in facts.done:
			facts.done.append(one["id"])
	_began = true
	_turn_air()
	_take(facts.done.size())
	back_to_checkpoint()


## The hour of the last step that names one, or the flight's own.
func _show_hour() -> void:
	var hour := float(flight.get("time_of_day", 9.0))
	for i in step + 1:
		hour = flight["steps"][i].get("time_of_day", hour)
	if _sun_moves:
		_world.sky.call(&"show_hour", hour)


## A pilot who dives out of the sun must know where it stands now.
func _tell_sun() -> void:
	if _sun == null:
		return
	facts.sun = _sun.global_basis.z.normalized()
	for pilot: Object in facts.pilots.values():
		if &"sun" in pilot:
			pilot.set(&"sun", facts.sun)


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
	for id: String in facts.pilots:
		_give_air(facts.pilots[id])


# Steps

func _begin() -> void:
	_turn_air()
	# In runs without a window there is a light too, and pilots who use the sun look at it.
	for light: Node in _world.sky.find_children("*", "DirectionalLight3D", true, false):
		_sun = light
	_sun_moves = _world.sky.has_method(&"show_hour") and flight["steps"].any(func(one: Dictionary) -> bool: return one.has("time_of_day"))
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
	_bring_kites(facts.step)
	_change_others(now.get("others", {}))
	_show_hour()
	if now.has("music"):
		_play_music(now["music"])
	if now.has("rings"):
		facts.bells.ring_alone(now["rings"])
	piece = FlightPiece.make(now, facts)
	if now.has("checkpoint") or step == 0:
		_keep(now.get("checkpoint", flight.get("start", {})))
	if now.has("goal"):
		Events.goal_changed.emit(now["goal"])
	if now.has("hint") and not now.has("hint_when"):
		_hint_at = facts.seconds + (GOAL_SECONDS if now.has("goal") else 0.0)


## A piece of music by its name in sound/mix.json, "" for silence, "auto" to give the choice back. By name,
## so that flights also load without sound/. It holds until another step says something else.
func _play_music(piece_name: String) -> void:
	var part := _world.get_parent().get_node_or_null(^"Sound") if _world.is_inside_tree() else null
	if part == null or not part.has_method(&"music"):
		return
	if piece_name == "auto":
		part.call(&"music_auto")
	else:
		part.call(&"music", piece_name)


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
		_note_time()
		sign_book(flight.get("signs", []))
		for list: String in facts.posted:
			var doors: Array = Game.progress["flags"].get(list, [])
			for door: String in facts.posted[list]:
				if door not in doors:
					doors.append(door)
			Game.progress["flags"][list] = doors
		Game.finish_flight(true)


## For whoever wants to know how long a flight takes people: the last ten finished ones, in the player's
## own save file under flags.flown. It goes nowhere else.
func _note_time() -> void:
	var flown: Array = Game.progress["flags"].get("flown", [])
	flown.append({"flight": Game.flight, "seconds": roundf(_spent), "falls": facts.falls})
	Game.progress["flags"]["flown"] = flown.slice(-10)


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


func _restore(kept: Dictionary) -> void:
	facts.recall(kept["facts"])
	facts.back_at = facts.seconds
	_groups.assign(kept["groups"])
	_times = kept["times"]
	facts.spilt = kept["spilt"]
	facts.spilling = 0.0
	_hinted.clear()
	_turn_air()
	_voice_free = facts.seconds
	_lost = 0.0
	_over_at = INF
	_world.put(facts.player, kept["place"])
	for id: String in kept["kites"]:
		if not facts.kites.has(id):
			_bring_kites(id)
	for i: int in kept["step"]:
		_change_others(flight["steps"][i].get("others", {}))
	for id: String in kept["kites"]:
		_world.put(facts.kites[id], kept["kites"][id])
		if kept["kites"][id]["index"] != null:
			facts.pilots[id].set(&"index", kept["kites"][id]["index"])
		if &"start_hull" in facts.pilots[id]:
			facts.pilots[id].set(&"start_hull", kept["kites"][id]["hull"])
			# He shows how it goes only once.
			if kept["fought"]:
				facts.pilots[id].set(&"introduces_himself", false)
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

## A kite with "from" joins when that step begins. `step_or_name`: the step, or who is needed.
func _bring_kites(step_or_name: String) -> void:
	for kite: Dictionary in flight.get("kites", []):
		if step_or_name in [kite.get("from", ""), kite["id"]] and not facts.kites.has(kite["id"]):
			_add_kite(kite)


## What the others do from this step on: {"barnaby": {"path": [...]}} is a new way for a racer,
## {"barnaby": {"pilot": "lost", ...}} another pilot in the same kite, {"raider": {"leaves": true}} sends him home.
func _change_others(others: Dictionary) -> void:
	for id: String in others:
		var data: Dictionary = others[id]
		var kite: Node3D = facts.kites.get(id)
		if not is_instance_valid(kite):
			continue
		if data.get("leaves", false):
			facts.kites.erase(id)
			facts.pilots.erase(id)
			_world.remove_kite(kite)
			continue
		var pilot := _make_pilot(data)
		if pilot != null:
			facts.pilots[id] = pilot
			kite.set(&"pilot", pilot)
			if pilot is Node:
				kite.add_child(pilot)


func _add_kite(data: Dictionary) -> void:
	var pilot := _make_pilot(data)
	if pilot != null:
		facts.pilots[data["id"]] = pilot
		facts.kites[data["id"]] = _world.add_kite(StringName(data["id"]), pilot, data.get("start", {}))


func _make_pilot(data: Dictionary) -> Object:
	var pilot: Object = Racer.new(data, facts.map)
	if data.has("pilot") and data["pilot"] != "racer":
		var script := "res://pilots/%s.gd" % data["pilot"]
		if not ResourceLoader.exists(script):
			push_error("Flight: no pilot is called \"%s\"" % data["pilot"])
			return null
		pilot = (load(script) as GDScript).new()
		if pilot.has_method(&"setup"):
			pilot.call(&"setup", data)
		_give_air(pilot)
	# His first volley goes wide, to show the player what a pennant means. Not every rival has to.
	if data.has("introduces_himself"):
		pilot.set(&"introduces_himself", data["introduces_himself"])
	if data.has("target"):
		pilot.set(&"target", facts.kites.get(data["target"]))
	return pilot


## Some rivals wait over warm air: they get the columns that blow now, again whenever one begins or ends.
func _give_air(pilot: Object) -> void:
	if &"warm_air" in pilot:
		pilot.set(&"warm_air", facts.map.air().filter(func(air: Dictionary) -> bool: return not air.get("off", false)))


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
		_kept["spent"] = _spent + Rules.num("sky.restart_time")
		_kept["facts"]["falls"] = facts.falls + 1
		facts.fell = reason
		_speak(true)


# Words

## `of_the_fall`: only what somebody says to the player's fall.
func _speak(of_the_fall := false) -> void:
	for i in _lines.size():
		var line: Dictionary = _lines[i]
		if of_the_fall != (line["when"] is Dictionary and line["when"].has("fell")):
			continue
		var key: String = line.get("say", "line_%d" % i)
		if facts.said.has(key) and (not line.has("repeat") or facts.seconds < facts.said[key] + float(line["repeat"])):
			continue
		if line.has("group") and line["group"] in _groups or _times.get(key, 0) >= int(line.get("most", 1000)):
			continue
		# Chatter waits for nobody: if somebody is talking, its moment has passed.
		if facts.seconds < _voice_free and (not _musts[i] or facts.said.has(key)) and not _cuts(line):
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
	_voice_free = (facts.seconds if _cuts(line) else maxf(_voice_free, facts.seconds)) + reading_seconds(text)
	facts.said[key] = _voice_free
	_times[key] = _times.get(key, 0) + 1
	Events.line_spoken.emit(who, words)


## A line with "cuts": true in the story takes the word from whoever is talking, and from all who wait.
static func _cuts(line: Dictionary) -> bool:
	return line.has("say") and Words.line(line["say"]).get("cuts", false)


static func _must(line: Dictionary) -> bool:
	if line.has("must"):
		return line["must"]
	return line.has("say") and str(Words.line(line["say"]).get("note", "")).contains("must")


## How long a line stays on screen, as the display counts it, with the short gap behind it.
static func reading_seconds(text: String) -> float:
	return clampf(1.1 + text.length() / 15.0, 1.8, 6.0) + 0.25
