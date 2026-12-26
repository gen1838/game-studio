class_name UiGentle
extends RefCounted
## Decides when "Gentle" is offered: after so many losses in the same fight, once for each flight, whatever
## the answer was. The flight's runner knows the step. Lost is lost, to a bolt, a rock or the sea.
## Which flights were asked is saved in Game.progress["settings"]["gentle_asked"]; the losses are not.

## True from the new start after such a loss until the offer is open.
var due := false

var _losses: Dictionary[String, int] = {}
var _earned := false


func _init() -> void:
	Events.kite_fell.connect(_on_fell)
	Events.flight_started.connect(_on_started)
	Events.phase_changed.connect(_on_phase)


## The offer stands on the screen. Leaving it in any way is an answer.
func offered() -> void:
	due = false
	Game.progress["settings"]["gentle_asked"] = _asked() + [Game.flight]
	Game.save()


func _on_started(_flight: String, _seed: int) -> void:
	due = _earned
	_earned = false


func _on_phase(_from: StringName, to: StringName) -> void:
	if to in [Game.HARBOUR, Game.TITLE]:
		due = false
		_earned = false


func _on_fell(kite: Node3D, reason: String) -> void:
	# In checks nobody is there to answer, and simulated pilots lose often.
	if not Game.pause_without_focus or Game.world == null or kite != Game.world.player:
		return
	var fight := _fight(reason)
	if fight.is_empty():
		return
	_losses[fight] = _losses.get(fight, 0) + 1
	_earned = _losses[fight] == int(Rules.num("difficulty.offer_after")) and Game.flight not in _asked() and not Options.on("gentle")


## The name of the fight under way: a rival's two halves are one. Outside of a "fight" step only a bolt
## makes it one. Empty if there is none.
func _fight(reason: String) -> String:
	var steps: Array = Game.world.flight.get("steps", [])
	var at: Variant = Game.world.runner.get(&"step") if Game.world.runner != null else null
	if not at is int or at < 0 or at >= steps.size():
		return ""
	var now: Dictionary = steps[at]
	if now.get("piece", "") == "fight":
		return "%s/%s" % [Game.flight, now.get("against", "")]
	return "%s/%s" % [Game.flight, now.get("id", at)] if reason == "bolt" else ""


func _asked() -> Array:
	var kept: Variant = Game.progress.get("settings", {}).get("gentle_asked", [])
	return kept if kept is Array else []
