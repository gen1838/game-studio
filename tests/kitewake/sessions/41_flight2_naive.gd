extends Node
## Flight 2 by people who do not know that each stair asks for a 270 degree turn. QA_CASE a: goes up the first stair, then
## holds the nose up all the way to the hives and afterwards follows the sign. b: enters each column, but
## weaves left and right in it instead of circling one way.
var d: Node
func turned() -> String:
	var p: Object = Game.world.runner.piece if d.flying() else null
	return "piece %s turned %s" % [p.step["id"], p.get(&"turned")] if p else "none"
func watch() -> void:
	while true:
		await d.wait(5)
		if d.flying(): d.note("AT %s height %.0f, %s, way %s, goal shown '%s'" % [d.plain(d.P.position), d.P.position.y, turned(), d.plain(Game.world.runner.way), str(d._disp().prompt.visible)])
func play() -> void:
	d.style = "keys"
	await d.wait(0.5); await d.tap(KEY_ENTER); await d.wait(0.6); await d.tap(KEY_ENTER); await d.wait(0.6)
	await d.click_on("Skip the talk")
	d.note("flying %s" % await d.until(d.flying, 60)); watch()
	if OS.get_environment("QA_CASE") == "a":
		await d.circle(Vector3(60, 0, -230), 186, 90, 36)
		d.note("NOW nose up in a wide ring round the hives")
		for i: int in 3: 
			for c: Vector3 in [Vector3(-400, 0, -300), Vector3(-400, 0, 200), Vector3(100, 0, 200), Vector3(100, 0, -300)]:
				if d.P and d.P.position.y > 292: break
				await d.go(Vector3(c.x, 320, c.z), 60, 40, 30) if d.flying() and Vector2(d.P.position.x - c.x, d.P.position.z - c.z).length() > 60 else null
				if d.P and d.P.position.y > 230: break
		while d.flying() and d.P.position.y < 292: await d.go(d.P.position + Vector3(0, 30, -60).rotated(Vector3.UP, d.P.model.yaw + 0.6), 5, 1, 30)
		await d.snap("a_up_by_nose")
		await d.go(Vector3(-150, 292, 0), 24, 60); await d.wait(1); await d.snap("a_at_hives")
		await d.wait(6)
		for k: int in 3:
			var way: Vector3 = Game.world.runner.way
			d.note("follows the sign to %s" % d.plain(way))
			if way == Vector3.INF: way = Vector3(-160, 250, -330)
			await d.go(Vector3(way.x, maxf(d.P.position.y - 5, 200), way.z), 40, 60); await d.snap("a_sign_%d" % k)
			await d.circle(Vector3(way.x, 0, way.z), 999, 25, 34); await d.snap("a_sign_%d_after" % k)
			await d.go(Vector3(-150, 290, 0), 30, 40)
	else:
		for at: Vector3 in [Vector3(60, 0, -230), Vector3(-160, 0, -330)]:
			await d.go(Vector3(at.x, d.P.position.y + 10, at.z), 50, 60)
			var side := 1.0
			for i: int in 24:
				if not d.flying(): return
				side = -side
				var aim: float = d.aim_at(Vector3(at.x, 0, at.z)).x + side * 25
				for t: int in 150:
					if d.flying(): d.steer_to(d.aim_at(Vector3(at.x, 0, at.z)).x + side * 25, 4, 4)
					await get_tree().physics_frame
				if d.gates > (0 if at.x > 0 else 1): break
			d.note("WEAVING at %s: gates %d, %s" % [d.plain(at), d.gates, turned()]); await d.snap("b_%d" % int(at.x))
	d.note("RESULT gates %d, %s" % [d.gates, turned()])
