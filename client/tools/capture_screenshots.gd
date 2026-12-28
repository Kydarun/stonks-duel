extends SceneTree

const SCENES := [
	{"name": "MainLobby", "path": "res://scenes/views/MainLobby.tscn"},
	{"name": "MatchmakingVS", "path": "res://scenes/views/MatchmakingVS.tscn"},
	{"name": "DuelPrep", "path": "res://scenes/views/DuelPrep.tscn"},
	{"name": "DuelBoard", "path": "res://scenes/views/DuelBoard.tscn"},
	{"name": "DuelResult", "path": "res://scenes/views/DuelResult.tscn"},
]

var _index: int = 0
var _wait_frames: int = 0
var _current_node: Node = null


func _init() -> void:
	DisplayServer.window_set_size(Vector2i(768, 1376))
	root.size = Vector2i(768, 1376)
	root.content_scale_size = Vector2i(768, 1376)


func _load_next() -> void:
	if _current_node != null:
		_current_node.queue_free()
		_current_node = null
	if _index >= SCENES.size():
		print("ALL SCREENSHOTS CAPTURED")
		quit(0)
		return
	var entry: Dictionary = SCENES[_index]
	var packed := load(entry["path"]) as PackedScene
	if packed == null:
		printerr("FAILED TO LOAD: " + entry["path"])
		quit(1)
		return
	_current_node = packed.instantiate()
	root.add_child(_current_node)
	_wait_frames = 6


func _process(_delta: float) -> bool:
	if _current_node == null and _index < SCENES.size():
		_load_next()
		return false
	if _wait_frames > 0:
		_wait_frames -= 1
		if _wait_frames == 0:
			var img := root.get_texture().get_image()
			var entry: Dictionary = SCENES[_index]
			var out_path := ProjectSettings.globalize_path("res://screenshots/%s.png" % entry["name"])
			var err := img.save_png(out_path)
			print("SAVED %s (err=%d, size=%dx%d)" % [out_path, err, img.get_width(), img.get_height()])
			_index += 1
			_load_next()
	return false
