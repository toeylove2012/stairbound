class_name Fall
extends Node2D
# The last blow: how a Hero falls. Thirteen ways, read off what struck him (Vfx mark and paint), so every card has an ending without a film of its own. He breaks, burns or flies, never blood.
# First everything holds its breath and the picture leans in, then his portrait gives way, and the light that is left of him rises as a sky lantern (the story: his lantern burns again). If it is mine, it goes dark and sinks.
# It came from the old web client (fx/finish.js) and had been lost on the way to Godot; the owner missed it on 2 Jan 2027. Check: -- --fall [--out=]
const NAME := {"split": ["SLICED", "ขาดสองท่อน"], "shatter": ["SHATTERED", "แตกละเอียด"], "burn": ["BURNED TO ASH", "ไหม้เป็นเถ้า"], "frozen": ["FROZEN SOLID", "แข็งแล้วแตก"], "zap": ["THUNDERSTRUCK", "โดนฟ้าผ่า"], "melt": ["MELTED", "ละลายหมด"], "light": ["GONE INTO LIGHT", "หายไปกับแสง"], "void": ["SWALLOWED", "ถูกความมืดกลืน"], "rip": ["TORN APART", "ฉีกเป็นชิ้น"], "chomp": ["DEVOURED", "โดนเขมือบ"], "launch": ["SENT FLYING", "ปลิวหายไป"], "squash": ["FLATTENED", "แบนแต๊ดแต๋"], "pierce": ["PIERCED", "พรุนทั้งตัว"]}
const BY_MARK := {"cut": "split", "twin": "split", "cross": "split", "moon": "split", "spin": "split", "gust": "split", "flurry": "rip", "dice": "rip", "claw": "rip", "dive": "rip", "vine": "rip", "bite": "chomp", "smash": "shatter", "glass": "shatter", "sound": "shatter", "clock": "shatter", "fist": "launch", "charge": "launch", "bounce": "squash", "thrust": "pierce", "spears": "pierce", "shot": "pierce", "arrow": "pierce", "spikes": "pierce", "ghost": "void", "void": "void", "seal": "void", "flame": "burn", "ice": "frozen", "bolt": "zap", "ray": "light", "pillar": "light", "splash": "melt", "gas": "melt"}
const BY_PAINT := {"fire": "burn", "hell": "burn", "ice": "frozen", "water": "frozen", "volt": "zap", "storm": "zap", "holy": "light", "poison": "melt", "shadow": "void", "arcane": "void", "night": "void"} # for blows that are only an element
static func of(x: Dictionary) -> String:
	var mk: String = x.get("mark", ""); var pt: String = str(x.get("paint", "")).trim_prefix("~")
	if mk in ["splash", "gas", "ray", "seal"] and BY_PAINT.has(pt): return BY_PAINT[pt]
	return BY_MARK.get(mk, BY_PAINT.get(pt, "shatter"))

var tex: Texture2D; var box := Vector2(270, 270); var kind := "shatter"; var way := Vector2(1, 0); var mirror := false; var pieces := []; var u := 0.0; var long := 1.3; var seeds := []; var mat: ShaderMaterial; var stuck := []; var m: Match
static func _halves(p: PackedVector2Array, q: Vector2, n: Vector2) -> Array:
	var a := PackedVector2Array(); var b := PackedVector2Array()
	for i in p.size():
		var x := p[i]; var y := p[(i + 1) % p.size()]; var dx := (x - q).dot(n); var dy := (y - q).dot(n)
		if dx >= 0.0: a.append(x)
		if dx <= 0.0: b.append(x)
		if dx * dy < 0.0: var c := x.lerp(y, dx / (dx - dy)); a.append(c); b.append(c)
	return [a, b].filter(func(v): return v.size() > 2)
static func sliced(cuts: Array) -> Array: # [[through, normal], ...] in a square of 0..1
	var l := [PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])]
	for c in cuts:
		var n := []
		for p in l: n.append_array(_halves(p, c[0], c[1]))
		l = n
	return l
