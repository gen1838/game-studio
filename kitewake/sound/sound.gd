class_name Sound
extends Node
## Everything you hear. Listens to Events and reads the world; it never changes the game.
## Lives as long as the game (sound.tscn, made by core/main.gd). Levels are in mix.json, notes in theme.json.
##
## Call from anywhere, also in tests without sound, where nothing happens:
##   Sound.speaker("ilka")          the one sound of a speaker, when a harbour line begins
##   Sound.text_tick()              for each few letters shown
##   Sound.play("sign")             any cue in mix.json
##   Sound.ring("theme_bell_3", at) any bell file, from a place, after real travel time
##   Sound.music("fall")            fixes the music until the next flight or phase; "" is silence
##   Sound.music_auto()             gives the choice back
##   Sound.layers(3)                how many layers of the crossing (or a fight) play, 1 to 4
##   Sound.harbour("ladle")         whose machine turns in the harbour; without it, the last island you were near
##   Sound.machine_stops("ladle")   Ilka lets the bellows go: heard once, then quiet. Any other machine just fades
##   Sound.still(true)              on a deck: no wind at all, and the harbour's machine alone, until still(false)
##   Sound.play("tally")            one clack of the Tally, for one kite home
## A flight may name its music in its own file: "music": "crossing", or "" for silence.
## Every island with a machine in mix.json has its voice at its harbour by itself, up to the flight named there.
## A flight keeps one quiet with "changes": {"sunday": {"machine": "stopped"}}.

const FILES := "res://sound/files/"
const PILOTS: Array[String] = ["maud", "fergus", "ilka", "pasco", "barnaby", "tam", "vesna", "jory"]
## Notes above or below Tam's bell for people without a bell of their own, all from the same five notes.
const STRANGERS: Array[int] = [-12, -10, -7, -5, -3, 0, 2, 5]
const MAP := "res://flights/map.json"
const SILENT := -80.0
const FLAT_VOICES := 20
const PLACED_VOICES := 16

static var _it: Sound = null

var _mix: Dictionary = {}
var _streams: Dictionary[String, AudioStream] = {}
var _rng := RandomNumberGenerator.new()
## Seconds of this scene's own clock, and seconds of flying: the second stands still in a pause.
var _now := 0.0
var _air_now := 0.0

var _flat: Array[Dictionary] = []
var _placed: Array[Dictionary] = []
var _cue_ready: Dictionary[String, float] = {}
var _last_take: Dictionary[String, int] = {}

## Bells on their way: {"at", "place", "file", "db", "pitch", "reach", "great"}.
var _coming: Array[Dictionary] = []
var _rang: Dictionary[int, float] = {}

var _duck_until: Dictionary[String, float] = {}
var _duck_now: Dictionary[String, float] = {}
var _duckers: Dictionary[String, AudioEffectAmplify] = {}
var _cloud_filter: AudioEffectLowPassFilter = null

var _loops: Dictionary[String, AudioStreamPlayer] = {}
## Every other kite in the air: {"kite", "player"}.
var _rushes: Array[Dictionary] = []
var _in_cloud := false
## Asked for by a flight, and how far it has come: 0 the usual wind, 1 none.
var _still := false
var _still_part := 0.0
var _cloud_part := 0.0

var _pieces: Dictionary[String, Dictionary] = {}
var _wanted := ""
var _fixed := false
var _layers := 1
var _fight_until := -1.0
var _fight_from := 0.0

## Attackers whose warning is on, by instance id.
var _attackers: Dictionary[int, bool] = {}
## The player that carries the whistle now, or null.
var _whistle: AudioStreamPlayer = null

## Island machines of this flight: {"id", "place", "player"}.
var _machines: Array[Dictionary] = []
var _stopped: Dictionary[String, bool] = {}
## The present or last flight's place in the story, from its file.
var _order := 1
var _near_island := "doorstep"
var _home_machine: AudioStreamPlayer = null
var _next_steam := 0.0

var _bolts: Array[Dictionary] = []
var _shots := -1
var _hull := 0.0
var _hurt := 0
var _was_hit := 0


func _enter_tree() -> void:
	_it = self


func _exit_tree() -> void:
	for player: Node in get_children():
		player.call(&"stop")
	# The sound thread lets go of a stream only while it mixes, and Godot reports a leak if the game ends first.
	# So wait for four mixes: about a tenth of a second, 0.4 at most.
	var mixes := 0
	var before := AudioServer.get_time_since_last_mix()
	for i: int in 200:
		OS.delay_msec(2)
		var since := AudioServer.get_time_since_last_mix()
		if since < before:
			mixes += 1
			if mixes == 4:
				break
		before = since
	if _it == self:
		_it = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.seed = 20261225
	_mix = JSON.parse_string(FileAccess.get_file_as_string("res://sound/mix.json"))
	_make_buses()
	_make_voices()
	_load_files()
	_make_loops()
	_make_pieces()
	_listen()
	_volumes_from_settings()
	_phase(&"", Game.phase)


# ---- For everyone -------------------------------------------------------------------------------

static func play(cue: String, db := 0.0, pitch := 1.0) -> void:
	if _it != null:
		_it._play(cue, db, pitch)


## In the harbour, when somebody begins to speak. `who` is the id in story/names.json.
static func speaker(who: String) -> void:
	if _it != null and _it._streams.has("speaker_%s.wav" % who):
		_it._play("speaker", 0.0, 1.0, "speaker_%s.wav" % who)


static func text_tick() -> void:
	play("text")


