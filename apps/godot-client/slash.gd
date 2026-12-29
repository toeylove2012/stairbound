class_name Slash
extends RefCounted
# Blows that belong to one card alone. A minion in OWN does not lunge like the others: its cut is drawn. (shaders/tide.gdshader)
const OWN := {"lord_captain_drownbeard": "tide"}
static func has(id: String) -> bool: return OWN.has(id.trim_suffix("_forged"))
static func _wave(m: Match, hit: Node2D, at: Vector2, turn: float, lean: float, big: float, late: float, seed_: float) -> void: # one wave, two halves: behind him and in front of him
	for h in [-1.0, 1.0]:
		var r := ColorRect.new(); r.size = Vector2(860, 600); r.pivot_offset = r.size * 0.5; r.position = at - r.size * 0.5; r.rotation = lean; r.scale = Vector2.ONE * big; r.mouse_filter = Control.MOUSE_FILTER_IGNORE; var s := ShaderMaterial.new(); s.shader = load("res://shaders/tide.gdshader"); r.material = s
		for q in [["half_", h], ["turn", turn], ["seed", seed_], ["t", -1.0], ["axes", Vector2(262, 158)], ["pen", 0.85 / big]]: s.set_shader_parameter(q[0], q[1])
		(hit.get_parent() if h < 0.0 else m.fx).add_child(r); r.z_index = 10 if h < 0.0 else 18; var w := r.create_tween(); w.tween_interval(late); w.tween_method(func(t: float): s.set_shader_parameter("t", t), 0.0, 0.82, 0.82); w.tween_callback(r.queue_free)
static func _fade(n: CanvasItem, from: float, late: float, long: float) -> void: var w := n.create_tween(); w.tween_property(n, "modulate:a", from, 0.0); w.tween_interval(late); w.tween_property(n, "modulate:a", 0.0, long); w.tween_callback(n.queue_free)
static func _glint(m: Match, at: Vector2, big: float) -> void: # a star on the blade
	var n := Node2D.new(); n.position = at; n.z_index = 45; n.material = m.add_mat(); m.fx.add_child(n); n.scale = Vector2.ONE * 0.1
	n.draw.connect(func():
		for q in [[118.0, 7.0, Color(0.55, 0.9, 1.0, 0.8)], [92.0, 3.6, Color.WHITE]]:
			for i in 2: var a := Vector2.from_angle(i * PI * 0.5); var b: Vector2 = a.orthogonal() * float(q[1]); var l: float = q[0] * (1.0 if i == 0 else 0.62); n.draw_colored_polygon(PackedVector2Array([a * l, b, -a * l, -b]), q[2] as Color)
		n.draw_texture_rect(m.dot(), Rect2(-60, -60, 120, 120), false, Color(0.5, 0.85, 1.0, 0.8)))
	var w := n.create_tween().set_parallel(); w.tween_property(n, "scale", Vector2.ONE * big, 0.07); w.tween_property(n, "rotation", 0.5, 0.24); w.chain().tween_property(n, "scale", Vector2.ONE * 0.05, 0.13); w.chain().tween_callback(n.queue_free)
static func _rings(m: Match, at: Vector2) -> void: # still water under his feet
	var n := Node2D.new(); n.position = at + Vector2(0, 62); n.z_index = 1; m.low.add_child(n); var st := {"t": 0.0}
	n.draw.connect(func():
		for i in 3:
			var r: float = 40.0 + fmod(st.t * 210.0 + i * 62.0, 186.0); var pts := PackedVector2Array()
			for k in 49: pts.append(Vector2(cos(k * TAU / 48.0) * r, sin(k * TAU / 48.0) * r * 0.42))
			n.draw_polyline(pts, Color(0.62, 0.95, 1.0, clampf((226.0 - r) / 150.0, 0.0, 1.0) * 0.9), 3.0, true))
	var w := n.create_tween(); w.tween_method(func(v: float): st.t = v; n.queue_redraw(), 0.0, 0.5, 0.5); _fade(n, 1.0, 0.34, 0.14)
static func _streak(m: Match, a: Vector2, b: Vector2) -> void: # where he was, and where he is
	var d := (b - a).normalized(); var o := d.orthogonal(); var g := Polygon2D.new(); g.polygon = PackedVector2Array([a - d * 40.0, a + o * 30.0, b + d * 120.0, a - o * 30.0]); g.vertex_colors = PackedColorArray([Color(0.3, 0.8, 1.0, 0.0), Color(0.45, 0.9, 1.0, 0.55), Color.WHITE, Color(0.45, 0.9, 1.0, 0.55)]); g.z_index = 17; m.fx.add_child(g); _fade(g, 1.0, 0.05, 0.16)
