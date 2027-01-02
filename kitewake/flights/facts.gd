class_name FlightFacts
extends RefCounted
## What has happened in this flight, and the answer to "is this condition true now?".
## Lines, steps and failures in a flight's file all use these conditions. Every field of one must hold:
##
##   at: seconds since the start            after: a line is said and read       wait: seconds more than that
##   unsaid: a line has not been said
##   near / within: closer to a place       passed / within: was that near, now moving away
##   in, left: inside a column or cloud, or fallen out of it      been_in, never_in: has been, or not
##   above, below: metres above the cloud   faster, slower: m/s
##   step: is under way                     done: is finished
##   kite / reached: a pilot got to that name in his path
##   landed: "player" or a kite's name      first_down: who landed first
##   not_done: is not finished yet
##   overshot, bumps, stalls, falls: at least so many missed landings, knocks on rock, stalls, falls
##   missed: a landing was missed in the last so many seconds
##   back: was put back at a checkpoint, after a fall or for getting lost, in the last so many seconds
##   spilling: at least this share of what you carry is spoilt, 0 to 1
##   spilt: all of it was, and you were put back, in the last so many seconds
##   no_lift: so many seconds of this step without warm air
##   astray: so many seconds flying away from the goal       moved: was put back for being far from everything, in the last so many
##   crept: at least so many seconds, outside warm air and lessons, slowly and with the nose up
##   slower_than: never went faster than so many m/s outside lessons
##   since: seconds since the step began     fell: the player falls now, "bolt", "rock" or "cloud_sea"
##   cloud: the player is inside cloud, or not
## With bells: heard_after, heard_within: an answer has just come, after at least, or at most, so many seconds
##   behind: that answer came from behind    rang_early: pressed again before it came, in the last so many seconds
##   no_ring: so many seconds without ringing   kite / answers: he has answered the player's bell so many times
##   wake: so many seconds in another kite's wake, in all      no_wake: not yet
## In a fight, `kite` names the rival:
##   attacks: pennants since the step began  attacks_over: attacks ended since the start      quiet: none under way
##   dodge: how he met the last one, "clean", "early", "late" or "stayed", for a moment after it
##   open, in_front, fallen: a rival's name  kite / struck: hits on him   kite / hull_below: share of his hull
##   felled_by_friend: that rival has fallen, and the last hit was not the player's
##   kite / higher, not_higher: he is at least, or at most, so many metres above the player
##   kite / trap: Fergus attacks somebody who went to his cracked bell, or not
##   kite_near: that `kite` is `within` metres of a place
##   close, far: metres to `kite`           state: his pilot is in that state, "with" or "lost"
##   sunny: a rival's name: he has to look into the sun to see the player
##   stalled: the player stalled in the last so many seconds
## While following somebody: glinted: his mirror gave its sign in the last so many seconds
##   kite / noticed: at least this share, 0 to 1, of being caught      close_call: nearly caught, so many seconds ago at most
##   flag: {"name": value} as the save file has it, such as the answer to a question between flights. In a list it must be among them
##   hurt: a bolt hit the player in the last so many seconds
##   flag: {"name": value} as the save file has it, such as the answer to a question between flights. In a list it must be among them
## With "cover": a rival's name, in the flight's file:
##   hidden: so many seconds with rock between him and the player
##   sheltered: a bolt of his flew past while the player was hidden, in the last so many seconds
## With "tune": note: the last one came "early", "late" or "right", just now
## With "doors": door: he stands at that one now      visited: he has been there      door_left: he still has to go there
##   door_heard: a second "after", for the talk at a door that must be over before its letter is read
## With crates to catch: hooked: that crate is on the line      sinking: one is about to be lost in the cloud
##   crate_near: metres to the nearest one still adrift          flinched: one has jerked away, so many seconds ago at most
##   let_go: the thief dropped a letter, in the last so many seconds      sent_on: one was missed, in the last so many
##   wrong_bells: at least so many wrong ones; right_bells: at most so many; wrong_now, guessed, rings: see pieces/choose.gd
##   in_white: so many seconds in cloud without a break     rang: the player rang in the last so many seconds
##   said_twice: that line was said at least twice
##   posted: the letter from that door was delivered
##   threw: how the last throw missed, "far" or "fast", for a moment after it
## With "listen": hears, lost_bell, covered: see pieces/listen.gd
## With several who follow: lost_count: exactly so many of them are lost now
## With a "roll", the names of all who follow: missing: at least so many of them are not with you
##   roll: the last ring's lamps came "dark" or "lit", in the last three seconds      fetches: he flies back to one
##   rang_twice: he has just rung again, at most so many seconds after the last time
##   found_him: the missing came to the ringer by themselves, in the last so many seconds
## With "stoke": ridden, missed_puffs: at least so many in a row      between_puffs: came in between two, so many seconds ago at most
##   carries: at least so many loads hang on his kite
## With "share": level: for so many seconds as high as the partner, and beside him      still: the bell has not swung for so many
##   ahead_by, behind_by: metres the player is before him, or after him      gust: one was seen coming in the last so many seconds
##   gusts: so many have come in this step or before      swings: at least this share of what the line bears, 0 to 1
## With "escort": stolen: so many thefts in this wave      robbed: anything was ever stolen      thieves_over: so many have left, with or without
##   driven_off: so many of them had nothing
## A list of conditions means: any one of them.

