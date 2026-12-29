extends "res://tests/test_flights_regards.gd"

func test_look(t: Check) -> void:
	for number in 4:
		for who: String in ["straight", "helps"]:
			var how := await _fly(t, who, number + 1, 260.0)
			_tell("LOOK %s %d" % [who, number + 1], how)

func test_fall(t: Check) -> void:
	for number in 2:
		var seen := {"for": 0.0, "fell": false, "next": 0.0, "clock": 0.0}
		var watch := func() -> void:
			if Game.phase != Game.FLYING or Game.world == null or Game.world.runner == null:
				return
			var facts: FlightFacts = Game.world.runner.get(&"facts")
			seen["clock"] += 1.0 / 60.0
			if facts.step == "between" and not seen["fell"]:
				seen["for"] += 1.0 / 60.0
				if seen["for"] > 2.0:
					seen["fell"] = true
					(Game.world.player as Kite).lose_hull(1000.0, "rock")
			if seen["fell"] and seen["clock"] > seen["next"]:
				seen["next"] = seen["clock"] + 8.0
				var others := ""
				for id: String in facts.kites:
					var kite: Node3D = facts.kites[id]
					if is_instance_valid(kite):
						others += " %s %s %s %.2f" % [id.right(7), Vector3i(kite.position), facts.pilots[id].get(&"state"), facts.bout.hull(id)]
				print("NOTE %d %.0f %s me %s v%.0f hull %.0f |%s" % [number, seen["clock"], facts.step, Vector3i(facts.player.position), facts.player.get(&"speed"), facts.player.get(&"hull"), others])
		var how := await _fly(t, "helps", number + 1, 330.0, "", watch)
		_tell("LOOK fall %d" % number, how)
