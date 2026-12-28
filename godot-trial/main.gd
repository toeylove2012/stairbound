extends Node
# Stairbound, one scene in Godot: the Aldermere board, two Heroes, six minions that can fight, one big move and a frame meter.
# Command line (after --): --shot=1.2,2.0 --out=/dir   pictures of the move at those seconds; --film: the move and one attack, for --write-movie.
const W := 1600.0
const H := 900.0
const ME := [["Pitchfork Imp", "pitchfork_imp", 2, 1, Vector2(0.44, 0.5)], ["The Nameless Ronin", "the_nameless_ronin", 5, 8, Vector2(0.5, 0.36)], ["Crested Ridgebird", "crested_ridgebird", 4, 5, Vector2(0.5, 0.5)]]
const FOE := [["Bell Wraith", "bell_wraith", 3, 5, Vector2(0.5, 0.5)], ["Beelzebub", "beelzebub", 6, 8, Vector2(0.5, 0.45)], ["Mimic", "mimic", 3, 4, Vector2(0.5, 0.5)]]
var view: SubViewport; var hud: CanvasLayer; var root: Node2D; var front: Node2D; var cam: Camera3D; var move: BigMove; var moves := {}; var floor_: ColorRect; var back_mat: ShaderMaterial; var res := 1.0; var move_btns := {}; var noise: Texture2D; var font: Font
var minions := []; var hero := []; var picked: Dictionary = {}; var aim: Line2D; var lock := false; var sounds := {}; var shake_ := 0.0; var shake_t := 0.0
var fps_label: Label; var frames := PackedFloat32Array(); var run_frames := PackedFloat32Array(); var runs_left := 0; var result := ""; var last_us := 0; var play_btn: Button; var ten_btn: Button; var shots: Array[float] = []; var out_dir := "."

func tex(n: String) -> Texture2D: return load("res://art/%s.webp" % n)
func _ready() -> void:
	noise = load("res://art/noise.png"); font = load("res://art/bitter-card.woff")
	res = clampf(900.0 / get_window().size.y, 0.55, 1.0) if OS.has_feature("mobile") else 1.0
	if FileAccess.file_exists("user://res") and OS.has_feature("mobile"): res = clampf(float(FileAccess.get_file_as_string("user://res")), 0.55, 1.0)
	var lim := AudioEffectHardLimiter.new(); lim.ceiling_db = -1.0; AudioServer.add_bus_effect(0, lim)
	_stage3d(); _table()
	_hud(); get_viewport().size_changed.connect(_fit); _fit(); reset()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			for s in a.substr(7).split(","): shots.append(float(s))
		if a.begins_with("--out="): out_dir = a.substr(6)
		if a == "--film": film = true
		if a.begins_with("--move="): first = a.substr(7)
		if a.begins_with("--hold="): hold_ = float(a.substr(7))
	if shots.size() > 0: _shoot()
	else: _warm()

# ---------- the 3D stage of the big moves, drawn over the 2D table ----------
func _stage3d() -> void:
	var env := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.04, 0.05, 0.1); e.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	e.glow_enabled = false; e.glow_intensity = 0.55; e.glow_strength = 1.0; e.glow_bloom = 0.0; e.glow_hdr_threshold = 0.86; e.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN; env.environment = e; add_child(env); set_meta("env", e)
	cam = Camera3D.new(); var pitch := deg_to_rad(50.0); var target := Vector3(0, 0, 1.12); cam.position = target + Vector3(0, sin(pitch), cos(pitch)) * 15.0; cam.rotation.x = -pitch; cam.near = 1.0; cam.far = 60.0; add_child(cam); cam.current = true
	# the 2D table is a picture at the far end of the 3D stage: so the pan and the fire stand in front of it, and one glow covers both
	view = SubViewport.new(); view.size_2d_override_stretch = true; view.disable_3d = true; view.render_target_update_mode = SubViewport.UPDATE_ALWAYS; view.gui_disable_input = true; add_child(view)
	var back := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(130, 60); back.mesh = qm; var bm := ShaderMaterial.new(); bm.shader = load("res://shaders/back.gdshader"); bm.set_shader_parameter("pic", view.get_texture()); bm.render_priority = -100; back_mat = bm; back.material_override = bm; back.position = Vector3(0, 0, -55); cam.add_child(back)