## A bell from a place: "harbour_ladle", "bell_great", "pilot_maud", "theme_bell_3". Heard after real travel time.
static func ring(what: String, place: Vector3, db := 0.0) -> void:
	if _it != null:
		_it._send_bell(what, place, db)


## How long sound needs from a place to the listener, for a glow that should come with it.
static func travel_time(place: Vector3) -> float:
	return (_it._ear().origin.distance_to(place) if _it != null else 0.0) / Rules.num("later.bell_sound_speed")


static func music(piece: String) -> void:
	if _it != null:
		_it._fixed = true
		_it._want(piece)


static func music_auto() -> void:
	if _it != null:
		_it._fixed = false
		_it._choose_music()


static func layers(count: int) -> void:
	if _it != null:
		_it._layers = clampi(count, 1, 4)


## Whose machine is heard in the harbour. The id of the island in flights/map.json.
static func harbour(island: String) -> void:
	if _it != null:
		_it._near_island = island


static func machine_stops(island: String) -> void:
	if _it != null:
		_it._stop_machine(island)


## No wind while the kite stands on a deck, so that its harbour's machine is heard alone. In the air there is
## always wind. It ends with still(false), another flight, a restart, the harbour or the title.
static func still(on: bool) -> void:
	if _it != null:
		_it._still = on


# ---- Setting up ---------------------------------------------------------------------------------

func _make_buses() -> void:
	for bus: String in _mix["buses"]:
		if AudioServer.get_bus_index(bus) >= 0:
			continue
		var index := AudioServer.bus_count
		AudioServer.add_bus()
		AudioServer.set_bus_name(index, bus)
		AudioServer.set_bus_send(index, _mix["buses"][bus]["to"])
		AudioServer.set_bus_volume_db(index, _mix["buses"][bus]["db"])
	# Ducking is an effect, so that the player's own volume settings stay as they are.
	for bus: String in ["Music", "Air", "Kites", "Bells", "Voices"]:
		var index := AudioServer.get_bus_index(bus)
		if bus == "Air" and _cloud_filter == null:
			_cloud_filter = AudioEffectLowPassFilter.new()
			_cloud_filter.cutoff_hz = 20000.0
			AudioServer.add_bus_effect(index, _cloud_filter)
		var amplify := AudioEffectAmplify.new()
		AudioServer.add_bus_effect(index, amplify)
		_duckers[bus] = amplify
		_duck_now[bus] = 0.0
	var far := AudioServer.get_bus_index("BellsFar")
	if AudioServer.get_bus_effect_count(far) == 0:
		var dull := AudioEffectLowPassFilter.new()
		dull.cutoff_hz = 3800.0
		AudioServer.add_bus_effect(far, dull)
		var room := AudioEffectReverb.new()
		room.room_size = 0.85
		room.damping = 0.55
		room.dry = 0.55
		room.wet = 0.45
		room.predelay_msec = 40.0
		AudioServer.add_bus_effect(far, room)
	if AudioServer.get_bus_effect_count(0) == 0:
		var limit := AudioEffectHardLimiter.new()
		limit.ceiling_db = -1.0
		limit.release = 0.12
		AudioServer.add_bus_effect(0, limit)


func _make_voices() -> void:
	for i: int in FLAT_VOICES:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_flat.append({"player": player, "tier": 9, "since": 0.0})
	for i: int in PLACED_VOICES:
		var player := AudioStreamPlayer3D.new()
		# Distance is worked out here, so that a bell's loudness is a promise and not a side effect.
		player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
		player.panning_strength = 1.8
		add_child(player)
		_placed.append({"player": player, "tier": 9, "since": 0.0})


func _load_files() -> void:
	var missing := 0
	for file: String in ResourceLoader.list_directory(FILES):
		var stream := load(FILES + file) as AudioStream
		if stream == null:
			missing += 1
		else:
			_streams[file] = stream
	if missing > 0 or _streams.is_empty():
		push_error("Sound: %d files loaded, %d did not" % [_streams.size(), missing])


func _looped(file: String) -> AudioStream:
	var stream: AudioStream = _streams.get(file)
	if stream is AudioStreamOggVorbis:
		stream.loop = true
	return stream


func _make_loops() -> void:
	for each: Array in [["calm", "wind_calm.ogg"], ["level", "wind_level.ogg"], ["fast", "wind_fast.ogg"], ["flutter", "flutter.ogg"], ["luff", "luff.ogg"], ["warm", "air_warm.ogg"], ["sinking", "air_sinking.ogg"], ["harbour", "harbour_air.ogg"], ["gears", "gears.ogg"]]:
		var player := AudioStreamPlayer.new()
		player.stream = _looped(each[1])
		player.bus = &"Kites" if each[0] in ["flutter", "luff"] else &"Air"
		player.volume_db = SILENT
		add_child(player)
		_loops[each[0]] = player
	_home_machine = AudioStreamPlayer.new()
	_home_machine.bus = &"Air"
	_home_machine.volume_db = SILENT
	add_child(_home_machine)


func _make_pieces() -> void:
	for piece: String in _mix["music"]:
		if not _mix["music"][piece] is Dictionary:
			continue
		var together := AudioStreamSynchronized.new()
		var files: Array = _mix["music"][piece]["files"]
		together.stream_count = files.size()
		for i: int in files.size():
			together.set_sync_stream(i, _looped(files[i]))
			together.set_sync_stream_volume(i, 0.0 if i == 0 else SILENT)
		var player := AudioStreamPlayer.new()
		player.stream = together
		player.bus = &"Music"
		player.volume_db = SILENT
		add_child(player)
		var gains: Array[float] = []
		gains.resize(files.size())
		_pieces[piece] = {"player": player, "stream": together, "gain": 0.0, "layers": gains, "left_at": 0.0}