const PLAYER := "player"

var map: LaneMap
var decks: Dictionary = {}
var seconds := 0.0
var step := ""
var done: Array[String] = []
## Seconds at which a line will have been read.
var said: Dictionary[String, float] = {}
var landed: Array[String] = []
var overshot := 0
var missed_at := -INF
var back_at := -INF
var moved_at := -INF
var astray := 0.0
## Loads spoilt so far, the last one's moment, and how badly the present one has suffered.
var spilt := 0
var spilt_at := -INF
var spilling := 0.0
var bumps := 0
var crept := 0.0
var fastest := 0.0
## The step under way only teaches a movement.
var learning := false
## The fight, and seconds since the step began.
var bout: FlightBout = null
var bells: FlightBells = null
var in_step := 0.0
var lifted_at := -INF
var fell := ""
## Towards the sun.
var sun := Vector3.ZERO
var stalls := 0
var falls := 0
## Crates and other loads, by name: {"at": Vector3, "hooked": bool, "gone": bool, "sinking": bool}. The piece
## "hook" moves them, `loads.gd` shows them.
var loads: Dictionary = {}
## Letters delivered, by the list in the save file: {"post_sent": ["sten"]}.
var posted: Dictionary = {}
## How often each line was said. The runner keeps count.
var said_times: Dictionary = {}
## Who flies behind the player, in the order of the lamps on his mirror. A ring asks them all: `lit` are those who
## are there, and `rolled_at` is that moment. ui/ shows it.
var roll: Array = []
var lit: Array[String] = []
var rolled_at := -INF
var found_him_at := -INF
## Seconds between the player's last two rings.
var ring_gap := INF
var _rang_before := 0.0
var flinched_at := -INF
## With "tune": how the last note came, "early", "late" or "right". With "doors": where he stands, and where he has been.
var note := ""
var note_at := -INF
var door := ""
var visited: Array[String] = []
## Doors still to come.
var doors_left: Array[String] = []
## Following somebody: his mirror's last sign, and when the player was last nearly caught.
var glinted_at := -INF
var close_call_at := -INF
var let_go_at := -INF
var sent_on_at := -INF
## Two bells, one lies (the piece "choose"): wrong ones so far, answers heard in this step.
var wrong_bells := 0
var wrong_at := -INF
var guessed_at := -INF
## Listening for a small bell in cloud.
var heard_him_at := -INF
var covered := ""
var covered_at := -INF
var rings := 0
## Seconds without a break in cloud.
var in_white := 0.0
var threw := ""
var threw_at := -INF
## With "stoke": puffs ridden and missed in a row, and when he last came into the air between two.
var ridden := 0
var missed_puffs := 0
var between_at := -INF
## Seconds spent in another kite's wake.
var in_wake := 0.0
## Seconds spent in each column and cloud.
var time_in: Dictionary[String, float] = {}
## Columns and clouds he has been in, also before he was put back.
var been: Array[String] = []
var player: Node3D = null
## The other kites and their pilots, by name. A pilot with a path also has `path` and `index`.
var kites: Dictionary = {}
var pilots: Dictionary = {}

