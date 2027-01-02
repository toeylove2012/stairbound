class_name Lesson
extends Control
# One lesson of the training hall: a small laid table (tools/godot-engine/lessons.json, played with the real rules by lessons.test.mjs), one thing to do at a time, shown by a moving hand.
signal leave(where: String) # "next", "again", "hall"
var m: Match; var l := {}; var at := -1; var plate: Panel; var words: VBoxContainer; var hint: Node2D; var clock := 0.0; var done := false; var lamp: Texture2D = load("res://art/ln/lit.webp")
static func find(k: String) -> Dictionary: return (A.data.lessons + A.data.tale.scenes).filter(func(x): return x.k == k)[0]
static func after_(k: String) -> String: # the next one not yet done, going round
	var ks: Array = A.data.lessons.map(func(x): return x.k); var i := ks.find(k)
	for n in range(1, ks.size()):
		if not A.learnt.has(ks[(i + n) % ks.size()]): return ks[(i + n) % ks.size()]
	return ks[(i + 1) % ks.size()]
static func title(k: String) -> String: # the elements are a rule, not a word: that lesson brings its own name
	var o: Dictionary = find(k); if o.has("name"): return A.L(o.name[0], o.name[1])
	var q: Array = A.data.thai.kw[k]; return q[2] if A.th else q[0]
static func ring() -> Control: # who beats whom, in one picture
	var c := Control.new(); c.custom_minimum_size = Vector2(398, 236); c.mouse_filter = MOUSE_FILTER_IGNORE; var ks := ["fire", "wood", "wind", "earth", "lightning", "water"]; var mid := Vector2(134, 118); var at := func(i: int) -> Vector2: return mid + Vector2.from_angle(-PI * 0.5 + TAU * i / 6.0) * 88.0
	var arrow := func(a: Vector2, b: Vector2) -> void:
		var d := (b - a).normalized(); var p := a + d * 29.0; var e := b - d * 30.0; c.draw_line(p, e - d * 7.0, A.GOLD, 4.0, true); c.draw_colored_polygon([e, e - d * 11.0 + d.orthogonal() * 7.0, e - d * 11.0 - d.orthogonal() * 7.0], A.GOLD)
	c.draw.connect(func(): for i in 6: arrow.call(at.call(i), at.call((i + 1) % 6)))
	c.draw.connect(func(): arrow.call(Vector2(325, 48), Vector2(325, 188)); arrow.call(Vector2(325, 188), Vector2(325, 48)))
	for i in 6: A.sprite(load("res://art/el9_%s.webp" % ks[i]), at.call(i), Vector2(48, 48), c)
	A.sprite(load("res://art/el9_holy.webp"), Vector2(325, 48), Vector2(48, 48), c); A.sprite(load("res://art/el9_shadow.webp"), Vector2(325, 188), Vector2(48, 48), c); return c
static func make(mt: Match, x: Dictionary) -> Lesson:
	var c := Lesson.new(); c.m = mt; c.l = x; c.mouse_filter = MOUSE_FILTER_IGNORE; c.set_anchors_preset(PRESET_FULL_RECT); mt.top.add_child(c); c._build(); return c
func _build() -> void:
	plate = Panel.new(); plate.add_theme_stylebox_override("panel", A.leather()); plate.position = Vector2(20, 150); plate.mouse_filter = MOUSE_FILTER_IGNORE; add_child(plate)
	words = VBoxContainer.new(); words.position = Vector2(34, 30); words.add_theme_constant_override("separation", 10); words.mouse_filter = MOUSE_FILTER_IGNORE; plate.add_child(words)
	hint = Node2D.new(); hint.z_index = 45; hint.draw.connect(_draw_hint); m.root.add_child(hint); next()
func step() -> Dictionary: return l.steps[at] if at >= 0 and at < l.steps.size() else {}
func _line(t: String, fs: int, c: Color, f: Font = A.body) -> Label:
	var n := Label.new(); n.text = A.wrap(t, 398.0, fs, f); n.add_theme_font_override("font", f); n.add_theme_font_size_override("font_size", fs); n.add_theme_color_override("font_color", c); n.mouse_filter = MOUSE_FILTER_IGNORE; words.add_child(n); return n
