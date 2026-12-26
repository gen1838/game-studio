extends Node
## Dives from gentle to steep: how much of Tam and the kite stays in the picture, and what lies ahead. Mouse, one restart for each.
var d: Node
func part_inside(box: Rect2, screen: Rect2) -> float:
	return box.intersection(screen).get_area() / maxf(box.get_area(), 1.0) * 100.0
func play() -> void:
	await d.wait(0.5)
	await d.click_on("Choose a flight"); await d.wait(0.4); await d.click_on("The Letter")
	await d.until(d.flying, 5)
	for pitch: int in [0, -10, -20, -30, -45, -60, -80]:
		await d.tap(KEY_R); await d.wait(1.5)
		for i: int in 260:
			if not d.flying(): break
			d.steer_to(0, pitch, 2)
			await get_tree().physics_frame
			if i % 40 == 39:
				var screen := Rect2(Vector2.ZERO, d._disp().size)
				var way: Vector2 = d.screen_box([d.P.position + d.P.velocity.normalized() * 300.0]).position
				d.note("DIVE %d after %.1f s: real pitch %.0f, speed %.0f, height %.0f, Tam %.0f%% inside, wing %.0f%% inside, spot 300 m ahead at %s of %s" % [pitch, i / 60.0, rad_to_deg(asin(d.P.velocity.normalized().y)), d.P.speed, d.P.position.y, part_inside(d.tam_box(), screen), part_inside(d.screen_box(d.P.get_node("Look").tip_points()), screen), way.round(), screen.size])
			if i == 90 or i == 180: await d.snap("dive%d_%d" % [-pitch, i / 90])
