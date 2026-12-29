class_name SharedLine
extends RefCounted
## Two kites under one load. Pure rules: no scene, no input, no chance. `step` before both kites move.
##
## - The line draws the two together: whoever is behind is pulled on, whoever is ahead is held, and the higher one
##   carries more. No kite can hurry by itself, so being ahead or behind alone never loses the load.
## - It also holds them apart like a pole: never nearer than shared.keep_clear.
## - Two things strain it: more height between them than carry.share_slack, or more way than carry.share_far. After
##   carry.share_strain seconds of that it slips.
## - A gust lifts or drops one of the two. It is the test of the flight, see `gust`.
##
## Numbers: rules/numbers.json, group carry; flight/feel.json, group shared.

const YOU := 0
const PARTNER := 1

## 0 to 1, the time beyond the limits. Red and creaking from a half on. At 1 it has slipped.
var strain := 0.0
## In the last tick: metres the partner is above you, and metres between you.
var higher := 0.0
var apart := 0.0

var _gusts: Array[Dictionary] = []

var _slack := Rules.num("carry.share_slack")
var _far := Rules.num("carry.share_far")
var _patience := Rules.num("carry.share_strain")
var _clear := Feel.num("shared.keep_clear")
var _clear_ease := Feel.num("shared.clear_ease")
var _yours := Feel.num("shared.clear_yours")
var _tug := Feel.num("shared.tug")
var _tug_most := Feel.num("shared.tug_most")
var _level := Feel.num("shared.level")
var _level_most := Feel.num("shared.level_most")
var _edge := Feel.num("shared.gust_edge")
var _ease := Feel.num("shared.ease")


## Wind that lifts one of the two, or drops him when `lift` is below 0: m/s, for so many seconds, after so many.
func gust(who: int, lift: float, seconds: float, wait := 0.0) -> void:
	_gusts.append({"who": who, "lift": lift, "lasts": seconds, "since": -wait})


## m/s upwards that the wind gives him now.
func gust_on(who: int) -> float:
	var sum := 0.0
	for one: Dictionary in _gusts:
		if one["who"] == who:
			sum += one["lift"] * minf(smoothstep(0.0, _edge, one["since"]), 1.0 - smoothstep(one["lasts"], one["lasts"] + _edge, one["since"]))
	return sum


func slipped() -> bool:
	return strain >= 1.0


## Says to both models what line and wind do to them in the coming tick.
func step(you: FlightModel, partner: FlightModel, delta: float) -> void:
	var off := partner.position - you.position
	higher = off.y
	apart = off.length()
	var out := absf(higher) > _slack or apart > _far
	strain = clampf(strain + (delta if out else -delta * _ease) / _patience, 0.0, 1.0)
	for one: Dictionary in _gusts:
		one["since"] += delta
	_gusts = _gusts.filter(func(one: Dictionary) -> bool: return one["since"] < one["lasts"] + _edge)

	var level := clampf(off.y * _level, -_level_most, _level_most)
	you.drawn = Vector3.UP * (level + gust_on(YOU))
	partner.drawn = Vector3.UP * (gust_on(PARTNER) - level)
	you.tugged = clampf(off.dot(you.heading()) * _tug, -_tug_most, _tug_most)
	partner.tugged = clampf(-off.dot(partner.heading()) * _tug, -_tug_most, _tug_most)

	# The pole. It takes away only as much of their coming nearer as is too fast for the way that is left.
	var way := off / apart if apart > 0.1 else Vector3(cos(you.yaw), 0.0, -sin(you.yaw))
	var nearer := (_goes(you) - _goes(partner)).dot(way)
	var most := (apart - _clear) * _clear_ease
	if nearer > most:
		you.drawn -= way * (nearer - most) * _yours
		partner.drawn += way * (nearer - most) * (1.0 - _yours)


func let_go(you: FlightModel, partner: FlightModel) -> void:
	for model: FlightModel in [you, partner]:
		model.drawn = Vector3.ZERO
		model.tugged = 0.0


func _goes(model: FlightModel) -> Vector3:
	return model.heading() * model.speed + model.drawn