## The settings screen may have run before the buses were there.
func _volumes_from_settings() -> void:
	if not ResourceLoader.exists("res://ui/options.gd"):
		return
	var options: GDScript = load("res://ui/options.gd")
	var buses: Variant = options.get_script_constant_map().get("BUSES")
	if not buses is Dictionary:
		return
	for key: String in buses:
		var bus := AudioServer.get_bus_index(buses[key])
		if bus >= 0:
			var volume := float(options.call(&"num", key))
			AudioServer.set_bus_volume_linear(bus, volume)
			AudioServer.set_bus_mute(bus, volume <= 0.0)


func _listen() -> void:
	Events.phase_changed.connect(_phase)
	Events.flight_started.connect(_flight_started)
	Events.kite_added.connect(_kite_added)
	Events.kite_removed.connect(_kite_removed)
	Events.kite_stalled.connect(func(kite: Node3D) -> void: _at_kite("stall", kite, 40.0))
	Events.kite_recovered.connect(func(kite: Node3D) -> void: _at_kite("recover", kite, 0.0))
	Events.cloud_entered.connect(func(kite: Node3D) -> void: _cloud(kite, true))
	Events.cloud_left.connect(func(kite: Node3D) -> void: _cloud(kite, false))
	Events.landed.connect(func(kite: Node3D, speed: float) -> void:
		var hard := clampf(speed / Rules.num("flight.landing_speed_max"), 0.0, 1.0)
		_at_kite("land", kite, 60.0, lerpf(-8.0, 0.0, hard)))
	Events.took_off.connect(func(kite: Node3D) -> void: _at_kite("take_off", kite, 40.0))
	Events.kite_slipped.connect(func(kite: Node3D, _direction: Vector2) -> void: _at_kite("slip", kite, 60.0))
	Events.bolt_fired.connect(_bolt_fired)
	Events.bolt_hit.connect(_bolt_hit)
	Events.shots_empty.connect(func(kite: Node3D) -> void:
		if _is_player(kite):
			_play("spring_empty"))
	Events.attack_warned.connect(_warned)
	Events.attack_ended.connect(_attack_ended)
	Events.attack_dodged.connect(func(kite: Node3D, _by: Node3D) -> void:
		if _is_player(kite):
			_play("spring_burst"))
	Events.kite_opened.connect(func(kite: Node3D, _seconds: float) -> void:
		if _is_here(kite) and not _is_player(kite):
			_play("opened"))
	Events.kite_closed.connect(func(kite: Node3D) -> void:
		if _is_here(kite) and not _is_player(kite):
			_play("closed"))
	Events.hull_changed.connect(_hull_changed)
	Events.kite_fell.connect(_fell)
	Events.bell_rung.connect(_bell_rung)
	Events.bell_answered.connect(_bell_answered)
	Events.line_thrown.connect(func(kite: Node3D) -> void: _at_kite("line_throw", kite, 60.0))
	Events.line_caught.connect(func(kite: Node3D, _what: String) -> void: _at_kite("line_catch", kite, 60.0))
	Events.goal_changed.connect(func(_key: String) -> void: _play("goal"))
	Events.gate_passed.connect(func(kite: Node3D, _index: int) -> void:
		if _is_player(kite):
			_play("gate"))
	# The text is a key of story/lines.json, or the words themselves. A letter is read: the ui plays its paper.
	Events.line_spoken.connect(func(_who: String, text: String) -> void:
		var letter := Words.has(text) and str(Words.line(text).get("where", "")) == "letter"
		if Game.phase == Game.FLYING and not letter:
			_play("horn"))
	get_viewport().gui_focus_changed.connect(func(_control: Control) -> void: _play("ui_move"))
	get_tree().node_added.connect(func(node: Node) -> void:
		if node is BaseButton:
			node.pressed.connect(func() -> void: _play("ui_accept")))


# ---- What happens -------------------------------------------------------------------------------

## False for a kite or bell of a flight that is over. The world takes its nodes out of the tree at once and
## frees them at the end of the tick, and until then signals about them still arrive. They have no place any
## more, and what they say must not reach the next flight. Ask here first in every listener that gets a node,
## except where something ends: an end always counts.
func _is_here(node: Node3D) -> bool:
	return is_instance_valid(node) and node.is_inside_tree()


func _is_player(kite: Node3D) -> bool:
	return kite != null and Game.world != null and kite == Game.world.player


## The listener: the camera in use, or the middle of the world.
func _ear() -> Transform3D:
	var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
	return camera.global_transform if camera != null else Transform3D.IDENTITY


func _phase(_from: StringName, to: StringName) -> void:
	var frozen := to == Game.PAUSED
	for voice: Dictionary in _flat + _placed:
		if voice["player"].bus != &"Menu" and voice["player"].bus != &"Voices":
			voice["player"].stream_paused = frozen
	if to == Game.HARBOUR or to == Game.TITLE:
		_quiet()
		_fixed = false
	if not frozen:
		_choose_music()


func _flight_started(_flight: String, _seed_value: int) -> void:
	_quiet()
	_fixed = false
	_layers = 1
	_stopped.clear()
	_place_machines()
	_choose_music()


## Forgets the last flight.
func _quiet() -> void:
	_coming.clear()
	_rang.clear()
	_bolts.clear()
	_in_cloud = false
	_still = false
	_fight_until = -1.0
	_attackers.clear()
	_end_whistle()
	_clear_machines()
	_shots = -1
	_hurt = 0
	_was_hit = 0
	_duck_until.clear()
	for voice: Dictionary in _placed:
		voice["player"].stop()


