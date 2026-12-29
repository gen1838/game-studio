extends Node
## Flight 1 by people who do not do what the card says. QA_CASE chooses.
var d: Node
var had := -1
func watch() -> void:
	while true:
		await d.wait(2)
		if d.flying(): d.note("AT %s h %.0f way %s lesson '%s' step %s" % [d.plain(d.P.position), d.P.position.y, d.plain(Game.world.runner.way), d.lesson_move(), Game.world.runner.piece.step["id"] if Game.world.runner.piece else "-"])
func fly(yaw: float, pitch: float, seconds: float) -> void:
	for i: int in int(seconds * 60):
		if d.flying(): d.steer_to(yaw, pitch)
		await get_tree().physics_frame
func start() -> void:
	await d.wait(0.5); await d.tap(KEY_ENTER)
	if Game.phase == &"harbour": 
		await d.wait(0.5); await d.click_on("Choose a flight"); await d.wait(0.5); await d.click_on("The Letter")
	d.note("flying %s" % await d.until(d.flying, 90)); watch()
func home() -> void:
	await d.go(Vector3(10, 215, 700), 40, 60)
	await d.go(Vector3(0, 185, 330), 40)
	await d.go(Vector3(0, 165, 130), 25, 20, 5, 28)
	await d.land(Vector3(0, 150, 0))
	d.note("harbour %s" % await d.until(func() -> bool: return Game.phase == &"harbour", 30))
	await d.wait(1); d.note("TALK START " + d.talk_text); await d.read_talk("x", false)
	d.note("FLAGS %s" % str(Game.progress["flags"]))
func play() -> void:
	d.style = "mouse"; d.state_every = 60
	var what := OS.get_environment("QA_CASE")
	if what == "drops":     # turns and wobbles, mouse barely moved, then dives into the cloud
		await start(); await d.wait(60); await d.snap("nohands_60"); await d.wait(60); await d.snap("nohands_120")
		d.key(KEY_DOWN, true); await d.until(func() -> bool: return Game.phase == &"down", 40); await d.snap("down"); d.let_go()
		await d.until(d.flying, 10); await d.wait(1); await d.snap("again"); await d.wait(10)
	elif what == "up":
		await start(); d.key(KEY_UP, true); await d.wait(40); await d.snap("up_40"); await d.wait(50); await d.snap("up_90"); await d.wait(40); d.let_go(); await d.snap("up_130")
	elif what == "far":
		await start(); await d.learn(Vector3(0, 200, 2950), 150, false)
		d.note("NOW flies east for ever"); await fly(90, 2, 12); await d.snap("far_12"); await fly(90, 2, 18); await d.snap("far_30"); await fly(90, 2, 60); await d.snap("far_90")
		d.note("NOW flies back the way he came"); await fly(180, 2, 15); await d.snap("back_15"); await fly(180, 2, 60); await d.snap("back_75")
	elif what == "late":    # reaches the last part, then waits until Barnaby has landed, is brought back, lands
		await start(); await d.learn(Vector3(0, 200, 2950), 150, false)
		await d.go(Vector3(0, 180, 1700), 40, 90, 8); await d.go(Vector3(40, 200, 1100), 40, 60)
		d.note("NOW loiters until he is down, then flies far off to be put back")
		await d.circle(Vector3(40, 0, 1140), 999, 45); await fly(90, 3, 100); await d.snap("late_put_back"); await home()
	elif what == "rock":
		await start(); await d.learn(Vector3(0, 200, 2950), 150, false)
		await d.go(Vector3(100, 190, 2000), 10, 60); await d.snap("rock"); await d.wait(3); await d.snap("rock_after"); await d.wait(6)
		d.note("NOW misses the deck, far too fast"); await d.go(Vector3(0, 180, 1700), 40, 90, 8); await d.go(Vector3(40, 240, 900), 40, 60)
		await d.go(Vector3(0, 200, 330), 40); await d.go(Vector3(0, 153, 0), 10, 30); await d.snap("fast_deck"); await d.wait(12); await d.snap("fast_deck_after")
		await d.tap(KEY_ESCAPE); await d.wait(0.3); await d.snap("pause"); await d.tap(KEY_ESCAPE); await d.wait(0.2); await home()
