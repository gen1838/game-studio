class_name Air
extends RefCounted
## The air at one point, and the one way to ask for it: `Air.sample(position)`.
## The sky scene answers through `sample_air(position, out)`; without a sky the air is still.

## m/s, upwards. Warm air is positive, the sheltered side of an island negative.
var lift := 0.0
## m/s.
var wind := Vector3.ZERO
## 0 clear, 1 inside thick cloud.
var cloud := 0.0

## The current sky, or null. Only core/world.gd sets it.
static var source: Node = null


static func sample(position: Vector3) -> Air:
	var air := Air.new()
	if is_instance_valid(source):
		source.call(&"sample_air", position, air)
	return air
