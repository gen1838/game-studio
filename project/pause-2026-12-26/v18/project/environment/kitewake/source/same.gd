extends SceneTree
# godot --headless --path . --script res://same.gd   builds two islands twice from nothing and compares every corner
func _init() -> void:
	for n: String in ["doorstep", "waymark"]:
		var h := []
		for k in 2:
			var i := KwIsland.make(n, {"rebuild": true, "body": true}); var a := []
			for c in i.get_children():
				if c is MeshInstance3D: a.append(hash(c.mesh.surface_get_arrays(0)))
			h.append(a); print(n, " solids ", i.solids.size()); i.free()
		print(n, "  SAME" if h[0] == h[1] else "  DIFFERENT", " ", h[0])
	quit()
