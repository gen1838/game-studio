class_name FlightModel
extends RefCounted
## How a kite flies. Pure rules: no scene, no input device, no clock, no chance.
## `step(input, air, delta)` moves it on by one tick. Every pilot flies this same model.
##
## Height is the only money: along its path the kite feels the wind's steady pull, drag, gravity,
## the price of turning and the brake of spread wings. Nothing else adds speed.
##
## The nose can rise only as far as the speed carries it (`climb_limit`): whoever holds "up" shoots up, eases off
## and ends in the best steady climb. Nobody is ever thrown down, and the stick always steers.
##
## Order inside a tick: timers, slip, steering, stall, turn, speed, move.

const STALLED := &"stalled"
const RECOVERED := &"recovered"
const SLIPPED := &"slipped"
const SLIP_REFUSED := &"slip_refused"
const TOOK_OFF := &"took_off"

## What the kite carries, see `weight`.
const NOTHING := &""
const LIGHT := &"light"
const HEAVY := &"heavy"

## World position in metres and velocity in m/s, air and wind included.
var position := Vector3.ZERO
var velocity := Vector3.ZERO
## Nose along -Z, banked.
var basis := Basis.IDENTITY
## Speed through the air in m/s.
var speed := 0.0
## NOTHING, LIGHT (crates: a little less pull) or HEAVY (a bell, a person: less pull, wider turns, no slip), from
## carry in the rules. It may change in flight: speed and height then change slowly, by themselves.
var weight := NOTHING:
	set(value):
		if value == weight:
			return
		weight = value
		_pull_lost = 0.0
		_turn_share = 1.0
		_may_slip = true
		match value:
			LIGHT:
				_pull_lost = Rules.num("carry.light_pull_lost")
			HEAVY:
				_pull_lost = Rules.num("carry.heavy_pull_lost")
				_turn_share = Rules.num("carry.heavy_turn")
				_may_slip = Rules.num("carry.heavy_slip") > 0.0
			NOTHING:
				pass
			_:
				push_error("FlightModel: no such weight: %s" % value)
				weight = NOTHING
## Too slow to slip. For looks and sound; steering works as always.
var stalled := false
var landed := false

## Radians. Yaw 0 looks along -Z and grows to the left, as in Node3D.rotation.
var yaw := 0.0
var pitch := 0.0
var bank := 0.0
## The stick as the wings feel it, a moment behind the hand.
var steer := Vector2.ZERO
## 0 to 1, for looks and sound.
var spread := 0.0
## Radians a second, positive to the left. For the camera.
var yaw_rate := 0.0
## m/s upwards from somebody's wake, part of the air of this tick. Kite says it; the hands-off nose uses it.
var wake := 0.0
## A line to another kite, said anew before every tick by SharedLine: m/s in any direction, and m/s2 along the path.
var drawn := Vector3.ZERO
var tugged := 0.0
## m/s that the air of the last tick rose, or sank below 0. For the display and for sound.
var lift := 0.0

## Seconds.
var slip_left := 0.0
var slip_wait := 0.0
## World direction of the slip under way, and what the player asked for.
var slip_direction := Vector3.ZERO
var slip_asked := Vector2.ZERO
var daze_left := 0.0
var rest_time := 0.0

## What happened in the last step, in order. Kite turns these into Events.
var happened: Array[StringName] = []

var _push := Vector3.ZERO
## Metres of the whole slip under way.
var _slip_way := Vector3.ZERO
# From the weight.
var _pull_lost := 0.0
var _turn_share := 1.0
var _may_slip := true

