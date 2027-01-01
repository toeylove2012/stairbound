class_name Hud
extends Control
# What lies over the table: the menu that folds away and the speed at the upper left, the ribbon that says whose turn it is, and the light round END TURN.
# Sizes: 900 units are the height of a phone (about 400 dp), so 88 units are a finger wide (40 dp).
const TOUCH := 88.0
var m: Match; var row: HBoxContainer; var drawer: Panel; var shade: Control; var open_btn: Button; var speed_btn: Button; var auto_btn: Button; var glow: Node2D; var state := "" # state of END TURN: "foe", "more" (something can still be played), "none"
static func make(mt: Match) -> Hud:
	var h := Hud.new(); h.m = mt; h.mouse_filter = MOUSE_FILTER_IGNORE; h.set_anchors_preset(PRESET_FULL_RECT); mt.top.add_child(h); h._build(); return h
static func inset() -> float: # a camera hole or a round corner at the left of the screen, in units
	if not OS.has_feature("mobile"): return 0.0
	var win := DisplayServer.window_get_size(); return clampf(DisplayServer.get_display_safe_area().position.x * A.get_viewport().get_visible_rect().size.x / maxf(1.0, win.x), 0.0, 130.0)
func _build() -> void:
	for c in get_children(): c.queue_free()
	drawer = null; shade = null; row = HBoxContainer.new(); row.add_theme_constant_override("separation", 12); row.position = Vector2(22 + inset(), 16); add_child(row)
	open_btn = A.button(row, "", Vector2(TOUCH, TOUCH - 4), _press, 30)
	var ic := Control.new(); ic.set_anchors_preset(PRESET_FULL_RECT); ic.mouse_filter = MOUSE_FILTER_IGNORE; open_btn.add_child(ic); ic.draw.connect(func():
		var c := ic.size * 0.5; var shut := m.log_ == null and drawer == null
		for w in [[9.0, Color(0.09, 0.04, 0.02)], [5.0, A.GOLD]]:
			if shut:
				for y in [-13.0, 0.0, 13.0]: ic.draw_line(c + Vector2(-18, y), c + Vector2(18, y), w[1], w[0], true)
			else: ic.draw_line(c + Vector2(-14, -14), c + Vector2(14, 14), w[1], w[0], true); ic.draw_line(c + Vector2(-14, 14), c + Vector2(14, -14), w[1], w[0], true))
	open_btn.set_meta("icon", ic)
	speed_btn = A.button(row, "%dx" % int(A.speed), Vector2(TOUCH, TOUCH - 4), func(): A.speed = 1.0 if A.speed > 2.5 else A.speed + 1.0; speed_btn.text = "%dx" % int(A.speed); Engine.time_scale = A.speed, 30)
	auto_btn = A.button(row, "AUTO", Vector2(118, TOUCH - 4), func(): m.auto = false; refresh(), 25); auto_btn.modulate = Color(1.45, 1.12, 0.62) # only while it plays for me: one tap takes the match back
	for b in [open_btn, speed_btn, auto_btn]: # a finger needs 88, the eye needs less: the picture is smaller than the place that can be pressed
		for z in ["normal", "hover", "pressed"]:
			var bx: StyleBox = b.get_theme_stylebox(z).duplicate()
			for sd in 4: bx.set_expand_margin(sd, -11.0)
			b.add_theme_stylebox_override(z, bx)
	row.modulate = Color(0.86, 0.84, 0.82)
	refresh()
func refresh() -> void: auto_btn.visible = m.auto; (open_btn.get_meta("icon") as Control).queue_redraw()
func _press() -> void:
	if drawer: fold()
	elif m.log_: m._log(); refresh()
	else: _open()
func fold() -> void:
	if drawer: drawer.queue_free(); shade.queue_free(); drawer = null; shade = null
	refresh()
func _open() -> void:
	shade = Control.new(); shade.set_anchors_preset(PRESET_FULL_RECT); add_child(shade); move_child(shade, 0); shade.gui_input.connect(func(e: InputEvent): if e is InputEventMouseButton and e.pressed: fold()) # a tap beside it shuts it
	var l := [["Leave", "ออกจากแมตช์", func(): m.quit.emit()]]
	if m.lesson == null:
		l.append(["AUTO: play for me", "AUTO: เล่นแทน", func(): m.auto = true; fold(); m._auto()] if not m.auto else ["AUTO: stop", "AUTO: หยุด", func(): m.auto = false; fold()])
		l.append(["Combat log", "บันทึกการต่อสู้", func(): fold(); m._log(); refresh()]); l.append(["ภาษาไทย", "English", func(): A.th = not A.th; A.save(); _build(); m.tongue()])
	l.append(["Music: on" if A.tune else "Music: off", "เพลง: เปิด" if A.tune else "เพลง: ปิด", func(): A.tune = not A.tune; A.save(); A.music(A.asked); _again()])
	l.append(["Sounds: on" if A.sfx else "Sounds: off", "เสียง: เปิด" if A.sfx else "เสียง: ปิด", func(): A.sfx = not A.sfx; A.save(); _again()])
	drawer = Panel.new(); drawer.add_theme_stylebox_override("panel", A.leather()); drawer.position = Vector2(row.position.x, 112); drawer.size = Vector2(344, 44 + l.size() * 92); add_child(drawer); var y := 26.0
	for q in l: A.button(drawer, A.L(q[0], q[1]), Vector2(300, 82), q[2], 26).position = Vector2(22, y); y += 92.0
	drawer.pivot_offset = Vector2(40, 0); drawer.scale = Vector2(0.9, 0.7); drawer.modulate.a = 0.0; var w := create_tween().set_parallel(); w.tween_property(drawer, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); w.tween_property(drawer, "modulate:a", 1.0, 0.1); refresh()
