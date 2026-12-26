extends RefCounted
## Which machines run in which flight, by the story's section 2b.


func test_when_machines_run(t: Check) -> void:
	if Sound._it == null:
		t.tree.root.add_child((load("res://sound/sound.tscn") as PackedScene).instantiate())
		await t.ticks(2)
	var sound: Sound = Sound._it
	for order: int in range(1, 29):
		sound._order = order
		t.equal(sound._voice_of("shrug"), "machine_shrug.ogg" if order < 15 or order == 28 else "", "shrug in %d" % order)
		t.equal(sound._voice_of("ladle"), "machine_ladle.ogg" if order <= 22 else "", "ladle in %d" % order)
		for island: String in ["doorstep", "sunday", "halfloaf", "long_breath", "goat_island"]:
			t.equal(sound._voice_of(island), "machine_%s.ogg" % island, "%s in %d" % [island, order])
	t.equal(sound._voice_of("arch"), "", "no machine on the arch")