func _fit() -> void:
	var s := get_viewport().get_visible_rect().size; var o := (s - Vector2(W, H)) * 0.5; view.size = Vector2i(Vector2(get_window().size) * res); get_viewport().scaling_3d_scale = res; view.size_2d_override = Vector2i(s); root.position = o; front.position = o; (hud.get_node("ui") as Control).size = s
	var f := rad_to_deg(2.0 * atan(s.y * 0.5 / 1679.0)); cam.set_meta("fov", f); cam.fov = f

# ---------- the table ----------
func _sprite(t: Texture2D, at: Vector2, size: Vector2, p: Node) -> Sprite2D: var s := Sprite2D.new(); s.texture = t; s.position = at; s.scale = size / t.get_size(); s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; p.add_child(s); return s
func _table() -> void:
	root = Node2D.new(); view.add_child(root)
	_sprite(tex("board"), Vector2(W, H) * 0.5, Vector2(2100, 900), root)
	for y in [313.0, 572.0]:
		_sprite(tex("rest"), Vector2(1506, y), Vector2(166, 162), root)
		_sprite(tex("back"), Vector2(1506, y - 22), Vector2(74, 99), root)
	for side in 2: # the heroes stand in the board's own stone (tools/make_hero_frames.py of the web game: same openings, same round arch)
		var box := Rect2(724, 586, 152, 170) if side == 0 else Rect2(726, 97, 149, 155); var h := box.size.y; var pic := tex("hero_me" if side == 0 else "hero_foe"); var c := Vector2(0.48, 0.42) if side == 0 else Vector2(0.52, 0.44); var ww := 0.82
		var hn := Node2D.new(); root.add_child(hn); var p := Polygon2D.new(); var pts := PackedVector2Array([Vector2(0, h)]); var uv := PackedVector2Array()
		for i in 25: pts.append(Vector2(box.size.x * (0.5 - 0.5 * cos(PI * i / 24.0)), 70.0 - 70.0 * sin(PI * i / 24.0)))
		pts.append(Vector2(box.size.x, h))
		for q in pts: uv.append((c + (q - box.size * 0.5) / box.size.x * ww) * 512.0)
		p.polygon = pts; p.uv = uv; p.texture = pic; p.position = box.position; hn.add_child(p); _sprite(tex("hero_aldermere_pc_me" if side == 0 else "hero_aldermere_pc_foe"), box.get_center(), box.size + Vector2(68, 68), hn)
		_sprite(tex("hp"), Vector2(box.end.x - 9, box.end.y - 20), Vector2(50, 56), hn); var l := _num(hn, Vector2(box.end.x - 9, box.end.y - 22), 25); hero.append({"hp": 30, "label": l, "pos": box.get_center(), "node": hn})
	floor_ = ColorRect.new(); floor_.position = Vector2(-400, -100); floor_.size = Vector2(2400, 1100); floor_.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(floor_)
	for k in ["flambe", "judgement", "last_cut"]:
		var m: BigMove = load("res://%s.gd" % k).new(); add_child(m); moves[k] = m
		m.back = back_mat
		m.setup(cam, noise, {"flambe": "floor", "judgement": "pool", "last_cut": "pass"}[k]); m.hit.connect(_move_hit); m.hit_one.connect(func(i: int):
			for x in minions:
				if x.side == 1 and x.slot == i and not x.dead: _hurt(x, move.damage))
		m.done.connect(_move_done); m.cue.connect(sound); m.land.connect(_jump); m.hit_hero.connect(_hero_hit); m.destroy.connect(func(i: int):
			for x in minions:
				if x.side == 1 and x.slot == i and not x.dead: x.dead = true; x["taken"] = true)
		m.shake.connect(func(p: float): shake_ = maxf(shake_, p))
	_use("judgement")
	aim = Line2D.new(); aim.width = 9; aim.default_color = Color("ff5a3c"); aim.visible = false; aim.antialiased = true