## Seconds with rock between the player and the kite that the flight calls "cover".
var hidden := 0.0
var sheltered_at := -INF

## With "escort": thefts in the wave under way, whether there ever was one, and thieves who have left.
var stolen := 0
var stolen_once := false
var stolen_in_all := 0
var thieves_over := 0

## With "share": what shared_bell.gd says about the bell between two kites.
var shared: Dictionary = {}

var _dodged_at := -INF
var _nearest: Dictionary[String, float] = {}
var _inside: Dictionary[String, bool] = {}
var _before_deck: Dictionary[String, bool] = {}
var _sea := 0.0


func _init(of_map: LaneMap) -> void:
	map = of_map
	decks = map.decks()
	_sea = map.flight.get("sea_level", 0.0)
	roll = map.flight.get("roll", [])


## Once a tick, before anything is asked.
func update(delta: float) -> void:
	seconds += delta
	in_step += delta
	if bout != null:
		bout.update(delta)
	if bells != null:
		bells.update(seconds, done)
	if bells != null and bells.rang_at != _rang_before:
		ring_gap = bells.rang_at - _rang_before if _rang_before > 0.0 else INF
		_rang_before = bells.rang_at
	if not roll.is_empty() and bells != null and bells.rang_at > rolled_at and bells.rang_at > 0.0:
		rolled_at = bells.rang_at
		lit.assign(roll.filter(func(id: String) -> bool: return not is_missing(id)))
	in_white = in_white + delta if Air.sample(player.position).cloud > 0.5 else 0.0
	if is_instance_valid(player.get(&"wake_of")):
		in_wake += delta
	for air: Dictionary in map.air():
		var id: String = air["id"]
		_inside[id] = map.touches(id, player.position)
		if _inside[id]:
			time_in[id] = time_in.get(id, 0.0) + delta
			if id not in been:
				been.append(id)
			if air["kind"] in ["warm", "puff"]:
				lifted_at = seconds
	if not learning:
		fastest = maxf(fastest, player.get(&"speed"))
	if not learning and seconds > lifted_at and not "landed" in player.call(&"flags") \
			and float(player.get(&"speed")) < 22.0 and Steering.heading(player).y > 0.04:
		crept += delta
	for id: String in _nearest:
		_nearest[id] = minf(_nearest[id], _flat(id))
	for id: String in decks:
		_watch_deck(id)
	if map.flight.has("cover") and bout != null:
		_watch_cover(map.flight["cover"], delta)


func is_true(when: Variant) -> bool:
	if when is Array:
		return when.any(is_true)
	for field: String in when:
		if not _holds(field, when[field], when):
			return false
	return true


func height(kite: Node3D) -> float:
	return kite.position.y - _sea


## A kite may join later, or have left.
func is_here(id: String) -> bool:
	return is_instance_valid(kites.get(id))


func is_missing(id: String) -> bool:
	return id not in landed and is_here(id) and pilots[id] is Follower and (pilots[id].state == Follower.LOST or pilots[id].waits_for_you())


func missing() -> Array:
	return roll.filter(is_missing)


func inside(id: String) -> bool:
	return _inside.get(id, false)


## In warm air, or still over the column that carried him up: its top is no reason to be anywhere else.
func over_warm_air() -> bool:
	if lifted_at == seconds:
		return true
	for air: Dictionary in map.air():
		if air["kind"] == "warm" and not air.get("off", false) and time_in.has(air["id"]) and _flat(air["id"]) < LaneMap.warm_radius(air) and player.position.y > float(air["top"]) - LaneMap.FADE:
			return true
	return false


