class_name SoftLook
extends Node
## What the painted look (D45, D47) needs besides its shaders: the last step over the whole picture, the strokes with
## their smaller copies, and the sun of the land on the player's own kite. An autoload. By art.

const SOFT := "res://look/soft/"

var _strokes: ImageTexture = null
var _screen := MeshInstance3D.new()


func _init() -> void:
	name = "SoftLook"
	add_to_group(&"look_switch") # core/game.gd calls refresh() before a flight is prepared
	process_mode = Node.PROCESS_MODE_ALWAYS
	var picture := (load(SOFT + "strokes.png") as Texture2D).get_image()
	picture.generate_mipmaps() # the import makes none
	_strokes = ImageTexture.create_from_image(picture)
	SkyLight.tell(&"soft_strokes", _strokes)
	var quad := QuadMesh.new()
	quad.size = Vector2(2.0, 2.0)
	_screen.mesh = quad
	_screen.extra_cull_margin = 16000.0
	_screen.layers = SkyLight.MAIN_ONLY
	_screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var paint := ShaderMaterial.new()
	paint.shader = load(SOFT + "soft_post.gdshader")
	paint.render_priority = -100 # before everything see-through
	_screen.material_override = paint


func _ready() -> void:
	add_child(_screen)
	get_tree().node_added.connect(func(node: Node) -> void: if node is KiteModel: _cast.call_deferred(node))


func refresh() -> void:
	for node: Node in get_tree().root.find_children("*", "Node3D", true, false):
		if node is KiteModel:
			_cast(node)


## The player's own kite, always near, gets the sun of the land, so its wing shades the pilot.
func _cast(node: Variant) -> void:
	if not is_instance_valid(node) or (node as KiteModel).person != "tam":
		return
	for part: GeometryInstance3D in (node as KiteModel).find_children("*", "GeometryInstance3D", true, false):
		part.layers = SkyLight.LAND_LAYER
		if part is MeshInstance3D and (part as MeshInstance3D).mesh != null:
			for i in (part as MeshInstance3D).mesh.get_surface_count():
				var paint := (part as MeshInstance3D).get_surface_override_material(i) as ShaderMaterial
				if paint != null:
					paint.set_shader_parameter(&"shadowed", true)
