class_name Partner
extends RefCounted
## Whoever carries a load together with you: he flies beside you, turns as you turn, and does his whole part to be
## as high as you. In a gust he can do nothing about his height, and you must go with him.
##
## SharedLoad gives him `you`, `side` and `helpless`. Numbers: rules/numbers.json carry.share_side; feel.json, partner.

var you: Kite = null
## 1: on your right, -1: on your left. It never changes in flight.
var side := 1.0
var helpless := false
## Set to true for one ring, for whoever makes the flight.
var ring := false


func think(kite: Node3D, _delta: float) -> KiteInput:
	var ask := KiteInput.new()
	if is_instance_valid(you):
		ask = steer((kite as Kite).model, you.model, side, helpless)
	ask.bell = ring
	ring = false
	return ask


## Pure: what he does beside another.
static func steer(own: FlightModel, other: FlightModel, on_side: float, no_height: bool) -> KiteInput:
	var ask := KiteInput.new()
	var right := Vector3(cos(other.yaw), 0.0, -sin(other.yaw))
	var ahead := Vector3(-sin(other.yaw), 0.0, -cos(other.yaw))
	var off := other.position + right * on_side * Rules.num("carry.share_side") - own.position
	var along := off.dot(ahead)
	var most := Feel.num("partner.aside_most")
	var wanted := other.yaw - clampf(off.dot(right) * Feel.num("partner.aside"), -most, most)
	ask.steer.x = clampf(-angle_difference(own.yaw, wanted) * 2.5, -1.0, 1.0)
	var nose := off.y * Feel.num("partner.nose") + other.velocity.y - own.velocity.y
	nose = clampf(nose - (4.0 if along > 4.0 else 0.0), -Feel.num("partner.nose_down"), Feel.num("partner.nose_up"))
	ask.steer.y = 0.0 if no_height else clampf((deg_to_rad(nose) - own.pitch) * 5.0, -1.0, 1.0)
	ask.spread = clampf((-along - 2.0) / 6.0, 0.0, 1.0)
	return ask
