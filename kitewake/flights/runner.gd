extends Node
## Plays one flight from its file: puts the other kites into the air, takes the steps one after another,
## says the lines when their moment comes, remembers checkpoints and ends the flight.
## The file's fields are explained in flights/README.md. A flight without "steps" is left alone.

## The display shows a goal this long. The hint follows it.
const GOAL_SECONDS := 6.5
## Metres from every named place at which the player is lost, and seconds until he is brought back.
const LOST := 1600.0
const LOST_SECONDS := 10.0
## Going astray: the goal so many degrees off the nose for so many seconds, and no warm air. Then `way` says
## where it is, until the nose is back within the smaller angle.
const ASTRAY := 75.0
const ASTRAY_BACK := 55.0
## For somebody who is high enough and only has to fly into the column.
const ASTRAY_HIGH := 12.0
const ASTRAY_SECONDS := 4.0
const LEARNT := 1.2
const SEEDS := "res://look/effects/seeds.gd"
## Said in every flight, behind its own lines, so that nobody is alone out there.
const COMMON := [
	{"say": "any_moved_1", "when": {"moved": 3.0}, "repeat": 10},
	{"say": "any_astray_1", "group": "astray", "when": {"astray": 5.0, "unsaid": "a1_f1_190"}},
	{"say": "any_astray_2", "when": {"astray": 5.0, "after": "any_astray_1", "wait": 25}, "repeat": 40},
	{"say": "any_lost_1", "group": "joke", "when": {"astray": 20.0, "after": "any_astray_1"}},
]

## What the last checkpoint remembers. Static, because a fall builds the world and this node anew.
static var _kept: Dictionary = {}

var flight: Dictionary = {}
var facts: FlightFacts = null
var piece: FlightPiece = null
## Number of the step under way. As many as there are steps: all done.
var step := -1
## Where the goal is, in the world, while the player goes astray. INF otherwise. The display points at it.
var way := Vector3.INF

