extends Node
# -- --ways : every place on the main menu is pressed with a real finger and leads to its room; nothing lies over anything else. --ways=film: from the start of the game to the menu and once through it, to be filmed
var main: Node; var bad := 0
func _w(t: float) -> void: await get_tree().create_timer(t, true, false, true).timeout
func _tap(at: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = down; e.position = main.pages.box.get_global_transform_with_canvas() * at; e.global_position = e.position; Input.parse_input_event(e); await _w(0.08)
func _mid(n: String) -> Vector2: var b: Control = main.pages.box.get_node(n); return b.position + b.size * 0.5
func _ready() -> void:
	var F := "user://save_ways.json"; DirAccess.remove_absolute(F); Save.open(F); Save.open_all(); Save.s.gold = 640; Save.s.packs = 3; Save.s.dust = 2100; A.th = true
	if main.arg.ways == "film": await _film(); get_tree().quit(); return
	A.tune = false; await main._menu(); await _w(0.3); var spots: Array = main.pages.box.get_children().filter(func(c): return c is Button)
	if spots.size() != 9: bad += 1; print("WAYS places ", spots.size())
	for i in spots.size():
		if not Rect2(0, 0, 1600, 900).encloses(Rect2(spots[i].position, spots[i].size)): bad += 1; print("WAYS outside ", spots[i].name)
		if minf(spots[i].size.x, spots[i].size.y) < 80: bad += 1; print("WAYS small ", spots[i].name)
		for j in i:
			if Rect2(spots[i].position, spots[i].size).intersects(Rect2(spots[j].position, spots[j].size)): bad += 1; print("WAYS one over the other ", spots[i].name, " ", spots[j].name)
	for n in spots.map(func(c): return str(c.name)):
		await main._menu(); await _w(0.15); var was: Control = main.ui; await _tap(_mid(n)); var t := Time.get_ticks_msec()
		if n == "wheel": await _w(0.2); (print("WAYS wheel") if main.pages.box.has_node("drawer") else _no(n)); await _tap(Vector2(300, 450)); await _w(0.2); (_no("wheel does not shut") if main.pages.box.has_node("drawer") else null); continue
		while is_instance_valid(was) and main.ui == was and Time.get_ticks_msec() - t < 6000: await get_tree().process_frame
		if main.ui == was or main.ui == null: _no(n)
		else: print("WAYS ", n); await _w(0.8)
	await main._menu(); var th: bool = A.th; main._wheel(); await _w(0.2); await _tap(Vector2(1380, 166)); await _w(0.8)
	if A.th == th or not main.pages.box.has_node("drawer"): _no("language")
	A.th = th; A.save(); print("WAYS DONE bad ", bad); get_tree().quit()
func _no(n: String) -> void: bad += 1; print("WAYS leads nowhere ", n)
func _film() -> void:
	A.tune = true; A.sfx = true; var T := Title.open(main)
	while is_instance_valid(T): await get_tree().process_frame
	await get_tree().create_timer(4.0).timeout; main._wheel(); await get_tree().create_timer(1.8).timeout; main.pages.box.get_node("drawer").queue_free(); await get_tree().create_timer(0.8).timeout
	main.pages.library(); await get_tree().create_timer(2.2).timeout; main.pages.stall(); await get_tree().create_timer(2.0).timeout; main.pages.stair(); await get_tree().create_timer(2.2).timeout; main._menu(); await get_tree().create_timer(1.6).timeout; main.pages.play(); await get_tree().create_timer(2.4).timeout
