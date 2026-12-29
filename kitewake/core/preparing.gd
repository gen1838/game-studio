class_name Preparing
extends CanvasLayer
## Draws everything a flight can show once, behind a cover, before the flight begins. The graphics driver compiles a
## shader when it is first drawn in a certain way, which takes up to two seconds, and would stop the flight.
## This happens for the player's view and again for the mirror's.
## A "way" is the shader, one or many copies, what the mesh's corners hold, with or without a shadow, and whether the
## land's sun reaches it.
##
## Hidden and far things are prepared too, so whoever makes his nodes before the flight begins need do nothing more.
## What is made during a flight must be drawn in a way that is already in the world at its start:
## tests/test_core_preparing.gd looks for that. Off in checks and drives.

## May take the place of the plain cover: a Control with `show_part(part: float)`, from 0 to 1.
const COVER := "res://ui/preparing.gd"
const SKY := Color(0.62, 0.78, 0.92)
const INK := Color(0.12, 0.14, 0.2)
## Metres in front of the camera: inside the reach of the land's shadow.
const AWAY := 12.0
## Value of `layers` for land and what stands on it, which has a sun of its own, with shadows (sky/light.gd).
const LAND := 2

static var on := true
## The way being drawn right now, for measuring.
static var drawing := ""

## Ways already drawn in this run of the program.
static var _done: Dictionary[String, bool] = {}

var _cover: Control = null
var _bar: ColorRect = null
var _run := 0


func _init() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false


## Every way in which this node is drawn, and whether it is there now makes no difference. None with `layers` 0:
## no camera ever sees that, as the ink outlines in the new look.
static func ways(node: GeometryInstance3D) -> PackedStringArray:
	var found := PackedStringArray()
	if node.layers == 0:
		return found
	var many := node as MultiMeshInstance3D
	var mesh := _mesh(node)
	if mesh == null:
		return found
	var kind := "one" if many == null else "many%s%s" % [" coloured" if many.multimesh.use_colors else "", " with data" if many.multimesh.use_custom_data else ""]
	for i in mesh.get_surface_count():
		# Drivers may compile the same shader again for a mesh whose corners hold other data.
		var corners := mesh.get_class()
		if mesh is ArrayMesh:
			corners = "%x/%d" % [(mesh as ArrayMesh).surface_get_format(i), (mesh as ArrayMesh).surface_get_primitive_type(i)]
		var how := "%s, corners %s, shadow %d%s" % [kind, corners, node.cast_shadow, ", land" if node.layers & LAND else ""]
		var paint := node.material_override
		if paint == null and node is MeshInstance3D:
			paint = (node as MeshInstance3D).get_surface_override_material(i)
		if paint == null:
			paint = mesh.surface_get_material(i)
		var called := "no material"
		if paint is ShaderMaterial and (paint as ShaderMaterial).shader != null:
			var shader := (paint as ShaderMaterial).shader
			called = shader.resource_path.get_file() if not shader.resource_path.is_empty() else "shader %d" % shader.get_instance_id()
		elif paint is BaseMaterial3D:
			# The engine writes a shader for each set of features. The same set gives the same one.
			var plain := paint as BaseMaterial3D
			called = "plain %d %d %d %d" % [plain.transparency, plain.shading_mode, plain.cull_mode, int(plain.vertex_color_use_as_albedo)]
		var way := "%s, %s" % [called, how]
		if way not in found:
			found.append(way)
	return found


## Whether this camera draws the node now: shown, near or far enough, and not outside the picture. For measuring.
static func in_view(node: GeometryInstance3D, camera: Camera3D) -> bool:
	if not node.is_visible_in_tree() or not node.layers & camera.cull_mask:
		return false
	var room := node.global_transform * node.get_aabb()
	var far := camera.global_position.distance_to(room.get_center())
	if far < node.visibility_range_begin or (node.visibility_range_end > 0.0 and far > node.visibility_range_end):
		return false
	for side in camera.get_frustum():
		var outside := true
		for i in 8:
			outside = outside and side.is_point_over(room.get_endpoint(i))
		if outside:
			return false
	return true


static func _mesh(node: GeometryInstance3D) -> Mesh:
	if node is MeshInstance3D:
		return (node as MeshInstance3D).mesh
	if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
		return (node as MultiMeshInstance3D).multimesh.mesh
	return null


## Nodes that together show every way that has not been drawn yet.
static func missing(world: Node) -> Array[GeometryInstance3D]:
	var wanted: Array[GeometryInstance3D] = []
	var known := _done.duplicate()
	for node: GeometryInstance3D in world.find_children("*", "GeometryInstance3D", true, false):
		var new_here := false
		for way in ways(node):
			new_here = new_here or not known.has(way)
			known[way] = true
		if new_here:
			wanted.append(node)
	return wanted


## Puts the cover up before the world is built, which takes seconds in which nothing can be drawn. False when
## something else has begun meanwhile.
func cover() -> bool:
	if not on or DisplayServer.get_name() == "headless":
		return true
	_run += 1
	var run := _run
	Game.preparing = true
	# Only the first flight of a program is sure to have something to prepare.
	_show_cover(_done.is_empty())
	# One picture to set it out, one to be sure that it is on the screen.
	for i in 2:
		await RenderingServer.frame_post_draw
	return run == _run