func _again() -> void: drawer.free(); shade.free(); _open(); drawer.modulate.a = 1.0

# ---------- END TURN ----------
func light() -> void: # the three looks of the button: called whenever the marks of the table are
	var b := m.end_btn; var now := "foe" if b.disabled else "more" if m.can_act() else "none"
	if glow == null: glow = Node2D.new(); b.get_parent().add_child(glow); b.get_parent().move_child(glow, b.get_index()); glow.draw.connect(_glow)
	if now == state: return
	state = now; glow.queue_redraw(); var tint: Color = {"foe": Color(0.62, 0.50, 0.40), "more": Color(1.0, 0.80, 0.55), "none": Color(1.12, 1.14, 1.05)}[now]
	for q in [["normal", tint], ["hover", tint * 1.1], ["pressed", tint * 0.8]]: b.add_theme_stylebox_override(q[0], A.painted("button_turn_on", 0.0, q[1]))
	b.add_theme_stylebox_override("disabled", A.painted("button_turn", 0.0, tint)); b.add_theme_color_override("font_disabled_color", Color("b39c82"))
func _process(_dt: float) -> void:
	if state == "none" and glow: glow.queue_redraw()
func _glow() -> void:
	if state != "none": return
	var p := 0.5 + 0.5 * sin(m.clock * 4.2); var s := StyleBoxFlat.new(); s.draw_center = true; var r := Rect2(m.end_btn.position, m.end_btn.size)
	for i in range(6, -1, -1): s.set_corner_radius_all(14 + i * 4); s.bg_color = Color(Color("38f07a").lerp(Color("ffe05a"), i / 6.0), 0.14 + 0.14 * p); glow.draw_style_box(s, r.grow(5.0 + i * (3.2 + 1.5 * p)))
	s.set_corner_radius_all(14); s.bg_color = Color("c8ffb0").lerp(Color("4dff86"), p); glow.draw_style_box(s, r.grow(4.0))

# ---------- the ribbon ----------
# dark stone with a gold edge, only as wide as its words; it grows out of the middle, waits, and goes. Returns when it has been read.
static func ribbon(mt: Match, t: String, hold: float, tint := Color.WHITE, big := 1.0) -> void:
	var b := Node2D.new(); b.position = Vector2(800, Match.MID); b.z_index = 45; mt.fx.add_child(b); var fs := int(54 * big); var w := clampf(A.title.get_string_size(t, 0, -1, fs).x + 190.0 * big, 420.0 * big, 1240.0); var h := 128.0 * big
	var g := GradientTexture2D.new(); g.fill = GradientTexture2D.FILL_RADIAL; g.fill_from = Vector2(0.5, 0.5); g.fill_to = Vector2(1.0, 0.5); g.gradient = Gradient.new(); g.gradient.set_color(0, Color(1.0, 0.80, 0.36, 0.75) * tint); g.gradient.set_color(1, Color(1.0, 0.70, 0.25, 0.0)); g.width = 128; g.height = 64; var halo := A.sprite(g, Vector2.ZERO, Vector2(w * 1.45, h * 2.5), b)
	halo.modulate.a = 0.6; var bar := h * 0.62; var far := w * 0.5 + 190.0 * big # a ribbon of dark smoke between two fine gold rules: what stands on the table is still seen around it
	var sm := GradientTexture2D.new(); sm.fill_from = Vector2.ZERO; sm.fill_to = Vector2(1, 0); sm.gradient = Gradient.new(); sm.gradient.offsets = PackedFloat32Array([0.0, 0.28, 0.72, 1.0]); var dk := Color(0.05, 0.03, 0.05); sm.gradient.colors = PackedColorArray([Color(dk, 0), Color(dk, 0.86), Color(dk, 0.86), Color(dk, 0)]); sm.width = 256; sm.height = 4; A.sprite(sm, Vector2.ZERO, Vector2(far * 2.0, bar), b)
	for y in [-0.5, 0.5]:
		var ln := Line2D.new(); ln.points = PackedVector2Array([Vector2(-far, y * bar), Vector2(-far * 0.45, y * bar), Vector2(far * 0.45, y * bar), Vector2(far, y * bar)]); ln.width = 2.6; ln.gradient = Gradient.new(); var gc := Color(0.95, 0.76, 0.38) * tint; ln.gradient.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0]); ln.gradient.colors = PackedColorArray([Color(gc, 0), Color(gc, 0.95), Color(gc, 0.95), Color(gc, 0)]); b.add_child(ln)
	A.label(b, Vector2(0, -1), fs, t, A.GOLD if tint == Color.WHITE else A.GOLD.lerp(tint, 0.35), w)
	b.scale = Vector2(0.72, 0.72); b.modulate.a = 0.0; A.sound("latch", 0.6); mt._to(b, "modulate:a", 1.0, 0.12); mt._to(halo, "modulate:a", 0.45, 0.18 + hold, Tween.TRANS_SINE); await mt._to(b, "scale", Vector2.ONE, 0.2, Tween.TRANS_BACK).finished; await mt.wait(hold)
	mt._to(b, "scale", Vector2(1.05, 1.05), 0.18, Tween.TRANS_SINE); mt._to(b, "modulate:a", 0.0, 0.18, Tween.TRANS_SINE).tween_callback(b.queue_free)
