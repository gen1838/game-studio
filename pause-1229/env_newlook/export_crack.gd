extends RefCounted
func put(name: String, faces: PackedVector3Array) -> void:
	var f := FileAccess.open("/tmp/claude-0/s/599889995537/scratchpad/env_newlook/mc/" + name, FileAccess.WRITE)
	f.store_buffer(faces.to_byte_array())
func test_look(t: Check) -> void:
	for id: String in ["doorstep", "doorstep_low"]:
		var old: BakedIsland = load("res://sky/baked/%s.res" % id)
		var soft: SoftIsland = load("res://sky/baked/soft_%s.res" % id)
		put(id + ".land", old.land.get_faces())
		put(id + ".old", old.near_rock.get_faces())
		put(id + ".new", soft.near_rock.get_faces())
		put(id + ".oldthings", old.things.get_faces())
		put(id + ".newthings", soft.things.get_faces())
		var boxes: PackedVector3Array = []
		for solid: Array in old.solids:
			var box := BoxMesh.new()
			box.size = solid[1]
			for p in box.get_faces(): boxes.append(solid[0] * p)
		put(id + ".solids", boxes)
		put(id + ".far", soft.near_rock.get_faces() if soft.far_rock == null else soft.far_rock.get_faces())
	t.ok(true, "done")
