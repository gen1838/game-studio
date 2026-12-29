class_name Steering
extends RefCounted
## How a computer pilot flies to a point, round a point, or onto a deck. Used by the racer and by the
## scripted pilots of the checks. It reads the kite only through its contract (basis, velocity, speed)
## and answers with a wish: x turn (-1 to 1), y wanted nose in degrees, z wings spread (0 to 1).

## Degrees of error at which the stick is full over.
const FULL := 28.0
const NOSE_FULL := 14.0
## Slower than this a pilot lowers the nose, whatever else he wants.
const SLOW := 20.0


static func heading(kite: Node3D) -> Vector3:
	return -kite.basis.z


static func ask(kite: Node3D, wish: Vector3) -> KiteInput:
	var asked := KiteInput.new()
	var nose := rad_to_deg(asin(clampf(heading(kite).y, -1.0, 1.0)))
	asked.steer = Vector2(clampf(wish.x, -1.0, 1.0), clampf((wish.y - nose) / NOSE_FULL, -1.0, 1.0))
	asked.spread = clampf(wish.z, 0.0, 1.0)
	return asked


## Straight at a point. Spends spare speed on height, and never climbs into a stall.
static func toward(kite: Node3D, at: Vector3) -> Vector3:
	var to := at - kite.position
	var ahead := heading(kite)
	var error := Vector2(ahead.x, ahead.z).angle_to(Vector2(to.x, to.z))
	var nose := rad_to_deg(atan2(to.y, maxf(Vector2(to.x, to.z).length(), 25.0)))
	return Vector3(error / deg_to_rad(FULL), _safe_nose(kite, nose), 0.0)


## Onto a circle about a point and round it, turning the way he arrived. `skill` below 1 circles too wide.
static func circle(kite: Node3D, middle: Vector3, radius: float, skill := 1.0) -> Vector3:
	var off := Vector2(middle.x - kite.position.x, middle.z - kite.position.z)
	var away := off.length()
	var ahead := heading(kite)
	var flat := Vector2(ahead.x, ahead.z).normalized()
	var side := 1.0 if flat.cross(off) >= 0.0 else -1.0
	var lead := asin(clampf(radius / maxf(away, 1.0), 0.0, 1.0))
	if away < radius:
		lead = PI / 2.0 + clampf((radius - away) / radius, 0.0, 1.0) * 0.6
	var turn := flat.angle_to(off.normalized().rotated(-side * lead)) / deg_to_rad(FULL)
	var speed: float = kite.get(&"speed")
	if away < radius * 1.3:
		turn += side * speed / (radius * _turn_rate(kite, speed)) * skill
	# Slow is tight and cheap: about 23 m/s, held with the nose.
	return Vector3(turn, _safe_nose(kite, clampf((speed - 23.0) * 1.5, -5.0, 20.0)), 0.0)


## Down onto a deck from its open end. `along`: metres before the deck's middle, below 0 past it.
static func land(kite: Node3D, deck: Dictionary, side := 0.0) -> Vector3:
	var way: Vector3 = deck["way"]
	var right := way.cross(Vector3.UP)
	var at: Vector3 = deck["at"] + right * side
	var speed: float = kite.get(&"speed")
	var before := (at - kite.position).dot(way)
	var near_end: float = before - deck["length"] * 0.5
	# A line that ends a quarter of the way along the deck.
	var line := at.y + 1.5 + maxf(before - deck["length"] * 0.2, 0.0) * 0.19
	var carrot := at - way * maxf(before - 70.0, -200.0)
	var wish := toward(kite, carrot)
	var velocity: Vector3 = kite.get(&"velocity")
	wish.y = clampf(-10.0 + (line - kite.position.y) * 1.6 - velocity.y * 0.3, -28.0, 14.0)
	var wanted := 19.5 if near_end < 60.0 else (27.0 if near_end < 160.0 else 40.0)
	wish.z = clampf((speed - wanted) / 3.0, 0.0, 1.0)
	if speed < 17.0:
		wish.y = minf(wish.y, -8.0)
	return wish


## Whether a kite is lined up with a deck and not too close or too high to get down to it.
static func lined_up(kite: Node3D, deck: Dictionary) -> bool:
	var way: Vector3 = deck["way"]
	var from: Vector3 = kite.position - deck["at"]
	var before := -from.dot(way)
	var beside := absf(from.dot(way.cross(Vector3.UP)))
	return before > 110.0 and beside < before * 0.35 and from.y < before * 0.5 and from.y > 0.0 and heading(kite).dot(way) > 0.6


## Where to begin the way down.
static func gate(deck: Dictionary) -> Vector3:
	return deck["at"] - deck["way"] * 330.0 + Vector3.UP * 62.0


## The kite's fastest turn at a speed, in radians a second. Its own model knows what a load does to it.
static func _turn_rate(kite: Node3D, speed: float) -> float:
	var model: FlightModel = kite.get(&"model") as FlightModel
	return model.turn_rate(speed) if model != null else turn_rate(speed)


## The same without a load, for a kite that has no model.
static func turn_rate(speed: float) -> float:
	var best := Rules.num("flight.best_turn_speed")
	var rate := deg_to_rad(Rules.num("flight.best_turn_rate"))
	if speed >= best:
		return rate * best / speed
	var stall := Rules.num("flight.stall_speed")
	return lerpf(deg_to_rad(Rules.num("flight.turn_rate_at_stall")), rate, clampf((speed - stall) / (best - stall), 0.0, 1.0))


static func _safe_nose(kite: Node3D, nose: float) -> float:
	var speed: float = kite.get(&"speed")
	var most := remap(clampf(speed, 22.0, 40.0), 22.0, 40.0, 8.0, 30.0)
	if speed < SLOW:
		most = -4.0
	return clampf(nose, -38.0, most)