func _kite_added(kite: Node3D) -> void:
	# After a restart those of the old flight are still in the list, and would take the places.
	_forget_rushes()
	# Announced before the world knows its player, so the name decides.
	if kite.name == &"player" or _rushes.size() >= 6:
		return
	var player := AudioStreamPlayer3D.new()
	player.stream = _looped("kite_rush.ogg")
	player.bus = &"Kites"
	player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
	player.panning_strength = 1.5
	player.volume_db = SILENT
	add_child(player)
	_rushes.append({"kite": kite, "player": player})


func _kite_removed(kite: Node3D) -> void:
	for i: int in range(_rushes.size() - 1, -1, -1):
		if _rushes[i]["kite"] == kite:
			_rushes[i]["player"].queue_free()
			_rushes.remove_at(i)


## The world clears a flight without saying goodbye to each kite.
func _forget_rushes() -> void:
	for i: int in range(_rushes.size() - 1, -1, -1):
		# Not handed to _is_here: a freed kite cannot be passed on as a Node3D.
		if not is_instance_valid(_rushes[i]["kite"]) or not _rushes[i]["kite"].is_inside_tree():
			_rushes[i]["player"].queue_free()
			_rushes.remove_at(i)


func _cloud(kite: Node3D, inside: bool) -> void:
	if _is_player(kite):
		_in_cloud = inside
		_play("cloud_in" if inside else "cloud_out")
		_choose_music()


## The one sound that must be heard. It says from which side: left, right, or straight behind (or ahead).
func _warned(kite: Node3D, target: Node3D) -> void:
	if not _is_here(kite):
		return
	if not _is_player(target):
		# A friend's call is no attack whistle, or you would slip away from your own help. It carries farther.
		if kite.has_method(&"is_friend") and kite.call(&"is_friend"):
			_play_at("got_him", kite.global_position, 500.0)
		else:
			_play_at("whistle_other", kite.global_position, 250.0)
		return
	var ear := _ear()
	var way := ear.basis.inverse() * (kite.global_position - ear.origin)
	var side := way.x / maxf(Vector2(way.x, way.z).length(), 0.001)
	_attackers[kite.get_instance_id()] = true
	_play("whistle_behind" if absf(side) < 0.17 else ("whistle_right" if side > 0.0 else "whistle_left"))
	_duck("warning")
	if _fight_until < _air_now:
		_fight_from = _air_now
	_fight_until = _air_now + float(_mix["music"]["fight_over_after"])
	_choose_music()


## The danger is over. A whistle that still sounds would now be a lie, so it fades, and the rest comes back.
func _attack_ended(kite: Node3D) -> void:
	if not _attackers.erase(kite.get_instance_id()):
		return
	if _attackers.is_empty():
		_end_whistle()
		_duck_until.erase("warning")
	if _fight_until > 0.0:
		_fight_until = _air_now + float(_mix["music"]["fight_over_after"])


func _end_whistle() -> void:
	if _whistle != null and _whistle.playing and _whistle.bus == &"Warning":
		var fading := _whistle
		var fade := create_tween()
		fade.tween_property(fading, ^"volume_db", SILENT, 0.08)
		fade.tween_callback(fading.stop)
	_whistle = null


func _bolt_fired(kite: Node3D, from: Vector3, velocity: Vector3) -> void:
	if not _is_here(kite):
		return
	if _is_player(kite):
		_play("fire")
		return
	_play_at("fire_other", from, 260.0)
	_bolts.append({"place": from, "velocity": velocity, "left": Rules.num("player_arms.bolt_life"), "near": INF})


func _bolt_hit(kite: Node3D, by: Node3D, _damage: float, place: Vector3) -> void:
	if not _is_here(kite):
		return
	if _is_player(kite):
		_was_hit = 3
		_play("hit_you")
		if not _bolts.is_empty():
			_bolts.pop_front()
	elif _is_player(by):
		_play("hit_them")
	else:
		_play_at("hit_far", place, 200.0)


func _hull_changed(kite: Node3D, hull: float) -> void:
	if not _is_player(kite):
		return
	if hull < _hull:
		_hurt = 2
		var full := Rules.num("player_kite.hull")
		for mark: float in [0.5, 0.25]:
			if _hull > full * mark and hull <= full * mark:
				_play("tear")
	_hull = hull


func _fell(kite: Node3D, _reason: String) -> void:
	if not _is_here(kite):
		return
	if _is_player(kite):
		_play("fall_you")
		_want("")
	else:
		_play_at("fall_them", kite.global_position, 300.0)
		_fight_until = minf(_fight_until, _air_now + 3.0)


func _bell_rung(kite: Node3D, place: Vector3) -> void:
	if not _is_here(kite):
		return
	if _is_player(kite):
		var player := _voice(_flat, 1)
		if player != null:
			_start(player, "pilot_tam.ogg", float(_mix["bells"]["own_db"]), 1.0, &"Bells")
	elif _first_ring(kite):
		_send_pilot_bell(kite, place)


## Without a kite it is a stranger's bell, and that is heard.
func _bell_answered(kite: Node3D, place: Vector3, false_bell: bool) -> void:
	if kite != null and not _is_here(kite):
		return
	var reef := _reef_bell(kite, false_bell)
	if reef != "":
		# Louder than the whole one, whose long ring would cover its second stroke from the first pair's 313 m.
		_send_bell(reef, place, float(_mix["bells"]["cracked_db"]) if "_cracked_" in reef else 0.0)
	elif false_bell:
		_send_bell("bell_false", place)
	elif kite == null or _first_ring(kite):
		_send_pilot_bell(kite, place)