static func _shards() -> Array: return sliced([[Vector2(0.50, 0.46), Vector2(1, 0.25)], [Vector2(0.50, 0.46), Vector2(-0.35, 1)], [Vector2(0.5, 0.5), Vector2(1, -1.1)], [Vector2(0.46, 0.48), Vector2(1, 1.2)], [Vector2(0.22, 0.4), Vector2(1, 0.4)], [Vector2(0.78, 0.56), Vector2(1, -0.3)], [Vector2(0.5, 0.2), Vector2(0.3, 1)], [Vector2(0.5, 0.8), Vector2(-0.2, 1)]])
static func _strips(n: int, lean: float) -> Array: return sliced(range(1, n).map(func(i): return [Vector2(i / float(n), 0.5), Vector2(1, lean)]))
static func seg(t: float, a: float, b: float) -> float: return clampf((t - a) / (b - a), 0.0, 1.0)
func _r(i: int, k := 0) -> float: return seeds[(i * 7 + k * 13) % seeds.size()] # 0..1, always the same for one piece
func _build() -> void:
	for i in 97: seeds.append(randf())
	mat = ShaderMaterial.new(); mat.shader = load("res://shaders/fall.gdshader"); mat.set_shader_parameter("noise", load("res://art/noise.png")); material = mat; texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	pieces = {"split": sliced([[Vector2(0.5, 0.5), Vector2(0.5, 1.0) if way.x >= 0 else Vector2(-0.5, 1.0)]]), "shatter": _shards(), "frozen": _shards(), "void": _shards(), "rip": _strips(5, 0.28), "melt": _strips(7, 0.0), "chomp": sliced([[Vector2(0.5, 0.36), Vector2(0.12, 1)], [Vector2(0.5, 0.66), Vector2(-0.1, 1)], [Vector2(0.34, 0.5), Vector2(1, 0.2)], [Vector2(0.67, 0.5), Vector2(1, -0.2)]])}.get(kind, sliced([]))
	long = {"launch": 1.0, "squash": 1.1, "split": 1.45, "frozen": 1.5, "pierce": 1.35}.get(kind, 1.3)
func _tone(a: Color, gray: float, glow: Color, k: float) -> void: mat.set_shader_parameter("mul", Vector3.ONE.lerp(Vector3(a.r, a.g, a.b), k)); mat.set_shader_parameter("gray", gray * k); mat.set_shader_parameter("add", Vector3(glow.r, glow.g, glow.b) * k)
func _eat(k: float, way_: Vector2, hot: Color) -> void: mat.set_shader_parameter("eaten", k); mat.set_shader_parameter("way", way_); mat.set_shader_parameter("hot", Vector3(hot.r, hot.g, hot.b))
var img: Image
func _solid(v: Vector2) -> bool: # is there something of him at this place (0..1)
	if img == null: img = tex.get_image(); (img.decompress() if img.is_compressed() else null)
	return img.get_pixel(clampi(int((1.0 - v.x if mirror else v.x) * img.get_width()), 0, img.get_width() - 1), clampi(int(v.y * img.get_height()), 0, img.get_height() - 1)).a > 0.5
