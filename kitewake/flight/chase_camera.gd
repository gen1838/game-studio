class_name ChaseCamera
extends Camera3D
## Follows a kite. World sets `target`, runs this after the kites and makes it current.
##
## - Up stays up: the view never rolls more than a hint, and takes only part of the kite's climb or dive,
##   so the horizon stays in the picture.
## - In a dive it rises, square to the view, and in a steep one it looks further down: otherwise the kite
##   would hide the place it dives at.
## - It looks into a turn: it aims where the nose will be in a moment, not where it was.
## - Speed shows in distance and width of view, both moderate.
## - Tam's feet, the lowest thing drawn, stay above the lower edge: the camera rises no further than that.
## - KiteMesh.SIZE 1.0 brings back the kite of old size, and here the numbers of group "camera_wide" with it.
## - Rock: the way from kite to camera is swept. In at once, out slowly.
## - Setting "reduce_motion" (ui/options.gd): no roll, no change of width or distance, no
##   looking ahead.
##   In a dive it still falls back, or the kite would hide the place ahead.
## - Two kites under one load (`beside`): it falls back, moves to his side and looks down, so that both kites and
##   the load are in the picture. It takes two seconds to do so, and steering feels the same.
##
## It moves in the physics tick, right after the kite; the engine draws both between two ticks.

const LAND := 1
## A jump longer than this is a new place, not flight.
const JUMP := 30.0

var target: Node3D = null
## 1 or -1: somebody shares your load on your right or left. 0: you fly alone. SharedLoad sets it.
var beside := 0.0

var _yaw := 0.0
## The kite's pitch, a moment late.
var _nose := 0.0
var _roll := 0.0
var _speed := 0.0
## How far the wings are open: Tam's legs hang lower then.
var _open := 0.0
## The same as `beside`, eased.
var _beside := 0.0
var _anchor := Vector3.INF
var _reach := 0.0
var _probe := SphereShape3D.new()

var _slow := Rules.num("flight.stall_speed")
var _look_ahead := Feel.num("camera.look_ahead")
var _turn_time := Feel.num("camera.turn_time")


func _ready() -> void:
	near = 0.25
	far = 5000.0
	_probe.radius = _num("rock_radius")
	if is_instance_valid(target):
		_follow(0.0)


func _physics_process(delta: float) -> void:
	if is_instance_valid(target):
		_follow(delta)