## Ilka's bells on the reef, "whole_1" and "cracked_1" to 4: a whole one says it once, a cracked one twice. A cracked
## one that is too far to tell sounds whole, on its own note. The two of a pair have different notes, so that the ear
## can follow each, and whether the whole one is the higher changes with every pair: the note gives nothing away.
## "cracked" without a number is no reef bell but the one Fergus carries, bell_false.
static func _reef_bell(kite: Node3D, cracked: bool) -> String:
	var parts := PackedStringArray() if kite == null else str(kite.get_meta(&"who", kite.name)).to_lower().trim_prefix("bell_").split("_")
	if parts.size() != 2 or parts[0] not in ["whole", "cracked"] or not parts[1].is_valid_int():
		return ""
	var high := (parts[1].to_int() % 2 == 1) == (parts[0] == "whole")
	return "reef_%s_%s" % ["cracked" if cracked else "whole", "high" if high else "low"]


## The same stroke may arrive as bell_rung and as bell_answered. It sounds once.
func _first_ring(kite: Node3D) -> bool:
	var id := kite.get_instance_id()
	if _air_now < _rang.get(id, -1.0):
		return false
	_rang[id] = _air_now + float(_mix["bells"]["again"])
	return true


## Whose bell: the meta "who", else the node's name. A harbour's id ("ladle") rings that harbour's bell,
## a pilot's name anywhere inside rings the pilot's, anybody else has a stranger's note.
func _send_pilot_bell(kite: Node3D, place: Vector3) -> void:
	var called := "" if kite == null else str(kite.get_meta(&"who", kite.name)).to_lower().trim_prefix("bell_")
	# "harbour_air" is the wind there, not a bell.
	if called != "air" and _streams.has("harbour_%s.ogg" % called):
		_send_bell("harbour_" + called, place)
		return
	for pilot: String in PILOTS:
		if pilot in called:
			_send_bell("pilot_" + pilot, place)
			return
	var step: int = STRANGERS[absi(called.hash()) % STRANGERS.size()]
	_send_bell("pilot_tam", place, 0.0, 2.0 ** (step / 12.0))


func _send_bell(what: String, place: Vector3, db := 0.0, pitch := 1.0) -> void:
	if not _streams.has(what + ".ogg"):
		push_error("Sound: no bell called %s" % what)
		return
	var great := what == "bell_great"
	var reach := float(_mix["bells"]["reach_harbour"]) if great or what.begins_with("harbour_") else Rules.num("later.bell_reach")
	var wait := 0.0 if great else travel_time(place)
	_coming.append({"at": _air_now + wait, "place": place, "file": what + ".ogg", "db": db, "pitch": pitch, "reach": reach, "great": great})


## A bell arrives. Farther means softer, duller and more echo; beyond its reach it fades to nothing.
func _arrive(bell: Dictionary) -> void:
	var rules: Dictionary = _mix["bells"]
	if bell["great"]:
		var everywhere := _voice(_flat, 1)
		if everywhere != null:
			_start(everywhere, bell["file"], bell["db"] + float(rules["db"]) + 2.0, 1.0, &"Bells")
		_duck("great")
		return
	var ear := _ear()
	var far := ear.origin.distance_to(bell["place"])
	var db := bell_db(far, bell["reach"], float(rules["half_every"])) + float(rules["db"]) + float(bell["db"])
	if db < -45.0:
		return
	var echo := clampf(inverse_lerp(float(rules["wet_from"]), float(rules["wet_full"]), far), 0.15, 1.0)
	for part: Array in [[&"Bells", 1.0 - echo], [&"BellsFar", echo]]:
		if part[1] <= 0.02:
			continue
		var player := _voice(_placed, 1) as AudioStreamPlayer3D
		if player != null:
			player.global_position = bell["place"]
			_start(player, bell["file"], db + linear_to_db(sqrt(part[1])), bell["pitch"], part[0])
	_duck("bell")


## Loudness against distance: 0 near, about 6 dB less for each further `half_every` metres at first, then slower.
static func bell_db(far: float, reach: float, half_every: float) -> float:
	var over := clampf((far - reach) / (reach * 0.25), 0.0, 1.0)
	return -6.0 * log(1.0 + far / half_every) / log(2.0) + linear_to_db(maxf(1.0 - over, 0.0001))


# ---- Playing one sound --------------------------------------------------------------------------

func _at_kite(cue: String, kite: Node3D, reach: float, db := 0.0) -> void:
	if not _is_here(kite):
		return
	if _is_player(kite):
		_play(cue, db)
	elif reach > 0.0:
		_play_at(cue, kite.global_position, reach, db)


func _play(cue: String, db := 0.0, pitch := 1.0, file := "") -> void:
	var how := _allowed(cue)
	if how.is_empty():
		return
	var player := _voice(_flat, int(how["tier"]))
	if player != null:
		if how["bus"] == "Warning":
			_whistle = player
		_start(player, _take(cue, how) if file.is_empty() else file, float(how["db"]) + db, pitch * _pitch(how), StringName(how["bus"]))


