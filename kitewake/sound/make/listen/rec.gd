## Records the running game's buses while a fixed list of events happens, worst moment included. Audio's own check.
## 1. Copy kitewake/ to a scratch folder and put rec.gd and rec.tscn beside project.godot.
## 2. There, set run/main_scene to "res://rec.tscn" and run: godot --headless --path . --import
## 3. godot --headless --path . -- <empty folder>     (76 seconds, real time)
## 4. python3 kitewake/sound/make/make.py check <that folder>
extends Node
var t := 0.0
var step := 0
var out := ""
var speed := 34.0
var recs := {}
var rival: Node3D
var busy := false
var tick := 0
func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	Game.load_progress("")
	Game.pause_without_focus = false
	add_child(load("res://core/main.tscn").instantiate())
	for b: String in ["Master", "Warning", "Bells", "Music", "Air", "Kites"]:
		var r := AudioEffectRecord.new(); r.format = AudioStreamWAV.FORMAT_16_BITS
		AudioServer.add_bus_effect(AudioServer.get_bus_index(b), r); recs[b] = r
	print("buses ", AudioServer.bus_count, " streams ", Sound._it._streams.size(), " master ", AudioServer.get_bus_volume_db(0))
	for r: AudioEffectRecord in recs.values(): r.set_recording_active(true)
func say(what: String) -> void: print("%.2f %s" % [t, what])
func near(x: float, z: float) -> Vector3: 
	var p := Game.world.player; return p.global_position + p.global_basis * Vector3(x, 0, z)
func at(s: float, f: Callable) -> void:
	plan.append([s, f])
var plan := []
func _process(d: float) -> void:
	t += d
	if plan.is_empty():
		at(3, func(): say("flight"); Game.start_flight("first_flight"); rival = Game.world.add_kite(&"rival", null, {}))
		at(9, func(): say("speed 55"); speed = 55.0)
		at(12, func(): say("whistle left, calm music"); rival.global_position = near(-60, 90); Events.attack_warned.emit(rival, Game.world.player))
		at(16, func(): say("full fight"); Sound.layers(3); Sound.music("fight"); busy = true)
		at(21, func(): say("great bell"); Sound.ring("bell_great", Vector3.ZERO))
		at(22, func(): say("whistle right, worst"); rival.global_position = near(70, 80); Events.attack_warned.emit(rival, Game.world.player))
		at(25, func(): say("whistle behind, worst"); rival.global_position = near(3, 110); Events.attack_warned.emit(rival, Game.world.player))
		at(28, func(): say("quiet, stall 14"); busy = false; speed = 14.0; Sound.music("cloud"))
		at(33, func(): say("cloud, 26"); speed = 26.0; Events.cloud_entered.emit(Game.world.player))
		at(37, func(): say("bell ilka 50"); Sound.ring("pilot_ilka", near(30, -40)))
		at(43, func(): say("bell ilka 200"); Sound.ring("pilot_ilka", near(-150, -130)))
		at(49, func(): say("bell ilka 400"); Sound.ring("pilot_ilka", near(0, -390)))
		at(55, func(): say("false 100"); Events.bell_answered.emit(rival, near(60, -80), true))
		at(60, func(): say("fall"); Events.kite_fell.emit(Game.world.player, "check"))
		at(66, func(): say("harbour"); Game.to_harbour())
		at(70, func(): Sound.speaker("ilka"))
		at(72, func(): Sound.speaker("vesna"))
		at(76, func(): done())
	while step < plan.size() and t >= plan[step][0]:
		plan[step][1].call(); step += 1
func _physics_process(_d: float) -> void:
	tick += 1
	var p := Game.world.player
	if p != null and is_instance_valid(p) and p.is_inside_tree() and Game.phase == Game.FLYING:
		p.model.speed = speed
		if p.position.y < 100: p.model.position.y = 300; p.position.y = 300
		if busy:
			if tick % 12 == 0: Events.bolt_fired.emit(p, p.position, Vector3.FORWARD)
			if tick % 15 == 0: Events.bolt_fired.emit(rival, near(4, 60), (near(3, -30) - near(4, 60)).normalized() * 150.0)
			if tick % 20 == 0: Events.bolt_hit.emit(p, rival, 0.0, p.position)
			if tick % 23 == 0: Events.bolt_hit.emit(rival, p, 0.0, rival.position)
			if tick % 90 == 0: Events.kite_slipped.emit(p, Vector2.RIGHT)
func done() -> void:
	for b: String in recs:
		recs[b].set_recording_active(false)
		(recs[b] as AudioEffectRecord).get_recording().save_to_wav(out + "/" + b + ".wav")
	print("done errors?"); get_tree().quit()