func _rule() -> void: var bar := ColorRect.new(); bar.color = Color("8a6a3a"); bar.custom_minimum_size = Vector2(398, 2); words.add_child(bar)
func _word() -> void: # the word, what it means
	var q: Array = A.data.thai.kw.get(l.k, ["", l.get("say", [""])[0], "", l.get("say", [""])[-1]]); _line(title(l.k), 36, A.GOLD, A.title)
	if not (done and l.k == "elements"): _line(q[3] if A.th else q[1], 22, Color("cfc3ad"))
	_rule()
func _story() -> void: # a scene of the first chapter: Old Wick is there, and says one thing at the beginning and one at the end
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 16); row.mouse_filter = MOUSE_FILTER_IGNORE; words.add_child(row); row.add_child(Tale.wick(112.0)); var c := VBoxContainer.new(); c.alignment = BoxContainer.ALIGNMENT_CENTER; c.mouse_filter = MOUSE_FILTER_IGNORE; row.add_child(c)
	for q in [[A.L("Old Wick", "ตาวิก"), 22, Color("cfc3ad"), A.body], [A.L(l.name[0], l.name[1]), 32, A.GOLD, A.title]]: var n := _line(q[0], q[1], q[2], q[3]); words.remove_child(n); n.text = A.wrap(q[0], 262.0, q[1], q[3]); c.add_child(n)
	if at == 0 or done: var t: Array = l.end if done else l.say; _line(A.L("“%s”", "“%s”") % A.L(t[0], t[1]), 30 if done else 25, Color("e8c27a"))
	_rule()
func _told() -> void: # the same words, spoken
	var n := "tale_%s_" % str(l.k).right(1); var ks: Array = l.steps.map(func(s): return n + "step%d" % (l.steps.find(s) + 1))
	if at == 0: A.bring_tale([n + "say"] + ks + [n + "end"])
	A.tell([n + "end"] if done else ([n + "say"] if at == 0 else []) + [ks[at]], 0.9 if done else 0.5 if at == 0 else 0.1)
func next() -> void: # the thing asked for has happened
	at += 1
	for c in words.get_children(): c.queue_free(); words.remove_child(c)
	done = at >= l.steps.size()
	if l.g == "tale": _story(); _told()
	else: _word()
	if l.k == "elements": words.add_child(ring())
	if not done:
		_line(A.L(step().t[0], step().t[1]), 28, Color("fff8ea")); _line(A.L("Step %d of %d", "ขั้นที่ %d จาก %d") % [at + 1, l.steps.size()], 22, Color("a89a80"))
		if at > 0: A.sound("coin_ring", 0.45)
	else:
		var said: Array = [[Tale.onward(l.k), "next"], [A.L("Again", "ลองอีกครั้ง"), "again"]]
		if l.g == "tale": Tale.passed(l.k); A.sound("fanfare_win", 0.45)
		else: _line(A.L("Learnt!", "เข้าใจแล้ว!"), 32, Color("8dff7a"), A.title); _line(A.L(l.end[0], l.end[1]), 28, Color("fff8ea")); A.learn(l.k); A.sound("fanfare_win", 0.6); said = [[A.L("Next: %s", "ต่อไป: %s") % title(after_(l.k)), "next"], [A.L("Again", "ลองอีกครั้ง"), "again"], [A.L("All lessons", "เลือกบทเรียน"), "hall"]]
		for b in said:
			var n := A.button(words, b[0], Vector2(398, 66), func(): leave.emit(b[1]), 25); n.mouse_filter = MOUSE_FILTER_STOP
			if b[1] == "next": m.main_look(n)
	await get_tree().process_frame
	if is_inside_tree(): words.reset_size(); plate.size = words.size + Vector2(68, 62); plate.position.y = clampf(886.0 - plate.size.y, 84.0, 150.0)
# ---------- what the player may do now
func allows(a: Array) -> bool: # a: what he wants to do, with uids and places
	if done: return true
	var s: Array = step().do
	if s[0] != a[0]: return false
	match str(s[0]):
		"play", "forge", "noplay": return m.g.players[0].hand[s[1]].uid == a[1] and (s.size() < 3 or a.size() < 3 or SB.T(SB.sameRef(SB.lessonRef(m.g, s[2]), a[2])))
		"hit", "no": return SB.T(SB.sameRef(SB.lessonRef(m.g, s[1]), a[1])) and SB.T(SB.sameRef(SB.lessonRef(m.g, s[2]), a[2]))
		"power": return s.size() < 2 or SB.T(SB.sameRef(SB.lessonRef(m.g, s[1]), a[1]))
		"titan": return s[2] == a[2]
	return true
