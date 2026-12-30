class_name Racer
extends RefCounted
## A pilot who flies a path from the flight's file, through KiteInput like everybody else. Nothing about
## his kite is better than yours. To keep a race close he can only wait: far ahead, he loafs with his
## wings a little open or takes another turn in the warm air, for a limited time. Behind, he gets no help.
##
## A path entry is one of: {"fly": [x, y, z], "within": m}, {"circle": "column", "to": height},
## {"land": "island.deck", "side": m to the right of its middle}. "name" lets a line refer to it, "under"
## is a speed he stays below there. "with_low": he leaves this point out if the player is higher than that. To show somebody how it goes: {"level": seconds}, {"dive": metres},
## {"climb": metres}, from wherever he is, and {"circle": "column", "with": true}: round and round, a little
## higher than the player, until he gets another path. A circle may go on
## "until" a step of the flight is under way. None of these is a race, so he does not loaf in them.

## Metres of lead at which he begins to loaf, and at which he loafs fully.
const EASY := Vector2(45.0, 130.0)
## Further ahead than this he climbs slowly instead, up to this height, so that he stays in sight.
const FAR := 140.0
const SLOWLY_TO := 320.0

var path: Array = []
var index := 0
var waited := 0.0
## Seconds of waiting he has in him.
var patience := 40.0
## "ahead": so many metres more than usual he likes to be in front.
var ahead := 0.0
## "waits": further ahead than so many metres he circles where he is. "loop": after the last point the first again.
var waits := INF
var loop := false
## Metres he is ahead of the player, or behind when negative. The runner tells him what he could see.
var lead := 0.0
## 1 circles as tightly as he means to. The checks' beginner has less.
var skill := 1.0
## For Kite: bolts leave him this much hull. A racer cannot be shot down; the flight's file says when he sinks.
var hull_floor := 10.0

var _map: LaneMap
var _decks: Dictionary = {}
var _final := false
var _circles := Vector3.INF
## Where the present entry of the path began: its number, height and seconds since.
var _since := -1
var _from := 0.0
var _seconds := 0.0


func _init(data: Dictionary, map: LaneMap) -> void:
	path = data.get("path", [])
	patience = data.get("patience", patience)
	ahead = data.get("ahead", ahead)
	waits = data.get("waits", waits)
	loop = data.get("loop", loop)
	_map = map
	_decks = map.decks()


func think(kite: Node3D, delta: float) -> KiteInput:
	return Steering.ask(kite, plan(kite, delta))


## What he wants: x turn, y nose in degrees, z wings spread.
func plan(kite: Node3D, delta: float) -> Vector3:
	var under: float = path[index].get("under", INF) if index < path.size() and path[index] is Dictionary else INF
	var wish := _plan(kite, delta)
	if float(kite.get(&"speed")) > under - 3.0:
		wish.z = maxf(wish.z, 0.6)
		wish.y = maxf(wish.y, -12.0)
	return wish


func _plan(kite: Node3D, delta: float) -> Vector3:
	if loop and index >= path.size():
		index = 0
	if lead > waits * (0.7 if _circles.is_finite() else 1.0):
		if not _circles.is_finite():
			# Over the point he is making for, if it is near, else beside him.
			_circles = kite.position + Steering.heading(kite) * 45.0
		return Steering.circle(kite, _circles, 40.0, skill)
	_circles = Vector3.INF
	if index >= path.size() or "landed" in kite.call(&"flags"):
		return Vector3(0.0, 0.0, 1.0)
	if path[index].has("with_low") and Game.world.player.position.y > float(path[index]["with_low"]):
		index += 1
		return Vector3.ZERO
	if _since != index:
		_since = index
		_from = kite.position.y
		_seconds = 0.0
	_seconds += delta
	if path[index].has("level") or path[index].has("dive") or path[index].has("climb") or path[index].has("with"):
		return _show(kite, path[index])
	var loaf := clampf(inverse_lerp(EASY.x, EASY.y, lead - ahead), 0.0, 1.0) if waited < patience else 0.0
	waited += loaf * delta
	var now: Dictionary = path[index]
	var wish := Vector3.ZERO
	if now.has("fly"):
		var at := LaneMap.point(now["fly"])
		wish = Steering.toward(kite, at)
		var away := kite.position.distance_to(at)
		var near: float = now.get("within", 45.0)
		# Missing a point by a little is no reason to turn round.
		if away < near or (away < near * 4.0 and (at - kite.position).dot(Steering.heading(kite)) < 0.0):
			index += 1
		_final = false
	elif now.has("circle"):
		wish = Steering.circle(kite, _map.place(now["circle"]), 40.0, skill)
		if kite.position.y > now["to"] and loaf < 0.5 and _may_leave(now):
			index += 1
	else:
		return _land(kite, _decks[now["land"]], now.get("side", 0.0), loaf)
	if lead - ahead > FAR and loaf > 0.0 and now.has("fly") and kite.position.y < SLOWLY_TO:
		# Nose up, about 20 m/s: the pace of somebody who does not know how to dive yet.
		wish.y = 25.0
	elif float(kite.get(&"speed")) > 24.0:
		wish.z = maxf(wish.z, loaf * 0.6)
	return wish


## "until": a step. He goes on circling until it is under way.
static func _may_leave(now: Dictionary) -> bool:
	return not now.has("until") or Game.world.runner.get(&"facts").step == now["until"]


func _show(kite: Node3D, now: Dictionary) -> Vector3:
	var speed: float = kite.get(&"speed")
	if now.has("level"):
		index += int(_seconds >= now["level"])
		return Vector3.ZERO
	if now.has("dive"):
		index += int(_from - kite.position.y >= now["dive"])
		return Vector3(0.0, -38.0, 0.0)
	if now.has("climb"):
		# Slow already: then he has shown what he could.
		index += int(kite.position.y - _from >= now["climb"] or (_seconds > 1.0 and speed < 22.0))
		return Vector3(0.0, 32.0 if speed > 24.0 else 5.0, 0.0)
	if now.has("until") and _may_leave(now):
		index += 1
	var wish := Steering.circle(kite, _map.place(now["circle"]), 45.0, skill)
	if now.has("until"):
		return wish
	var over := kite.position.y - (Game.world.player.position.y + 14.0 if Game.world != null else kite.position.y)
	if over > 0.0 and kite.position.y > 130.0:
		wish.y = minf(wish.y, 0.0)
		wish.z = clampf(over / 12.0, 0.0, 0.8) if speed > 19.0 else 0.0
	return wish


func _land(kite: Node3D, deck: Dictionary, side: float, loaf: float) -> Vector3:
	if not _final and Steering.lined_up(kite, deck):
		_final = true
	elif _final and (deck["at"] - kite.position).dot(deck["way"]) < -deck["length"] * 0.5:
		_final = false
	if _final:
		return Steering.land(kite, deck, side)
	var wish := Steering.toward(kite, Steering.gate(deck))
	if float(kite.get(&"speed")) > 24.0:
		wish.z = loaf * 0.6
	return wish