## Everything a restart from a checkpoint must know.
func remember() -> Dictionary:
	return {"seconds": seconds, "done": done.duplicate(), "said": said.duplicate(), "landed": landed.duplicate(),
			"loads": loads.duplicate(true), "posted": posted.duplicate(true), "visited": visited.duplicate(), "overshot": overshot, "bumps": bumps, "stalls": stalls, "falls": falls, "in_wake": in_wake, "crept": crept, "fastest": fastest, "stolen_once": stolen_once, "stolen_in_all": stolen_in_all, "thieves_over": thieves_over, "time_in": time_in.duplicate(), "been": been.duplicate(), "wrong_bells": wrong_bells}


func recall(kept: Dictionary) -> void:
	for field: String in kept:
		set(field, kept[field].duplicate() if kept[field] is Array or kept[field] is Dictionary else kept[field])
	# The clock goes back: what happened after that moment has not happened.
	for field: StringName in [&"note_at", &"glinted_at", &"close_call_at", &"flinched_at", &"let_go_at", &"sent_on_at", &"wrong_at", &"guessed_at", &"threw_at", &"between_at", &"rolled_at", &"found_him_at", &"heard_him_at", &"covered_at"]:
		set(field, -INF)


## Fields a condition may have, for the check that finds slips of the pen.
static func known() -> Array[String]:
	return ["at", "after", "unsaid", "wait", "near", "within", "passed", "in", "left", "been_in", "never_in", "above", "below",
			"faster", "said_twice", "slower", "step", "done", "kite", "reached", "landed", "first_down", "overshot", "missed", "back", "spilling", "spilt", "bumps", "stalls",
			"since", "fell", "no_lift", "cloud", "heard_after", "heard_within", "behind", "rang_early", "no_ring", "answers", "wake", "no_wake", "falls", "not_done", "attacks", "attacks_over", "quiet", "dodge", "open", "in_front", "fallen", "felled_by_friend", "struck", "hull_below", "sunny", "close", "far", "state", "higher", "not_higher", "stalled", "hooked", "sinking", "crate_near", "flinched", "note", "threw", "posted", "astray", "moved", "crept", "slower_than", "kite_near", "glinted", "noticed", "close_call", "door", "visited", "door_left", "door_heard", "flag", "lost_count", "ridden", "missed_puffs", "between_puffs", "carries", "let_go", "sent_on", "wrong_bells", "right_bells", "wrong_now", "guessed", "rings", "in_white", "rang", "hurt", "hidden", "sheltered", "level", "still", "ahead_by", "behind_by", "gust", "gusts", "swings", "stolen", "robbed", "thieves_over", "driven_off", "trap", "missing", "roll", "fetches", "found_him", "rang_twice", "hears", "lost_bell", "covered"]


