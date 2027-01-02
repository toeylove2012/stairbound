class_name CombatLog
extends Control
# What happened in this match, in pictures: one row for every deed: who, then whom it met and what it did. The rows come from match.gd (`story`). Nothing of it is ever saved.
const VERB := {"minion": ["played", "ลงสนาม"], "location": ["played", "ลงสนาม"], "weapon": ["armed", "ถืออาวุธ"], "spell": ["cast", "ร่ายเวท"], "secret": ["set a trap", "วางกับดัก"], "trap": ["trap!", "กับดักทำงาน!"], "power": ["used a power", "ใช้สกิล"], "attack": ["attacked", "โจมตี"], "itself": ["did", "ความสามารถ"], "quest": ["quest", "เควสต์"], "hero": ["job", "อาชีพ"]}
const SWORD := preload("res://art/kit/icon_sword.webp") # held here: a picture loaded inside `draw` is gone before it is painted (white square)
const MINE := Color("7fd66f"); const FOE := Color("f0786a"); const W := 424.0
var story: Array; var list: VBoxContainer; var sc: ScrollContainer; var seen := {}
static func make(rows: Array, r: Rect2) -> CombatLog: var c := CombatLog.new(); c.story = rows; c.position = r.position; c.size = r.size; c._build(); return c
func _build() -> void:
	mouse_filter = MOUSE_FILTER_STOP; var bg := Panel.new(); bg.set_anchors_preset(PRESET_FULL_RECT); bg.add_theme_stylebox_override("panel", A.leather()); bg.mouse_filter = MOUSE_FILTER_IGNORE; add_child(bg)
	A.label(self, Vector2(size.x * 0.5, 42), 27, A.L("Combat log", "บันทึกการต่อสู้"), A.GOLD, size.x - 80)
	sc = ScrollContainer.new(); sc.position = Vector2(26, 74); sc.size = size - Vector2(44, 104); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; add_child(sc)
	list = VBoxContainer.new(); list.add_theme_constant_override("separation", 7); list.custom_minimum_size.x = W; list.mouse_filter = MOUSE_FILTER_PASS; sc.add_child(list)
func show_all() -> void: # a row that has grown is drawn again
	var stick: bool = seen.is_empty() or sc.scroll_vertical >= sc.get_v_scroll_bar().max_value - sc.size.y - 40.0; var now := {}
	for i in story.size():
		var r: Dictionary = story[i]; var h := hash(r); var k: int = r.get_or_add("no", Time.get_ticks_usec() + i); h = hash(r); now[k] = true
		if seen.has(k) and seen[k][0] == h: continue
		var n := _row(r)
		if seen.has(k): var old: Control = seen[k][1]; list.add_child(n); list.move_child(n, old.get_index()); list.remove_child(old); old.queue_free()
		else: list.add_child(n)
		seen[k] = [h, n]
	for k in seen.keys(): if not now.has(k): seen[k][1].queue_free(); seen.erase(k)
	if stick:
		for i in 2: await get_tree().process_frame
		if is_instance_valid(sc): sc.scroll_vertical = int(sc.get_v_scroll_bar().max_value)
func _row(r: Dictionary) -> Control:
	var c := Control.new(); c.mouse_filter = MOUSE_FILTER_PASS
	if r.has("turn") or r.has("say"):
		c.custom_minimum_size = Vector2(W, 40); var col: Color = A.GOLD if r.has("say") else MINE if r.turn == 0 else FOE; var t: String = r.say if r.has("say") else A.L("Your turn", "ตาคุณ") if r.turn == 0 else A.L("Enemy turn", "ตาศัตรู")
		c.draw.connect(func(): var w := A.title.get_string_size(t, 0, -1, 24).x * 0.5 + 16.0; for s in [-1.0, 1.0]: c.draw_line(Vector2(W * 0.5 + s * w, 21), Vector2(W * 0.5 + s * W * 0.49, 21), Color(col, 0.45), 2.0)); A.label(c, Vector2(W * 0.5, 20), 24, t, col, W); return c
	var hits: Array = r.hits.filter(func(h): return h.key != r.get("by", "")); var back: Array = r.hits.filter(func(h): return h.key == r.get("by", "")); var per := 4; var lines := maxi(1, ceili(hits.size() / float(per))); var why := hits.any(func(h): return h.has("el")); var tall := 92.0 + (22.0 if why else 0.0); var high := 34.0 + lines * tall; c.custom_minimum_size = Vector2(W, high); var col := MINE if r.side == 0 else FOE
	c.draw.connect(func(): c.draw_style_box(A.box(Color(col.darkened(0.72), 0.62), Color(0, 0, 0, 0), 0, 10), Rect2(0, 0, W, high)); c.draw_rect(Rect2(0, 8, 5, high - 16), col); if hits.size(): _arrow(c, Vector2(112, 34 + 36), r.verb == "attack"))
	var name_ := A.L("Your Hero", "ฮีโร่เรา") if r.id == "hero" and r.side == 0 else A.L("Enemy Hero", "ฮีโร่ศัตรู") if r.id == "hero" else str(A.data.heroes[r.hero].power.name) if r.id == "power" else A.L("A card", "การ์ด") if r.id == "" else str(A.data.cards[r.id].name if A.data.cards.has(r.id) else "").replace("&amp;", "&")
	var v: Array = VERB.get(r.verb, VERB.itself); var l := A.label(c, Vector2(W * 0.5 + 8, 17), 21, "", Color.WHITE, W - 20); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; l.text = "%s · %s" % [name_, A.L(v[0], v[1])]; l.add_theme_color_override("font_color", Color("fff0d8"))
	_who(c, Vector2(50, 70), 68.0, r, back[0] if back else {})
	for i in hits.size(): _who(c, Vector2(168 + (i % per) * 71, 70 + (i / per) * tall), 60.0, hits[i], hits[i])
	return c