func _num(p: Node, at: Vector2, size: int) -> Label:
	var l := Label.new(); l.add_theme_font_override("font", font); l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02)); l.add_theme_constant_override("outline_size", int(size * 0.36)); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.size = Vector2(80, 40); l.position = at - Vector2(40, 20); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(l); return l

func reset() -> void:
	for m in minions: m.node.queue_free()
	minions.clear(); picked = {}
	for i in 2:
		hero[i].hp = 30
		hero[i].label.text = "30"
	for side in 2:
		for i in 3: _spawn(side, i, (ME if side == 0 else FOE)[i])
	if aim.get_parent() == null: front.add_child(aim)

func _spawn(side: int, i: int, d: Array) -> void:
	var n := Node2D.new(); n.position = Vector2(800 + (i - 1) * 158, 343 if side == 1 else 507); root.add_child(n)
	var sh := _sprite(tex("frame"), Vector2(5, 9), Vector2(140, 175), n); sh.modulate = Color(0, 0, 0, 0.42)
	var pic := _sprite(tex(d[1]), Vector2(0, 2), Vector2(103, 142), n); var mt := ShaderMaterial.new(); mt.shader = load("res://shaders/card.gdshader"); mt.set_shader_parameter("noise", noise); mt.set_shader_parameter("mid", d[4]); mt.set_shader_parameter("crop", Vector2(0.52, 0.956)); pic.material = mt
	var fr := _sprite(tex("frame_legend" if d[1] == "beelzebub" else "frame"), Vector2.ZERO, Vector2(134, 168), n); var mf := ShaderMaterial.new(); mf.shader = mt.shader; mf.set_shader_parameter("oval", false); mf.set_shader_parameter("noise", noise); fr.material = mf
	_sprite(tex("atk"), Vector2(-46, 64), Vector2(50, 51), n); _sprite(tex("hp"), Vector2(47, 64), Vector2(43, 48), n)
	minions.append({"node": n, "side": side, "atk": d[2], "hp": d[3], "max": d[3], "home": n.position, "slot": i, "mats": [mt, mf], "atk_l": _num(n, Vector2(-45, 62), 25), "hp_l": _num(n, Vector2(47, 62), 25), "used": false, "dead": false, "name": d[0]}); _write(minions[-1])

func _write(m: Dictionary) -> void: m.atk_l.text = str(m.atk); m.hp_l.text = str(m.hp); m.hp_l.modulate = Color("ff6a5a") if m.hp < m.max else Color.WHITE
func _par(m: Dictionary, k: String, v: Variant) -> void:
	for x in m.mats: x.set_shader_parameter(k, v)

# ---------- fighting ----------
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and lock: move.tap()
	if not (e is InputEventMouseButton) or lock: return
	var p: Vector2 = e.position - root.position; var m := _at(p)
	if e.pressed:
		if not picked.is_empty() and not m.is_empty() and m.side == 1:
			_attack(picked, m)
			return
		picked = m if not m.is_empty() and m.side == 0 else {}
		if not picked.is_empty(): sound("click", 0.7, 1.2)
	elif not picked.is_empty() and not m.is_empty() and m.side == 1: _attack(picked, m)
	for k in minions: k.node.scale = Vector2.ONE * (1.07 if not picked.is_empty() and is_same(k, picked) else 1.0)
func _at(p: Vector2) -> Dictionary:
	for m in minions:
		if not m.dead and Rect2(m.node.position - Vector2(70, 86), Vector2(140, 172)).has_point(p): return m
	return {}
