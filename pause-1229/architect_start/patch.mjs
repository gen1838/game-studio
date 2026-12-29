// Once: the reading back of meshes in the branch's sky/pieces.gd and look/anime.gd. Each text must be there exactly once.
import { readFileSync, writeFileSync } from 'node:fs';
const B = '/tmp/claude-0/s/599889995537/scratchpad/faster-start/kitewake';
const change = (file, pairs) => {
  let text = readFileSync(`${B}/${file}`, 'utf8');
  for (const [from, to] of pairs) {
    if (text.split(from).length !== 2) throw new Error(`${file}: ${text.split(from).length - 1} times: ${from.slice(0, 80)}`);
    text = text.replace(from, () => to);
  }
  writeFileSync(`${B}/${file}`, text);
};
change('sky/pieces.gd', [
  [`static var _summed: Dictionary[String, ShaderMaterial] = {}
`, `static var _summed: Dictionary[String, ShaderMaterial] = {}
## The corners of meshes, by mesh and surface. A mesh lives in the graphics card's memory, and reading it back from there
## is slow on a real card, so it is done once and not for every place where the thing stands.
static var _corners: Dictionary[String, Array] = {}
`],
  [`	_models.clear()
	_looks.clear()
`, `	_models.clear()
	_looks.clear()
	_corners.clear()
`],
  [`		for place: Transform3D in pieces[called]:
			var here := "%s" % (place.origin / CELL).round() if two else ""
			if model.is_empty() and not grown(called):
				_pour(_group(groups, here, "plain", SkyLight.paint("paint", "models")), stand_in(called, skin, alive).surface_get_arrays(0), place, Color.WHITE)
`, `		var plain := stand_in(called, skin, alive).surface_get_arrays(0) if model.is_empty() and not grown(called) else []
		for place: Transform3D in pieces[called]:
			var here := "%s" % (place.origin / CELL).round() if two else ""
			if not plain.is_empty():
				_pour(_group(groups, here, "plain", SkyLight.paint("paint", "models")), plain, place, Color.WHITE)
`],
  [`static func _pour(all: Dictionary, arrays: Array, at: Transform3D, tint: Color) -> void:
`, `## The list is the caller's own, what is in it is not: put another array there and do not change the one you find.
static func _arrays_of(mesh: Mesh, surface: int) -> Array:
	var key := "%d %d" % [mesh.get_instance_id(), surface]
	if not _corners.has(key):
		_corners[key] = mesh.surface_get_arrays(surface)
	return _corners[key].duplicate()


static func _pour(all: Dictionary, arrays: Array, at: Transform3D, tint: Color) -> void:
`],
  [`	var turn := at.basis.orthonormalized()
	for way: Vector3 in arrays[Mesh.ARRAY_NORMAL]:
		all["normal"].append(turn * way)
`, `	all["normal"].append_array(Transform3D(at.basis.orthonormalized(), Vector3.ZERO) * (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array))
`],
  [`	for i in points.size():
		all["color"].append(colours[i] * tint if not colours.is_empty() else tint)
`, `	if tint == Color.WHITE and not colours.is_empty():
		all["color"].append_array(colours)
	else:
		for i in points.size():
			all["color"].append(colours[i] * tint if not colours.is_empty() else tint)
`],
  [`		var painted := AnimeLook.painted(part["mesh"], skin)
		if part.has("kinds"):
			for i in painted.get_surface_count():
				painted.surface_get_material(i).set_meta(&"kinds", true)
		var mesh := _fewer(painted)
`, `		var paints: Array[ShaderMaterial] = []
		for i in (part["mesh"] as Mesh).get_surface_count():
			paints.append(AnimeLook.paint(part["mesh"].surface_get_material(i) as BaseMaterial3D, skin))
			if part.has("kinds"):
				paints[i].set_meta(&"kinds", true)
		var mesh := _fewer(part["mesh"], paints)
`],
  [`		for i in painted.get_surface_count():
			for move: String in moves:
				(painted.surface_get_material(i) as ShaderMaterial).set_shader_parameter(move, moves[move])
`, ``],
  [`static func _fewer(mesh: Mesh) -> Mesh:
	var groups: Dictionary[String, Dictionary] = {}
	for surface in mesh.get_surface_count():
		_pour_surface(groups, "", mesh, surface, Transform3D.IDENTITY)
	var less := ArrayMesh.new()
	for which in groups:
		less.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _arrays(groups[which]))
`, `static func _fewer(mesh: Mesh, paints: Array[ShaderMaterial]) -> Mesh:
	var groups: Dictionary[String, Dictionary] = {}
	for surface in mesh.get_surface_count():
		_pour_surface(groups, "", mesh, surface, Transform3D.IDENTITY, Color.WHITE, paints[surface])
	var less := ArrayMesh.new()
	for which in groups:
		var arrays := _arrays(groups[which])
		less.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		_corners["%d %d" % [less.get_instance_id(), less.get_surface_count() - 1]] = arrays
`],
  [`	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR] if arrays[Mesh.ARRAY_COLOR] != null else PackedColorArray()
	if colours.is_empty():
		colours.resize(`, `	var colours: PackedColorArray = (arrays[Mesh.ARRAY_COLOR] as PackedColorArray).duplicate() if arrays[Mesh.ARRAY_COLOR] != null else PackedColorArray()
	if colours.is_empty():
		colours.resize(`],
  [`static func _pour_surface(groups: Dictionary[String, Dictionary], where: String, mesh: Mesh, surface: int, at: Transform3D, tone := Color.WHITE) -> void:
	var paint := mesh.surface_get_material(surface) as ShaderMaterial
	if paint == kinds():
		_pour(_group(groups, where, "kinds", paint), mesh.surface_get_arrays(surface), at, tone)
`, `static func _pour_surface(groups: Dictionary[String, Dictionary], where: String, mesh: Mesh, surface: int, at: Transform3D, tone := Color.WHITE, other: ShaderMaterial = null) -> void:
	var paint := other if other != null else mesh.surface_get_material(surface) as ShaderMaterial
	if paint == kinds():
		_pour(_group(groups, where, "kinds", paint), _arrays_of(mesh, surface), at, tone)
`],
  [`		_pour(_group(groups, where, "plain", paint), mesh.surface_get_arrays(surface), at, tone)
`, `		_pour(_group(groups, where, "plain", paint), _arrays_of(mesh, surface), at, tone)
`],
  [`one draw for whatever they are made of
		var arrays := mesh.surface_get_arrays(surface)
`, `one draw for whatever they are made of
		var arrays := _arrays_of(mesh, surface)
`],
  [`draws the same tones, and lamps too
		var arrays := mesh.surface_get_arrays(surface)
`, `draws the same tones, and lamps too
		var arrays := _arrays_of(mesh, surface)
`],
  [`	_pour(_group(groups, where, kind, paint), mesh.surface_get_arrays(surface), at, ((tint`, `	_pour(_group(groups, where, kind, paint), _arrays_of(mesh, surface), at, ((tint`],
]);
change('look/anime.gd', [
  [`	for i in copy.get_surface_count():
		var old := copy.surface_get_material(i) as BaseMaterial3D
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://look/anime.gdshader")
		if old != null:
			paint.set_shader_parameter(&"tint", skin.get(old.resource_name, old.albedo_color))
			if old.albedo_texture != null:
				paint.set_shader_parameter(&"picture", old.albedo_texture)
			for start in KINDS:
				if old.resource_name.begins_with(start):
					paint.set_shader_parameter(&"kind", KINDS[start])
			if old.emission_enabled or old.resource_name == "lamp":
				paint.set_shader_parameter(&"glow", 0.95)
		copy.surface_set_material(i, paint)
	return copy
`, `	for i in copy.get_surface_count():
		copy.surface_set_material(i, paint(copy.surface_get_material(i) as BaseMaterial3D, skin))
	return copy


## The anime material for one material of a model, for whoever needs no copy of the mesh: a copy goes through the
## graphics card's memory and back, which is slow.
static func paint(old: BaseMaterial3D, skin: Dictionary = {}) -> ShaderMaterial:
	var made := ShaderMaterial.new()
	made.shader = preload("res://look/anime.gdshader")
	if old != null:
		made.set_shader_parameter(&"tint", skin.get(old.resource_name, old.albedo_color))
		if old.albedo_texture != null:
			made.set_shader_parameter(&"picture", old.albedo_texture)
		for start in KINDS:
			if old.resource_name.begins_with(start):
				made.set_shader_parameter(&"kind", KINDS[start])
		if old.emission_enabled or old.resource_name == "lamp":
			made.set_shader_parameter(&"glow", 0.95)
	return made
`],
]);
console.log('done');
