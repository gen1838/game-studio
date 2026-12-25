class_name KwPieces
# Imported models by name. Pieces of one kind on one island are drawn together: one draw call for each part of the model.
static var list := {}
static var models := {} # name -> [{mesh, at}] or [] when there is no file
var wanted := {} # name -> [Transform3D]
static func load_list(p := "res://pieces.json") -> void: list = JSON.parse_string(FileAccess.get_file_as_string(p)); models.clear()
static func model(n: String) -> Array:
	if list.is_empty(): load_list()
	if models.has(n): return models[n]
	var out := []; var root: Node = null
	if list.has(n):
		var f: String = list[n].file
		if ResourceLoader.exists(f): root = (load(f) as PackedScene).instantiate()
		elif FileAccess.file_exists(f): # not imported by the editor: read the file as it is
			var d := GLTFDocument.new(); var s := GLTFState.new()
			if d.append_from_file(f, s) == OK: root = d.generate_scene(s)
	if root != null:
		for m: Node in [root] + root.find_children("*", "MeshInstance3D", true, false):
			if m is MeshInstance3D and m.mesh != null:
				var x: Transform3D = m.transform; var up := m.get_parent()
				while up is Node3D: x = up.transform * x; up = up.get_parent()
				out.append({"mesh": m.mesh, "at": x})
			elif m is ImporterMeshInstance3D: out.append({"mesh": m.mesh.get_mesh(), "at": m.transform})
		root.free()
	models[n] = out; return out
# True when a model exists and will be placed; false asks the caller for a stand-in.
func put(n: String, x: Transform3D) -> bool:
	if model(n).is_empty(): return false
	if not wanted.has(n): wanted[n] = []
	wanted[n].append(x); return true
func flush(to: Node3D, skin: Dictionary, solid: bool) -> void:
	for n: String in wanted:
		var xs: Array = wanted[n]
		for part: Dictionary in model(n):
			var mesh: Mesh = part.mesh.duplicate(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = xs.size()
			for i in xs.size(): mm.set_instance_transform(i, xs[i] * part.at)
			for s in mesh.get_surface_count():
				var old := mesh.surface_get_material(s); var m := ShaderMaterial.new(); m.shader = load("res://piece.gdshader")
				if old is BaseMaterial3D:
					m.set_shader_parameter("tint", skin.get(old.resource_name, old.albedo_color))
					if old.albedo_texture: m.set_shader_parameter("picture", old.albedo_texture)
					if old.emission_enabled: m.set_shader_parameter("glow", 1.2)
				mesh.surface_set_material(s, m)
			var i := MultiMeshInstance3D.new(); i.name = n; i.multimesh = mm; to.add_child(i)