func _look() -> void: # the colour of the whole at this moment
	match kind:
		"burn": _tone(Color(0.5, 0.3, 0.2), 0.7, Color(1.2, 0.5, 0.1), seg(u, 0.0, 0.5)); _eat(seg(u, 0.08, 0.95), Vector2(0, 1), Color(1.0, 0.45, 0.08))
		"frozen": _tone(Color(0.85, 1.25, 1.6), 0.9, Color(0.35, 0.55, 0.7), seg(u, 0.0, 0.2))
		"zap": var on := u < 0.42; var w := on and int(u * 30.0) % 2 == 0; _tone(Color(2.2, 2.2, 2.6) if w else Color(0.10, 0.10, 0.14), 1.0, Color(1, 1, 1.2) if w else Color(0, 0, 0), 1.0); _eat(seg(u, 0.44, 1.0), Vector2(0, -1), Color(0.6, 0.75, 1.0))
		"melt": _tone(Color(0.6, 0.95, 0.25), 0.8, Color(0.25, 0.6, 0.05), seg(u, 0.0, 0.35)); _eat(seg(u, 0.4, 1.0) * 0.9, Vector2(0, -1), Color(0.6, 1.0, 0.2))
		"light": _tone(Color(1.7, 1.5, 1.05), 0.4, Color(1.2, 0.95, 0.5), seg(u, 0.0, 0.4)); _eat(seg(u, 0.3, 1.0), Vector2(0, 1), Color(1.0, 0.9, 0.6))
		"void": _tone(Color(0.4, 0.22, 0.6), 0.9, Color(0.25, 0.05, 0.4), seg(u, 0.0, 0.4))
func _act(i: int, c: Vector2) -> Array: # where this piece is now: [away, turned, size]; c: its middle, from the middle of the portrait
	var o := c * box
	match kind:
		"split": var e := smoothstep(0.24, 1.0, u); var s := -1.0 if c.y < 0.0 else 1.0; var t := Vector2(1.0, -0.5) if way.x >= 0 else Vector2(1.0, 0.5); return [t * -s * 95.0 * e + Vector2(0, 60.0 * e * e * s), -s * 0.20 * e, Vector2.ONE]
		"shatter": var e := 1.0 - pow(1.0 - seg(u, 0.14, 1.0), 2.4); return [Vector2.ZERO if e <= 0.0 else (o.normalized() * 260.0 * (0.75 + 0.6 * _r(i)) + way * 90.0) * e + Vector2(0, 320.0 * e * e), (_r(i, 1) - 0.5) * 7.0 * e, Vector2.ONE * (1.0 - 0.35 * e)]
		"frozen": var e := 1.0 - pow(1.0 - seg(u, 0.42, 1.0), 2.6); return [o.normalized() * 300.0 * (0.8 + 0.6 * _r(i)) * e + Vector2(0, 420.0 * e * e), (_r(i, 1) - 0.5) * 9.0 * e, Vector2.ONE * (1.0 - 0.3 * e)]
		"void": var k := seg(u, 0.12 + 0.22 * (1.0 - o.length() / (box.x * 0.7)), 0.96); var e := k * k; return [o.rotated(4.2 * e) * (1.0 - e) - o, 5.0 * e, Vector2.ONE * (1.0 - 0.94 * e)]
		"rip": var e := 1.0 - pow(1.0 - seg(u, 0.2, 1.0), 2.0); var s := 1.0 if i % 2 else -1.0; return [Vector2(o.x * 1.5 * e, s * 120.0 * e + 230.0 * e * e), s * 0.5 * e, Vector2.ONE]
		"melt": var k := seg(u, 0.05 + ((i * 3) % 7) * 0.035, 0.98); var sy := 1.0 - 0.84 * pow(k, 1.6); return [Vector2(0, box.y * 0.5 * (1.0 - sy)), 0.0, Vector2(1.0 + 0.30 * k, sy)]
		"chomp": var k := seg(u, 0.17, 1.0); var midl := absf(c.y) < 0.2; return [Vector2(0, (0.0 if midl else 420.0 * k * k)) + Vector2(o.x * 0.8 * k, 0), 0.0 if midl else (_r(i) - 0.5) * 3.0 * k, Vector2.ONE * (maxf(0.0, 1.0 - k * 14.0) if midl else 1.0 - 0.4 * k)]
		"launch":
			var s := -1.0 if mirror else 1.0
			var e := 1.0 - pow(1.0 - u, 3.0); return [Vector2(s * 520.0 * e, (-380.0 if not mirror else 330.0) * e - 150.0 * sin(PI * u)), s * 14.0 * u, Vector2.ONE * maxf(0.03, (1.0 + 0.35 * sin(minf(1.0, u * 5.0) * PI)) * (1.0 - 0.95 * e))]
		"squash":
			var a := seg(u, 0.0, 0.1); var b := seg(u, 0.42, 0.62); var sy := 1.0 - 0.84 * a; var sx := 1.0 + 0.45 * a
			if b > 0.0: sy = 0.16 + 1.15 * sin(b * PI * 0.5); sx = 1.45 - 0.6 * sin(b * PI * 0.5)
			var g := seg(u, 0.62, 0.72); return [Vector2(0, box.y * 0.5 * (1.0 - sy)), 0.0, Vector2(sx, sy) * (1.0 + 0.3 * g) * (1.0 if g < 1.0 else 0.0)]
		"pierce": var k := pow(seg(u, 0.50, 0.92), 2.0); return [Vector2(box.y * 0.35 * k * signf(way.x + 0.01), box.y * 0.5 * k) + (Vector2(_r(int(u * 60.0)) - 0.5, 0) * 7.0 if u < 0.46 else Vector2.ZERO), 1.45 * k * signf(way.x + 0.01), Vector2(1.0, 1.0 - 0.1 * k)]
		"light": return [Vector2(0, -80.0 * (1.0 - pow(1.0 - u, 2.0))), 0.0, Vector2.ONE * (1.0 + 0.08 * u)]
		"burn", "zap": return [Vector2(sin(u * 90.0) * (1.6 if kind == "burn" else 5.0 * float(u < 0.42)), 0), 0.0, Vector2.ONE]
	return [Vector2.ZERO, 0.0, Vector2.ONE]
