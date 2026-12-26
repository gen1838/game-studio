extends RefCounted
## The effects start with a flight and answer the common events without an error. How they look is for the eye:
## see tools/shot.mjs.


func test_effects_answer_events(t: Check) -> void:
	Game.start_flight("first_flight", 7)
	await t.ticks(2)
	t.ok(not ResourceLoader.exists(World.EFFECTS) or Game.world.has_node(^"Effects"), "World adds look/effects.tscn")
	var me := Game.world.player
	var other := Game.world.add_kite(&"check_other", null, {"position": [0, 300, -80]})
	Events.attack_warned.emit(other, me)
	Events.bolt_fired.emit(other, other.position, Vector3(0, 0, 90))
	Events.bolt_hit.emit(me, other, 1.0, me.position)
	Events.kite_slipped.emit(me, Vector2.RIGHT)
	Events.bell_rung.emit(other, other.position)
	await t.ticks(20)
	Game.world.remove_kite(other)
	await t.ticks(20)
	Game.to_harbour()
