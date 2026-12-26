extends Node3D
func _ready() -> void:
	var to := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): to = a.trim_prefix("--shots=")
	for who: String in ["tam", "barnaby"]:
		KiteMesh.dump_to = to + "/" + who + "_"
		var kite := KiteModel.new(); add_child(kite); kite.setup(who)
	get_tree().quit()
