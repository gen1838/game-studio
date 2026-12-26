extends Node
## The first scene. Makes the world, then the parts that live as long as the game: ui and sound.

const UI := "res://ui/ui.tscn"
const SOUND := "res://sound/sound.tscn"


func _ready() -> void:
	var world := World.new()
	world.name = "World"
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world)
	Game.world = world
	_add_lasting(UI, "res://core/standin/ui.gd", "Ui")
	if ResourceLoader.exists(SOUND):
		_add_lasting(SOUND, "", "Sound")


func _add_lasting(path: String, stand_in: String, called: String) -> void:
	var node: Node = Parts.make(path, stand_in)
	if node != null:
		node.name = called
		node.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(node)
