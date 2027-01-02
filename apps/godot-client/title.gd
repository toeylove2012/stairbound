class_name Title
extends Control
# The opening. The crest wakes, its star jumps down and climbs the stair on which the name stands; every step it touches throws up a letter, white hot. At the top nothing happens for a moment. Then it falls through all of it in one line,
# the dark is cut open and the menu lies behind. The name stands alone in the middle of the painting for a moment, then it climbs to its corner. About six seconds; a tap goes to the cut, a second tap to the menu. The name on the menu stays alive (living).
const L := [[0, 109, 142, 269], [126, 104, 251, 269], [234, 92, 377, 244], [365, 80, 477, 244], [460, 66, 610, 230], [593, 52, 734, 217], [718, 40, 865, 204], [849, 28, 986, 178], [969, 14, 1120, 177], [1103, 0, 1240, 151]] # where each letter lies in the picture (tools/godot-engine/title_cut.py)
const HOPS := [0.95, 1.19, 1.40, 1.585, 1.745, 1.885, 2.01, 2.12, 2.22, 2.31]; const TOP := 2.62; const CUT := 3.02; const OPEN := 3.18; const HOME := 5.00; const END := 5.93
const NOTE := [0.75, 0.84, 1.0, 1.125, 1.26, 1.5, 1.68, 2.0, 2.25, 2.52] # five notes, going up
const FROM := Vector2(180, 322); const CREST := Vector2(866, 374); const A_ := Vector2(1560, 168); const B_ := Vector2(40, 716)
static func mat(n: String, q := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/title_%s.gdshader" % n)
	for k in q: m.set_shader_parameter(k, q[k])
	return m
static func _tex(p: Node, t: Texture2D, r: Rect2, m: Material) -> TextureRect: var x := TextureRect.new(); x.texture = t; x.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; x.stretch_mode = TextureRect.STRETCH_SCALE; x.position = r.position; x.size = r.size; x.material = m; x.mouse_filter = Control.MOUSE_FILTER_IGNORE; x.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; p.add_child(x); return x
static func living(p: Node, r: Rect2) -> Control: # the name on the menu: light runs over it now and then, and the star at its top answers
	var k := minf(r.size.x / 1240.0, r.size.y / 269.0); var c := Control.new(); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.position = r.position + (r.size - Vector2(1240, 269) * k) * 0.5; c.scale = Vector2.ONE * k; p.add_child(c)
	_tex(c, load("res://art/title/glow.webp"), Rect2(-90, -82, 1420, 449), mat("shade")); _tex(c, load("res://art/title/glow.webp"), Rect2(-90, -90, 1420, 449), mat("glow", {"alive": true})); _tex(c, load("res://art/logo_stairbound.webp"), Rect2(0, 0, 1240, 269), mat("gold", {"alive": true})); var s := ColorRect.new(); s.position = Vector2(1080, -110); s.size = Vector2(240, 240); s.material = mat("star", {"alive": true}); s.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(s); return c

var main: Node; var t := 0.0; var waits := false; var landed := -1; var done := {}; var root: Node2D; var name_: Node2D; var letters := []; var glow: TextureRect; var night: ColorRect; var crest: TextureRect; var star: ColorRect; var trail: Line2D; var word: Label; var menu := []; var hurry := false; var shade: TextureRect; var shake := 0.0
static func open(m: Node) -> Title:
	var l := CanvasLayer.new(); l.layer = 60; m.add_child(l); var x := Title.new(); x.main = m; x.set_anchors_preset(Control.PRESET_FULL_RECT); l.add_child(x); return x
func _ready() -> void:
	set_process(false); night = ColorRect.new(); night.set_anchors_preset(Control.PRESET_FULL_RECT); night.mouse_filter = Control.MOUSE_FILTER_IGNORE; night.material = mat("night", {"noise": load("res://art/noise.png"), "dir": (A_ - B_).normalized()}); add_child(night)
	root = Node2D.new(); add_child(root); crest = TextureRect.new(); crest.texture = load("res://art/boot_v2.png"); crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; crest.set_anchors_preset(Control.PRESET_FULL_RECT); crest.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(crest); move_child(crest, 1)
	for i in 2: await get_tree().process_frame
	A.held = true; await main._menu() # the menu is painted behind the dark
	name_ = Node2D.new(); name_.position = FROM; root.add_child(name_); shade = _tex(name_, load("res://art/title/glow.webp"), Rect2(-90, -82, 1420, 449), mat("shade", {"power": 0.0})); glow = _tex(name_, load("res://art/title/glow.webp"), Rect2(-90, -90, 1420, 449), mat("glow", {"power": 0.0, "upto": -200.0}))
	for i in 10:
		var r := Rect2(L[i][0], L[i][1], L[i][2] - L[i][0], L[i][3] - L[i][1]); var x := _tex(name_, load("res://art/title/letter_%d.webp" % i), r, mat("gold", {"at": r.position, "size": r.size, "heat": 1.0})); x.pivot_offset = Vector2(r.size.x * 0.5, r.size.y); x.visible = false; letters.append(x)
	trail = Line2D.new(); trail.width = 20.0; trail.width_curve = Curve.new(); trail.width_curve.add_point(Vector2(0, 0)); trail.width_curve.add_point(Vector2(1, 1)); trail.gradient = Gradient.new(); trail.gradient.colors = PackedColorArray([Color(1.0, 0.35, 0.05, 0.0), Color(1.0, 0.90, 0.62, 0.95)]); trail.joint_mode = Line2D.LINE_JOINT_ROUND; var ad := CanvasItemMaterial.new(); ad.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; trail.material = ad; root.add_child(trail)
	star = ColorRect.new(); star.size = Vector2(300, 300); star.pivot_offset = star.size * 0.5; star.material = mat("star", {"power": 0.0}); star.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(star)
	for c in main.pages.box.get_children():
		if c is Control: menu.append([c, c.modulate.a, c.position.y]); c.modulate.a = 0.0
	waits = OS.has_feature("web") # a browser gives no sound before the first touch
	if waits: word = A.label(root, Vector2(800, 720), 34, A.L("Tap to begin", "แตะเพื่อเริ่ม"), A.GOLD, 700)
	set_process(true)
func _input(e: InputEvent) -> void:
	if not ((e is InputEventMouseButton or e is InputEventScreenTouch or e is InputEventKey) and e.is_pressed()) or done.has("end"): return
	get_viewport().set_input_as_handled()
	if not is_processing(): return
	if waits: waits = false; word.queue_free(); return
	if t < 0.25: return
	if t < CUT - 0.05: # to the cut: the letters that are missing stand there at once
		for i in range(landed + 1, 10): _land(i, true)
		landed = 9; t = CUT - 0.05
	else: hurry = true # a second tap, however soon: the name does not stay in the middle
func _once(k: String) -> bool:
	if done.has(k): return false
	done[k] = true; return true
func foot(i: int) -> Vector2: return FROM + Vector2((L[i][0] + L[i][2]) * 0.5, L[i][3] - 26.0) # where the star touches
func star_at(x: float) -> Vector2:
	if x < 0.45: return CREST
	if x < HOPS[0]: var k := (x - 0.45) / (HOPS[0] - 0.45); var b := foot(0); return CREST.lerp(Vector2(330, 60), k).lerp(Vector2(330, 60).lerp(b, k), k)
	for i in 9:
		if x < HOPS[i + 1]: var k: float = (x - HOPS[i]) / (HOPS[i + 1] - HOPS[i]); return foot(i).lerp(foot(i + 1), k) + Vector2(0, -(205.0 - i * 6.0) * 4.0 * k * (1.0 - k))
	if x < CUT - 0.04: var k := 1.0 - pow(1.0 - clampf((x - HOPS[9]) / (TOP - HOPS[9]), 0.0, 1.0), 3.0); return foot(9).lerp(A_ + Vector2(-90, 0), k) + Vector2(0, -70.0 * sin(PI * k))
	return (A_ + Vector2(-90, 0)).lerp(B_, clampf((x - CUT + 0.04) / 0.07, 0.0, 1.0))
func _land(i: int, quiet := false) -> void:
	letters[i].visible = true; letters[i].set_meta("born", t)
	if quiet: return
	A.sound("coin_ring", 0.34 + i * 0.02, NOTE[i]); A.sound("hit_body" if i < 9 else "hit_big", 0.30 + i * 0.04, 1.25 - i * 0.05); shake = maxf(shake, 3.0 + i * 0.7)
	var n := Vfx.make(root, foot(i) + Vector2(0, 8), "holy", 0.5, 3, "bounce"); n.R = 62.0; n.K = 1.0; n.D = Vector2(0.3, -1).normalized(); n.many = 0; n.heavy = 1
	n.job = func(): n.mark("none"); var p := n.out(n.g(0.0, 0.4)); n.ring(Vector2.ZERO, Vector2(40.0 + 90.0 * p, 9.0 + 16.0 * p), 4.5 * (1.0 - p) + 0.4)
func _process(dt: float) -> void:
	var v := get_viewport_rect().size; var mid := (v - Vector2(1600, 900)) * 0.5; shake = maxf(0.0, shake - dt * 40.0)
	if waits: word.modulate.a = 0.55 + 0.45 * sin(Time.get_ticks_msec() * 0.004)
	else: t += minf(dt, 0.05)
	if hurry and t > OPEN + 0.12: t = maxf(t, HOME); hurry = false
	var zoom := 1.0 + 0.045 * smoothstep(HOPS[9], CUT, t) * (1.0 if t < OPEN else 0.0); root.scale = Vector2.ONE * zoom; root.position = mid + Vector2(800, 450) * (1.0 - zoom) + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake
	while landed < 9 and t >= HOPS[landed + 1]: landed += 1; _land(landed)
	var s := star_at(t); star.position = s - star.size * 0.5; var still := smoothstep(TOP - 0.1, TOP + 0.1, t) * (1.0 - smoothstep(CUT - 0.03, CUT, t)); var on := smoothstep(0.12, 0.45, t) * (1.0 - smoothstep(CUT + 0.02, CUT + 0.08, t)); star.material.set_shader_parameter("power", on * (1.0 + 0.35 * sin(t * 40.0) * (1.0 - still) + 0.9 * still * absf(sin(t * 9.0)))); star.scale = Vector2.ONE * (0.8 + 0.5 * still); star.rotation = t * 1.4
	trail.clear_points()
	if t > 0.45 and t < CUT + 0.05:
		for i in 14: trail.add_point(star_at(t - (13 - i) * 0.011))
	crest.modulate.a = 1.0 - smoothstep(0.42, 0.72, t); crest.pivot_offset = v * 0.5; crest.scale = Vector2.ONE * (1.0 + 0.04 * sin(clampf(t / 0.42, 0.0, 1.0) * PI) - 0.10 * smoothstep(0.42, 0.75, t))
	var nm: ShaderMaterial = night.material; nm.set_shader_parameter("size", v); nm.set_shader_parameter("t", Time.get_ticks_msec() * 0.001); nm.set_shader_parameter("mid", mid + (A_ + B_) * 0.5); nm.set_shader_parameter("star", root.position + s * zoom); nm.set_shader_parameter("light", smoothstep(0.45, 0.8, t) * (1.0 - 0.75 * still) * (1.0 - smoothstep(CUT, CUT + 0.05, t))); var open_ := clampf((t - OPEN) / 0.55, 0.0, 1.0); nm.set_shader_parameter("gap", pow(open_, 1.6) * 1150.0 + (3.0 if t > CUT + 0.03 else 0.0)); night.visible = open_ < 1.0
	# the name: white when it is born, then it cools; dark while everybody holds his breath; white again when it is cut
	var burst := clampf(1.0 - (t - OPEN) / 0.85, 0.0, 1.0) if t >= OPEN else 0.0
	for i in 10:
		var x: TextureRect = letters[i]
		if not x.visible: continue
		var a: float = t - x.get_meta("born"); var up := 1.0 - pow(1.0 - clampf(a / 0.09, 0.0, 1.0), 2.0); x.scale = Vector2(1.0 + 0.16 * (1.0 - up), 0.15 + 0.85 * up + 0.13 * sin(clampf((a - 0.05) / 0.16, 0.0, 1.0) * PI)); var h := maxf(clampf(1.0 - a / 0.75, 0.0, 1.0) * (1.0 - still), burst); x.material.set_shader_parameter("heat", h); x.material.set_shader_parameter("dim", lerpf(0.80, 0.30, still) if t < OPEN else 1.0); x.material.set_shader_parameter("glint", -400.0 if t < HOME else lerpf(-200.0, 1500.0, (t - HOME) / 0.8))
	glow.material.set_shader_parameter("upto", (L[landed][2] if landed >= 0 else -200.0)); glow.material.set_shader_parameter("power", maxf(0.42 * (1.0 - still), burst * 1.5) if t < OPEN else maxf(0.2, burst * 1.5))
	if t > TOP - 0.25 and _once("hush"): A.sound("swish_quick", 0.45, 1.2)
	if t > CUT - 0.05 and _once("fall"): A.sound("ronin_dash", 0.8)
	if t > CUT and _once("cut"):
		A.sound("slash_cleave", 0.8, 0.95); var n := Vfx.make(root, Vector2.ZERO, "holy", 0.62, 6, "cut"); n.job = func(): n.brush(n.line(A_ + (A_ - B_) * 0.2, B_ + (B_ - A_) * 0.2, 16), 15.0, 0.0, 0.05, 0.10, 0.34, 1.6)
	if t > CUT + 0.04 and _once("ink"): # one drawing in black and gold
		var c := ColorRect.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; var m := ShaderMaterial.new(); m.shader = load("res://shaders/inkframe.gdshader")
		for q in [["at", (mid + Vector2(800, 450)) / v], ["ratio", v.x / v.y], ["night", 1.0], ["lit", Color(1.0, 0.60, 0.14)]]: m.set_shader_parameter(q[0], q[1])
		c.material = m; add_child(c); get_tree().create_timer(0.085).timeout.connect(c.queue_free)
	if t > OPEN and _once("open"):
		A.sound("ronin_tear", 0.9); A.sound("shock_debris", 0.7); A.sound("el_holy", 0.6); A.held = false; A.music(A.asked); shake = 15.0; _embers()
	shade.material.set_shader_parameter("power", 0.85 * smoothstep(OPEN + 0.15, OPEN + 0.6, t)); main.dusk(1.0 - smoothstep(HOME, HOME + 0.45, t))
	if t > HOME: # it takes its place above the menu, and the boards come in under it one after the other
		var k := clampf((t - HOME) / 0.42, 0.0, 1.0); k = 1.0 - pow(1.0 - k, 4.0); var h: Rect2 = main.HOME; var z := minf(h.size.x / 1240.0, h.size.y / 269.0); name_.scale = Vector2.ONE * lerpf(1.0, z, k); name_.position = FROM.lerp(h.position + (h.size - Vector2(1240, 269) * z) * 0.5, k)
	if t > HOME + 0.16 and _once("boards"):
		for i in menu.size():
			if not is_instance_valid(menu[i][0]): continue # the menu was built anew meanwhile
			var c: Control = menu[i][0]
			if c.is_queued_for_deletion() or c == main.logo: continue
			c.position.y = menu[i][2] + 34.0; var w := c.create_tween().set_parallel(); w.tween_property(c, "modulate:a", menu[i][1], 0.20).set_delay(i * 0.035); w.tween_property(c, "position:y", menu[i][2], 0.30).set_delay(i * 0.035).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if t >= END and _once("end"):
		if is_instance_valid(main.logo): main.logo.modulate.a = 1.0
		set_process(false); get_parent().queue_free()
		var kept: Dictionary = Save.kept_match() if main.arg.is_empty() else {}
		if kept: main.waiting(kept)
		elif Save.beginner() and not Save.s.road.asked and main.arg.is_empty(): Tale.open(main.pages)
		else: main.tell()
func _embers() -> void:
	var p := CPUParticles2D.new(); p.texture = GradientTexture2D.new(); var g: GradientTexture2D = p.texture; g.width = 16; g.height = 16; g.fill = GradientTexture2D.FILL_RADIAL; g.fill_from = Vector2(0.5, 0.5); g.fill_to = Vector2(0.5, 0.0); g.gradient = Gradient.new(); g.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	p.position = Vector2(800, 440); p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE; p.emission_rect_extents = Vector2(620, 70); p.one_shot = true; p.explosiveness = 0.92; p.amount = 110; p.lifetime = 1.15; p.direction = Vector2(0, -1); p.spread = 75.0; p.gravity = Vector2(0, 160); p.initial_velocity_min = 80.0; p.initial_velocity_max = 520.0; p.damping_min = 120.0; p.damping_max = 320.0; p.scale_amount_min = 0.2; p.scale_amount_max = 0.8; p.color = Color(1.0, 0.72, 0.30); p.material = trail.material; p.z_index = 7; root.add_child(p); p.emitting = true
