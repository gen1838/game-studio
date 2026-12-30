extends Node
func _ready() -> void:
	for f in ["stroke","numbers","slip_sign","wing_sign","air_line"]:
		var s = load("res://ui/%s.gd" % f)
		print(f, " ", s != null and s.can_instantiate())
	for v in [Vector3(1,0,40),Vector3(12,2,38),Vector3(-12,2,38),Vector3(8,6,-70)]: print(load("res://ui/slip_sign.gd").way_of(v))
	get_tree().quit()
