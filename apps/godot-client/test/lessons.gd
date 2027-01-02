extends Node
# -- --lessons [--th] [--only=taunt,rush] [--shots] --out=/dir : plays every lesson with the mouse, exactly where the hand points, and checks that the table then says what the lesson says
var main: Node; var bad := 0
func _ready() -> void:
	if main.arg.has("film"): return # only the hands are wanted (tale.gd)
	A.th = main.arg.has("th"); A.tune = false; A.learnt = {}; var only: Array = (main.arg.get("only", "") as String).split(",", false); Engine.time_scale = 3.0; var n := 0
	for l in A.data.lessons + A.data.tale.scenes:
		if only.size() and not l.k in only: continue
		main.lesson(l.k); await get_tree().process_frame
		while main.m == null or main.m.lesson == null: await get_tree().process_frame
		var m: Match = main.m; var u: Lesson = m.lesson; var tries := 0; await get_tree().create_timer(0.3).timeout; n += 1
		while not u.done and tries < 40:
			if m.busy and m.modal == null: await get_tree().process_frame; continue
			if u.plate.find_children("*", "Button", true, false).size() or A.learnt.has(l.k): bad += 1; print("TOO SOON ", l.k)
			var i := u.at; var s: Dictionary = u.step(); if main.arg.has("shots") and tries % 9 == 0: await get_tree().create_timer(1.4).timeout; await _shot("%s_%d" % [l.k, i])
			if s.do[0] in ["play", "noplay", "forge"]: await get_tree().create_timer(0.4).timeout # until the card lies still
			await _do(m, s.do); tries += 1; var t := 0
			while u.at == i and t < 240: t += 1; await get_tree().process_frame
			while m.busy and m.modal == null and not u.done: await get_tree().process_frame
			if u.at == i: bad += 1; print("STUCK ", l.k, " step ", i + 1, " ", s.do); break
			for k in s.see:
				var v = m.g.players
				for q in (k as String).split("."): v = null if v == null else v.size() if q == "length" else v[int(q)] if v is Array and int(q) < v.size() else v.get(q) if v is Dictionary else null
				if JSON.stringify(v) != JSON.stringify(s.see[k]): bad += 1; print("LIE ", l.k, " step ", i + 1, " ", k, " is ", v, " not ", s.see[k])
		if u.plate.get_rect().intersects(Rect2(m._side() - 145, 420 - 232, 290, 464)): bad += 1; print("HIDDEN the enemy's card lies under the words ", l.k)
		if main.arg.has("shots"): await get_tree().create_timer(1.0).timeout; await _shot(l.k + "_end")
		await get_tree().process_frame
		if u.plate.find_children("*", "Button", true, false).size() != (2 if l.g == "tale" else 3) or not (Tale.at() >= 1 if l.g == "tale" else A.learnt.has(l.k)): bad += 1; print("NO END ", l.k)
		if u.plate.get_global_rect().end.y > 890: print("LONG ", l.k, " ", u.plate.get_global_rect().end.y)
	if only.is_empty() or main.arg.has("menu"): # the menu stands over the words, and its Leave really leaves
		Engine.time_scale = 1.0; main.lesson(A.data.lessons[0].k); await get_tree().process_frame
		while main.m == null or main.m.lesson == null: await get_tree().process_frame
		var q: Match = main.m; await get_tree().create_timer(1.0).timeout; var left := [false]; q.quit.connect(func(): left[0] = true); q.hud._press(); await get_tree().create_timer(0.5).timeout; await _shot("menu"); var b: Button = q.hud.drawer.find_children("*", "Button", true, false)[0]; var at := b.get_global_transform_with_canvas() * (b.size * 0.5)
		for down in [true, false]: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = down; e.position = at; e.global_position = at; get_viewport().push_input(e, true); await get_tree().process_frame
		if not left[0]: bad += 1; print("COVERED the menu of a lesson cannot be used")
	print("LESSONS ", n, " bad ", bad, " learnt ", A.learnt.size()); get_tree().quit()
func _shot(k: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/L_%s.jpg" % [main.arg.get("out", "."), k], 0.86)
func _do(m: Match, s: Array) -> void:
	var g := m.g; var o: Vector2 = m.root.position; var w := func(q) -> Vector2: return m.pos(SB.lessonRef(g, q)) if q else Vector2(800, 553)
	match str(s[0]):
		"play", "noplay", "forge": var f: CardFace = m.hand[g.players[0].hand[s[1]].uid]; await _drag(o + f.position + CardFace.SIZE * 0.5, o + (m.DECK[0] if s[0] == "forge" else w.call(s[2]) if s.size() > 2 else Vector2(800, 520)))
		"hit", "no": await _drag(o + w.call(s[1]), o + w.call(s[2]))
		"power": (await _drag(o + m.POWER[0], o + w.call(s[1]))) if s.size() > 1 else (await _tap(o + m.POWER[0]))
		"titan": await _tap(o + w.call(s[1])); await get_tree().create_timer(0.3).timeout; _press(m, s[2])
		"end": m.end_btn.pressed.emit()
		"pick": await get_tree().create_timer(0.5).timeout; _press(m, s[1])
func _press(m: Match, i: int) -> void:
	if m.modal: var l: Array = m.modal.find_children("*", "Button", true, false); l[i].pressed.emit()
func _tap(p: Vector2) -> void: _btn(p, true); await get_tree().process_frame; _btn(p, false); await get_tree().process_frame
func _drag(a: Vector2, b: Vector2) -> void:
	_btn(a, true); await get_tree().process_frame
	for i in 10: var p := a.lerp(b, (i + 1) / 10.0); var e := InputEventMouseMotion.new(); e.position = p; e.global_position = p; e.button_mask = MOUSE_BUTTON_MASK_LEFT; Input.parse_input_event(e); await get_tree().process_frame
	_btn(b, false); await get_tree().process_frame
func _btn(p: Vector2, on: bool) -> void: var e := InputEventMouseButton.new(); e.position = p; e.global_position = p; e.button_index = MOUSE_BUTTON_LEFT; e.pressed = on; Input.parse_input_event(e)