## From a place, without travel time. Fades out evenly in dB until `reach` metres.
func _play_at(cue: String, place: Vector3, reach: float, db := 0.0) -> void:
	var far := _ear().origin.distance_to(place)
	if far > reach:
		return
	var how := _allowed(cue)
	if how.is_empty():
		return
	var player := _voice(_placed, int(how["tier"])) as AudioStreamPlayer3D
	if player != null:
		player.global_position = place
		_start(player, _take(cue, how), float(how["db"]) + db - 24.0 * far / reach, _pitch(how), StringName(how["bus"]))


func _allowed(cue: String) -> Dictionary:
	var how: Dictionary = _mix["cues"].get(cue, {})
	if how.is_empty():
		push_error("Sound: no cue called %s" % cue)
		return {}
	if _now < _cue_ready.get(cue, 0.0):
		return {}
	_cue_ready[cue] = _now + float(how.get("wait", 0.05))
	return how


func _take(cue: String, how: Dictionary) -> String:
	var files: Array = how["files"]
	var pick := 0
	if files.size() > 1:
		pick = (_last_take.get(cue, 0) + _rng.randi_range(1, files.size() - 1)) % files.size()
		_last_take[cue] = pick
	return files[pick]


func _pitch(how: Dictionary) -> float:
	var vary := float(how.get("vary", 0.0))
	return float(how.get("pitch", 1.0)) * (1.0 + _rng.randf_range(-vary, vary))


## A free player, or the one of the least important, oldest sound. Never takes from something more important.
func _voice(pool: Array[Dictionary], tier: int) -> Node:
	var worst: Dictionary = {}
	for voice: Dictionary in pool:
		if not voice["player"].playing:
			worst = voice
			break
		if worst.is_empty() or voice["tier"] > worst["tier"] or (voice["tier"] == worst["tier"] and voice["since"] < worst["since"]):
			worst = voice
	if worst["player"].playing and worst["tier"] < tier:
		return null
	worst["tier"] = tier
	worst["since"] = _now
	return worst["player"]


func _start(player: Node, file: String, db: float, pitch: float, bus: StringName) -> void:
	player.stop()
	player.stream = _streams.get(file)
	player.volume_db = db
	player.pitch_scale = maxf(pitch, 0.05)
	player.bus = bus
	player.stream_paused = false
	if player.stream != null:
		player.play()


# ---- Every tick ---------------------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if Game.phase == Game.PAUSED:
		return
	_air_now += delta
	for i: int in range(_coming.size() - 1, -1, -1):
		if _coming[i]["at"] <= _air_now:
			_arrive(_coming.pop_at(i))
	var kite := _player()
	if kite == null:
		return
	_watch_bolts(kite, delta)
	_watch_spring(kite)
	_hurt = maxi(_hurt - 1, 0)
	_was_hit = maxi(_was_hit - 1, 0)
	if _hurt == 1 and _was_hit == 0:
		_play("rock")
	if _fight_until > 0.0:
		if _air_now > _fight_until and _attackers.is_empty():
			_fight_until = -1.0
			_choose_music()
		elif _wanted == "fight" and not _fixed:
			_layers = _fight_layers(kite)


func _player() -> Node3D:
	var kite: Node3D = Game.world.player if Game.world != null else null
	return kite if is_instance_valid(kite) and kite.is_inside_tree() else null


## A bolt that misses you: heard where it comes closest.
func _watch_bolts(kite: Node3D, delta: float) -> void:
	for i: int in range(_bolts.size() - 1, -1, -1):
		var bolt := _bolts[i]
		bolt["place"] += bolt["velocity"] * delta
		bolt["left"] -= delta
		var near := kite.global_position.distance_to(bolt["place"])
		if near > bolt["near"]:
			if bolt["near"] < 14.0:
				_play_at("bolt_pass", bolt["place"], 90.0)
			_bolts.remove_at(i)
		elif bolt["left"] <= 0.0:
			_bolts.remove_at(i)
		else:
			bolt["near"] = near


## One click for each shot wound, rising a little, so the ear knows how full the spring is.
func _watch_spring(kite: Node3D) -> void:
	var found: Variant = kite.get(&"shots")
	if not (found is float or found is int):
		return
	var shots := int(found)
	var full := int(Rules.num("player_arms.spring_size"))
	if _shots >= 0 and shots > _shots:
		if shots >= full:
			_play("spring_full")
		else:
			_play("spring", 0.0, 2.0 ** ((shots - full * 0.5) / 18.0))
	_shots = shots


func _fight_layers(kite: Node3D) -> int:
	var hull: Variant = kite.get(&"hull")
	if (hull is float or hull is int) and hull <= Rules.num("player_kite.hull") * 0.4:
		return 3
	for rush: Dictionary in _rushes:
		if is_instance_valid(rush["kite"]) and rush["kite"].get(&"hull") != null and float(rush["kite"].get(&"hull")) <= Rules.num("first_rival.hull") * 0.4:
			return 3
	return 2 if _air_now - _fight_from > 12.0 else 1


func _process(delta: float) -> void:
	_now += delta
	_blend_air(delta)
	_blend_ducks(delta)
	_blend_music(delta)


# ---- Wind ---------------------------------------------------------------------------------------

