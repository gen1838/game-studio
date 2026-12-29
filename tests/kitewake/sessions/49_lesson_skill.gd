extends Node
## The lesson of flight 1 and the lines in it, by different hands. QA_STYLE mouse|pad|keys, QA_SKILL quick|slow|clumsy.
var d: Node
var move := ""
var began := 0
func play() -> void:
	d.style = OS.get_environment("QA_STYLE"); var skill := OS.get_environment("QA_SKILL")
	var wait_for: float = {"quick": 0.15, "slow": 3.0, "clumsy": 1.2}[skill]
	var down: float = {"quick": -60.0, "slow": -12.0, "clumsy": -45.0}[skill]
	var up: float = {"quick": 45.0, "slow": 10.0, "clumsy": 60.0}[skill]
	d.clumsy = 0.6 if skill == "clumsy" else 0.0
	Events.goal_changed.connect(func(_a: Variant, _b: Variant = null, _c: Variant = null, _e: Variant = null) -> void: d.note("STEP"))
	await d.wait(0.8); await d.choose("Fly"); d.note("flying %s" % await d.until(d.flying, 90))
	await d.until(func() -> bool: return d.lesson_move() != "", 3)
	var at := Vector3(0, 200, 2950)
	for i: int in 150 * 60:
		if not d.flying(): await get_tree().physics_frame; continue
		var m: String = d.lesson_move()
		if m == "": break
		if m != move: move = m; began = d.ticks; d.note("LESSON SHOWS %s, height %.0f speed %.0f" % [m, d.P.position.y, d.P.speed])
		var to: float = d.aim_at(at).x
		if d.ticks - began < wait_for * 60 or m == "done": d.steer_to(to, 0)
		elif m == "dive": d.steer_to(to, down)
		elif m == "climb": d.steer_to(to, up if d.P.speed > 19 else -6)
		else:
			var v: Vector3 = d.P.position - at; v.y = 0
			var dir: Vector3 = Vector3(-v.z, 0, v.x).normalized() - v.normalized() * clampf((v.length() - 34) / 25.0, -1, 1)
			d.steer_to(to if v.length() > 120 else rad_to_deg(atan2(dir.x, -dir.z)), 2, 4)
		if d.ticks - began == 40: await d.snap("%s_%s" % [skill, m])
		await get_tree().physics_frame
	d.note("RESULT lesson over %s after %.0f s" % [d.lesson_move() == "", d.t()]); await d.go(Vector3(0, 180, 1700), 40, 12, 8)
