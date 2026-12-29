extends RefCounted
## Maud, flight 26, against simulated people: npc's guesses, not measured players.
## KITEWAKE_DUELS fights a line, 2 without it, 20 for the designer's limits. A new try after a fall begins at her last mark.

const Duel := preload("res://tests/pilots_duel.gd")
const MOST := 600.0
## The designer's room between the cloud sea and the high cloud, in each part.
const ROOMS: Array[float] = [180.0, 140.0, 100.0]


## The high cloud comes down when a part begins.
class HighCloud:
	extends Node
	var height := ROOMS[0]

	func sample_air(at: Vector3, out: Air) -> void:
		out.cloud = 1.0 if at.y > height else 0.0

	func comes_down(to: float) -> void:
		height = maxf(to, height - 4.0 * Duel.DT)


## "right": fast, above her, shoots while she climbs back. "low": slow and level, slips and shoots. "laps": fast laps
## under the high cloud, never shoots. "up": holds up.
class Flies:
	extends Duel.Person
	var way := "right"
	var cloud: HighCloud

	func think(kite: Node3D, delta: float) -> KiteInput:
		var asked := super(kite, delta)
		if way == "up":
			return asked
		var model: FlightModel = kite.get(&"model")
		var hunts := way != "laps" and rival.open
		var pitch := 0.0
		if way == "low":
			asked.spread = 1.0 if model.speed > 20.0 else 0.0
			pitch = 0.0 if model.speed > 17.0 else -6.0
		else:
			pitch = 6.0 if model.speed > 31.0 else (2.0 if model.speed > 28.0 else (-5.0 if model.speed < 26.0 else 0.0))
			if kite.position.y > cloud.height - 20.0:
				pitch = minf(pitch, -5.0)
		if kite.position.y < 30.0:
			pitch = maxf(pitch, 3.0)
		if not hunts:
			asked.fire = asked.fire and way != "laps"
			asked.steer.y = (deg_to_rad(pitch) - model.pitch) * 2.5 / model.turn_rate(model.speed)
			asked.steer.x = 0.35 if way == "laps" else clampf(asked.steer.x, -0.3, 0.3)
		return asked


func test_duels(t: Check) -> void:
	var fights := maxi(int(OS.get_environment("KITEWAKE_DUELS")), 2)
	var lines := OS.get_environment("KITEWAKE_WHO").split(",", false)
	if lines.is_empty():
		lines = PackedStringArray(["right beginner", "right expert", "laps beginner"])
	for line: String in lines:
		var way := line.get_slice(" ", 0)
		var who := line.get_slice(" ", 1)
		var times: Array[int] = []
		var falls := 0
		var quiet := 0.0
		var parts: Array[int] = []
		var trouble: Array[String] = []
		for i in fights:
			var how := _fight(way, who, i + 1)
			if how["won"]:
				times.append(roundi(how["time"]))
			falls += how["falls"]
			print("MAUD FIGHT %s %d: %s after %d s, falls %d, whistles %d, moments %d, hull lost in each %s, parts %s s" % [line, i + 1, "won" if how["won"] else "not won", how["time"], how["falls"], how["attacks"], how["moments"], how["losses"], how["parts"]])
			quiet = maxf(quiet, how["quiet"])
			parts.append_array(how["parts"])
			trouble.append_array(how["trouble"])
		times.sort()
		parts.sort()
		print("MAUD %s: won %d of %d, median of winners %d s %s, falls %d, longest quiet %.0f s, shortest part %d s" % [line, times.size(), fights,
				times[times.size() / 2] if not times.is_empty() else -1, times, falls, quiet, parts[0] if not parts.is_empty() else -1])
		t.ok(quiet <= Rules.num("maud.quiet_limit"), "%s: never quiet for longer than %.0f s" % [line, quiet])
		if way in ["right", "laps", "up"]:
			t.ok(times.size() >= fights * 0.8 if way == "right" else times.is_empty(), "%s: won %d of %d" % [line, times.size(), fights])
		t.equal(trouble, [] as Array[String], "%s: no bolt out of turn" % line)


func _fight(way: String, who: String, number: int) -> Dictionary:
	var trace := OS.has_environment("KITEWAKE_TRACE")
	var how := {"won": false, "time": 0.0, "falls": 0, "quiet": 0.0, "parts": [], "trouble": [], "attacks": 0, "moments": 0, "used": 0, "losses": []}
	var part := 1
	var before := Air.source
	var since := 0.0
	while how["time"] < MOST and not how["won"]:
		var cloud := HighCloud.new()
		cloud.height = ROOMS[part - 1]
		Air.source = cloud
		var maud := Maud.new()
		maud.setup({"part": part})
		var duel := Duel.new(who, Duel.HOLDS_UP if way == "up" else Duel.WAIT, true, number * 100 + how["falls"], maud)
		var person := Flies.new()
		for field: String in ["skill", "plan", "slips", "dives", "chance", "rival"]:
			person.set(field, duel.person.get(field))
		person.way = way
		person.cloud = cloud
		duel.person = person
		duel.you.pilot = person
		duel.you.put(Vector3(0.0, cloud.height - 60.0, 0.0), 0.0, 34.0)
		duel.him.put(Vector3(40.0, cloud.height - 15.0, 160.0), 0.0, 30.0)
		var next := 0
		var was_open := false
		var was_warn := false
		var hull_then := 0.0
		while how["time"] + duel.time < MOST and duel.you.hull > 0.0 and duel.him.hull > 0.0:
			duel.tick()
			how["attacks"] += int(maud.state == Rival.WARN and not was_warn)
			was_warn = maud.state == Rival.WARN
			if maud.open and not was_open:
				how["moments"] += 1
				hull_then = duel.him.hull
			elif was_open and not maud.open:
				how["losses"].append(roundi(hull_then - duel.him.hull))
			was_open = maud.open
			cloud.comes_down(ROOMS[maud.part - 1])
			if maud.part != part:
				part = maud.part
				how["parts"].append(roundi(how["time"] + duel.time - since))
				since = how["time"] + duel.time
			if trace and duel.time >= next * 1.0:
				next += 1
				print("NOTE %3.0f %s%s part %d hull %.0f; you y %.0f %.0f m/s hull %.0f shots %.0f; she %.0f m, up %.0f, %.0f m/s, off nose %.0f, off tail %.0f" % [how["time"] + duel.time, maud.state, " OPEN" if maud.open else "", maud.part, duel.him.hull, duel.you.position.y, duel.you.speed, duel.you.hull, duel.you.shots, maud._distance, duel.him.position.y - duel.you.position.y, duel.him.speed, maud._off_nose, maud._off_tail])
		how["quiet"] = maxf(how["quiet"], duel.quiet)
		how["trouble"].append_array(duel.trouble)
		how["time"] += duel.time
		if duel.won():
			how["won"] = true
			how["parts"].append(roundi(how["time"] - since))
		elif duel.you.hull <= 0.0:
			how["falls"] += 1
			how["time"] += 5.0
		duel.done()
		cloud.free()
	Air.source = before
	return how
