extends Node
# -- --points [--out=/dir] : the meter of a class: there from the first turn, also at 0; a real tap says where the points come from and what they do; the first ones are explained once in a save; nobody sees points he has no use for
var main: Node; var bad := 0
func _w(t: float) -> void: await get_tree().create_timer(t, true, false, true).timeout
func _no(t: String) -> void: bad += 1; print("POINTS wrong: ", t)
func _ready() -> void:
	var F := "user://save_points.json"; DirAccess.remove_absolute(F); Save.open(F); Save.open_all(); A.th = true; A.tune = false
	for c in Points.OF:
		if main.arg.has("who") and not c in main.arg.who.split(","): continue
		var k: String = Points.OF[c]; main.me = c; main.foe = "swordsman"; main.mine = []; main.purpose = ""; main._go()
		while main.m == null or not is_instance_valid(main.m) or main.m.stage == null: await get_tree().process_frame
		var m: Match = main.m; var t0 := Time.get_ticks_msec()
		while not m.modal and Time.get_ticks_msec() - t0 < 15000: await get_tree().process_frame
		await _w(0.4)
		while m.modal: # the first hand is kept
			var l: Array = m.modal.find_children("*", "Button", true, false).filter(func(b): return not b.disabled)
			if l.size(): l[-1].pressed.emit()
			await _w(0.3)
		await _w(1.2); m.auto = false; m.g.active = 0; m.g.players[0].hand = []; m.g.players[0].quest = null; m.g.players[0]["coins" if k == "crowns" else k] = 0; m.busy = false; m.sync(); m._sync_hand(); var p: Points = m.hero[0].points
		if not p.visible or p.key != k or p.n != 0: _no(c + " has no meter at 0")
		if m.hero[1].points.visible: _no(c + ": the other side shows one")
		Save.s["met"] = {}; m.g.players[0]["coins" if k == "crowns" else k] = 1; m.sync(); await _w(0.3)
		if not is_instance_valid(m.told_) or not Save.s.met.has(k): _no(c + ": the first point is not explained")
		if main.arg.has("out"): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/p_%s_1.jpg" % [main.arg.out, k], 0.9)
		m._hush_points(); m.g.players[0]["coins" if k == "crowns" else k] = 2; m.sync(); await _w(0.1)
		if is_instance_valid(m.told_): _no(c + ": explained twice")
		var at: Vector2 = get_viewport().get_final_transform() * m.low.get_global_transform_with_canvas() * (p.position + Vector2(40, 0))
		for down in [true, false]: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = down; e.position = at; e.global_position = at; Input.parse_input_event(e); await _w(0.12)
		if not is_instance_valid(m.told_): _no(c + ": a tap says nothing")
		else:
			var r := Rect2(m.told_.position, m.told_.size); var words := " ".join(PackedStringArray(m.told_.get_children().filter(func(x): return x is Label).map(func(x): return x.text)))
			if r.position.x < -40 or r.position.y < 0 or r.end.x > 1640 or not "ได้จาก" in words or not "ใช้ทำอะไร" in words: _no(c + ": the words " + str(r))
		if main.arg.has("out"): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/p_%s_2.jpg" % [main.arg.out, k], 0.9)
		if c == "glasswright": m.g.players[0].coins = 1; m.g.players[0].lenses = 1; m.sync(); (_no("a Glasswright sees Coins") if p.key != "lenses" or "Coins" in m.hero[0].info.text else null)
		m.queue_free(); main.m = null; await _w(0.2)
	print("POINTS DONE bad ", bad); get_tree().quit()
