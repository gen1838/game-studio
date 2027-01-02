class_name UiTitleTurn
extends RefCounted
## Which main menu has its turn (D73): A at every start of the game, then the other one each time a flight was left.
## Coming back from the harbour without a flight shows the same one again.

## THE ONE PLACE for menu B: put its class, an heir of UiTitle, second in this list. Nothing else has to change.
var menus: Array[Script] = [UiTitleBrush]

var _turn := 0
var _flew := false


func _init() -> void:
	Events.flight_started.connect(func(_flight: String, _seed: int) -> void: _flew = true)


## The main menu to open now.
func next() -> UiTitle:
	if _flew:
		_turn += 1
		_flew = false
	return menus[_turn % menus.size()].new()
