extends RefCounted
## Every model in props/ opens and shows something. Passes while the folder is empty or missing.


func test_models_open(t: Check) -> void:
	var models := Array(ResourceLoader.list_directory("res://props")).filter(func(file: String) -> bool: return file.get_extension() == "glb")
	t.ok(true, "%d models" % models.size())
	for file: String in models:
		var scene := load("res://props/" + file) as PackedScene
		t.ok(scene != null, "%s does not open" % file)
		if scene == null:
			continue
		var model := scene.instantiate()
		t.ok(model is MeshInstance3D or not model.find_children("*", "MeshInstance3D", true, false).is_empty(), "%s shows nothing" % file)
		model.free()
