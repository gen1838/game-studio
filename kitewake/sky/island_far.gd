class_name SkyIslandFar
extends SkyNearFar
## Beyond SkyIsland.FAR an island's things are one mesh of all their far models, in place of many draws. The island
## has this and both nodes as its children.

var near := Node3D.new()
var far := Node3D.new()


func _init() -> void:
	near.name = "Near"
	far.name = "Far"
	far.visible = false


func sort_for(at: Vector3) -> void:
	far.visible = at.distance_to((get_parent() as Node3D).global_position) > SkyIsland.FAR
	near.visible = not far.visible