func _draw() -> void:
	if tex == null: return
	var late := 1.0 - seg(u, 0.80, 1.0) if kind in ["split", "shatter", "frozen", "rip", "chomp", "pierce"] else 1.0
	for i in pieces.size():
		var p: PackedVector2Array = pieces[i]; var c := Vector2.ZERO
		for v in p: c += v / p.size()
		var q := _act(i, c - Vector2(0.5, 0.5)); var x := Transform2D(q[1], q[2], 0.0, (c - Vector2(0.5, 0.5)) * box + q[0]); var P := PackedVector2Array(); var U := PackedVector2Array()
		for v in p: P.append(x * ((v - c) * box)); U.append(Vector2(1.0 - v.x if mirror else v.x, v.y))
		if absf(q[2].x * q[2].y) < 0.0005: continue
		draw_polygon(P, PackedColorArray([Color(1, 1, 1, late)]), U, tex)
# lines of light along the cuts, without the tone of the portrait
func _cracks(c: CanvasItem) -> void:
	var k := (1.0 - seg(u, 0.10, 0.34)) if kind != "frozen" else seg(u, 0.1, 0.4) * (1.0 - seg(u, 0.42, 0.5))
	if pieces.size() < 2 or k <= 0.0 or kind in ["melt", "void"]: return
	for i in pieces.size():
		var p: PackedVector2Array = pieces[i]; var mid := Vector2.ZERO
		for v in p: mid += v / p.size()
		var q := _act(i, mid - Vector2(0.5, 0.5)); var x := Transform2D(q[1], q[2], 0.0, (mid - Vector2(0.5, 0.5)) * box + q[0])
		for j in p.size():
			var a := p[j]; var b := p[(j + 1) % p.size()]
			if (is_equal_approx(a.x, b.x) and (a.x < 0.01 or a.x > 0.99)) or (is_equal_approx(a.y, b.y) and (a.y < 0.01 or a.y > 0.99)): continue # not along the edge of the portrait
			a = a.lerp(mid, 0.0); var A_ := x * ((a - mid) * box); var B_ := x * ((b - mid) * box); var col := Color(0.75, 0.95, 1.0) if kind == "frozen" else Color(1.0, 0.86, 0.5); 
			for n in 10:
				var v := a.lerp(b, (n + 0.5) / 10.0)
				if _solid(v): c.draw_line(A_.lerp(B_, n / 10.0), A_.lerp(B_, (n + 1) / 10.0), Color(col, 0.30 * k), 5.0, true); c.draw_line(A_.lerp(B_, n / 10.0), A_.lerp(B_, (n + 1) / 10.0), Color(1, 1, 1, 0.8 * k), 1.5, true)
