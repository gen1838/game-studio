extends RefCounted
func test_look(t: Check) -> void:
	var b: BakedIsland = load("res://sky/baked/doorstep.res")
	for p: String in ["hoist_house", "hoist_head", "hoist_car"]:
		for at: Transform3D in b.pieces.get(p, []): print("MIRROR ", p, at.origin + Vector3(-135, 148, 0), " ", at.basis.x)
	t.ok(true, "x")
