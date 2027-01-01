class_name GreatHammer
## The steam hammer of Halfloaf's great bell: where each moving piece is, some seconds after Maud's lever is pulled. By props.
## Places are measured from the tower's origin: the ground under the middle of the bell. The numbers come from make/great_bell.py.

const REST := -32.0  ## degrees: drawn back
const BLOW_AT := 0.22  ## seconds: here it touches. Sound, light and steam belong to this moment
const BACK := 1.8  ## seconds it takes to be drawn back again
const PIVOT := Vector3(5.1, 5.85, 0.0)
const TAIL := Vector2(0.82, 0.57)
const WHEEL := Vector3(6.4, 5.78, 1.1)
const PINION := Vector3(7.4456, 5.78, 1.1)
const VENT := Vector3(8.68, 8.03, -0.12)
const PINION_TURNS := -2.8
const TOOTH := 360.0 / 28.0


## The hammer's angle about +Z, in degrees. 0: it touches the bell.
static func angle(seconds: float) -> float:
	if seconds <= 0.0 or seconds >= BLOW_AT + BACK:
		return REST
	if seconds < BLOW_AT:
		return REST * (1.0 - pow(seconds / BLOW_AT, 2.0))
	return REST * smoothstep(0.0, 1.0, (seconds - BLOW_AT) / BACK)


## Places for the pieces: great_hammer, great_hammer_rod, great_hammer_wheel, great_hammer_pinion.
static func places(seconds: float) -> Dictionary:
	var a := deg_to_rad(angle(seconds))
	var tail := TAIL.rotated(a)
	# The wheel moves on by four whole teeth while the hammer is drawn back, so every stroke begins with the same picture.
	var turn := deg_to_rad(4.0 * TOOTH * smoothstep(0.0, 1.0, clampf((seconds - BLOW_AT) / BACK, 0.0, 1.0)))
	return {
		"great_hammer": Transform3D(Basis(Vector3.BACK, a), PIVOT),
		"great_hammer_rod": Transform3D(Basis.IDENTITY, PIVOT + Vector3(tail.x, tail.y, 0.0)),
		"great_hammer_wheel": Transform3D(Basis(Vector3.BACK, turn), WHEEL),
		"great_hammer_pinion": Transform3D(Basis(Vector3.BACK, turn * PINION_TURNS), PINION),
	}