func _holds(field: String, value: Variant, when: Dictionary) -> bool:
	match field:
		"at":
			return seconds >= value
		"after":
			return said.has(value) and seconds >= said[value] + float(when.get("wait", 0.0))
		"said_twice":
			return said_times.get(value, 0) >= 2
		"unsaid":
			return not said.has(value)
		"near":
			return player.position.distance_to(map.place(value)) <= float(when.get("within", 60.0))
		"passed":
			_nearest[value] = minf(_nearest.get(value, INF), _flat(value))
			return _nearest[value] <= float(when.get("within", 200.0)) and _flat(value) > _nearest[value] + 40.0
		"in":
			return inside(value)
		"left":
			return time_in.get(value, 0.0) > 1.0 and not inside(value) and player.position.y < map.air_called(value)["top"] - LaneMap.FADE
		"been_in":
			return value in been
		"never_in":
			return value not in been
		"above":
			return height(player) >= value
		"below":
			return height(player) <= value
		"faster":
			return player.get(&"speed") > value
		"slower":
			return player.get(&"speed") < value
		"step":
			return step == value
		"done":
			return value in done
		"not_done":
			return value not in done
		"falls":
			return falls >= value
		"reached":
			return _reached(when.get("kite", ""), value)
		"landed":
			return value in landed
		"first_down":
			return not landed.is_empty() and landed[0] == value
		"overshot":
			return overshot >= value
		"missed":
			return seconds - missed_at <= value
		"back":
			return seconds - back_at <= value
		"spilling":
			return spilling >= value
		"spilt":
			return seconds - spilt_at <= value
		"bumps":
			return bumps >= value
		"stalls":
			return stalls >= value
		"since":
			return in_step >= value
		"no_lift":
			return minf(in_step, seconds - lifted_at) >= value
		"cloud":
			return (Air.sample(player.position).cloud > 0.5) == value
		"heard_after":
			return seconds - bells.heard_at < 2.0 and bells.took >= value
		"heard_within":
			return seconds - bells.heard_at < 2.0 and bells.took <= value
		"behind":
			return seconds - bells.heard_at < 2.0 and bells.behind == value
		"rang_early":
			return seconds - bells.early_at <= value
		"no_ring":
			return seconds - bells.rang_at >= value
		"answers":
			return bells.answers.get(when["kite"], 0) >= value
		"wake":
			return in_wake >= value
		"no_wake":
			return (in_wake == 0.0) == value
		"fell":
			return fell == value
		"attacks":
			return bout.in_step >= value
		"attacks_over":
			return bout.over >= value
		"quiet":
			return bout.under_way != value
		"dodge":
			return bout.answered(value)
		"open":
			return is_here(value) and kites[value].call(&"is_open")
		"in_front":
			return is_here(value) and rad_to_deg(Steering.heading(player).angle_to(kites[value].position - player.position)) < 45.0
		"felled_by_friend":
			return value in bout.fallen and value in bout.by_friend
		"fallen":
			return value in bout.fallen
		"struck":
			return bout.struck.get(when["kite"], 0) >= value
		"hull_below":
			return bout.hull(when["kite"]) < value
		"sunny":
			return is_here(value) and sun != Vector3.ZERO and rad_to_deg(sun.angle_to(player.position - kites[value].position)) < Rules.num("later.sun_angle")
		"close":
			return is_here(when["kite"]) and kites[when["kite"]].position.distance_to(player.position) <= value
		"far":
			return is_here(when["kite"]) and kites[when["kite"]].position.distance_to(player.position) >= value
		"state":
			return pilots.has(when["kite"]) and str(pilots[when["kite"]].get(&"state")) == value
		"higher":
			return is_here(when["kite"]) and kites[when["kite"]].position.y - player.position.y >= value
		"not_higher":
			return is_here(when["kite"]) and kites[when["kite"]].position.y - player.position.y <= value
		"hurt":
			return bout.hurt_within(value)
		"hidden":
			return hidden >= value
		"sheltered":
			return seconds - sheltered_at <= value
		"stalled":
			return bout.stalled_within(value)
		"hooked":
			return loads.get(value, {}).get("hooked", false)
		"sinking":
			return loads.values().any(func(load: Dictionary) -> bool: return load["sinking"]) == value
		"crate_near":
			return loads.values().any(func(load: Dictionary) -> bool: return not load["hooked"] and load["at"].distance_to(player.position) <= value)
		"astray":
			return astray >= value
		"slower_than":
			return fastest < value
		"crept":
			return crept >= value
		"moved":
			return seconds - moved_at <= value
		"posted":
			return posted.values().any(func(doors: Array) -> bool: return value in doors)
		"flinched":
			return seconds - flinched_at <= value
		"note":
			return note == value and seconds - note_at <= 1.0
		"door_heard":
			return said.has(value) and seconds >= said[value]
		"flag":
			return value.keys().all(func(id: String) -> bool:
				var kept: Variant = Game.progress["flags"].get(id, "")
				return value[id] in kept if kept is Array else str(kept) == str(value[id]))
		"door":
			return door == value
		"visited":
			return value in visited
		"door_left":
			return value in doors_left
		"kite_near":
			return is_here(when["kite"]) and kites[when["kite"]].position.distance_to(map.place(value)) <= float(when.get("within", 60.0))
		"glinted":
			return seconds - glinted_at <= value
		"noticed":
			return pilots.get(when["kite"]) is Patrol and pilots[when["kite"]].sees >= value
		"close_call":
			return seconds - close_call_at <= value
		"let_go":
			return seconds - let_go_at <= value
		"sent_on":
			return seconds - sent_on_at <= value
		"wrong_bells":
			return wrong_bells >= value
		"right_bells":
			return wrong_bells <= value
		"wrong_now":
			return seconds - wrong_at <= value
		"guessed":
			return seconds - guessed_at <= value
		"in_white":
			return in_white >= value
		"rang":
			return bells.rang_at > 0.0 and seconds - bells.rang_at <= value
		"rings":
			return rings >= value
		"hears":
			return seconds - heard_him_at <= value
		"lost_bell":
			return is_finite(heard_him_at) and seconds - heard_him_at >= value
		"covered":
			return covered == value and seconds - covered_at <= 1.0
		"threw":
			return threw == value and seconds - threw_at <= 1.0
		"ridden":
			return ridden >= value
		"missed_puffs":
			return missed_puffs >= value
		"between_puffs":
			return seconds - between_at <= value
		"carries":
			return loads.values().filter(func(load: Dictionary) -> bool: return load["hooked"]).size() >= value
		"lost_count":
			return pilots.values().filter(func(pilot: Object) -> bool: return pilot is Follower and pilot.state == Follower.LOST).size() == int(value)
		"level", "still":
			return shared.get(field, 0.0) >= value
		"ahead_by":
			return shared.get("ahead", 0.0) >= value
		"behind_by":
			return shared.get("ahead", 0.0) <= -value
		"gust":
			return seconds - shared.get("gust_at", -INF) <= value
		"gusts":
			return shared.get("gusts", 0) >= value
		"swings":
			return shared.get("strain", 0.0) >= value
		"stolen":
			return stolen >= value
		"robbed":
			return stolen_once == value
		"thieves_over":
			return thieves_over >= value
		"driven_off":
			return thieves_over - stolen_in_all >= value
		"trap":
			return is_here(when["kite"]) and pilots[when["kite"]].get(&"_trap") == value
		"missing":
			return missing().size() >= value
		"roll":
			return seconds - rolled_at <= 3.0 and value == ("lit" if lit.size() == roll.size() else "dark")
		"fetches":
			return value == missing().any(func(id: String) -> bool:
				var to: Vector3 = kites[id].position - player.position
				return to.length() < 350.0 and rad_to_deg(Steering.heading(player).angle_to(to)) < 40.0)
		"rang_twice":
			return ring_gap <= value and seconds - bells.rang_at <= 1.0
		"found_him":
			return seconds - found_him_at <= value
		"wait", "within", "kite":
			return true
	push_error("Flight: no condition is called \"%s\"" % field)
	return false


