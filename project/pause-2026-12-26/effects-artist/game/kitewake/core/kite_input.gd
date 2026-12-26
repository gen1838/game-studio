class_name KiteInput
extends RefCounted
## What a pilot asks of a kite for one tick. Player, rivals and followers all use this and nothing else.

## x right, y nose up. Each from -1 to 1. (0, -1) is a full dive.
var steer := Vector2.ZERO
## 0 wings in, 1 wings fully spread: brake and land.
var spread := 0.0
## Direction of a slip, x right, y up. Zero means no slip. Set it for one tick to ask for one.
var slip := Vector2.ZERO
## Held to shoot.
var fire := false
## True for the tick in which the bell is rung.
var bell := false
## True for the tick in which the line is thrown.
var line := false


## The same request with every value inside its range, so that no pilot can cheat.
func clamped() -> KiteInput:
	var safe := KiteInput.new()
	safe.steer = steer.limit_length(1.0)
	safe.spread = clampf(spread, 0.0, 1.0)
	safe.slip = slip.limit_length(1.0)
	safe.fire = fire
	safe.bell = bell
	safe.line = line
	return safe
