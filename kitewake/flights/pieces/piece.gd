class_name FlightPiece
extends RefCounted
## One thing the player does, made from a step of a flight's file. `tick` is called once a tick and says
## DONE, FAILED or, while it goes on, nothing. New pieces: add a file here and its name to `ALL`.
## Every step may also have "goal" and "hint" (keys of lines) and "checkpoint" (a place to begin again).

const DONE := &"done"
const FAILED := &"failed"

## Name in the file: its script, and the fields it needs. An empty script is a piece nobody has made yet.
const ALL := {
	"goto": {"script": "res://flights/pieces/goto.gd", "needs": ["place"]},
	"round": {"script": "res://flights/pieces/round.gd", "needs": ["place"]},
	"race": {"script": "res://flights/pieces/race.gd", "needs": ["against", "place"]},
	"learn": {"script": "res://flights/pieces/learn.gd", "needs": ["move", "place", "goal", "hint"]},
	"climb": {"script": "res://flights/pieces/climb.gd", "needs": ["to"]},
	"land": {"script": "res://flights/pieces/land.gd", "needs": ["on"]},
	"carry": {"script": "res://flights/pieces/carry.gd", "needs": ["place"]},
	"fight": {"script": "res://flights/pieces/fight.gd", "needs": ["against"]},
	"cover": {"script": "res://flights/pieces/cover.gd", "needs": ["against", "rocks"]},
	"until": {"script": "res://flights/pieces/until.gd", "needs": ["when"]},
	"ring": {"script": "res://flights/pieces/ring.gd", "needs": ["bell"]},
	"search": {"script": "res://flights/pieces/search.gd", "needs": ["kite"]},
	"lead": {"script": "res://flights/pieces/lead.gd", "needs": ["kite", "place"]},
	"post": {"script": "res://flights/pieces/post.gd", "needs": ["on", "to"]},
	"hook": {"script": "res://flights/pieces/hook.gd", "needs": ["crates"]},
	"escort": {"script": "res://flights/pieces/escort.gd", "needs": ["kite"]},
	"lid": {"script": "res://flights/pieces/lid.gd", "needs": ["kite", "part"]},
	"fetch": {"script": "res://flights/pieces/fetch.gd", "needs": ["kite"]},
	"share": {"script": "res://flights/pieces/share.gd", "needs": ["with", "place"]},
	"held_view": {"script": "res://flights/pieces/held_view.gd", "needs": ["camera", "at", "kites"]},
	"tune": {"script": "res://flights/pieces/tune.gd", "needs": ["bells"]},
	"choose": {"script": "res://flights/pieces/choose.gd", "needs": ["true", "false"]},
	"chase": {"script": "res://flights/pieces/chase.gd", "needs": ["thief", "letters"]},
	"listen": {"script": "res://flights/pieces/listen.gd", "needs": ["bell", "place"]},
	"follow": {"script": "res://flights/pieces/follow.gd", "needs": ["kite", "place"]},
	"stoke": {"script": "res://flights/pieces/stoke.gd", "needs": ["place", "air", "sack", "at"]},
	"doors": {"script": "res://flights/pieces/doors.gd", "needs": ["doors", "island"]},
	"gather": {"script": "res://flights/pieces/gather.gd", "needs": ["groups", "place"]},
	"ringer": {"script": "res://flights/pieces/ringer.gd", "needs": ["place"]},
	"all_home": {"script": "res://flights/pieces/all_home.gd", "needs": ["on", "from", "last"]},
	"bring": {"script": "res://flights/pieces/bring.gd", "needs": ["on", "all", "air"]},
}

## A piece may set a place to begin again in the middle of its step. The runner takes it and empties this.
var checkpoint: Dictionary = {}
var step: Dictionary = {}
var facts: FlightFacts = null


## A piece for a step, or null (and an error) when there is none of that name.
static func make(for_step: Dictionary, with_facts: FlightFacts) -> FlightPiece:
	var known: Dictionary = ALL.get(for_step.get("piece", ""), {})
	if known.get("script", "").is_empty():
		push_error("Flight: step \"%s\" wants the piece \"%s\", which does not exist yet" % [for_step.get("id", ""), for_step.get("piece", "")])
		return null
	var piece: FlightPiece = (load(known["script"]) as GDScript).new()
	piece.step = for_step
	piece.facts = with_facts
	piece.begin()
	return piece


func begin() -> void:
	pass


func tick(_delta: float) -> StringName:
	return &""


## Where the player should be heading, for scripted pilots and whoever wants to show it.
func target() -> Vector3:
	return facts.map.place(step["place"])


## Whether flying away from `target` means that the player has lost his way.
## Other pieces lead only with "leads": metres from the place inside which nothing points any more, and only
## until somebody attacks.
func leads() -> bool:
	if step.has("leads"):
		return facts.bout.in_step == 0 and away() > float(step["leads"])
	return step["piece"] in ["goto", "round", "race", "climb", "land", "carry", "post", "hook", "learn"] and (step["piece"] != "climb" or step.has("place"))


## The flight's "roll": everybody in his place behind the player, one after the other. Only at a new start or after
## he was put back: then nobody is missing.
func line_up() -> void:
	if facts.back_at < facts.seconds:
		return
	var before := FlightFacts.PLAYER
	for id: String in facts.roll:
		if not facts.is_here(id) or id in facts.landed:
			continue
		if not facts.pilots[id] is Follower:
			for kite: Dictionary in Game.world.flight["kites"]:
				if kite["id"] == id:
					Game.world.runner.call(&"_change_others", {id: kite})
		facts.pilots[id].behind = before
		facts.pilots[id].waits = false
		before = id


func player() -> Node3D:
	return facts.player


func away() -> float:
	return player().position.distance_to(target())