func _reached(kite: String, called: String) -> bool:
	var pilot: Object = pilots.get(kite)
	if pilot == null:
		return false
	var path: Array = pilot.get(&"path")
	for i in mini(pilot.get(&"index"), path.size()):
		if path[i].get("name", "") == called:
			return true
	return false


func _flat(id: String) -> float:
	var at := map.place(id)
	return Vector2(at.x - player.position.x, at.z - player.position.z).length()


func _watch_cover(from: String, delta: float) -> void:
	var covered := false
	if is_here(from) and from not in bout.fallen and player.is_inside_tree():
		var ray := PhysicsRayQueryParameters3D.create(kites[from].position, player.position, 1)
		covered = not player.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
	hidden = hidden + delta if covered else 0.0
	if bout.dodged_at != _dodged_at:
		_dodged_at = bout.dodged_at
		if covered:
			sheltered_at = seconds


## Counts a landing that was tried and missed: low over the deck's near end, then past its far end.
func _watch_deck(id: String) -> void:
	var deck: Dictionary = decks[id]
	var from: Vector3 = player.position - deck["at"]
	var along := from.dot(deck["way"])
	var lined: bool = absf(from.dot((deck["way"] as Vector3).cross(Vector3.UP))) < deck["width"] and from.y > -12.0 and from.y < 35.0
	if lined and along > -70.0 and along < 0.0 and Steering.heading(player).dot(deck["way"]) > 0.5:
		_before_deck[id] = true
	elif _before_deck.get(id, false) and along > deck["length"] * 0.5 + 12.0:
		_before_deck[id] = false
		if not "landed" in player.call(&"flags"):
			overshot += 1
			missed_at = seconds
