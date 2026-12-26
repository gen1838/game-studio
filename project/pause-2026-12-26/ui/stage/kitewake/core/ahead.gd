class_name Ahead
extends Node
## Reads the models flights will need from the disk while title and harbour are shown, one after the other in the
## background, so that the first flight need not wait for them. A flight that begins earlier reads the rest itself.
## Models only: the finished islands in sky/baked/ hold a collision shape, which the engine builds between two
## pictures however the file is read. That took up to 0.4 s for one island and would be seen at the title. The kites in
## look/models/ are left out for the same reason: Tam's kite alone held up a picture.

const FOLDERS := ["res://sky/pieces", "res://props"]
const KIND := "glb"

var _files: PackedStringArray = []
var _open := ""
## Without a hold on them the engine would forget them again.
var _kept: Array[Resource] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for folder: String in FOLDERS:
		for file in ResourceLoader.list_directory(folder):
			if file.get_extension() == KIND:
				_files.append(folder.path_join(file))


func is_done() -> bool:
	return _open.is_empty() and _files.is_empty()


func _process(_delta: float) -> void:
	# Checks and drives begin their flights at once, and a flight that is under way must not be disturbed.
	if not Preparing.on or Game.phase not in [Game.TITLE, Game.HARBOUR]:
		return
	if not _open.is_empty():
		if ResourceLoader.load_threaded_get_status(_open) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return
		var found := ResourceLoader.load_threaded_get(_open)
		if found != null:
			_kept.append(found)
		_open = ""
	if _files.is_empty() or DisplayServer.get_name() == "headless":
		set_process(false)
		return
	_open = _files[0]
	_files.remove_at(0)
	if ResourceLoader.load_threaded_request(_open) != OK:
		_open = ""