## The movement being learnt, for the display: {"move", "goal", "hint", "share" 0 to 1, "gained" metres}.
## Empty when nothing is. Done, it stands at 1 for LEARNT seconds.
var lesson := {}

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
## "crossbow": "whistle" in the flight's file: nobody shoots before the first whistle.
var _waits_for_whistle := false
var _told_at := -INF
## "stays_up" of a step: the height he must come down from, seconds since he last did, and when the sign came.
var _highest := -INF
var _up_for := 0.0
var _down_told_at := -INF
var _down_told := false
var _learnt := 0.0
## Seconds off the way, also when nobody says so.
var _off_way := 0.0
## The golden seeds at the top of a climb.
var _crown: Node3D = null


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
	if flight.has("load"):
		facts.loads[flight["load"]["id"]] = {"at": facts.player.position, "hooked": true, "sinking": false,
				"hang": LaneMap.point(flight["load"].get("hang", [2.2, -1.1, -0.6])), "scale": float(flight["load"].get("scale", 1.0))}
	if flight.has("load") or flight["steps"].any(func(one: Dictionary) -> bool: return one["piece"] in ["hook", "chase", "stoke"]):
		var loads := FlightLoads.new()
		loads.facts = facts
		_world.add_child.call_deferred(loads)
		tree_exiting.connect(loads.queue_free)
	_lines = flight.get("lines", []) + COMMON.filter(func(line: Dictionary) -> bool: return Words.has(line["say"]))
	for line: Dictionary in _lines:
		_musts.append(_must(line))
	# A fall leaves a checkpoint for the very next start of the same flight, and only for that one.
	if _kept.get("fell_at", -INF) + (Rules.num("sky.restart_time") + 0.5) * Engine.physics_ticks_per_second > Engine.get_physics_frames() \
			and _kept.get("flight", "") == Game.flight:
		_resume = _kept
		_resume.erase("fell_at")
		_spent = _resume.get("spent", 0.0)
	_kept = {}
	if str(flight.get("crossbow", "")) == "whistle":
		_waits_for_whistle = not _resume.get("whistled", false)
		flight["crossbow"] = not _waits_for_whistle
	Events.attack_warned.connect(_on_warned)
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
	facts.player.set(&"weight", StringName(flight["load"]["weight"]) if flight.has("load") else (&"light" if facts.loads.values().any(func(load: Dictionary) -> bool: return load["hooked"] and not load.get("stowed", false)) else &""))
	_watch_race()
	_leave_lesson()
	_tell_sun()
	_watch_way(delta)
	_tell_of_whistle()
	_tell_down(delta)
	if _learnt > 0.0:
		_learnt -= delta
		if _learnt <= 0.0:
			_step_done()
	elif piece != null:
		var how := piece.tick(delta)
		if not piece.checkpoint.is_empty():
			_keep(piece.checkpoint)
			piece.checkpoint = {}
		match how:
			FlightPiece.DONE when not lesson.is_empty():
				_learnt = LEARNT
			FlightPiece.DONE:
				_step_done()
			FlightPiece.FAILED:
				var spilt := facts.spilt + 1
				back_to_checkpoint()
				facts.back_at = -INF
				facts.spilt = spilt
				facts.spilt_at = facts.seconds
	_show_lesson()
	for failed: Dictionary in flight.get("failed", []):
		if facts.is_true(failed["when"]):
			if failed.get("then", "checkpoint") == "end":
				Game.finish_flight(false)
				return
			back_to_checkpoint()
			if failed.has("say") and Words.has(failed["say"]):
				_voice_free = 0.0
				_say(failed["say"], failed)
	_speak()
	if _hint_at == INF and piece != null and piece.step.has("hint_when") and facts.step not in _hinted and facts.is_true(piece.step["hint_when"]):
		_hint_at = facts.seconds
	# "Come up from below" helps nobody who is above.
	if facts.seconds >= _hint_at and not (_is_above() and _down_told):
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
	# What belongs to steps before the last one has been said, and what follows from it.
	for line: Dictionary in _lines:
		var when: Dictionary = line["when"] if line["when"] is Dictionary else {}
		var old: Array = facts.done.slice(0, -1)
		if line.has("say") and (when.get("done", "") in old or when.get("step", "") in facts.done or facts.said.has(when.get("after", ""))) and not when.has("landed"):
			facts.said[line["say"]] = 0.0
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


## The puffs of warm air as they come at the start, and then with every new beat from the steps before `number`.
func _beat_puffs(number: int) -> void:
	for map: Variant in [facts.map, _world.sky.get(&"map")]:
		if map is LaneMap:
			map.begin_puffs()
	for i in number:
		_change_beat(flight["steps"][i])


## "beat": {"kettle": 8} in a step: from now on that air blows every 8 seconds. One clock serves all maps.
func _change_beat(now: Dictionary) -> void:
	for id: String in now.get("beat", {}):
		facts.map.puff(id).beat(float(now["beat"][id]), Game.seconds())


# Steps

func _begin() -> void:
	_turn_air()
	_beat_puffs(0)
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
	_learnt = 0.0
	_highest = -INF
	_up_for = 0.0
	_down_told_at = -INF
	_down_told = false
	lesson = {}
	facts.learning = false
	facts.in_step = 0.0
	facts.bout.in_step = 0
	piece = null
	_show_crown()
	if step >= flight["steps"].size():
		facts.step = ""
		return
	var now: Dictionary = flight["steps"][step]
	facts.step = now["id"]
	_bring_kites(facts.step)
	_change_others(now.get("others", {}))
	_change_beat(now)
	_show_hour()
	if now.has("music"):
		_play_music(now["music"])
	_be_still(now.get("still", false))
	if now.has("great_bell"):
		_strike_great_bell(LaneMap.point(now["great_bell"]))
	if now.has("sound"):
		_play_sound(now["sound"])
	if now.has("rings"):
		facts.bells.ring_alone(now["rings"])
	piece = FlightPiece.make(now, facts)
	facts.learning = now["piece"] == "learn"
	if facts.learning:
		lesson = {"move": now["move"], "goal": now["goal"], "hint": now["hint"], "share": 0.0}
	if now.has("checkpoint") or step == 0:
		_keep(now.get("checkpoint", flight.get("start", {})))
	if now.has("goal"):
		Events.goal_changed.emit(now["goal"])
	if now.has("hint") and not now.has("hint_when") and lesson.is_empty():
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


