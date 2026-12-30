extends SceneTree
func _init() -> void:
	var b := ResourceLoader.load("res://sunday.res") as BakedIsland
	for k: String in b.pieces:
		if k in ["sunday_low","sunday_tall","sunday_long","sunday_house","bell_frame","clock"]:
			for x: Transform3D in b.pieces[k]: print("AT %s %s yaw %.2f" % [k, x.origin.snappedf(0.1), x.basis.get_euler().y])
	quit()