# Numbers, read once. A new model reads them again.
var _pull := Rules.num("flight.steady_pull")
var _drag := Rules.num("flight.drag")
var _gravity := Rules.num("flight.gravity_along_path")
var _best_speed := Rules.num("flight.best_turn_speed")
var _best_rate := deg_to_rad(Rules.num("flight.best_turn_rate"))
var _stall_rate := deg_to_rad(Rules.num("flight.turn_rate_at_stall"))
var _turn_cost := Rules.num("flight.full_turn_cost")
var _stall_speed := Rules.num("flight.stall_speed")
var _recovery_speed := Rules.num("flight.stall_recovery_speed")
var _brake := Rules.num("flight.spread_brake")
var _landing_speed := Rules.num("flight.landing_speed_max")
var _slip_distance := Rules.num("dodge.slip_distance")
var _slip_time := Rules.num("dodge.slip_time")
var _slip_cost := Rules.num("dodge.slip_cost")
var _slip_pause := Rules.num("dodge.slip_wait")
var _slip_up_price := Feel.num("handling.slip_up_price")
var _steer_weight := Feel.num("handling.steer_weight")
var _pitch_limit := deg_to_rad(Feel.num("handling.pitch_limit"))
var _pitch_soft := deg_to_rad(Feel.num("handling.pitch_limit_soft"))
var _bank_limit := deg_to_rad(Feel.num("handling.bank_limit"))
var _climb_speeds := Rules.list("flight.steepest_nose_speeds")
var _climb_noses := Rules.list("flight.steepest_nose")
var _climb_ease := deg_to_rad(Rules.num("flight.nose_ease"))
var _climb_soft := deg_to_rad(Feel.num("handling.climb_soft"))
var _float_speed := Feel.num("handling.float_speed")
var _landing_sink := Feel.num("handling.landing_sink_max")
var _launch_speed := Feel.num("handling.launch_speed")
var _launch_pitch := deg_to_rad(Feel.num("handling.launch_pitch"))
var _push_time := Feel.num("rock.push_time")


## A fresh kite in the air. Restart by making a new one, never by resetting an old one.
func _init(at := Vector3.ZERO, new_yaw := 0.0, new_pitch := 0.0, new_speed := -1.0) -> void:
	position = at
	yaw = new_yaw
	pitch = clampf(new_pitch, -_pitch_limit, _pitch_limit)
	speed = Rules.num("flight.level_speed") if new_speed < 0.0 else new_speed
	velocity = heading() * speed
	basis = Basis.from_euler(Vector3(pitch, yaw, 0.0))


## Direction of flight through the air.
func heading() -> Vector3:
	return Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))


## Fastest turn to the side at a speed, in radians a second: helpless when slow, best at 30 m/s, wide when fast,
## and wider with a heavy load.
func turn_rate(at_speed: float) -> float:
	return _nose_rate(at_speed) * _turn_share


## The same for the nose, which no load slows: "up" answers as always.
func _nose_rate(at_speed: float) -> float:
	if at_speed >= _best_speed:
		return _best_rate * _best_speed / at_speed
	var share := clampf((at_speed - _stall_speed) / (_best_speed - _stall_speed), 0.0, 1.0)
	return lerpf(_stall_rate, _best_rate, share)


## The steepest nose that this speed carries, in radians: at 20 m/s the best steady climb, below 16 down.
## It is flight.steepest_nose in the rules, with straight lines between.
func climb_limit(at_speed: float) -> float:
	for i in range(1, _climb_speeds.size()):
		if at_speed < _climb_speeds[i]:
			var share := clampf(inverse_lerp(_climb_speeds[i - 1], _climb_speeds[i], at_speed), 0.0, 1.0)
			return deg_to_rad(lerpf(_climb_noses[i - 1], _climb_noses[i], share))
	return deg_to_rad(_climb_noses[-1])


## 0 to 1: how near the nose is to that line while the hand asks for more. For the display and for sound.
func climb_strain() -> float:
	return clampf(1.0 - (climb_limit(speed) - pitch) / _climb_soft, 0.0, 1.0) if steer.y > 0.1 and not landed else 0.0


func slipping() -> bool:
	return slip_left > 0.0


