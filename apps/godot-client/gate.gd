class_name Gate
extends RefCounted
# The ways between the rooms: the two Heroes who meet before a match. (The opening of the game is title.gd.)

# ---------- the meeting ----------
const SLANT := [Vector2(110, 0), Vector2(700, 0), Vector2(590, 500), Vector2(0, 500)]
static func stone(p: Node, r: Rect2, tint := Color.WHITE) -> NinePatchRect: # dark stone with gold corners, the material of the ribbon
	var n := NinePatchRect.new(); n.texture = load("res://art/kit/button_turn.webp"); n.patch_margin_left = 64; n.patch_margin_right = 64; n.patch_margin_top = 60; n.patch_margin_bottom = 60; var k := r.size.y / 146.0 if r.size.y < 146.0 else 1.0; n.size = r.size / k; n.scale = Vector2(k, k); n.position = r.position; n.modulate = tint; n.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(n); return n
static func plank(p: Node, r: Rect2, k := 1.5) -> Panel: # the plaque of wood and bronze, larger
	var n := Panel.new(); n.add_theme_stylebox_override("panel", A.pill()); n.size = r.size / k; n.scale = Vector2(k, k); n.position = r.position; n.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(n); return n
static func banner(p: Node, id: String, s: int) -> Node2D: # a tall slanted flag with the Hero on it
	var h: Dictionary = A.data.heroes[id]; var n := Node2D.new(); p.add_child(n); n.position = Vector2(40 + 820 * s, 170); var edge: Color = [Color("b98a4a"), Color("b0603e")][s]
	for i in 5: var sh := Polygon2D.new(); sh.polygon = PackedVector2Array(SLANT); sh.color = Color(0, 0, 0, 0.13); sh.position = Vector2(6 + i * 3, 10 + i * 4); n.add_child(sh)
	var t := A.pic(A.face(id)); var z := t.get_size(); var k := maxf(700.0 / z.x, 500.0 / z.y); var off := Vector2((z.x - 700.0 / k) * 0.5, (z.y - 500.0 / k) * 0.22)
	var f := Polygon2D.new(); f.polygon = PackedVector2Array(SLANT); f.uv = PackedVector2Array(SLANT.map(func(v): return v / k + off)); f.texture = t; f.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; n.add_child(f)
	var low := Polygon2D.new(); low.polygon = PackedVector2Array([Vector2(652, 220), Vector2(590, 500), Vector2(0, 500), Vector2(61, 220)]); low.vertex_colors = PackedColorArray([Color(0, 0, 0, 0), Color(0.02, 0.01, 0.05, 0.85), Color(0.02, 0.01, 0.05, 0.85), Color(0, 0, 0, 0)]); n.add_child(low)
	var fe := Line2D.new(); fe.points = PackedVector2Array(SLANT); fe.closed = true; fe.width = 30.0; fe.default_color = Color(0.09, 0.045, 0.03); fe.joint_mode = Line2D.LINE_JOINT_SHARP; fe.antialiased = true; n.add_child(fe)
	var fr := Line2D.new(); fr.points = PackedVector2Array(SLANT); fr.closed = true; fr.width = 24.0; fr.texture = load("res://art/kit/rim.webp"); fr.texture_mode = Line2D.LINE_TEXTURE_TILE; fr.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED; fr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR; fr.joint_mode = Line2D.LINE_JOINT_SHARP; fr.antialiased = true; fr.default_color = [Color(0.92, 0.88, 0.78), Color(0.88, 0.70, 0.62)][s]; n.add_child(fr) # the worn bronze rim of the plaques
	var nm := str(h.name).trim_prefix("Overlord "); var w := clampf(A.title.get_string_size(nm, 0, -1, 40).x + 150.0, 330.0, 560.0); plank(n, Rect2(310 - w * 0.5, 424, w, 92)); var lb := A.label(n, Vector2(310, 468), 40, nm, A.GOLD, w - 60)
	while A.title.get_string_size(nm, 0, -1, lb.get_theme_font_size("font_size")).x > w - 70: lb.add_theme_font_size_override("font_size", lb.get_theme_font_size("font_size") - 1)
	A.label(n, Vector2(326, 392), 25, (str(h.get("etFloorLabel", "")) if h.get("boss") else "") if s == 1 and h.get("boss") else A.L("YOU", "คุณ") if s == 0 else A.L("OPPONENT", "คู่ต่อสู้"), edge.lightened(0.4), 400)
	var em := "res://art/kit/emblem_%s.webp" % id
	if ResourceLoader.exists(em): A.sprite(load(em), Vector2(112, 26) if s == 0 else Vector2(690, 26), Vector2(128, 128), n)
	return n