## "great_bell": [x, y, z] in a step: the steam hammer strikes it once, and the whole cloud lights from there.
## By name, as the music, so that flights also load without sound/ and look/.
func _strike_great_bell(place: Vector3) -> void:
	for call: Array in [["res://sound/sound.gd", &"ring", ["bell_great", place]], ["res://look/effects/effects.gd", &"great_bell", [place]]]:
		if ResourceLoader.exists(call[0]):
			(load(call[0]) as GDScript).callv(call[1], call[2])


## "sound": one sound as the step begins, by its name in sound/mix.json. By name, as the music.
func _play_sound(cue: String) -> void:
	var part := _world.get_parent().get_node_or_null(^"Sound") if _world.is_inside_tree() else null
	if part != null and part.has_method(&"play"):
		part.call(&"play", cue)


## "still": true in a step: no wind as long as the kite stands on a deck, and no words on the screen. By name, as the music.
func _be_still(on: bool) -> void:
	var part := _world.get_parent().get_node_or_null(^"Sound") if _world.is_inside_tree() else null
	if part != null and part.has_method(&"still"):
		part.call(&"still", on)
	if on:
		Events.goal_changed.emit("")


## "button" is an input action, or "steer". The display shows the right key or gamepad button before the
## words and leaves both until the player has done it.
func _show_hint(now: Dictionary) -> void:
	Events.goal_changed.emit("[%s] %s" % [now["button"], Words.text(now["hint"])] if now.has("button") else str(now["hint"]))


func _show_lesson() -> void:
	if lesson.is_empty():
		return
	var own := piece.step
	lesson["share"] = piece.get(&"share")
	# Well before "failed" puts back whoever only climbs, the sign says what to do about it.
	var high: String = own.get("too_high", "")
	var too_high := Words.has(high) and facts.height(facts.player) > float(own["high"])
	lesson["goal"] = high if too_high else str(own["goal"])
	lesson["hint"] = own["high_hint"] if too_high else own["hint"]
	lesson["move"] = "dive" if too_high else own["move"]
	if lesson["move"] == "climb":
		lesson["gained"] = piece.get(&"gained")
	else:
		lesson.erase("gained")


func _step_done() -> void:
	facts.done.append(facts.step)
	_turn_air()
	Events.gate_passed.emit(facts.player, step)
	_take(step + 1)


func _finish() -> void:
	if is_inf(_over_at):
		_over_at = facts.seconds + float(flight.get("linger", 2.0))
	# Everybody may finish what they are saying, within reason.
	if facts.seconds >= _over_at and (flight.get("cuts_words", false) or facts.seconds >= _voice_free + 0.6 or facts.seconds >= _over_at + 9.0):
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
			"index": facts.pilots[id].get(&"index"), "hull": _hull_of(id),
		}
		_kept["kites"][id].merge(place.get("kites", {}).get(id, {}), true)
	if place.get("line", false):
		_keep_line(place)
	_kept["fought"] = facts.bout.over > 0
	_kept["whistled"] = not _waits_for_whistle


## "line": true in a checkpoint: everybody on the flight's "roll" begins there behind the player, one after the other.
func _keep_line(place: Dictionary) -> void:
	var at := LaneMap.point(place["position"])
	var back := Vector3.BACK.rotated(Vector3.UP, -deg_to_rad(place.get("yaw", 0.0)))
	for i in facts.roll.size():
		var spot := at + back * 16.0 * (i + 1) + back.cross(Vector3.UP) * (8.0 if i % 2 == 0 else -8.0) + Vector3.DOWN * 0.6 * (i + 1)
		if _kept["kites"].has(facts.roll[i]) and facts.roll[i] not in facts.landed:
			_kept["kites"][facts.roll[i]].merge({"position": [spot.x, spot.y, spot.z], "yaw": place.get("yaw", 0.0), "pitch": 0.0, "speed": place.get("speed", 30.0)}, true)


