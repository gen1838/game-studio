extends Node
## STAGED places in flight 1: draws and triangles round Doorstep, how well Barnaby stands out, walls touched. Runs in both builds.
var d: Node
func has_look() -> bool: return has_node("/root/LookSwitch")
func grab() -> Image:
	RenderingServer.force_draw(false); RenderingServer.force_draw(false)
	return get_viewport().get_texture().get_image()
func pose(at: Vector3, yaw: float, pitch: float = 0) -> void:
	d.P.place_at(Transform3D(Basis.from_euler(Vector3(deg_to_rad(pitch), deg_to_rad(-yaw), 0)), at), 30)
func looks() -> Array: return ["new", "old"] if has_look() else ["before"]
func swap() -> void:
	if has_look(): await d.tap(KEY_F2)
func play() -> void:
	await d.wait(0.8); await d.choose("Fly"); await d.until(d.flying, 90)
	var foe: Node3D = Game.world.kites().filter(func(k: Node3D) -> bool: return k != d.P)[0]
	# heaviest places
	for look: String in looks():
		var best := [0, 0, "", ""]
		for a in range(0, 360, 30):
			for r: Array in [[170, 165], [260, 200], [420, 260]]:
				var at := Vector3(-120 + sin(deg_to_rad(a)) * r[0], r[1], 60 + cos(deg_to_rad(a)) * r[0])
				pose(at, rad_to_deg(atan2(-120 - at.x, at.z - 60))); await d.wait(0.15); RenderingServer.force_draw(false); RenderingServer.force_draw(false)
				var n := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME); var m := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
				if n > best[0]: best[0] = n; best[2] = "%s from %d" % [d.plain(at), a]
				if m > best[1]: best[1] = m; best[3] = "%s from %d" % [d.plain(at), a]
		d.note("HEAVIEST %s: draws %d at %s, triangles %d at %s" % [look, best[0], best[2], best[1], best[3]])
		await swap()
	# the rival, against sky, bright cloud, cloud sea, rock
	foe.set_physics_process(false)
	for spot: Array in [["high_sky", Vector3(0, 260, 2700), 0, 12], ["level", Vector3(0, 200, 2700), 0, 0], ["sun_side", Vector3(0, 200, 2700), 90, 4], ["away", Vector3(0, 200, 2700), 180, 4], ["left", Vector3(0, 200, 2700), 270, 4], ["sea", Vector3(0, 260, 2700), 0, -14], ["shrug", Vector3(0, 190, 1800), 0, -2], ["doorstep", Vector3(0, 200, 420), -18, -2]]:
		for far: float in [60.0, 150.0, 300.0]:
			for look: String in looks():
				pose(spot[1], spot[2], spot[3]); await d.wait(0.1)
				var way: Vector3 = -d.P.basis.z
				foe.global_position = d.P.position + way * far + d.P.basis.y * far * 0.10 + d.P.basis.x * far * 0.06; foe.basis = Basis.from_euler(Vector3(0, deg_to_rad(-spot[2]), deg_to_rad(20))); foe.reset_physics_interpolation(); await d.wait(0.05)
				d.P.set_physics_process(false); get_tree().paused = true; foe.show(); var a := grab(); foe.hide(); var b := grab(); foe.show(); get_tree().paused = false; d.P.set_physics_process(true)
				var n := 0; var dark := 0.0; var full := 0.0
				for y in a.get_height():
					for x in a.get_width():
						var p := a.get_pixel(x, y); var q := b.get_pixel(x, y)
						var c := absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b)
						if c > 0.09: n += 1; full += c / 3; dark += p.get_luminance() - q.get_luminance()
				d.note("RIVAL %s %3.0f m %s: %d pixels, mean contrast %.3f, brightness %+.3f" % [spot[0], far, look, n, full / maxi(n, 1), dark / maxi(n, 1)])
				if far == 150.0 and spot[0] in ["level", "sun_side", "sea"]: a.get_region(Rect2i(a.get_width() / 2 - 160, 0, 480, 360)).save_png(d.out + "/rival_%s_%s.png" % [spot[0], look])
				await swap()
			if has_look() and not get_node("/root/LookSwitch").on: await swap()
