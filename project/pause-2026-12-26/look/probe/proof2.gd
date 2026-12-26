extends Node3D
func _ready() -> void:
	for f in DirAccess.get_files_at("res://sky/baked"):
		var r: Resource = load("res://sky/baked/" + f.trim_suffix(".remap"))
		if not r is BakedIsland or r.near_rock == null: continue
		var c: PackedColorArray = r.near_rock.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		var low := 0
		for one in c: low += int(one.b < 0.03)
		print("RES %s damp %.1f%%" % [f, 100.0 * low / c.size()])
	get_tree().quit()