func _arrow(c: Control, at: Vector2, strikes: bool) -> void:
	if strikes: c.draw_texture_rect(SWORD, Rect2(at - Vector2(19, 19), Vector2(38, 38)), false)
	else: c.draw_line(at - Vector2(16, 0), at + Vector2(8, 0), A.GOLD, 5.0); c.draw_colored_polygon([at + Vector2(18, 0), at + Vector2(4, -10), at + Vector2(4, 10)], A.GOLD)
func _late(p: Control, art: String, pic: Array) -> void: # the picture was not here yet
	await A.want([art])
	if is_instance_valid(p) and A._pics.has(art): pic[0] = A.pic(art); p.queue_redraw()
func _who(c: Control, at: Vector2, z: float, x: Dictionary, h: Dictionary) -> void: # a round picture, and on it what became of him
	var art := "" 
	if x.id == "hero": art = A.face(x.hero)
	elif x.id == "power": art = A.art_of(A.data.heroes[x.hero].power)
	elif x.id != "" and A.data.cards.has(x.id): art = A.art_of(A.data.cards[x.id])
	var ring := Color("7fd66f") if x.side == 0 else Color("f0786a"); var dead: bool = h.get("dead", false); var p := Control.new(); p.position = at; p.mouse_filter = MOUSE_FILTER_IGNORE; c.add_child(p); var pic := [A.pic(art) if art and A._pics.has(art) else load("res://art/back_nightstair.webp")]; if art and not A._pics.has(art): _late(p, art, pic)
	p.draw.connect(func():
		var tex: Texture2D = pic[0]; var pts := PackedVector2Array(); var uv := PackedVector2Array(); var s := tex.get_size(); var k := minf(s.x, s.y) / z
		for i in 40: var d := Vector2.from_angle(TAU * i / 40.0) * z * 0.5; pts.append(d); uv.append((s * Vector2(0.5, 0.5 if x.id == "" else 0.46) + d * k * 0.92) / s)
		p.draw_circle(Vector2.ZERO, z * 0.5 + 4.0, Color("1a0f08")); p.draw_polygon(pts, [Color(0.62, 0.52, 0.52) if dead else Color.WHITE], uv, tex); p.draw_arc(Vector2.ZERO, z * 0.5 + 1.0, 0, TAU, 40, ring, 3.0, true)
		if dead: for q in [-1.0, 1.0]: p.draw_line(Vector2(-z * 0.30, -z * 0.30 * q), Vector2(z * 0.30, z * 0.30 * q), Color(1.0, 0.25, 0.2, 0.85), 3.5, true))
	if h.is_empty(): return
	var n: int = h.get("n", 0)
	if n != 0: A.label(p, Vector2(0, z * 0.5 + 6), 30, ("%+d" % n), Color("8dff7a") if n > 0 else Color("ffcf5a") if h.has("el") else Color("ff6a58"), 120)
	elif h.has("word"): A.label(p, Vector2(0, z * 0.5 + 6), 18, h.word, Color("bfe2ff"), 120)
	if h.has("el"): # fire beats wood: that is where the extra came from
		for i in 2: A.sprite(load("res://art/el9_%s.webp" % h.el[i]), Vector2(-17 + i * 34, z * 0.5 + 36), Vector2(24, 24), p)
		A.label(p, Vector2(0, z * 0.5 + 35), 18, "›", A.GOLD, 40)