func _follow(delta: float) -> void:
	var model: FlightModel = target.get(&"model")
	var calm: bool = Options.on("reduce_motion")
	var at := target.global_position
	var fresh := delta <= 0.0 or not _anchor.is_finite() or _anchor.distance_to(at) > JUMP
	if fresh:
		_yaw = model.yaw
		_nose = model.pitch
		_roll = 0.0
		_speed = model.speed
		_open = model.spread
		_beside = beside
		_anchor = at

	# The view may lead or trail the nose by this much at most, also after a bounce off rock.
	var ahead := 0.0 if calm else clampf(model.yaw_rate * _look_ahead, -0.5, 0.5)
	var step := angle_difference(_yaw, model.yaw + ahead) * _share(delta, _turn_time)
	_yaw = wrapf(_yaw + clampf(step, -4.0 * delta, 4.0 * delta), -PI, PI)
	_nose = lerpf(_nose, model.pitch, _share(delta, 0.2))
	_roll = lerpf(_roll, 0.0 if calm else -model.bank * Feel.num("camera.roll_share"), _share(delta, 0.22))
	_speed = lerpf(_speed, model.speed, _share(delta, Feel.num("camera.speed_time")))
	_open = lerpf(_open, model.spread, _share(delta, 0.2))

	# Follows flight exactly and a sideways jump a little late.
	_anchor += model.velocity * delta
	_anchor = _anchor.lerp(at, _share(delta, Feel.num("camera.slip_time")))
	var quick := 0.35 if calm else clampf(inverse_lerp(_slow, 55.0, _speed), 0.0, 1.0)
	fov = lerpf(Feel.num("camera.fov_slow"), Feel.num("camera.fov_fast"), quick)
	_beside = move_toward(_beside, beside, delta / Feel.num("camera.pair_time"))
	var pair := smoothstep(0.0, 1.0, absf(_beside))
	var turn := _nose * pitch_share(_nose)
	var view := Basis.from_euler(Vector3(turn, _yaw, _roll))
	var diving := smoothstep(0.0, Feel.num("camera.dive_rise_full"), -rad_to_deg(_nose))
	var far := lerpf(_num("distance_slow"), _num("distance_fast"), quick) * (1.0 + Feel.num("camera.dive_back") * diving)
	far = lerpf(far, Feel.num("camera.pair_distance"), pair)
	var up := Vector3.UP * lerpf(_num("height"), Feel.num("camera.pair_height"), pair)
	# So far may the camera be above the kite, square to the view, with the feet still in the picture.
	var down := Feel.num("camera.feet_down") + Feel.num("camera.feet_open") * _open * diving
	var feet := Vector3(0.0, -down, Feel.num("camera.feet_back")).rotated(Vector3.RIGHT, _nose - turn)
	var edge := tan(deg_to_rad(fov) * 0.5) * Feel.num("camera.low_most")
	var room := (far + up.dot(view.z) - feet.z) * edge + feet.y
	var rise := _soft_min(_num("dive_rise") * diving, room - up.dot(view.y))
	var arm := view.z * far + up + view.y * rise + view.x * Feel.num("camera.pair_aside") * pair * signf(_beside)
	# Never so late that the kite leaves the picture, which is less high than wide and small near rock.
	var late := view.inverse() * (_anchor - at)
	var most := Vector3(1.0, 0.35, 0.35) * _num("slip_most") * _reach
	var lower := minf(maxf(room - arm.dot(view.y), 0.0) * _reach, most.y)
	_anchor = at + view * late.clamp(-most, Vector3(most.x, lower, most.z))

	var free := _free_way(arm)
	_reach = free if fresh else minf(free, lerpf(_reach, 1.0, _share(delta, Feel.num("camera.rock_return"))))
	# Only the eye looks down: moving with it, the camera would rise, and the load would stay as low in the picture.
	var look := view * Basis(Vector3.RIGHT, -deg_to_rad(Feel.num("camera.pair_down")) * pair)
	global_transform = Transform3D(look, _anchor + arm * _reach)
	if fresh:
		reset_physics_interpolation()


## The part of the kite's climb or dive that the view takes: more of it in a steep dive.
static func pitch_share(pitch: float) -> float:
	var steep := smoothstep(Feel.num("camera.steep_from"), Feel.num("handling.pitch_limit"), -rad_to_deg(pitch))
	return lerpf(Feel.num("camera.pitch_share"), Feel.num("camera.steep_share"), steep)


## The smaller of two lengths, rounded off where they meet: a plain minimum would stop the camera's rise with a jerk.
static func _soft_min(a: float, b: float) -> float:
	var near_by := maxf(1.0 - absf(a - b), 0.0)
	return minf(a, b) - near_by * near_by * 0.25


## A number of the camera that belongs to the size of the kite.
static func _num(key: String) -> float:
	return Feel.num(("camera_wide." if KiteMesh.SIZE > 0.99 else "camera.") + key)


## How much of a gap closes in this tick when it takes `time` seconds to close two thirds.
static func _share(delta: float, time: float) -> float:
	return 1.0 - exp(-delta / maxf(time, 0.0001))


## Share of the arm that is free of rock, from 0 to 1.
func _free_way(arm: Vector3) -> float:
	var ask := PhysicsShapeQueryParameters3D.new()
	ask.shape = _probe
	ask.transform = Transform3D(Basis.IDENTITY, _anchor)
	ask.motion = arm
	ask.collision_mask = LAND
	return get_world_3d().direct_space_state.cast_motion(ask)[0]
