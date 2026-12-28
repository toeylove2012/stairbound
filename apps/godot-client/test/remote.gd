extends Node
# -- --remote=/dir : the game with a save of its own, played from outside. /dir/do holds lines: tap x y | drag x y x y | wait s | shot name (in units of 1600x900)
var main: Node
func _ready() -> void:
	var dir: String = main.arg.remote; var F := "user://save_remote.json"; DirAccess.remove_absolute(F); Save.open(F); main._menu(); var f := dir + "/do"
	while true:
		await get_tree().create_timer(0.1, true, false, true).timeout
		if not FileAccess.file_exists(f): continue
		var l := FileAccess.get_file_as_string(f).split("\n", false); DirAccess.remove_absolute(f)
		for s in l:
			var q := s.split(" ")
			match q[0]:
				"tap": await _mouse(Vector2(float(q[1]), float(q[2])), [])
				"drag": await _mouse(Vector2(float(q[1]), float(q[2])), [Vector2(float(q[3]), float(q[4]))])
				"wait": await get_tree().create_timer(float(q[1]), true, false, true).timeout
				"shot": await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [dir, q[1]], 0.88)
		FileAccess.open(dir + "/done", FileAccess.WRITE).store_string("ok")
func _mouse(at: Vector2, to: Array) -> void:
	_move(at, false); await get_tree().process_frame; _btn(at, true); await get_tree().create_timer(0.08, true, false, true).timeout
	for t in to:
		for i in 14: at = at.lerp(t, (i + 1) / 14.0); _move(at, true); await get_tree().process_frame
	_btn(at, false); await get_tree().create_timer(0.1, true, false, true).timeout
func _move(p: Vector2, down: bool) -> void: var e := InputEventMouseMotion.new(); e.position = p; e.global_position = p; e.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0; Input.parse_input_event(e)
func _btn(p: Vector2, on: bool) -> void: var e := InputEventMouseButton.new(); e.position = p; e.global_position = p; e.button_index = MOUSE_BUTTON_LEFT; e.pressed = on; e.button_mask = MOUSE_BUTTON_MASK_LEFT if on else 0; Input.parse_input_event(e)