# lays the two flags over the picture of the place; returns the bar that fills while everything is fetched
static func meet(r: Control, me: String, foe: String) -> ColorRect:
	var flags := [banner(r, me, 0), banner(r, foe, 1)]; r.set_meta("flags", flags)
	var bed := ColorRect.new(); bed.color = Color(0.05, 0.03, 0.05, 0.8); bed.position = Vector2(546, 786); bed.size = Vector2(508, 14); r.add_child(bed); var bar := ColorRect.new(); bar.color = Color("ffcf6e"); bar.position = Vector2(550, 790); bar.size = Vector2(0, 6); r.add_child(bar)
	var vs := Node2D.new(); vs.position = Vector2(800, 412); r.add_child(vs); A.sprite(load("res://art/badge_duel.webp"), Vector2(5, 9), Vector2(262, 262), vs).modulate = Color(0, 0, 0, 0.45); A.sprite(load("res://art/badge_duel.webp"), Vector2.ZERO, Vector2(250, 250), vs); vs.scale = Vector2.ONE * 2.4; vs.modulate.a = 0.0; r.set_meta("vs", vs); var w := r.create_tween().set_parallel()
	for s in 2: var x: float = flags[s].position.x; flags[s].position.x += [-1000.0, 1000.0][s]; w.tween_property(flags[s], "position:x", x, 0.42).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	if Tale.says(foe) != "": # one sentence, as long as the two stand there
		var g := GradientTexture2D.new(); g.fill_from = Vector2.ZERO; g.fill_to = Vector2(1, 0); g.gradient = Gradient.new(); g.gradient.offsets = PackedFloat32Array([0.0, 0.25, 0.75, 1.0]); g.gradient.colors = PackedColorArray([Color(0.02, 0.01, 0.04, 0), Color(0.02, 0.01, 0.04, 0.78), Color(0.02, 0.01, 0.04, 0.78), Color(0.02, 0.01, 0.04, 0)]); var dark := TextureRect.new(); dark.texture = g; dark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; dark.position = Vector2(150, 690); dark.size = Vector2(1300, 72); dark.mouse_filter = Control.MOUSE_FILTER_IGNORE; r.add_child(dark); r.move_child(dark, 0)
		var l := A.label(r, Vector2(800, 726), 38, Tale.quoted(Tale.says(foe)), Color("ffe2a0"), 1300); l.add_theme_constant_override("outline_size", 8); l.modulate.a = 0.0; w.tween_property(l, "modulate:a", 1.0, 0.35).set_delay(0.55)
	A.sound("swish_heavy", 0.5); w.tween_property(vs, "scale", Vector2.ONE, 0.2).set_delay(0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); w.tween_property(vs, "modulate:a", 1.0, 0.1).set_delay(0.32); w.tween_callback(func(): A.any(["clash_far_1", "clash_far_2", "clash_far_3"], 0.5); sparks(r, 26)).set_delay(0.52); return bar
static func sparks(r: Control, n: int) -> void:
	var p := CPUParticles2D.new(); p.position = Vector2(800, 415); p.one_shot = true; p.explosiveness = 1.0; p.amount = n; p.lifetime = 0.6; p.spread = 180.0; p.gravity = Vector2(0, 500); p.initial_velocity_min = 180.0; p.initial_velocity_max = 620.0; p.scale_amount_min = 2.0; p.scale_amount_max = 6.0; p.color = Color("ffd98a"); p.emitting = true; r.add_child(p)
# everything is there: they strike together once, a flash, and the table lies behind it
static func clash(page: Control, r: Control) -> void:
	_deaf(page); var flags: Array = r.get_meta("flags"); var w := page.create_tween(); w.tween_interval(0.01); w.set_parallel()
	for s in 2: var x: float = flags[s].position.x; w.tween_property(flags[s], "position:x", x + [60.0, -60.0][s], 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); w.tween_property(flags[s], "position:x", x + [-1100.0, 1100.0][s], 0.34).set_delay(0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	var f := ColorRect.new(); f.color = Color(1.0, 0.93, 0.74, 0.0); f.set_anchors_preset(Control.PRESET_FULL_RECT); f.mouse_filter = Control.MOUSE_FILTER_IGNORE; page.add_child(f)
	w.tween_callback(func(): A.sound("clash_heavy", 0.45); sparks(r, 44)).set_delay(0.09); w.tween_property(f, "color:a", 0.5, 0.06).set_delay(0.09); w.tween_property(f, "color:a", 0.0, 0.26).set_delay(0.15); w.tween_property(r.get_meta("vs"), "modulate:a", 0.0, 0.12).set_delay(0.12); w.tween_property(page, "modulate:a", 0.0, 0.30).set_delay(0.18); w.chain().tween_callback(page.queue_free)
static func _deaf(n: Node) -> void: # what is leaving takes no more taps
	if n is Control: n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in n.get_children(): _deaf(c)
