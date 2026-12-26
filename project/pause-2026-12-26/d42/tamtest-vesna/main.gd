extends Node
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scene="):
			get_tree().change_scene_to_file.call_deferred(a.trim_prefix("--scene="))