## Nobody says a thing twice because the player fell. What he had no time to read is said again.
func _keep_said() -> void:
	var before: Dictionary = _kept["facts"]
	for key: String in facts.said:
		if facts.said[key] <= facts.seconds and not before["said"].has(key):
			before["said"][key] = before["seconds"]
	before["been"] = facts.been.duplicate()
	_kept["fought"] = _kept["fought"] or facts.bout.over > 0
	_keep_landed()


## Who has landed has landed: a race is not flown again because the player was put back.
func _keep_landed() -> void:
	for id: String in facts.landed:
		if id == FlightFacts.PLAYER or id in _kept["facts"]["landed"] or not facts.is_here(id):
			continue
		_kept["facts"]["landed"].append(id)
		var kite: Node3D = facts.kites[id]
		var ahead := Steering.heading(kite)
		# He touches down once more, a little behind, and rolls out to where he stands.
		var at := kite.position - Vector3(ahead.x, 0.0, ahead.z).normalized() * 16.0 + Vector3.UP * 0.5
		_kept["kites"][id].merge({"position": [at.x, at.y, at.z], "yaw": rad_to_deg(atan2(ahead.x, -ahead.z)), "pitch": -3.0, "speed": 17.0,
				"index": (facts.pilots[id].get(&"path") as Array).size() if facts.pilots[id].get(&"path") is Array else null}, true)


## He sets his own hull only in his first tick, so somebody who has just come has none yet.
func _hull_of(id: String) -> float:
	var own: Variant = facts.pilots[id].get(&"start_hull")
	return float(own) if own != null and not facts.bout.hulls.has(id) and id not in facts.bout.fallen else facts.bout.hull(id)


func _restore(kept: Dictionary) -> void:
	facts.recall(kept["facts"])
	facts.back_at = facts.seconds
	_groups.assign(kept["groups"])
	_times = kept["times"]
	facts.said_times = _times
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
	_beat_puffs(kept["step"])
	for id: String in kept["kites"]:
		# Who had fallen by then stays down. Brought back, he would fight on without a hull, and nobody could stop him.
		if kept["kites"][id]["hull"] <= 0.0:
			_send_away(id)
			if id not in facts.bout.fallen:
				facts.bout.fallen.append(id)
			continue
		_world.put(facts.kites[id], kept["kites"][id])
		if kept["kites"][id]["index"] != null:
			facts.pilots[id].set(&"index", kept["kites"][id]["index"])
		# Put back without a fall, the bout still knows what happened since.
		facts.bout.hulls.erase(id)
		if kept["kites"][id]["hull"] > 0.0:
			facts.bout.fallen.erase(id)
		if &"start_hull" in facts.pilots[id]:
			facts.pilots[id].set(&"start_hull", kept["kites"][id]["hull"])
			facts.bout.hulls[id] = kept["kites"][id]["hull"]
			# He shows how it goes only once.
			if kept["fought"]:
				facts.pilots[id].set(&"introduces_himself", false)
	# A new try begins with watchers who know nothing.
	for id: String in facts.pilots:
		if facts.pilots[id] is Patrol:
			facts.pilots[id].set(&"sees", 0.0)
			facts.pilots[id].set(&"state", Patrol.FLYING)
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
		facts.moved_at = facts.seconds # also before: a piece asks while it begins again
		back_to_checkpoint()
		facts.moved_at = facts.seconds


