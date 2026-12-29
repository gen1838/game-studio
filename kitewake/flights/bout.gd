class_name FlightBout
extends RefCounted
## What has happened between the player and his rivals, for the conditions of lines and hints.
## It only listens to Events. A new start or a checkpoint begins with a new one.

const NOTHING := ""
## How the player met the last attack. LATE: he slipped after the whistle, but was hit. EARLY: he slipped
## just before it, and was hit. STAYED: he was hit and did not slip.
const CLEAN := "clean"
const EARLY := "early"
const LATE := "late"
const STAYED := "stayed"
## Slips this many seconds before a whistle were meant for it.
const EARLY_BY := 2.0

var player: Node3D = null
## Pennants raised at the player, and how many of those attacks are over.
var attacks := 0
var over := 0
## The same since the step began. The runner sets it back.
var in_step := 0
var under_way := false
var answer := NOTHING
var answered_at := -INF
var stalled_at := -INF
var hurt_at := -INF
var dodged_at := -INF
## The player's hits on each rival, and what is left of their hulls, 0 to 1.
var struck: Dictionary[String, int] = {}
var hulls: Dictionary[String, float] = {}
var fallen: Array[String] = []
## Those of them whose last hit was not the player's.
var by_friend: Array[String] = []
## True while the hull loses to a bolt: that is no knock on rock.
var by_bolt := false

var _seconds := 0.0
var _warned_at := -INF
var _slipped_at := -INF
var _hits := 0


func _init(of_player: Node3D) -> void:
	player = of_player
	Events.attack_warned.connect(_on_warned)
	Events.attack_ended.connect(_on_ended)
	Events.attack_dodged.connect(_on_dodged)
	Events.kite_slipped.connect(_on_slipped)
	Events.kite_stalled.connect(_on_stalled)
	Events.bolt_hit.connect(_on_bolt_hit)
	Events.hull_changed.connect(_on_hull_changed)
	Events.kite_fell.connect(_on_fell)


func update(delta: float) -> void:
	_seconds += delta


func answered(how: String) -> bool:
	return answer == how and _seconds - answered_at <= 2.5


func stalled_within(seconds: float) -> bool:
	return _seconds - stalled_at <= seconds


func hurt_within(seconds: float) -> bool:
	return _seconds - hurt_at <= seconds


func hull(id: String) -> float:
	return 0.0 if id in fallen else hulls.get(id, 1.0)


func _on_warned(_kite: Node3D, target: Node3D) -> void:
	if target != player:
		return
	attacks += 1
	in_step += 1
	under_way = true
	_warned_at = _seconds
	_hits = 0


func _on_ended(_kite: Node3D) -> void:
	if not under_way:
		return
	under_way = false
	over += 1
	answer = NOTHING
	if _hits > int(Rules.num("dodge.clean_dodge_max_hits")):
		answer = LATE if _slipped_at >= _warned_at else (EARLY if _slipped_at > _warned_at - EARLY_BY else STAYED)
	answered_at = _seconds


## Comes right after attack_ended.
func _on_dodged(target: Node3D, _by: Node3D) -> void:
	if target == player:
		answer = CLEAN
		answered_at = _seconds
		dodged_at = _seconds


func _on_slipped(kite: Node3D, _direction: Vector2) -> void:
	if kite == player:
		_slipped_at = _seconds


func _on_stalled(kite: Node3D) -> void:
	if kite == player:
		stalled_at = _seconds


func _on_bolt_hit(kite: Node3D, by: Node3D, _damage: float, _position: Vector3) -> void:
	if kite == player:
		_hits += 1
		hurt_at = _seconds
		by_bolt = true
		return
	by_friend.erase(str(kite.name))
	if by == player:
		struck[str(kite.name)] = struck.get(str(kite.name), 0) + 1
	else:
		by_friend.append(str(kite.name))


func _on_hull_changed(kite: Node3D, hull_left: float) -> void:
	var pilot: Object = kite.get(&"pilot")
	if kite == player or pilot == null:
		return
	# A rival brings his own hull. Everybody else has one like the player's.
	var full: float = pilot.call(&"number", &"hull") if pilot.has_method(&"number") else Rules.num("player_kite.hull")
	hulls[str(kite.name)] = hull_left / full


func _on_fell(kite: Node3D, _reason: String) -> void:
	if kite != player:
		fallen.append(str(kite.name))