func _attack(a: Dictionary, b: Dictionary) -> void:
	lock = true; picked = {}; a.node.z_index = 5; var to: Vector2 = b.home + (a.home - b.home).normalized() * 96.0; var back: Vector2 = a.home + (a.home - b.home).normalized() * 26.0
	var tw := create_tween(); tw.tween_property(a.node, "position", back, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); tw.tween_property(a.node, "position", to, 0.11).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	tw.tween_callback(func(): sound("clash", 1.0, 1.0); sound("thud", 1.0, 1.0); shake_ = 0.6; _hurt(b, a.atk); _hurt(a, b.atk); var k: Vector2 = b.home + (b.home - a.home).normalized() * 16.0; var t2 := create_tween(); t2.tween_property(b.node, "position", k, 0.05); t2.tween_property(b.node, "position", b.home, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	tw.tween_interval(0.07); tw.tween_property(a.node, "position", a.home, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_callback(func(): a.node.z_index = 0; a.node.scale = Vector2.ONE; lock = false)
func _number(at: Vector2, n: int) -> void:
	var l := _num(front, at, 62); l.text = "-%d" % n; l.add_theme_color_override("font_color", Color("ffe9a8")); l.size = Vector2(160, 90); l.position = at - Vector2(80, 50); l.pivot_offset = Vector2(80, 45); l.scale = Vector2.ONE * 2.2
	var tw := create_tween(); tw.tween_property(l, "scale", Vector2.ONE, 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_interval(0.55); tw.tween_property(l, "position:y", l.position.y - 40, 0.35); tw.parallel().tween_property(l, "modulate:a", 0.0, 0.35); tw.tween_callback(l.queue_free)
func _hurt(m: Dictionary, n: int) -> void:
	if m.dead: return
	m.hp -= n; _write(m); _number(m.home, n)
	var tf := create_tween(); tf.tween_method(func(v: float): _par(m, "flash", v), 0.85, 0.0, 0.28)
	if m.hp <= 0:
		m["taken"] = move.t >= 0.0 and move.halves.size() > 0 # the move itself has taken this card apart
		m.dead = true; var td := create_tween(); td.tween_interval(0.25); td.tween_callback(func(): sound("crunch", 0.6, 0.9)); td.tween_method(func(v: float): _par(m, "burn", v), 0.0, 1.0, 0.75)
		for c in m.node.get_children():
			if c.material == null: td.parallel().tween_property(c, "modulate:a", 0.0, 0.4)

# ---------- the big move ----------
# the enemies' cards as they are now, side by side in one picture: the move takes them off the table
var snap_: SubViewport
func _take() -> void:
	if snap_ == null:
		snap_ = SubViewport.new(); snap_.size = Vector2i(1440, 460); snap_.size_2d_override = Vector2i(720, 230); snap_.size_2d_override_stretch = true; snap_.transparent_bg = true; snap_.disable_3d = true; add_child(snap_)
	for c in snap_.get_children(): c.queue_free()
	var list := []
	for i in 3: list.append({"px": Vector2.ZERO, "dies": false, "there": false})
	for m in minions:
		if m.side == 1 and not m.dead:
			var i: int = m.slot; var n: Node2D = m.node.duplicate(); n.position = Vector2(90 + 180 * i, 115); n.visible = true; snap_.add_child(n); list[i] = {"px": m.home, "dies": m.hp <= move.damage, "there": true}
	var hn: Node2D = hero[1].node.duplicate(); hn.position = Vector2(630, 115) - hero[1].pos; hn.visible = true; snap_.add_child(hn)
	snap_.render_target_update_mode = SubViewport.UPDATE_ONCE; move.take(list, snap_.get_texture())
func _jump() -> void:
	for m in minions:
		if m.dead: continue
		var h0: Vector2 = m.home + (move.nudge[m.slot] if m.side == 1 and move.t >= 0.0 else Vector2.ZERO)
		var h := 20.0 if m.side == 0 else 9.0; var tw := create_tween(); tw.tween_interval(absf(m.home.x - 800.0) * 0.00018); tw.tween_property(m.node, "position", h0 + Vector2(0, -h), 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); tw.parallel().tween_property(m.node, "rotation", 0.05 if m.home.x > 800.0 else -0.05, 0.09); tw.tween_property(m.node, "position", h0, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); tw.parallel().tween_property(m.node, "rotation", 0.0, 0.13)
		tw.tween_callback(func(): sound("thud", 0.35, 1.3 + randf() * 0.3))
func _use(k: String) -> void: move = moves[k]; floor_.material = move.floor_mat
func cast() -> void:
	if lock: return
	_take(); lock = true; picked = {}; run_frames.clear(); (get_meta("env") as Environment).glow_enabled = true; move.play()
func _move_hit() -> void:
	for m in minions:
		if m.side == 1: _hurt(m, move.damage)
	if move.hits_hero: _hero_hit(move.damage)
func _hero_hit(n: int) -> void: hero[1].hp = maxi(0, hero[1].hp - n); hero[1].label.text = str(hero[1].hp); _number(hero[1].pos, n)
func _tune(p95: float) -> void:
	var goal := 1000.0 / clampf(DisplayServer.screen_get_refresh_rate(), 50.0, 120.0) * 1.12; var old := res
	if p95 > goal and res > 0.55: res = maxf(0.55, res - (0.14 if p95 > goal * 1.5 else 0.08))
	if res != old:
		_fit()
		var f := FileAccess.open("user://res", FileAccess.WRITE)
		if f: f.store_string(str(res))
func _move_done() -> void:
	lock = false; (get_meta("env") as Environment).glow_enabled = false
	for m in minions:
		_par(m, "lightup", Vector3.ZERO)
		_par(m, "dark", 0.0)
	var q := _stats(run_frames); result = "last move: p95 %.1f ms, longest %.1f ms  (%d%%)" % [q[1], q[0], int(res * 100)]
	if not film and shots.is_empty(): _tune(q[1])
	if runs_left > 0:
		ten.append_array(run_frames); runs_left -= 1; ten_btn.text = "%d" % runs_left if runs_left > 0 else "x10"
		if runs_left > 0:
			reset()
			cast()
		else:
			var s := _stats(ten); result = "TEN MOVES: p95 %.1f ms, longest %.1f ms, %d fps\nscreen %d Hz, %d x %d, sharpness %d%%, last of ten p95 %.1f" % [s[1], s[0], int(round(s[2])), int(DisplayServer.screen_get_refresh_rate()), get_window().size.x, get_window().size.y, int(res * 100), q[1]]; ten.clear()
var film := false
var first := "judgement"
var hold_ := 0.0
var film_wait := 1.5
var ten := PackedFloat32Array()
func _stats(a: PackedFloat32Array) -> Array:
	if a.is_empty(): return [0.0, 0.0, 0.0]
	var s := a.duplicate(); s.sort(); var sum := 0.0
	for v in s: sum += v
	return [s[-1], s[int((s.size() - 1) * 0.95)], 1000.0 * s.size() / maxf(sum, 0.001)]

# ---------- buttons, meter, sound ----------
func _hud() -> void:
	hud = CanvasLayer.new(); hud.layer = 10; add_child(hud); front = Node2D.new(); hud.add_child(front); var ui := Control.new(); ui.name = "ui"; ui.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.add_child(ui)
	var box := HBoxContainer.new(); box.add_theme_constant_override("separation", 14); box.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT); box.position = Vector2(26, -104); box.offset_top = -104; box.offset_left = 26; ui.add_child(box)
	_button(box, "RONIN", 170, func(): _press_move("judgement")); _button(box, "FLAMBE", 170, func(): _press_move("flambe")); _button(box, "LAST CUT", 190, func(): _press_move("last_cut")); ten_btn = _button(box, "x10", 96, func(): _press_ten()); _button(box, "Reset", 130, func(): _press_reset())
	fps_label = Label.new(); fps_label.add_theme_font_size_override("font_size", 21); fps_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9)); fps_label.add_theme_constant_override("outline_size", 7); fps_label.position = Vector2(26, 18); ui.add_child(fps_label)
func _press_move(k: String) -> void:
	if lock: return
	_use(k)
	runs_left = 0
	_revive()
	cast()
func _press_ten() -> void:
	if lock: return
	ten.clear(); runs_left = 10; ten_btn.text = "10"
	reset()
	cast()
func _press_reset() -> void:
	if not lock: reset()
func _revive() -> void:
	for m in minions:
		if m.side == 1 and m.dead:
			reset()
			return
func _button(p: Node, text: String, w: float, f: Callable) -> Button:
	var b := Button.new(); b.text = text; b.custom_minimum_size = Vector2(w, 72); b.focus_mode = Control.FOCUS_NONE; b.add_theme_font_size_override("font_size", 27); b.add_theme_color_override("font_color", Color("ffe7b0"))
	for st in ["normal", "hover", "pressed"]:
		var s := StyleBoxFlat.new(); s.bg_color = Color("4a2c10") if st == "normal" else Color("6b421b"); s.border_color = Color("e2b765"); s.set_border_width_all(3); s.set_corner_radius_all(12); s.shadow_color = Color(0, 0, 0, 0.5); s.shadow_size = 6; b.add_theme_stylebox_override(st, s)
	b.pressed.connect(f); p.add_child(b); return b
func sound(n: String, v := 1.0, pitch := 1.0) -> void:
	if not sounds.has(n): sounds[n] = load("res://sfx/%s.mp3" % n)
	var a := AudioStreamPlayer.new(); a.stream = sounds[n]; a.volume_db = linear_to_db(v) - 3.0; a.pitch_scale = pitch; add_child(a); a.finished.connect(a.queue_free); a.play()

func _process(dt: float) -> void:
	var now := Time.get_ticks_usec()
	if last_us > 0:
		frames.append((now - last_us) / 1000.0)
		if frames.size() > 600: frames.remove_at(0)
	if last_us > 0 and move.t >= 0.0: run_frames.append((now - last_us) / 1000.0)
	last_us = now
	if Engine.get_process_frames() % 20 == 0:
		var s := _stats(frames); fps_label.text = "Godot  %d fps   p95 %.1f ms   longest %.1f ms   (last %d frames)\n%s" % [int(round(s[2])), s[1], s[0], frames.size(), result]
	# the table shakes with the 3D stage; minions take the light of the fire
	shake_t += dt; shake_ = maxf(0.0, shake_ - dt * 2.6 * maxf(shake_, 0.35)); var o := Vector2(sin(shake_t * 61.0), cos(shake_t * 47.0)) * 9.0 * shake_ * shake_; root.position = (get_viewport().get_visible_rect().size - Vector2(W, H)) * 0.5 + o; cam.h_offset = -o.x / 112.0; cam.v_offset = o.y / 112.0
	for m in minions:
		if m.side == 1: m.node.visible = not (move.t >= 0.0 and move.holds(m.slot)) and not (m.dead and move.halves.size() > 0 and move.t >= 0.0) and not m.get("taken", false)
	if runs_left > 0 and move.held > 0.5: move.tap()
	for m in minions: # the enemies make room for a move, and come back after it
		var off: Vector2 = move.nudge[m.slot] if m.side == 1 and move.t >= 0.0 else Vector2.ZERO
		if off != Vector2.ZERO:
			if off != m.get("off", Vector2.ZERO): m.node.position = m.home + off
			m["off"] = off
		elif m.get("off", Vector2.ZERO) != Vector2.ZERO: m.node.position = m.home; m["off"] = Vector2.ZERO
	minions[1].node.modulate = Color.WHITE.lerp(Color(0.35, 0.28, 0.32), move.dark if move.away and move.t >= 0.0 else 0.0)
	hero[1].node.visible = not (move.t >= 0.0 and move.has_method("holds_hero") and move.holds_hero())
	if move.t >= 0.0:
		for m in minions:
			_par(m, "lightup", move.tint_ * move.light * (1.0 if m.side == 1 else 0.55))
			_par(m, "dark", move.dark)
	aim.visible = not picked.is_empty()
	if aim.visible:
		var a: Vector2 = picked.home; var b := front.get_local_mouse_position(); var pts := PackedVector2Array()
		for i in 21: pts.append(a.lerp(b, i / 20.0) + Vector2(0, -80.0 * sin(i / 20.0 * PI)))
		aim.points = pts

# Every shader and sound of the move is used once behind a curtain, so that nothing is compiled while it plays.
func _warm() -> void:
	lock = true; var c := ColorRect.new(); c.color = Color(0.04, 0.05, 0.1); c.set_anchors_preset(Control.PRESET_FULL_RECT); hud.get_node("ui").add_child(c); var l := _num(c, get_viewport().get_visible_rect().size * 0.5, 44); l.text = "Stairbound"; l.size = Vector2(600, 80); l.position -= Vector2(260, 20)
	for n in ["hush", "click", "charge", "swish_heavy", "slam", "bell_toll", "fire_burst", "thud", "clash", "film_furnace_roar", "metal_break", "quake", "coin_ring", "crunch", "gale", "sub_drop", "card_brush", "glint", "film_iai", "swish_quick", "sheath", "cast_hum", "latch", "cut_ring", "wind_cut", "ronin_domain", "ronin_dash", "ronin_slide", "ronin_click", "ronin_tear", "clash_heavy", "hit_big", "swing_air", "hit_body", "hit_body2", "hit_body3", "fall_debris", "steel_scrape", "slash_cleave", "slash_sharp", "slash_crisp", "slash_short", "slash_quick", "slash_metal", "slash_impact", "slash_wind", "blade_ground", "shock_debris"]: sounds[n] = load("res://sfx/%s.mp3" % n)
	(get_meta("env") as Environment).glow_enabled = true
	for k in moves:
		_use(k); _take(); move.visible = true; move.speed = 0.0; move.muted = true
		for s in move.warm_at:
			move.t = s; move.apply()
			for i in 2: await get_tree().process_frame
		move.rest(); move.muted = false; move.speed = 1.0
	(get_meta("env") as Environment).glow_enabled = false; _use(first)
	for m in minions:
		_par(m, "lightup", Vector3.ZERO); _par(m, "dark", 0.0)
	await get_tree().process_frame; var tw := create_tween(); tw.tween_property(c, "modulate:a", 0.0, 0.4); tw.tween_callback(c.queue_free); lock = false; frames.clear(); last_us = 0
	if film: _film()

# ---------- for the workshop ----------
func _shoot() -> void:
	fps_label.visible = false; _use(first)
	move.held = hold_
	_take()
	for i in 4: await get_tree().process_frame
	for s in shots:
		if s < 0.0:
			move.t = -1.0; move.visible = false
		else:
			move.visible = true; (get_meta("env") as Environment).glow_enabled = true; move.speed = 0.0; move.muted = true; move.t = s; move.apply()
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/s_%05.2f.jpg" % [out_dir, maxf(s, 0.0)], 0.9)
	get_tree().quit()
func _film() -> void: # an attack, then the move; the player's tap is played by a clock
	fps_label.visible = false; _use(first); await get_tree().create_timer(0.7).timeout; cast()
	while move.t >= 0.0:
		if move.held > film_wait: move.tap()
		await get_tree().process_frame
	await get_tree().create_timer(0.8).timeout; get_tree().quit()