func _watch_way(delta: float) -> void:
	var astray := false
	var high: bool = piece != null and piece.has_method(&"is_high") and piece.call(&"is_high")
	if piece != null and piece.leads() and not "landed" in facts.player.call(&"flags") and facts.seconds - facts.lifted_at > 2.0 and not facts.over_warm_air():
		var to := piece.target() - facts.player.position
		var ahead := Steering.heading(facts.player)
		var off := absf(rad_to_deg(Vector2(ahead.x, ahead.z).angle_to(Vector2(to.x, to.z))))
		astray = off > (ASTRAY if _off_way == 0.0 else (ASTRAY_HIGH if high else ASTRAY_BACK))
		# Off to the race instead of the lesson is a way too: soon "race_from" makes it the right one.
		if astray and not lesson.is_empty() and _may_race():
			var home := facts.map.place(flight["race_to"]) - facts.player.position
			astray = absf(rad_to_deg(Vector2(ahead.x, ahead.z).angle_to(Vector2(home.x, home.z)))) > ASTRAY_BACK
	_off_way = _off_way + delta if astray else 0.0
	# High enough already: the arrow leads to the seeds, and nobody says "wrong way".
	facts.astray = 0.0 if high else _off_way
	way = piece.target() if _off_way >= ASTRAY_SECONDS else Vector3.INF


## As in flight 1, golden seeds are where to go: in the step's own column, from its line to the column's top.
func _show_crown() -> void:
	if is_instance_valid(_crown):
		_crown.queue_free()
	_crown = null
	if step >= flight["steps"].size() or not flight["steps"][step].has("seeds") or not ResourceLoader.exists(SEEDS):
		return
	var now: Dictionary = flight["steps"][step]
	var air := facts.map.air_called(now["place"])
	var line := float(flight.get("sea_level", 0.0)) + float(now["to"])
	_crown = (load(SEEDS) as GDScript).call(&"column", Vector3(air["at"][0], line, air["at"][1]), LaneMap.warm_radius(air), float(air["top"]) - line, LaneMap.lift(air), int(now["seeds"]))
	_world.add_child.call_deferred(_crown)


## A step that leads down, for somebody who does not know how: {"stays_up": {"say": key, "after": 20, "again": 30}}.
## With "above": only while he is so many metres higher than the goal.
func _tell_down(delta: float) -> void:
	if piece == null or not piece.step.has("stays_up"):
		return
	var asks: Dictionary = piece.step["stays_up"]
	var at := facts.player.position.y
	if asks.has("above") and not _is_above():
		_up_for = 0.0
	_highest = maxf(_highest, at)
	_up_for += delta
	if at < _highest - 3.0:
		_highest = at
		_up_for = 0.0
		if _down_told and facts.seconds - _down_told_at >= GOAL_SECONDS:
			_down_told = false
			Events.goal_changed.emit(piece.step["goal"])
	elif _up_for >= float(asks["after"]) and facts.seconds - _down_told_at >= float(asks["again"]) \
			and facts.seconds >= _voice_free and facts.spilling <= 0.0 and Words.has(asks["say"]):
		_down_told_at = facts.seconds
		_down_told = true
		Events.goal_changed.emit(asks["say"])


## Higher above the goal than "stays_up" allows.
func _is_above() -> bool:
	var asks: Dictionary = piece.step.get("stays_up", {}) if piece != null else {}
	return asks.has("above") and facts.player.position.y >= piece.target().y + float(asks["above"])


# The first whistle

func _on_warned(_rival: Node3D, target: Node3D) -> void:
	if not _waits_for_whistle or not is_inside_tree() or target != facts.player:
		return
	_waits_for_whistle = false
	flight["crossbow"] = true
	_kept["whistled"] = true


func _tell_of_whistle() -> void:
	if _waits_for_whistle and Input.is_action_just_pressed(&"fire") and facts.seconds - _told_at > 5.0 and Words.has("a1_f3_hint_wait"):
		_told_at = facts.seconds
		Events.goal_changed.emit("a1_f3_hint_wait")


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
## By step: nobody who has fallen. By name: whoever is asked for.
func _bring_kites(step_or_name: String) -> void:
	for kite: Dictionary in flight.get("kites", []):
		if kite["id"] in facts.bout.fallen and step_or_name != kite["id"]:
			continue
		if step_or_name in [kite.get("from", ""), kite["id"]] and not facts.kites.has(kite["id"]):
			_add_kite(kite)