static func _surge(m: Match, hit: Node2D, at: Vector2, turn: float) -> void: # the great wave; it falls over him and is gone
	var r := ColorRect.new(); r.size = Vector2(900, 760); r.pivot_offset = Vector2(450.0 - turn * 215.0, 690); r.scale = Vector2(0.42, 0.44); r.position = Vector2(at.x - turn * 72.0, at.y + 62.0) - r.pivot_offset; r.z_index = 9; r.mouse_filter = Control.MOUSE_FILTER_IGNORE; var s := ShaderMaterial.new(); s.shader = load("res://shaders/surge.gdshader"); r.material = s; s.set_shader_parameter("turn", turn); s.set_shader_parameter("t", 0.0); hit.get_parent().add_child(r)
	var w := r.create_tween(); w.tween_method(func(t: float): s.set_shader_parameter("t", t), 0.0, 0.86, 0.86); w.tween_callback(r.queue_free); var f := r.create_tween(); f.tween_interval(0.50); f.tween_property(r, "rotation", turn * 0.42, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
static func _ink(m: Match, at: Vector2, lit := Color(0, 0, 0, 0)) -> void:
	var v := m.get_viewport().get_visible_rect().size; var r := ColorRect.new(); r.size = v + Vector2(200, 200); r.position = -m.root.position - Vector2(100, 100); r.z_index = 60; r.mouse_filter = Control.MOUSE_FILTER_IGNORE; var s := ShaderMaterial.new(); s.shader = load("res://shaders/inkframe.gdshader"); s.set_shader_parameter("at", (at + m.root.position) / v); s.set_shader_parameter("ratio", v.x / v.y); s.set_shader_parameter("night", 1.0 if lit.a > 0.0 else 0.0); s.set_shader_parameter("lit", lit); r.material = s; m.fx.add_child(r); r.create_tween().tween_interval(0.084).finished.connect(r.queue_free)
static func tide(m: Match, u: Unit, hit: Node2D, home: Vector2, to: Vector2, whole := true) -> void: # returns when the blow lands; the water falls in by itself. whole: the long one, with the great wave
	hit.z_index = 15; var back := hit.create_tween(); back.tween_interval(2.0 if whole else 1.35); back.tween_callback(func(): hit.z_index = 0) # he stands inside the wave, the others outside
	var dir := (to - home).normalized(); var side := 1.0 if dir.y < 0.0 else -1.0; u.z_index = 20; var still := 0.40 if whole else 0.17
	var sea := ColorRect.new(); sea.color = Color(0.01, 0.05, 0.15, 0.0); sea.position = Vector2(-600, -200); sea.size = Vector2(2800, 1300); sea.mouse_filter = Control.MOUSE_FILTER_IGNORE; m.low.add_child(sea); var k := sea.create_tween(); k.tween_property(sea, "color:a", 0.72 if whole else 0.46, 0.18); k.tween_interval(1.12 if whole else 0.62); k.tween_property(sea, "color:a", 0.0, 0.28); k.tween_callback(sea.queue_free) # the light goes out of the table
	A.sound("cast_out", 0.5, 0.75); var w := m.create_tween(); w.tween_property(u, "position", home - dir * 30.0, minf(still, 0.24)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); w.parallel().tween_property(u, "scale", Vector2.ONE * (1.30 if whole else 1.16), minf(still, 0.24)); w.parallel().tween_property(u, "rotation", -0.16 * side, minf(still, 0.24))
	if whole:
		A.sound("hush", 0.6, 0.8); _rings(m, home); w.tween_interval(still - 0.24); m.get_tree().create_timer(0.22).timeout.connect(func(): _glint(m, home + Vector2(38, 8) - dir * 30.0, 1.25); A.sound("glint", 0.7, 1.15))
	w.tween_property(u, "position", to - dir * 96.0, 0.07 if whole else 0.09).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN); w.parallel().tween_property(u, "rotation", 0.10 * side, 0.07); await w.finished
	if whole: _streak(m, home, to); A.sound("slash_cleave", 0.95, 0.95); _ink(m, to); await m.wait(0.084); (_surge(m, hit, to, side) if hit is Unit else null); A.sound("el_big", 0.7, 1.1)
	else: A.sound("slash_cleave", 0.8, 1.05)
	var fit := 0.50 if hit is Unit else 0.66; _wave(m, hit, to + Vector2(0, 18), 1.0, -0.14, fit * 0.88, 0.0, 3.0); _wave(m, hit, to + Vector2(0, -2), -1.0, 0.20, fit * 1.06, 0.15, 11.0) # round him alone: his neighbours stand 166 away; await m.wait(0.15); A.sound("el_water", 0.75, 0.9); await m.wait(0.13); A.sound("gale", 0.35, 1.2)
	if whole: m.shake = maxf(m.shake, 0.75); m.get_tree().create_timer(0.46).timeout.connect(func(): A.sound("shock_debris", 0.6, 0.9); m.shake = maxf(m.shake, 0.4))
	var b := u.create_tween(); b.tween_interval(0.50 if whole else 0.34); b.tween_property(u, "position", home, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); b.parallel().tween_property(u, "scale", Vector2.ONE, 0.3); b.parallel().tween_property(u, "rotation", 0.0, 0.2); b.tween_callback(func(): u.z_index = 0)