static func _sparks(m_: Match, at: Vector2, n: int, c: Color, up := 0.0, long_ := 0.9, wide := 90.0) -> void:
	var p := CPUParticles2D.new(); p.texture = m_.dot(); p.material = m_.add_mat(); p.position = at; p.one_shot = true; p.explosiveness = 0.5 if up != 0.0 else 1.0; p.amount = n; p.lifetime = long_; p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = wide; p.spread = 180.0 if up == 0.0 else 35.0; p.direction = Vector2(0, -1); p.gravity = Vector2(0, 260.0 if up == 0.0 else -up); p.initial_velocity_min = 60.0; p.initial_velocity_max = 380.0 if up == 0.0 else 120.0; p.scale_amount_min = 0.05; p.scale_amount_max = 0.24; p.color = c; m_.fx.add_child(p); p.emitting = true
	m_.get_tree().create_timer(long_ + 0.8, true, false, true).timeout.connect(p.queue_free)
# ---------- the whole scene
static func scene(m_: Match, side: int, x: Dictionary, near := true) -> void: # x: {mark, paint, dir} of the last blow; empty: nobody struck (no cards left, both at once)
	var h: Dictionary = m_.hero[side]; var at: Vector2 = h.home; var k := of(x) if not x.is_empty() else "void"; var hurry := func() -> bool: return Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var dark := ColorRect.new(); dark.color = Color(0.01, 0.015, 0.05, 0.0); dark.size = Vector2(3200, 1800); dark.position = Vector2(-800, -450); dark.mouse_filter = Control.MOUSE_FILTER_IGNORE; m_.low.add_child(dark); m_.low.move_child(dark, (h.node as Node2D).get_index()); dark.z_index = 0
	var bars := []
	if near: # it holds its breath: the picture leans in, the rest goes dark
		var z := 1.6; var to := Vector2(1180, 285) if side == 1 else Vector2(400, 590); m_.zoom_at = (to - at * z) / (1.0 - z); m_.create_tween().tween_property(m_, "zoom", z, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT); # he stands at the edge of the table: the picture brings him towards the middle, the bars hide where it ends
		for q in m_.units.values(): q.create_tween().tween_property(q, "modulate", Color(0.30, 0.33, 0.48), 0.35)
		dark.create_tween().tween_property(dark, "color:a", 0.62, 0.35); A.sound("sub_drop", 0.9)
		for i in 2: var b := ColorRect.new(); b.color = Color.BLACK; b.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.size = Vector2(3200, 130); b.position = Vector2(-800, -130 if i == 0 else 900); m_.add_child(b); b.z_index = 60; bars.append(b); b.create_tween().tween_property(b, "position:y", -8.0 if i == 0 else 786.0, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		var w := 0.0
		while w < 0.55 and not hurry.call(): w += m_.get_process_delta_time(); await m_.get_tree().process_frame
	var f := Fall.new(); f.m = m_; f.kind = k; f.tex = h.pic.texture; f.box = (h.box as Rect2).size / 1.16; f.mirror = side == 1; f.way = x.get("dir", Vector2(1, 0)) if x.get("dir", Vector2.ZERO) != Vector2.ZERO else Vector2(1, 0); f.position = Vector2(0, f.box.y * 0.06); f._build(); (h.node as Node2D).z_index = 2; h.node.add_child(f); h.node.move_child(f, h.pic.get_index() + 1)
	var line := Node2D.new(); line.material = m_.add_mat(); line.position = at + f.position; m_.fx.add_child(line); line.draw.connect(func(): f._cracks(line)); h.pic.visible = false; h.ring.visible = false; f._begin(at); var said := false
	while f.u < 1.0:
		await m_.get_tree().process_frame
		if not is_instance_valid(f) or not is_instance_valid(line): return
		f.u = minf(1.0, f.u + m_.get_process_delta_time() / f.long * (3.0 if hurry.call() else 1.0)); f._look(); f.queue_redraw(); line.queue_redraw(); f._during(at)
		if f.u > 0.45 and not said and near:
			said = true; var l := A.label(m_.fx, Vector2(clampf(at.x, 240, 1400), at.y + (-175.0 if side == 0 else 214.0)), 40, A.L(NAME[k][0], NAME[k][1]), Color("ffe2a0"), 520); l.add_theme_constant_override("outline_size", 12); l.scale = Vector2.ONE * 1.5; l.pivot_offset = l.size * 0.5; var t := l.create_tween(); t.tween_property(l, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_interval(0.9); t.tween_property(l, "modulate:a", 0.0, 0.3); t.tween_callback(l.queue_free)
	f.queue_free(); line.queue_free(); _lantern(m_, side, at); m_.create_tween().tween_interval(0.01)
	if near:
		var w := 0.0
		while w < 0.75 and not hurry.call(): w += m_.get_process_delta_time(); await m_.get_tree().process_frame
		m_.create_tween().tween_property(m_, "zoom", 1.0, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		for q in m_.units.values(): q.create_tween().tween_property(q, "modulate", Color.WHITE, 0.5)
		for i in 2: var t: Tween = bars[i].create_tween(); t.tween_property(bars[i], "position:y", -130.0 if i == 0 else 900.0, 0.35); t.tween_callback(bars[i].queue_free)
	dark.create_tween().tween_property(dark, "color:a", 0.0, 0.5); m_.get_tree().create_timer(0.7, true, false, true).timeout.connect(dark.queue_free)
static func _lantern(m_: Match, side: int, at: Vector2) -> void: # what is left of him: the enemy's light is free and goes up; mine goes dark and sinks
	var z: Vector2 = m_.wick.get_size(); var g := A.sprite(m_.dot(), Vector2.ZERO, Vector2(210, 210), m_.fx); g.material = m_.add_mat(); g.position = at; g.modulate = Color(1.0, 0.62, 0.24, 0.0); var s := A.sprite(m_.wick, Vector2.ZERO, Vector2(74.0 * z.x / z.y, 74), m_.fx); s.position = at; s.modulate.a = 0.0; var free_ := side == 1; A.sound("harp_up" if free_ else "hush", 0.55)
	for q in [s, g]:
		var w: Tween = q.create_tween(); w.tween_property(q, "modulate:a", 1.0 if q == s else 0.5 if free_ else 0.25, 0.25); w.parallel().tween_property(q, "position", at + Vector2(26, 120 if free_ else 20), 0.5).set_trans(Tween.TRANS_SINE); w.tween_property(q, "position", at + (Vector2(-190, 300) if free_ else Vector2(20, 70)), 1.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		if not free_: w.parallel().tween_property(q, "modulate", Color(0.22, 0.26, 0.42, 1.0) if q == s else Color(1, 0.6, 0.2, 0.0), 1.1)
		w.parallel().tween_property(q, "modulate:a", 0.0, 0.7).set_delay(1.2); w.tween_callback(q.queue_free)
func _begin(at: Vector2) -> void: # what is heard and seen round him in the first moment
	var hit := func(mk: String, pt: String, big := 7) -> void: Vfx.hit(m, at, {"mark": mk, "paint": pt, "chip": "spark"}, big, way, true, 0.8)
	match kind:
		"split": A.sound("slash_ring", 1.0); hit.call("cut", "steel", 4)
		"shatter": A.sound("slam", 1.0); A.sound("glitter", 0.4); _sparks(m, at, 50, Color(1.0, 0.8, 0.45))
		"burn": A.sound("fire_burst", 1.0); A.sound("el_fire", 0.9); _sparks(m, at + Vector2(0, 60), 90, Color(1.0, 0.5, 0.12), 300.0, 1.5)
		"frozen": A.sound("el_water", 0.9); hit.call("ice", "ice", 5)
		"zap": A.sound("el_wind", 1.0); hit.call("bolt", "volt", 4); stuck = [0.14, 0.28]
		"melt": A.sound("el_shadow", 0.8); _sparks(m, at + Vector2(0, 90), 40, Color(0.6, 1.0, 0.2), 120.0, 1.3)
		"light": A.sound("el_holy", 1.0); A.sound("harp_up", 0.6); hit.call("pillar", "holy", 4); _sparks(m, at + Vector2(0, 80), 70, Color(1.0, 0.9, 0.6), 220.0, 1.7)
		"void": A.sound("el_shadow", 1.0); A.sound("hush", 0.7); hit.call("void", "shadow", 4)
		"rip": A.sound("rip", 1.0); hit.call("claw", "steel", 4)
		"chomp": A.sound("crunch", 1.0); hit.call("bite", "bone", 4)
		"launch": A.sound("punch_1", 1.0); A.sound("gale", 0.6); hit.call("fist", "gold", 4)
		"squash": A.sound("slam", 1.0); hit.call("smash", "earth", 4)
		"pierce": A.sound("slash_quick", 0.8); stuck = [0.0, 0.07, 0.14, 0.21, 0.28, 0.36]
var _done := {}
func _during(at: Vector2) -> void: # what comes later
	var once := func(k: String, t: float) -> bool:
		if u < t or _done.has(k): return false
		_done[k] = true; return true
	match kind:
		"split": if once.call("a", 0.26): A.sound("ward_break", 0.5); A.sound("fall_debris", 0.7)
		"shatter": if once.call("a", 0.14): A.sound("shock_debris", 1.0); A.sound("quake", 0.7); m.shake = maxf(m.shake, 0.9); m._burst(at, Color("ffcf7a"), 60)
		"frozen": if once.call("a", 0.42): A.sound("ward_break", 1.0); A.sound("glitter", 0.5); m.shake = maxf(m.shake, 0.6); _sparks(m, at, 90, Color(0.7, 0.92, 1.0))
		"zap":
			for i in stuck.size(): if once.call("z%d" % i, stuck[i]): Vfx.hit(m, at, {"mark": "bolt", "paint": "volt", "chip": "spark"}, 7, way, true); A.sound("el_wind", 0.6, 1.2)
			if once.call("a", 0.46): _sparks(m, at, 50, Color(0.5, 0.6, 0.9), 90.0, 1.2)
		"void": if once.call("a", 0.95): A.sound("sub_drop", 0.9); m._burst(at, Color("a05cff"), 40)
		"rip": if once.call("a", 0.12): A.sound("rip", 0.9, 0.85); Vfx.hit(m, at, {"mark": "claw", "paint": "steel", "chip": "spark"}, 7, -way, true)
		"chomp": if once.call("a", 0.18): A.sound("slam", 0.8); m.shake = maxf(m.shake, 0.8)
		"launch": if once.call("a", 0.97): A.sound("glint", 0.9); m._burst(at + _act(0, Vector2.ZERO)[0], Color("fff0b0"), 24)
		"squash": if once.call("a", 0.64): A.sound("snap_1", 1.0); m._burst(at, Color("ffd98a"), 46)
		"pierce":
			for i in stuck.size(): if once.call("p%d" % i, stuck[i]): A.sound("hit_body", 0.7, 1.0 + i * 0.05); Vfx.hit(m, at + Vector2((_r(i) - 0.5) * 130.0, (_r(i, 2) - 0.5) * 130.0), {"mark": "arrow", "paint": "steel", "chip": "feather"}, 2, way, false)
			if once.call("a", 0.90): A.sound("thud", 1.0); A.sound("fall_debris", 0.6); m.shake = maxf(m.shake, 0.6); m._dust(at)