func _blend_air(delta: float) -> void:
	var air: Dictionary = _mix["air"]
	var kite := _player()
	var flying := kite != null and Game.phase in [Game.FLYING, Game.DOWN]
	var speed := 0.0
	if flying:
		var found: Variant = kite.get(&"speed")
		speed = float(found) if found is float or found is int else 0.0
	var aground := flying and _landed(kite)
	_still_part = move_toward(_still_part, 1.0 if _still and aground else 0.0, delta / float(air["still_seconds"]))
	for kind: String in ["calm", "level", "fast", "luff", "flutter"]:
		var part := _on_line(air[kind]["speeds"], speed) if flying else 0.0
		if kind in ["luff", "flutter"]:
			part = 0.0 if aground else part
		else:
			_loops[kind].pitch_scale = 1.0 + (speed - 34.0) / 10.0 * float(air["pitch_per_10"])
			part = sin(part * PI * 0.5) * (1.0 - _still_part)
		_fade(_loops[kind], part, float(air[kind]["db"]), delta, 0.25)
	# The air itself, not the climb: whoever climbs on his own speed hears only the wind grow thin.
	var lift := Air.sample(kite.position).lift if flying and not aground else 0.0
	_fade(_loops["warm"], _on_line(air["warm"]["lifts"], lift), float(air["warm"]["db"]), delta, 0.9)
	_fade(_loops["sinking"], _on_line(air["sinking"]["lifts"], -lift), float(air["sinking"]["db"]), delta, 0.9)
	_blend_machines(delta, flying)
	_fade(_loops["harbour"], 1.0 if Game.phase == Game.HARBOUR else (0.5 if Game.phase == Game.TITLE else 0.0), float(air["harbour"]["db"]), delta, 1.5)

	_cloud_part = move_toward(_cloud_part, 1.0 if _in_cloud and flying else 0.0, delta / 0.6)
	_cloud_filter.cutoff_hz = 20000.0 * (float(air["cloud_cut"]) / 20000.0) ** _cloud_part

	var ear := _ear().origin
	var rush: Dictionary = air["rush"]
	_forget_rushes()
	for one: Dictionary in _rushes:
		var player: AudioStreamPlayer3D = one["player"]
		var other: Node3D = one["kite"]
		player.global_position = other.global_position
		var near := 1.0 - clampf(inverse_lerp(float(rush["near"]), float(rush["far"]), ear.distance_to(other.global_position)), 0.0, 1.0)
		var fast: Variant = other.get(&"speed")
		player.pitch_scale = clampf(0.75 + (float(fast) if fast != null else 34.0) / 136.0, 0.7, 1.3)
		var loud := near * near if flying else 0.0
		if loud > 0.001:
			player.volume_db = linear_to_db(loud) + float(rush["db"])
			if not player.playing:
				player.play(_rng.randf_range(0.0, 3.0))
		elif player.playing:
			player.stop()


## A loop follows a loudness from 0 to 1. `seconds` for the whole way.
func _fade(player: AudioStreamPlayer, to: float, db: float, delta: float, seconds: float) -> void:
	player.stream_paused = Game.phase == Game.PAUSED
	var now := move_toward(db_to_linear(player.volume_db - db), to, delta / seconds)
	player.volume_db = linear_to_db(maxf(now, 0.0001)) + db
	if now > 0.001:
		if not player.playing and player.stream != null:
			player.play(_rng.randf_range(0.0, player.stream.get_length()))
	elif player.playing:
		player.stop()


func _landed(kite: Node3D) -> bool:
	return kite.has_method(&"flags") and "landed" in kite.call(&"flags")


func _on_line(points: Array, at: float) -> float:
	if at <= points[0][0]:
		return points[0][1]
	for i: int in range(1, points.size()):
		if at <= points[i][0]:
			return lerpf(points[i - 1][1], points[i][1], inverse_lerp(points[i - 1][0], points[i][0], at))
	return points[-1][1]


# ---- Machines -----------------------------------------------------------------------------------

func _clear_machines() -> void:
	for machine: Dictionary in _machines:
		machine["player"].queue_free()
	_machines.clear()


## The file of an island's machine if it still runs at this point of the story, else "".
func _voice_of(island: String) -> String:
	var known: Dictionary = _mix["machines"]["islands"].get(island, {})
	var still: bool = _order > int(known.get("until", 99)) and _order < int(known.get("again", 99))
	if known.is_empty() or still or _stopped.has(island):
		return ""
	return known["file"]


## One voice for each island of this flight that has a machine, at its harbour deck or else its middle.
func _place_machines() -> void:
	if Game.world == null:
		return
	var flight := Game.world.flight
	_order = int(flight.get("order", 1))
	if not FileAccess.file_exists(MAP):
		return
	var map: Variant = JSON.parse_string(FileAccess.get_file_as_string(MAP))
	if not map is Dictionary:
		return
	for id: String in flight.get("islands", []):
		if _voice_of(id).is_empty():
			continue
		var island: Dictionary = map.get("islands", {}).get(id, {}).duplicate(true)
		island.merge(flight.get("changes", {}).get(id, {}), true)
		var drowned: bool = island.has("gone_at") and Game.world.sea_level >= float(island["gone_at"])
		var at: Variant = island.get("decks", {}).get("harbour", {}).get("at", island.get("centre"))
		if drowned or island.get("machine") == "stopped" or not at is Array:
			continue
		var player := AudioStreamPlayer3D.new()
		player.stream = _looped(_voice_of(id))
		player.bus = &"Air"
		player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
		player.panning_strength = 1.5
		player.volume_db = SILENT
		add_child(player)
		player.global_position = Vector3(at[0], at[1], at[2])
		_machines.append({"id": id, "place": player.global_position, "player": player})


func _stop_machine(island: String) -> void:
	if _voice_of(island).is_empty():
		return
	_stopped[island] = true
	if not _mix["machines"]["islands"][island].get("stops", false):
		return
	for machine: Dictionary in _machines:
		if machine["id"] == island:
			_play_at("machine_stops", machine["place"], float(_mix["machines"]["far"]))
			return
	_play("machine_stops")


