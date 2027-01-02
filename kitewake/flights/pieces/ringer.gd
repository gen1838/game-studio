extends FlightPiece
## You have reached somebody who rings, and those who were lost can hear him. {"piece": "ringer", "place": name}
## With `lead.enough_behind` of the flight's "roll" behind you, you go on: he keeps ringing for the rest, and they come
## in last (all_home.gd). With fewer you fetch them, or circle here until, after `lead.wait_max` seconds,
## the missing find his bell by themselves.

## Somebody nearer than this flies to his place himself: in white nobody sees 100 m, and the mirror sees a lamp there.
const OUT_OF_SIGHT := 120.0
## Farther than this the arrow does not send him back for one.
const NEAR := 450.0
## The first of those who come by themselves appears so many metres behind the player.
const CLOSEST := 30.0


func begin() -> void:
	line_up()


func tick(_delta: float) -> StringName:
	var enough := mini(int(Rules.num("lead.enough_behind")), facts.roll.size())
	var short := enough - (facts.roll.size() - facts.missing().size())
	if short <= 0:
		return DONE
	if facts.in_step >= Rules.num("lead.wait_max"):
		_find_him(short)
	return &""


func target() -> Vector3:
	var best := facts.map.place(step["place"])
	var least := NEAR
	for id: String in facts.missing():
		var far: float = facts.kites[id].position.distance_to(player().position)
		if far < least:
			least = far
			best = facts.kites[id].position
	return best


func leads() -> bool:
	return true


## Every way round is right here.
func is_high() -> bool:
	return true


## They come out of the white on your own way, behind the last one who is with you, 15 m apart.
func _find_him(many: int) -> void:
	facts.found_him_at = facts.seconds
	var trail: PackedVector3Array = player().call(&"path", 12.0)
	var from := CLOSEST
	for id: String in facts.roll:
		if facts.is_here(id) and not facts.is_missing(id):
			from = maxf(from, facts.kites[id].position.distance_to(player().position) + 15.0)
	for id: String in facts.missing().slice(0, many):
		var kite: Node3D = facts.kites[id]
		if kite.position.distance_to(player().position) > OUT_OF_SIGHT:
			var spot := _on_trail(trail, from)
			var way := -spot.basis.z
			Game.world.put(kite, {"position": [spot.origin.x, spot.origin.y, spot.origin.z], "yaw": rad_to_deg(atan2(way.x, -way.z)), "speed": 32.0})
			from += 15.0
		facts.pilots[id].join()


## So many metres back along his way, facing along it. Beyond its end, straight on from there.
static func _on_trail(trail: PackedVector3Array, far: float) -> Transform3D:
	var left := far
	var way := Vector3.FORWARD
	for i in range(1, trail.size()):
		var piece := trail[i - 1] - trail[i]
		if piece.length() < 0.01:
			continue
		way = piece.normalized()
		if left <= piece.length():
			return Transform3D(Basis.looking_at(way), trail[i - 1] - way * left)
		left -= piece.length()
	return Transform3D(Basis.looking_at(way), trail[trail.size() - 1] - way * left)
