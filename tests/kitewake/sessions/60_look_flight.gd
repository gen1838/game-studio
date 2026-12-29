extends Node
## Flight 1 from the title to the harbour. QA_STYLE, QA_CLUMSY 0..1, QA_LOOK old = F2 on the title.
## Draws and triangles are noted twice a second. QA_F2=1: F2 at many moments, also in talk, pause, settings, cloud, after a restart and a loss.
var d: Node
var most := [0, 0]
var on := true
func meter(where: String) -> Array:
	RenderingServer.force_draw(false)
	var a := [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)]
	if not where.is_empty() or a[0] > most[0] or a[1] > most[1] or OS.get_environment("QA_ALL"):
		d.note("DRAWS %d TRIANGLES %d at %s %s" % [a[0], a[1], d.plain(d.P.position) if d.P else "-", where])
	most = [maxi(most[0], a[0]), maxi(most[1], a[1])]
	return a
func meters() -> void:
	while on:
		await d.wait(0.5)
		if d.flying(): meter("")
func look() -> bool: return has_node("/root/LookSwitch") and get_node("/root/LookSwitch").on
func f2(where: String, pictures := false) -> void:
	if not has_node("/root/LookSwitch"):
		if pictures: await d.snap(where + "_before")
		return
	var was := look()
	if pictures: await d.snap(where + "_" + ("new" if was else "old"))
	var phase: StringName = Game.phase
	await d.tap(KEY_F2); await d.wait(0.1)
	if pictures: await d.snap(where + "_" + ("new" if look() else "old"))
	d.note("F2 at %s: %s to %s, phase %s to %s" % [where, was, look(), phase, Game.phase])
	await d.tap(KEY_F2); await d.wait(0.1); d.note("F2 back: %s" % look())
func play() -> void:
	d.style = OS.get_environment("QA_STYLE") if OS.get_environment("QA_STYLE") else "mouse"
	d.clumsy = OS.get_environment("QA_CLUMSY").to_float()
	var many := OS.get_environment("QA_F2") == "1"
	await d.wait(0.8); d.note("starts in the new look: %s" % look())
	if OS.get_environment("QA_LOOK") == "old": await d.tap(KEY_F2); await d.wait(0.2)
	if many: await f2("title")
	await d.choose("Fly"); await d.until(d.flying, 90); meters()
	if many: await f2("start", true)
	await d.learn(Vector3(0, 200, 2950), 150, false); d.note("LESSON over at %.0f s" % d.t())
	if many:
		d.key(KEY_DOWN, true); await d.until(func() -> bool: return "cloud" in d.P.flags() or Game.phase == &"down", 40); await f2("cloud_sea", true)
		await d.until(func() -> bool: return Game.phase == &"down", 20); await f2("down"); d.let_go()
		await d.until(d.flying, 10); await d.wait(0.5); await f2("after_loss", true)
		d.key(KEY_R, true); await d.wait(0.8); d.key(KEY_R, false); await d.until(d.flying, 20); await d.wait(0.3); await f2("after_restart", true)
		await d.tap(KEY_ESCAPE); await d.wait(0.3); await f2("pause", true)
		await d.click_on("Settings"); await d.wait(0.4); await f2("settings", true); await d.tap(KEY_ESCAPE); await d.wait(0.3); await d.tap(KEY_ESCAPE) if Game.phase == &"paused" else await d.wait(0.1)
		await d.wait(0.3); d.note("after settings: phase %s" % Game.phase)
		if Game.phase == &"paused": await d.click_on("Fly on"); await d.wait(0.3)
		await d.learn(Vector3(0, 200, 2950), 150, false)
	await d.go(Vector3(0, 180, 1700), 40, 90, 8); await f2("race", true)
	await d.go(Vector3(0, 95, 1545), 20); await d.go(Vector3(40, 160, 1230), 40)
	await d.circle(Vector3(40, 0, 1140), 245, 90, 36); await f2("column", true)
	await d.go(Vector3(10, 215, 700), 30); await d.go(Vector3(5, 205, 600), 30); await f2("small_cloud", true)
	await d.go(Vector3(0, 185, 330), 40); await f2("deck_ahead", true)
	await d.go(Vector3(0, 165, 130), 25, 20, 5, 28); await f2("final", true)
	await d.land(Vector3(0, 150, 0)); await f2("landed", true)
	d.let_go(); d.button(1, false); d.axis(4, 0.0)
	d.note("harbour %s" % await d.until(func() -> bool: return Game.phase == &"harbour", 30)); on = false
	await d.wait(1); await f2("talk", many); await d.click_on("Skip the talk"); await d.wait(0.5); await f2("harbour", many)
	d.note("RESULT flown %s, most draws %d, most triangles %d" % [Game.progress["flights"], most[0], most[1]])
