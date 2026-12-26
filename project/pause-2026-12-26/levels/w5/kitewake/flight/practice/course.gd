class_name PracticeCourse
extends RefCounted
## The first flight's goals, without a scene: round three poles, then land on the deck. Then fly freely.
## A pole is rounded by turning about it, near it, between the island's ground and just over the pole's
## top. So the second pole asks for the height that only the warm air gives easily.

const POLE := 35.0
## How far round a pole you must go, in degrees. Flying straight past gives less than 180.
const ROUND := 200.0
const REACH := 110.0
const OVER := 5.0

## Ground of each island at its pole.
var poles: Array[Vector3] = []
var stage := 0
## Seconds at which each goal was reached.
var times: Array[float] = []
## Part of the present pole already rounded, 0 to 1.
var part := 0.0

var _swept := 0.0
var _bearing := INF


func _init(grounds: Array[Vector3]) -> void:
	poles = grounds


func finished() -> bool:
	return stage > poles.size()


## Call once a tick. True in the tick in which a goal is reached.
func update(at: Vector3, landed: bool, seconds: float) -> bool:
	if finished():
		return false
	var done := false
	if stage == poles.size():
		done = landed
	else:
		done = _round(at, poles[stage])
	if done:
		stage += 1
		times.append(seconds)
		_swept = 0.0
		_bearing = INF
		part = 0.0
	return done


func text() -> String:
	if finished():
		return "The sky is yours. Nose up to leave the deck."
	if stage == poles.size():
		return "Land on the deck: wings spread, slower than %d" % int(Rules.num("flight.landing_speed_max"))
	return ["Fly round the pole on the first island", "The next pole is higher. Seeds rise where the air is warm", "Now the third. Through the cloud, or round it?"][stage]


func _round(at: Vector3, pole: Vector3) -> bool:
	var from := Vector2(at.x - pole.x, at.z - pole.z)
	var high := at.y - pole.y
	if from.length() > REACH or high < 0.0 or high > POLE + OVER:
		_swept = 0.0
		_bearing = INF
		part = 0.0
		return false
	if is_finite(_bearing):
		_swept += angle_difference(_bearing, from.angle())
	_bearing = from.angle()
	part = clampf(absf(rad_to_deg(_swept)) / ROUND, 0.0, 1.0)
	return part >= 1.0