## Returns at once when there is nothing to do. Otherwise the flight stands still until all is drawn.
func begin(world: World) -> void:
	_run += 1
	var run := _run
	var wanted: Array[GeometryInstance3D] = []
	if on and DisplayServer.get_name() != "headless":
		wanted = missing(world)
	if wanted.is_empty():
		_end()
		return
	Game.preparing = true
	get_tree().paused = true
	_show_cover()
	# Only the pictures are kept back. The nodes keep their own `visible`, which others may change meanwhile.
	var held: Array[GeometryInstance3D] = []
	held.assign(world.find_children("*", "GeometryInstance3D", true, false))
	for node in held:
		RenderingServer.instance_set_visible(node.get_instance(), false)
	# The first picture has only the cover and the sky.
	await RenderingServer.frame_post_draw
	for i in wanted.size():
		if run != _run or not is_instance_valid(world.camera):
			break
		var now: PackedStringArray = ways(wanted[i]) if is_instance_valid(wanted[i]) else PackedStringArray()
		if not now.is_empty():
			drawing = now[0]
			var stand_ins: Array[Node] = []
			for camera in _cameras(world):
				stand_ins.append(_copy(wanted[i]))
				camera.add_child(stand_ins[-1])
			await RenderingServer.frame_post_draw
			for stand_in: Variant in stand_ins:
				if is_instance_valid(stand_in):
					(stand_in as Node).free()
			if run == _run and is_instance_valid(wanted[i]):
				for way in ways(wanted[i]):
					_done[way] = true
		if run == _run:
			_show_part((i + 1.0) / (wanted.size() + 1.0))
	drawing = ""
	for node: Variant in held:
		if is_instance_valid(node) and (node as Node).is_inside_tree():
			RenderingServer.instance_set_visible((node as GeometryInstance3D).get_instance(), (node as GeometryInstance3D).is_visible_in_tree())
	# Another flight has begun meanwhile: it does the rest.
	if run != _run:
		return
	# Once with everything in its place: pictures and meshes go to the graphics card now.
	_cameras(world)
	await RenderingServer.frame_post_draw
	if run == _run:
		_end()


## The player's camera and those of smaller pictures of the same world, as the mirror's. A picture with other settings,
## such as no smooth edges, needs shaders of its own. Asks each small picture to be drawn next time.
func _cameras(world: World) -> Array[Camera3D]:
	var found: Array[Camera3D] = [world.camera]
	for view: SubViewport in get_tree().root.find_children("*", "SubViewport", true, false):
		var camera := view.get_camera_3d()
		if camera != null and view.find_world_3d() == world.get_world_3d():
			found.append(camera)
			# "Once" still stands there after that one picture, so it has to be said again each time.
			if view.render_target_update_mode in [SubViewport.UPDATE_DISABLED, SubViewport.UPDATE_ONCE]:
				view.render_target_update_mode = SubViewport.UPDATE_ONCE
	return found


## For harbour and title: what was being prepared is gone.
func stop() -> void:
	_run += 1
	_end()


func _end() -> void:
	visible = false
	if Game.preparing:
		Game.preparing = false
		get_tree().paused = Game.phase == Game.PAUSED


## One small copy with the same mesh and materials, right in front of the camera.
func _copy(node: GeometryInstance3D) -> GeometryInstance3D:
	var mesh := _mesh(node)
	var size := maxf(mesh.get_aabb().size.length(), 0.001)
	var made: GeometryInstance3D
	if node is MultiMeshInstance3D:
		var from := (node as MultiMeshInstance3D).multimesh
		var many := MultiMesh.new()
		many.transform_format = from.transform_format
		many.use_colors = from.use_colors
		many.use_custom_data = from.use_custom_data
		many.mesh = mesh
		many.instance_count = 1
		if from.transform_format == MultiMesh.TRANSFORM_3D:
			many.set_instance_transform(0, Transform3D.IDENTITY)
		else:
			many.set_instance_transform_2d(0, Transform2D.IDENTITY)
		made = MultiMeshInstance3D.new()
		(made as MultiMeshInstance3D).multimesh = many
	else:
		made = MeshInstance3D.new()
		(made as MeshInstance3D).mesh = mesh
		for i in mesh.get_surface_count():
			(made as MeshInstance3D).set_surface_override_material(i, (node as MeshInstance3D).get_surface_override_material(i))
	made.material_override = node.material_override
	made.cast_shadow = node.cast_shadow
	# On the first layer both the player's camera and the mirror's draw it.
	made.layers = LAND if node.layers & LAND else 1
	# Some shaders move their mesh to another place, so its box says nothing.
	made.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5)
	made.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	made.transform = Transform3D(Basis.from_scale(Vector3.ONE / size), Vector3(0.0, 0.0, -AWAY))
	return made


## `with_bar`: false while it is not known yet whether there is anything to prepare.
func _show_cover(with_bar := true) -> void:
	if _cover == null:
		if ResourceLoader.exists(COVER):
			_cover = (load(COVER) as GDScript).new()
		else:
			_cover = ColorRect.new()
			(_cover as ColorRect).color = SKY
			_bar = ColorRect.new()
			_bar.color = INK
			_cover.add_child(_bar)
			# In shares of the cover, so that it stays in place when the window changes.
			_bar.anchor_top = 0.5
			_bar.anchor_bottom = 0.5
			_bar.anchor_left = 0.3
			_bar.offset_bottom = 6.0
		add_child(_cover)
		# With the offsets: the anchors alone would keep the size it has now, which is nothing.
		_cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if _bar != null:
		_bar.visible = with_bar
	visible = true
	_show_part(0.0)


func _show_part(part: float) -> void:
	if _cover.has_method(&"show_part"):
		_cover.call(&"show_part", part)
	elif _bar != null:
		_bar.anchor_right = 0.3 + 0.4 * maxf(part, 0.02)