func step(input: KiteInput, air: Air, delta: float) -> void:
	happened.clear()
	slip_wait = maxf(slip_wait - delta, 0.0)
	daze_left = maxf(daze_left - delta, 0.0)
	spread = input.spread
	lift = air.lift
	if landed:
		_roll_out(input, delta)
		return

	if input.slip != Vector2.ZERO:
		_start_slip(input.slip)
	var asked := input.steer * (0.3 if daze_left > 0.0 else 1.0)
	steer += (asked - steer) * (1.0 - exp(-delta / _steer_weight))
	_check_stall()

	var used := _turn(delta)
	var before := speed
	speed = maxf(speed + (_acceleration(used) + tugged) * delta, 1.0)

	velocity = heading() * (before + speed) * 0.5 + Vector3.UP * air.lift + air.wind + drawn + _push
	_push *= exp(-delta / _push_time)
	position += velocity * delta + _slip_step(delta)
	bank = steer.x * _bank_limit
	basis = Basis.from_euler(Vector3(pitch, yaw, -bank))


## True when touching a deck now is a landing and not a bounce.
func can_land() -> bool:
	return speed <= _landing_speed and -velocity.y <= _landing_sink


func touch_down() -> void:
	landed = true
	stalled = false
	rest_time = 0.0
	pitch = 0.0
	bank = 0.0
	yaw_rate = 0.0
	steer = Vector2.ZERO
	slip_left = 0.0
	_push = Vector3.ZERO
	velocity = heading() * speed
	basis = Basis.from_euler(Vector3(0.0, yaw, 0.0))


## The deck ended under the kite.
func leave_deck() -> void:
	landed = false
	happened.append(TOOK_OFF)


## Too fast for the deck: it throws the kite up again, slower.
func skip_off(normal: Vector3) -> void:
	speed = maxf(speed * 0.88, _recovery_speed)
	pitch = _launch_pitch
	stalled = false
	steer = Vector2.ZERO
	_push = normal * 3.0


## Rock. Throws the kite along the wall and away from it, never back where it came from and never
## slower than it can fly. Returns how square the hit was, 0 to 1.
func hit_rock(normal: Vector3) -> float:
	var forward := heading()
	var square := clampf(-forward.dot(normal), 0.0, 1.0)
	var along := forward - normal * forward.dot(normal)
	along.y *= 0.5
	if along.length() < 0.25:
		# Straight into the wall: leave to the side you were leaning to.
		var right := Vector3(cos(yaw), 0.0, -sin(yaw))
		var side := normal.cross(Vector3.UP)
		if side.length() < 0.1:
			side = right
		var lean := side.dot(right) * (1.0 if steer.x >= 0.0 else -1.0)
		along = side * (1.0 if lean >= 0.0 else -1.0)
	var away := (along.normalized() * 0.8 + normal * 0.6).normalized()
	yaw = atan2(-away.x, -away.z)
	pitch = clampf(asin(clampf(away.y, -1.0, 1.0)), deg_to_rad(-30.0), deg_to_rad(30.0))
	if normal.y > 0.5:
		pitch = maxf(pitch, _launch_pitch)
	elif normal.y < -0.5:
		pitch = minf(pitch, -_launch_pitch)
	var lost := Feel.num("rock.speed_lost") * lerpf(0.25, 1.0, square)
	speed = maxf(speed * (1.0 - lost), Feel.num("rock.leave_speed"))
	stalled = false
	steer = Vector2.ZERO
	slip_left = 0.0
	daze_left = Feel.num("rock.daze")
	_push = normal * Feel.num("rock.push")
	velocity = heading() * speed + _push
	return square


