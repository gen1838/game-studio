class_name Racer
extends RefCounted
## A pilot who flies a path from the flight's file, through KiteInput like everybody else. Nothing about
## his kite is better than yours. To keep a race close he can only wait: far ahead, he loafs with his
## wings a little open or takes another turn in the warm air, for a limited time. Behind, he gets no help.
##
## A path entry is one of: {"fly": [x, y, z], "within": m}, {"circle": "column", "to": height},
## {"land": "island.deck", "side": m to the right of its middle}. "name" lets a line refer to it, "under"
## is a speed he stays below there.

## Metres of lead at which he begins to loaf, and at which he loafs fully.
const EASY := Vector2(45.0, 130.0)

var path: Array = []
var index := 0
var waited := 0.0
## Seconds of waiting he has in him.
var patience := 40.0
## Metres he is ahead of the player, or behind when negative. The runner tells him what he could see.
var lead := 0.0
## 1 circles as tightly as he means to. The checks' beginner has less.
var skill := 1.0
## For Kite: bolts leave him this much hull. A racer cannot be shot down; the flight's file says when he sinks.
var hull_floor := 10.0

var _map: LaneMap
var _decks: Dictionary = {}
var _final := false


func _init(data: Dictionary, map: LaneMap) -> void:
	path = data.get("path", [])
	patience = data.get("patience", patience)
	_map = map
	_decks = map.decks()


func think(kite: Node3D, delta: float) -> KiteInput:
	return Steering.ask(kite, plan(kite, delta))


## What he wants: x turn, y nose in degrees, z wings spread.
func plan(kite: Node3D, delta: float) -> Vector3:
	var under: float = path[index].get("under", INF) if index < path.size() else INF
	var wish := _plan(kite, delta)
	if float(kite.get(&"speed")) > under - 3.0:
		wish.z = maxf(wish.z, 0.6)
		wish.y = maxf(wish.y, -12.0)
	return wish


func _plan(kite: Node3D, delta: float) -> Vector3:
	if index >= path.size() or "landed" in kite.call(&"flags"):
		return Vector3(0.0, 0.0, 1.0)
	var loaf := clampf(inverse_lerp(EASY.x, EASY.y, lead), 0.0, 1.0) if waited < patience else 0.0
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
		if kite.position.y > now["to"] and loaf < 0.5:
			index += 1
	else:
		return _land(kite, _decks[now["land"]], now.get("side", 0.0), loaf)
	if float(kite.get(&"speed")) > 24.0:
		wish.z = maxf(wish.z, loaf * 0.6)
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
