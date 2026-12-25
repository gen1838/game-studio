extends CanvasLayer
## Stand-in for ui/ui.tscn: starts the first flight by itself and shows the state in one line.

const FIRST := "first_flight"

var _text := Label.new()


func _ready() -> void:
	_text.position = Vector2(16.0, 12.0)
	_text.add_theme_color_override(&"font_color", Color(0.1, 0.15, 0.25))
	add_child(_text)


func _physics_process(_delta: float) -> void:
	if Game.phase == Game.TITLE:
		Game.start_flight(FIRST)


func _process(_delta: float) -> void:
	var kite := Game.world.player
	if is_instance_valid(kite):
		_text.text = "%s   %s   %.1f s   height %.0f m   (stand-in display)" % [Game.build_id, Game.phase, Game.seconds(), kite.position.y - Game.world.sea_level]