func _start_slip(asked: Vector2) -> void:
	if slip_wait > 0.0 or stalled or not _may_slip:
		happened.append(SLIP_REFUSED)
		return
	var right := Vector3(cos(yaw), 0.0, -sin(yaw))
	slip_asked = asked.normalized()
	slip_direction = (right * slip_asked.x + right.cross(heading()) * slip_asked.y).normalized()
	_slip_way = slip_direction * _slip_distance
	# Up only as far as the speed above the stall pays for.
	_slip_way.y = minf(_slip_way.y, maxf(speed * speed - _stall_speed * _stall_speed, 0.0) / (2.0 * _gravity * _slip_up_price))
	slip_left = _slip_time
	slip_wait = _slip_pause
	speed = after_slip(speed, _slip_way.y)
	happened.append(SLIPPED)


## Speed left after a slip that gains so many metres of height. Height is never a present: it costs at least
## the speed it is worth, so slipping up again and again climbs no better than climbing.
func after_slip(at_speed: float, gained: float) -> float:
	var worth := 2.0 * _gravity * maxf(gained, 0.0) * _slip_up_price
	return maxf(minf(at_speed - _slip_cost, sqrt(maxf(at_speed * at_speed - worth, 0.0))), 1.0)


## Fast at once, then easing out: it answers on the tick of the press.
func _slip_step(delta: float) -> Vector3:
	if slip_left <= 0.0:
		return Vector3.ZERO
	var before := slip_left / _slip_time
	slip_left = maxf(slip_left - delta, 0.0)
	if slip_left < 0.0001:
		slip_left = 0.0
	var after := slip_left / _slip_time
	return _slip_way * (before * before - after * after)


func _check_stall() -> void:
	if not stalled and speed <= _stall_speed:
		stalled = true
		happened.append(STALLED)
	elif stalled and speed >= _recovery_speed:
		stalled = false
		happened.append(RECOVERED)


## Turns the path. Returns the part of the stick that did work, which is what costs speed.
## A heavy kite turns less for the same stick, and pays only for the turn it makes: else "up" with a bell on the
## line would sink in turns in which an empty kite climbs.
func _turn(delta: float) -> Vector2:
	# In a steep climb or dive a big turn on the compass is only a small turn of the path.
	var narrow := maxf(cos(pitch), 0.3)
	var rate := turn_rate(speed)
	var used := steer
	var room := _pitch_limit - pitch * signf(steer.y)
	used.y *= clampf(room / _pitch_soft, 0.0, 1.0)
	var most := climb_limit(_stall_speed if stalled else speed)
	if used.y > 0.0:
		used.y *= clampf((most - pitch) / _climb_soft, 0.0, 1.0)
	pitch = clampf(pitch + used.y * _nose_rate(speed) * delta, -_pitch_limit, _pitch_limit)
	if pitch > most:
		pitch -= minf(_climb_ease, (pitch - most) * 6.0) * delta
	yaw_rate = -used.x * rate / narrow
	yaw = wrapf(yaw + yaw_rate * delta, -PI, PI)
	return Vector2(used.x * _turn_share, used.y)


func _acceleration(used: Vector2) -> float:
	var braking := clampf((speed - _float_speed) / (_landing_speed - _float_speed), 0.0, 1.0)
	return _pull - _pull_lost - _drag * speed * speed - _gravity * sin(pitch) \
			- _turn_cost * used.length_squared() - _brake * spread * braking


## On a deck the wings hold themselves spread. Nose up, wings in, lets the wind catch them again.
func _roll_out(input: KiteInput, delta: float) -> void:
	var before := speed
	speed = move_toward(speed, 0.0, _brake * delta)
	# Also while standing, so that you can turn away from what is in front before you leave.
	yaw_rate = -input.steer.x * _stall_rate
	yaw = wrapf(yaw + yaw_rate * delta, -PI, PI)
	velocity = heading() * (before + speed) * 0.5
	position += velocity * delta
	basis = Basis.from_euler(Vector3(0.0, yaw, 0.0))
	if speed > 0.0:
		return
	rest_time += delta
	if rest_time > 0.3 and input.steer.y > 0.5 and input.spread < 0.5:
		speed = _launch_speed
		pitch = _launch_pitch
		leave_deck()
