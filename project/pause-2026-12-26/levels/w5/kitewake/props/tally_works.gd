class_name TallyWorks
extends RefCounted
## How far every wheel of the Tally has turned after `count` kites. Whole numbers are at rest; 9.5 is half-way through the tenth
## kite. By props; the same sums as `carried` in make/machines.py, which cut_check.py uses to see that nothing crosses.
## All angles are radians round the game's Y. Lists run from right to left: ones, tens, hundreds.

const PEG_ON := 0.84642      # half the angle over which a number's peg pushes the slotted wheel
const PEG_AT := 0.40437
const SLOT_AT := 1.2
const ONE_AT := 0.86         # the slotted wheel's single peg, which pushes the cross at every tenth kite
const CROSS_AT := 1.08366
const STEP := PI / 10.0      # half a slot


## {"numbers": 3 angles, "carries": 2, "crosses": 2, "drive": 1}
static func turns(count: float) -> Dictionary:
	var numbers: Array[float] = [count * PI]
	var carries: Array[float] = []
	var crosses: Array[float] = []
	var way := 1.0
	for i in 2:
		var turn := numbers[-1] * way
		var steps := floorf(turn / PI + 1e-6)
		var peg := clampf(turn - steps * PI - PI / 2.0, -PEG_ON, PEG_ON)
		var gone := steps * 2.0 * STEP + atan2(PEG_AT * sin(peg), SLOT_AT - PEG_AT * cos(peg)) + STEP
		carries.append(-way * (gone + STEP))
		var tens := floorf((gone + 1e-6) / TAU)
		var one := clampf(gone - tens * TAU - (TAU - STEP), -STEP, STEP)
		var quarter := tens * PI / 2.0 + atan2(ONE_AT * sin(one), CROSS_AT - ONE_AT * cos(one)) + PI / 4.0
		crosses.append(way * quarter)
		numbers.append(-way * 2.0 * quarter)
		way = -way
	return {"numbers": numbers, "carries": carries, "crosses": crosses, "drive": -2.2 * count * PI}


## The digit that a number shows: it changes when the board stands edge-on. place: 0 ones, 1 tens, 2 hundreds.
static func digit(count: float, place: int) -> int:
	return int(roundf(absf(turns(count).numbers[place]) / PI)) % 10