func _blend_machines(delta: float, flying: bool) -> void:
	var rules: Dictionary = _mix["machines"]
	var ear := _ear().origin
	var nearest := INF
	# Bells and the whistle win: a machine steps back at once, more than the wind does.
	var step_back := ["warning", "bell", "great"].any(func(why: String) -> bool: return _now < _duck_until.get(why, 0.0))
	for machine: Dictionary in _machines:
		var player: AudioStreamPlayer3D = machine["player"]
		player.stream_paused = Game.phase == Game.PAUSED
		var far := ear.distance_to(machine["place"])
		if flying and far < nearest:
			nearest = far
			_near_island = machine["id"]
		var near := 1.0 - clampf(inverse_lerp(float(rules["near"]), float(rules["far"]), far), 0.0, 1.0)
		var loud := near * near if flying and not _stopped.has(machine["id"]) else 0.0
		var usual := linear_to_db(maxf(loud, 0.0001)) + float(rules["db"])
		if loud > 0.001:
			usual = lerpf(usual, float(rules["alone_db"]), _still_part)
		player.volume_db = move_toward(player.volume_db, usual + (float(rules["under_bell"]) if step_back else 0.0), delta * 160.0)
		if loud > 0.001:
			if not player.playing and player.stream != null:
				player.play(_rng.randf_range(0.0, player.stream.get_length()))
		elif player.playing and player.volume_db < -70.0:
			player.stop()

	var home := Game.phase == Game.HARBOUR
	_fade(_loops["gears"], 1.0 if home else 0.0, float(rules["gears_db"]), delta, 1.5)
	var file := _voice_of(_near_island)
	if home and not file.is_empty() and _home_machine.stream != _streams.get(file):
		_home_machine.stop()
		_home_machine.stream = _looped(file)
	_fade(_home_machine, 1.0 if home and not file.is_empty() else 0.0, float(rules["harbour_db"]), delta, 0.5)
	if home and _now > _next_steam:
		if _next_steam > 0.0:
			var big: bool = rules["islands"].get(_near_island, {}).get("valve", false)
			_play("steam_valve" if big and _rng.randf() < 0.3 else "steam")
		_next_steam = _now + _rng.randf_range(float(rules["steam_every"][0]), float(rules["steam_every"][1]))
	elif not home:
		_next_steam = 0.0


# ---- Making room --------------------------------------------------------------------------------

func _duck(why: String) -> void:
	_duck_until[why] = _now + float(_mix["ducks"][why]["hold"])


func _blend_ducks(delta: float) -> void:
	var ducks: Dictionary = _mix["ducks"]
	for bus: String in _duckers:
		var to := 0.0
		for why: String in ["warning", "bell", "great", "pause"]:
			var on: bool = Game.phase == Game.PAUSED if why == "pause" else _now < _duck_until.get(why, 0.0)
			if on:
				to = minf(to, float(ducks[why].get(bus, 0.0)))
		if bus == "Air" and _cloud_part > 0.0:
			to = minf(to, float(_mix["air"]["cloud_db"]) * _cloud_part)
		var seconds: float = ducks["in_seconds"] if to < _duck_now[bus] else ducks["out_seconds"]
		_duck_now[bus] = move_toward(_duck_now[bus], to, delta * 12.0 / seconds)
		_duckers[bus].volume_db = _duck_now[bus]


# ---- Music --------------------------------------------------------------------------------------

## What fits now, unless somebody has fixed it.
func _choose_music() -> void:
	if _fixed:
		return
	match Game.phase:
		Game.TITLE:
			_want("title")
		Game.HARBOUR:
			_want("harbour")
		Game.DOWN:
			_want("")
		Game.FLYING:
			var own := str(Game.world.flight.get("music", "fly")) if Game.world != null else "fly"
			if own != "fly":
				_want(own)
			elif _fight_until > _air_now or not _attackers.is_empty():
				_want("fight")
			else:
				_want("cloud" if _in_cloud else "fly")


func _want(piece: String) -> void:
	if piece == "none":
		piece = ""
	if piece != "" and not _pieces.has(piece):
		push_error("Sound: no music called %s" % piece)
		piece = ""
	if piece == "fight" and _wanted != "fight":
		_layers = 1
	_wanted = piece


func _blend_music(delta: float) -> void:
	for piece: String in _pieces:
		var state := _pieces[piece]
		var rules: Dictionary = _mix["music"][piece]
		var player: AudioStreamPlayer = state["player"]
		var on := piece == _wanted
		var fade := float(rules["fade_in"] if on else rules["fade_out"])
		if not on and (Game.phase == Game.DOWN or _wanted == "") and piece != "title":
			fade = minf(fade, 0.8)
		if on and not player.playing:
			player.play(state["left_at"] if rules.get("goes_on", false) else 0.0)
		state["gain"] = move_toward(state["gain"], 1.0 if on else 0.0, delta / fade)
		player.volume_db = linear_to_db(maxf(sin(state["gain"] * PI * 0.5), 0.0001)) + float(rules["db"])
		if state["gain"] <= 0.0 and player.playing:
			state["left_at"] = player.get_playback_position()
			player.stop()
		var gains: Array[float] = state["layers"]
		for i: int in range(1, gains.size()):
			gains[i] = move_toward(gains[i], 1.0 if i < _layers and on else gains[i] if not on else 0.0, delta / float(_mix["music"]["layer_seconds"]))
			(state["stream"] as AudioStreamSynchronized).set_sync_stream_volume(i, linear_to_db(maxf(gains[i], 0.0001)))
