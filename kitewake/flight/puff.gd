class_name AirPuff
extends RefCounted
## Warm air that comes in puffs, as a clock: when does it blow, how strongly, and when next? Pure: no scene, no
## chance. `time` is always the flight's own clock, so a restart gives the same puffs again.
##
## Numbers: rules/numbers.json, `sky.puff_lift`, `puff_time` and `puff_every`. The first puff starts at `first`.
## LaneMap says where the air stands, and multiplies `strength` with its own edge.

## Seconds from the start of one puff to the start of the next.
var every := Rules.num("sky.puff_every")

var _lift := Rules.num("sky.puff_lift")
var _lasts := Rules.num("sky.puff_time")
var _edge := Feel.num("puff.edge")
## A puff that starts here, from which all later ones are counted, and the same before the last change.
var _from := 0.0
var _before := 0.0
var _every_before := every


## `every_seconds` 0 takes the rule's.
func _init(first := 0.0, every_seconds := 0.0) -> void:
	begin(first, every_seconds)


## All over again, for a flight that starts anew. Whoever holds this clock need not fetch another.
func begin(first := 0.0, every_seconds := 0.0) -> void:
	_from = first
	_before = first
	every = _allowed(every_seconds) if every_seconds > 0.0 else Rules.num("sky.puff_every")
	_every_before = every


## From now on another beat. The puff that blows and the one after it still come when they were due.
func beat(every_seconds: float, time: float) -> void:
	var due := time + until_next(time)
	_every_before = _every_at(time)
	_before = _start_before(time)
	_from = due
	every = _allowed(every_seconds)


## 0 to 1. Rises and falls softly, and gives as much height as a puff that is all there for `puff_time`.
func strength(time: float) -> float:
	var since := time - _start_before(time)
	if since < 0.0:
		return 0.0
	return minf(smoothstep(0.0, _edge, since), 1.0 - smoothstep(_lasts, _lasts + _edge, since))


## m/s upwards in the middle of it.
func lift(time: float) -> float:
	return _lift * strength(time)


## Is it worth flying into? Half strength or more.
func blowing(time: float) -> bool:
	return strength(time) >= 0.5


## Seconds until the next one starts, never 0: while one starts, this is the one after it.
func until_next(time: float) -> float:
	var start := _start_before(time)
	if time < start:
		return start - time
	if time < _from:
		return minf(start + _every_before, _from) - time
	return start + every - time


## The start of the puff under way or just over. Before the first one: the first one's.
func _start_before(time: float) -> float:
	if time >= _from:
		return _from + floorf((time - _from) / every) * every
	return _before + maxf(floorf((time - _before) / _every_before), 0.0) * _every_before


func _every_at(time: float) -> float:
	return every if time >= _from else _every_before


## Two puffs never run into each other.
func _allowed(seconds: float) -> float:
	return maxf(seconds, _lasts + 2.0 * _edge)
