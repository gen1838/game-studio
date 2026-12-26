extends RefCounted
## Since "up" held always flies slowly and safely: does that alone solve what flights 2 and 8 ask?

const Pilots := preload("res://tests/flights_pilots.gd")


## Down from the top hives with the full boxes, nose held up all the way and turning towards home.
func test_honey_with_the_nose_up(t: Check) -> void:
	for most: float in [-90.0, 0.0]:
		var signs: Array[float] = []
		var on_goal := func(key: String) -> void:
			if key == "a1_f2_hint_down":
				signs.append(snappedf(Game.seconds(), 0.1))
		Events.goal_changed.connect(on_goal)
		var how := await Pilots.fly(t, "pascos_stairs", func(_map: LaneMap, _step: int) -> Object: return Lazy.new(most), 100.0, 1000, Callable(), "down")
		Events.goal_changed.disconnect(on_goal)
		var facts: FlightFacts = how["facts"]
		print("NOTE honey, nose %s: ended %s after %.0f s, steps at %s, spilt %d, falls %d, told to come down at %s" % [
				"held up" if most == 0.0 else "as a careful pilot", how["ended"], how["seconds"], how["steps"], facts.spilt, how["falls"], signs])
		t.ok(signs.is_empty() if most < 0.0 else signs.size() >= 2 and signs[0] >= 20.0 and signs[0] < 28.0 and signs[1] - signs[0] >= 30.0, "only who stays up is told how to come down, and not too often")
		t.equal(how["ended"], most < 0.0, "careful hands bring it home, up alone does not")


class Lazy:
	extends Racer
	var _least := 0.0

	func _init(least: float) -> void:
		super({"path": [{"land": "doorstep.harbour", "under": 31}], "patience": 0.0}, LaneMap.new(Game.world.flight))
		_least = least

	func plan(kite: Node3D, delta: float) -> Vector3:
		var wish := super(kite, delta)
		if _least == 0.0 and Game.world.runner.get(&"facts").step == "down":
			wish = Vector3(wish.x, 30.0, 0.0)
		return wish