## What the others do from this step on: {"barnaby": {"path": [...]}} is a new way for a racer,
## {"barnaby": {"pilot": "lost", ...}} another pilot in the same kite, {"raider": {"leaves": true}} sends him home.
## {"raider": {"habit": "guards", "place": [x, y, z]}} gives the same pilot a habit.
func _change_others(others: Dictionary) -> void:
	for id: String in others:
		var data: Dictionary = others[id]
		var kite: Node3D = facts.kites.get(id)
		if not is_instance_valid(kite):
			continue
		if data.has("habit") and not data.has("pilot"):
			# The same pilot, with his hull and all he knows, but from now on he guards a place, or waits for a bell.
			facts.pilots[id].set(&"habit", StringName(data["habit"]))
			facts.pilots[id].set(&"place", LaneMap.point(data["place"]))
			continue
		if data.get("leaves", false):
			_send_away(id)
			continue
		if facts.pilots.get(id) is Patrol and not data.has("pilot"):
			# The same patrol goes on with another way or another look. What he has noticed so far stays, and on
			# the same round he does not turn back to its first point.
			var same: bool = data.has("path") and facts.pilots[id].path == data["path"].map(LaneMap.point)
			var news := data.duplicate()
			if same:
				news.erase("path")
			facts.pilots[id].call(&"setup", news)
			continue
		var pilot := _make_pilot(data)
		if pilot != null:
			facts.pilots[id] = pilot
			kite.set(&"pilot", pilot)
			if pilot is Node:
				kite.add_child(pilot)


func _send_away(id: String) -> void:
	var kite: Variant = facts.kites.get(id)
	facts.kites.erase(id)
	facts.pilots.erase(id)
	if is_instance_valid(kite):
		_world.remove_kite(kite)


func _add_kite(data: Dictionary) -> void:
	var pilot := _make_pilot(data)
	if pilot != null:
		facts.pilots[data["id"]] = pilot
		facts.kites[data["id"]] = _world.add_kite(StringName(data["id"]), pilot, data.get("start", {}))
		# A small lamp under the kite, drawn by effects, whoever flies it.
		if data.get("light", false) or _has_lamp(data):
			facts.kites[data["id"]].set_meta(&"light", true)


## "lamp": a door on Doorstep. If the player brought its answer home, this kite carries a lamp and holds the wake longer.
func _has_lamp(data: Dictionary) -> bool:
	return data.has("lamp") and data["lamp"] in Game.progress["flags"].get("post_answered", [])


func _make_pilot(data: Dictionary) -> Object:
	if _has_lamp(data):
		data = data.merged({"reach": Rules.num("lead.answered_reach")}, true)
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
		if facts.pilots[id] is Racer and flight.has("race_to"):
			var goal := facts.map.place(flight["race_to"])
			(facts.pilots[id] as Racer).lead = facts.player.position.distance_to(goal) - facts.kites[id].position.distance_to(goal)


## "race_from": {"within": metres to `race_to`, "below": height, "step": id}: whoever flies on without the lesson has
## begun the race. Nothing may wait for something that nobody does. Higher up is somebody who only holds the nose up:
## he still needs to be told how to come down.
func _leave_lesson() -> void:
	if lesson.is_empty() or not _may_race() or facts.player.position.distance_to(facts.map.place(flight["race_to"])) > float(flight["race_from"]["within"]):
		return
	for i in flight["steps"].size():
		if flight["steps"][i]["id"] == flight["race_from"]["step"]:
			_take(i)
			return


func _may_race() -> bool:
	return flight.has("race_from") and facts.height(facts.player) < float(flight["race_from"]["below"])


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
	facts.said_times = _times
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
