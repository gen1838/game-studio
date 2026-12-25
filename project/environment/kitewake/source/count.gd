extends SceneTree
# godot --headless --path . --script res://count.gd   triangles of every island: rock, then everything on it; near and far
func _init() -> void:
	for n: String in ["doorstep", "shrug", "sunday", "ladle", "halfloaf", "long_breath", "mind_the_goat", "waymark"]:
		var out := n
		for d in [1, 2]:
			var t := Time.get_ticks_msec(); var i := KwIsland.make(n, {"detail": d}); var a := []
			for c in i.get_children(): if c is MeshInstance3D: a.append(c.mesh.get_faces().size() / 3)
			out += "  detail %d: %s in %d parts, %d ms" % [d, str(a), a.size(), Time.get_ticks_msec() - t]; i.free()
		print(out)
	quit()
