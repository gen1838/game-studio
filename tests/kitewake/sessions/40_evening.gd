extends Node
## A whole evening from the title to the end of flight 3 in one go, on a fresh save. QA_STYLE: mouse, keys or pad.
var d: Node
var warn := 0
## Keeps circling until the game takes the stair as climbed, as somebody would who has understood it.
## Barnaby's fall, picture by picture.
func fall_of(k: Node3D) -> void:
	for i: int in 9:
		if Game.phase != &"flying" or not is_instance_valid(k): return
		d.note("FALLING %d at %s, distance %.0f" % [i, d.plain(k.position), k.position.distance_to(d.P.position)]); await d.snap("fall_%d" % i); await d.wait(0.35)
func stair(at: Vector3, height: float, radius: float) -> void:
	# QA_OLD: the hands of the first two recorded evenings, which circled only until these heights.
	if OS.get_environment("QA_OLD"):
		var old: Array = {172.0: [175, 90], 234.0: [238, 120], 283.0: [290, 120]}[height]
		await d.circle(at, old[0], old[1], radius); d.note("OLD HANDS leave at %.0f, stairs done %d" % [d.P.position.y if d.P else 0.0, d.gates]); return
	var before: int = d.gates
	var end: int = d.ticks + 7200
	while d.ticks < end and d.gates == before and d.flying(): await d.circle(at, 9999, 0.5, radius); await get_tree().physics_frame
	d.note("STAIR done %s at height %.0f, asked %.0f" % [d.gates != before, d.P.position.y if d.P else 0.0, height])
func at_harbour() -> bool: return Game.phase == &"harbour"
func hands_off() -> void:
	d.let_go(); d.axis(0, 0.0); d.axis(1, 0.0); d.axis(4, 0.0); d.axis(5, 0.0); d.button(1, false)
func read(name: String) -> void:
	for i: int in 60:
		if not d.sees("Skip the talk"): break
		await d.wait(2.0)
		if i % 3 == 0 or d.talk_text.begins_with("maud"): await d.snap("%s_%02d" % [name, i])
		if d.style == "mouse": await d.click_on("Next") if d.sees("Next") else await d.tap(KEY_ENTER)
		elif d.style == "pad": await d.pad_tap(JOY_BUTTON_A)
		else: await d.tap(KEY_ENTER)
		await d.wait(0.1)
func every(name: String, seconds: float, count: int, on: Callable) -> void:
	for i: int in count:
		await d.wait(seconds)
		if not on.call(): return
		await d.snap("%s_%02d" % [name, i])
func play() -> void:
	d.style = OS.get_environment("QA_STYLE") if OS.get_environment("QA_STYLE") else "mouse"
	d.note("style %s, text %s, less motion %s" % [d.style, Options.num("text_size"), Options.on("reduce_motion")])
	await d.wait(1.0); await d.snap("title")
	d.watch_words()
	Events.kite_fell.connect(func(k: Node3D, _r: String) -> void:
		if k != d.P: fall_of(k))
	if OS.get_environment("QA_FROM") != "2": await one()
	else: await d.choose("Fly on"); await d.wait(0.6)
	await two()
func one() -> void:
	await d.choose("Fly")
	d.note("flying: %s" % await d.until(d.flying, 60))
	await d.wait(0.5); await d.snap("f1_begin")
	d.note("LESSON FINISHED %s" % await d.learn(Vector3(0, 200, 2950)))
	await d.wait(1.0); await d.snap("f1_race")
	await d.go(Vector3(0, 180, 1700), 40, 90, 8); await d.snap("f1_dive")
	await d.go(Vector3(0, 95, 1545), 20); await d.snap("f1_arch")
	await d.go(Vector3(40, 160, 1230), 40); await d.snap("f1_bowl")
	await d.circle(Vector3(40, 0, 1140), 245, 60, 36); await d.snap("f1_column")
	await d.go(Vector3(40, 240, 950), 30)
	await d.go(Vector3(10, 215, 700), 30); await d.snap("f1_before_cloud")
	await d.go(Vector3(5, 205, 600), 30); await d.snap("f1_in_cloud")
	await d.go(Vector3(0, 185, 330), 40); await d.snap("f1_deck_ahead")
	await d.go(Vector3(0, 165, 130), 25, 20, 5, 28); await d.snap("f1_final")
	await d.land(Vector3(0, 150, 0)); await d.snap("f1_landed"); hands_off()
	d.note("harbour 1: %s" % await d.until(at_harbour, 30)); await d.wait(1)
	await read("talk1"); await d.wait(0.6); await d.snap("harbour1")
func two() -> void:
	await d.choose("Fly on"); await d.wait(1); await read("talk2a")
	d.note("flight 2: %s" % await d.until(d.flying, 60))
	await d.wait(3); await d.snap("f2_start")
	await stair(Vector3(60, 0, -230), 172, 36); await d.snap("f2_first_top")
	await d.go(Vector3(-160, 178, -330), 45, 40); await d.snap("f2_washing")
	await stair(Vector3(-160, 0, -330), 234, 32); await d.snap("f2_washing_top")
	await d.go(Vector3(-430, 230, -70), 45, 40); await d.snap("f2_dark")
	await stair(Vector3(-430, 0, -70), 283, 32); await d.snap("f2_dark_top")
	await d.go(Vector3(-150, 290, 0), 26, 60); await d.wait(0.8); await d.snap("f2_hives")
	await d.go(Vector3(-60, 240, 200), 40, 60, 5, 26); await d.snap("f2_down")
	await d.go(Vector3(0, 190, 330), 40, 60, 5, 26); await d.snap("f2_deck")
	await d.go(Vector3(0, 165, 130), 25, 30, 5, 26)
	await d.land(Vector3(0, 150, 0)); await d.snap("f2_landed"); hands_off()
	d.note("harbour 2: %s" % await d.until(at_harbour, 30)); await d.wait(1)
	await read("talk2b"); await d.wait(0.6); await d.snap("harbour2")
	if not at_harbour(): return
	await d.choose("Fly on"); await d.wait(1); await read("talk3a")
	d.note("flight 3: %s" % await d.until(d.flying, 60))
	var begun: int = d.ticks
	every("f3", 8.0, 40, func() -> bool: return Game.phase in [&"flying", &"down"])
	Events.kite_opened.connect(func(_k: Node3D, _s: float) -> void: d.note("OPEN at %.1f s" % ((d.ticks - begun) / 60.0)))
	await d.fight2(OS.get_environment("QA_LIMIT").to_float() if OS.get_environment("QA_LIMIT") else 400.0, 0.6, true, [Vector3(40, 0, 1140), Vector3(40, 0, 800), Vector3(360, 0, 1240), Vector3(-280, 0, 1240)], 2.5)
	hands_off()
	d.note("FLIGHT 3 took %.0f s, phase %s" % [(d.ticks - begun) / 60.0, Game.phase])
	d.words_result(); await d.wait(1)
	await read("talk3b"); await d.wait(0.6); await d.snap("harbour3")