func tried(a: Array) -> void: # a blow the rules refuse: here that is the lesson
	if not done and str(step().do[0]) in ["no", "noplay"] and allows(a): next()
func foe_turn() -> Array: return step().do[1] if not done and str(step().do[0]) == "end" else []
# ---------- the hand that shows it
func _process(dt: float) -> void: clock += dt; plate.visible = m.hud.drawer == null and m.peek == null and m.modal == null and not (m.stage and m.stage.on); hint.visible = plate.visible and not done and not m.busy and m.held.is_empty() and not m.src.has("targets"); hint.queue_redraw()
func _spot(w) -> Vector2: var r = SB.lessonRef(m.g, w); return m.pos(r) if r else Vector2(800, m.ROW[0])
func _draw_hint() -> void:
	var s: Array = step().get("do", []); if s.is_empty(): return
	var a := Vector2.ZERO; var b = null
	match str(s[0]):
		"play", "noplay", "forge":
			if s[1] >= m.g.players[0].hand.size() or not m.hand.has(m.g.players[0].hand[s[1]].uid): return
			var f: CardFace = m.hand[m.g.players[0].hand[s[1]].uid]; a = f.position + CardFace.SIZE * 0.5; b = m.DECK[0] if s[0] == "forge" else _spot(s[2]) if s.size() > 2 else Vector2(800, m.ROW[0])
		"hit", "no": a = _spot(s[1]); b = _spot(s[2])
		"power": a = m.POWER[0]; b = _spot(s[1]) if s.size() > 1 else null
		"titan": a = _spot(s[1])
		"end": a = m.end_btn.position + m.end_btn.size * 0.5
		_: return
	var t := fmod(clock, 1.7) / 1.7; var c := Color("ffc35a"); var beat := 0.5 + 0.5 * sin(clock * 5.0)
	_light(a, 150 + 26 * beat, Color(c, 0.55)); hint.draw_arc(a, 48 + 5 * beat, 0, TAU, 48, Color(c, 0.85), 3.0, true)
	if b == null: _lantern(a + Vector2(0, 10.0 * beat - 20.0), 1.0); return
	var way := func(k: float) -> Vector2: return a.lerp(b, k) + Vector2(0, -70.0 * sin(k * PI))
	var n := maxi(8, int(a.distance_to(b) / 24.0)); var h := smoothstep(0.1, 0.75, t); var gone := 1.0 - smoothstep(0.88, 1.0, t)
	for i in range(1, n): var k := i / float(n); var near := clampf(1.0 - (h - k) * 2.2, 0.0, 1.0) if k < h else 0.0; _light(way.call(k), 16.0 + 30.0 * near, Color(c, 0.35 + 0.5 * near * gone)) # the light it leaves on its way
	_light(b, 130, Color(c, 0.2 + 0.5 * smoothstep(0.7, 0.85, t))); hint.draw_arc(b, 42, 0, TAU, 48, Color(c, 0.3 + 0.55 * smoothstep(0.7, 0.85, t)), 3.0, true); _lantern(way.call(h), gone)
func _light(p: Vector2, d: float, c: Color) -> void: hint.draw_texture_rect(m.dot(), Rect2(p - Vector2(d, d) * 0.5, Vector2(d, d)), false, c)
func _lantern(p: Vector2, on: float) -> void: _light(p, 150, Color(1.0, 0.72, 0.3, 0.6 * on)); hint.draw_set_transform(p, 0.10 * sin(clock * 3.1)); hint.draw_texture_rect(lamp, Rect2(-27, -33, 54, 66), false, Color(1, 1, 1, on)); hint.draw_set_transform(Vector2.ZERO) # a small sky lantern shows the way
func _exit_tree() -> void:
	if l.get("g") == "tale": A.hush("tale")
	if is_instance_valid(hint): hint.queue_free()
