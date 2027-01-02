class_name Pages
extends Node
# The rooms of the tower between two matches: library (cards and decks), the press (make and grind one card), stall, parcel, stairwell, the landing after a match. No history of matches: the owner does not want one.
# Every room is one painted picture with the live things on top, laid out on 1600 x 900 in the middle of the screen. What moves is only what was touched.
var main: Node; var box: Control; var bg: TextureRect
var tab := ""; var mana_ := -1; var leaf := 0; var edit := {} # the library: whose cards, which cost, which page, the deck on the bench
const W := Vector2(1600, 900); const INKY := Color(0.045, 0.06, 0.11, 0.86); const EDGE := Color("5f7088"); const SLATE := Color("172030"); const LAMP := Color("54401c"); const RED := Color("ff9a80")

# ---------- pieces ----------
var back_ := Callable(); var home := false # what the back button of the phone does on this page; home: the main menu
func room(k: String, dim := 1.0) -> Control:
	back_ = Callable(); home = false
	main._clear(); main.ui = Control.new(); main.ui.set_anchors_preset(Control.PRESET_FULL_RECT); main.layer.add_child(main.ui)
	bg = TextureRect.new(); bg.texture = A.pic(k); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.set_anchors_preset(Control.PRESET_FULL_RECT); bg.modulate = Color(dim, dim, dim); main.ui.add_child(bg)
	box = Control.new(); box.set_anchors_preset(Control.PRESET_CENTER); box.size = W; box.position = -W * 0.5; box.offset_left = -800; box.offset_top = -450; box.offset_right = 800; box.offset_bottom = 450; main.ui.add_child(box); return box
func plate(r: Rect2, c := INKY, p: Node = box) -> Panel: var n := Panel.new(); n.add_theme_stylebox_override("panel", A.leather() if r.size.x > 300 and r.size.y > 125 and c == INKY else A.box(c, EDGE, 2, 12)); n.position = r.position; n.size = r.size; n.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(n); return n
func btn(r: Rect2, t: String, f: Callable, fs := 26, p: Node = box) -> Button: var b := A.button(p, t, r.size, f, fs); b.position = r.position; return b
func lead(b: Button) -> Button: # the one thing to do on this page is lit from inside
	b.add_theme_stylebox_override("normal", A.wood(b.size.y, true)); b.add_theme_stylebox_override("hover", A.wood(b.size.y, true, Color(1.15, 1.12, 1.05))); b.add_theme_color_override("font_color", Color("fff6de")); return b
func sign_(ic: String, r: Rect2, t: String, f: Callable, fs := 26) -> Button: # a board with a painted sign on its left end
	var b := btn(r, t, f, fs); var h := r.size.y * 0.56; picture("res://art/kit/ic_%s.webp" % ic, Rect2(r.size.y * 0.32, (r.size.y - h) * 0.5, h, h), b, false)
	for k in ["normal", "hover", "pressed", "disabled"]: (b.get_theme_stylebox(k) as StyleBoxTexture).content_margin_left = h * 1.4
	return b
func picture(k: String, r: Rect2, p: Node = box, cover := true) -> TextureRect:
	var t := TextureRect.new(); t.texture = A.pic(k) if not k.begins_with("res://") else load(k); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.position = r.position; t.size = r.size; t.clip_contents = cover; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; p.add_child(t); return t
static func notch(t: TextureRect, cut := 16.0, foot := 0.0) -> void: # a picture in a plate with cut corners
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/notch.gdshader"); m.set_shader_parameter("size", t.size); m.set_shader_parameter("cut", cut); m.set_shader_parameter("foot", foot); t.material = m
func heads(t: TextureRect, at := 0.18) -> void: # what does not fit is cut from below: nobody loses his head
	var z := t.texture.get_size(); var w := minf(z.x, z.y * t.size.x / t.size.y); var h := w * t.size.y / t.size.x; var a := AtlasTexture.new(); a.atlas = t.texture; a.region = Rect2((z.x - w) * 0.5, (z.y - h) * at, w, h); t.texture = a
func text(at: Vector2, fs: int, t: String, c := A.GOLD, w := 600.0, p: Node = box) -> Label: return A.label(p, at, fs, t, c, w)
func lines(r: Rect2, fs: int, t: String, c := Color("f3e6cd"), p: Node = box) -> Label: var l := A.label(p, Vector2.ZERO, fs, "", c, r.size.x); l.add_theme_constant_override("outline_size", 5); l.text = A.wrap(t, r.size.x - 6, fs); l.position = r.position; l.size = r.size; l.vertical_alignment = VERTICAL_ALIGNMENT_TOP; return l
# touch: a short press and a long one (right mouse button = long)
func touch(r: Rect2, tap: Callable, hold := Callable(), p: Node = box) -> Button:
	var b := Button.new(); b.flat = true; b.focus_mode = Control.FOCUS_NONE; b.position = r.position; b.size = r.size; b.button_mask = MOUSE_BUTTON_MASK_LEFT | MOUSE_BUTTON_MASK_RIGHT; b.mouse_filter = Control.MOUSE_FILTER_PASS; p.add_child(b)
	for s in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	var st := {"n": 0, "held": false}
	b.button_down.connect(func():
		st.n += 1; st.held = false; var me: int = st.n
		if not hold.is_valid(): return
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT): st.held = true; hold.call(); return
		await get_tree().create_timer(0.38).timeout
		if is_instance_valid(b) and st.n == me and b.button_pressed: st.held = true; hold.call())
	b.pressed.connect(func():
		st.n += 1
		if not st.held: tap.call())
	return b
func purse() -> void:
	var x := 1580.0
	for q in [["shut", int(Save.s.packs), Color("fff0d0")], ["oil", int(Save.s.dust), Color("ffe08a")], ["coin", int(Save.s.gold), Color("ffc99a")]]:
		plate(Rect2(x - 138, 14, 138, 54)).add_theme_stylebox_override("panel", A.pill()); picture("res://art/kit/ic_%s.webp" % q[0], Rect2(x - 150, 7, 66, 66), box, false); text(Vector2(x - 46, 41), 25, str(q[1]), q[2], 100); x -= 158
func head(t: String, back: Callable) -> void: back_ = back; sign_("back", Rect2(16, 10, 156, 62), A.L("Back", "กลับ"), back, 23); text(Vector2(444, 41), 36, t, A.GOLD, 520).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; purse()
func say(t: String, c := Color.WHITE, hold := 1.3) -> void: # a word at the bottom, gone by itself
	var l := text(Vector2(800, 800), 30, t, c, minf(1100.0, A.title.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x + 80.0)); l.z_index = 50; l.add_theme_stylebox_override("normal", A.box(Color(0.03, 0.04, 0.08, 0.90), EDGE, 2, 12)); l.modulate.a = 0.0; var w := l.create_tween(); w.tween_property(l, "modulate:a", 1.0, 0.1); w.tween_interval(hold); w.tween_property(l, "modulate:a", 0.0, 0.3); w.tween_callback(l.queue_free)
func face(id: String, at: Vector2, w: float, p: Node = box, gold := false) -> CardFace: # at = the middle
	var c := CardFace.make(id, A.data.cards, {"golden": gold}); c.scale = Vector2.ONE * (w / 453.0); c.position = at - CardFace.SIZE * 0.5; p.add_child(c); return c
signal _never
var _asked := 0
func want(rooms: Array, ids := []) -> void: # what a page needs. Who asked for another page meanwhile (slow net, two quick taps) does not get the older one pushed in front of it: that one waits for ever
	_asked += 1; var me := _asked; var l := rooms.duplicate()
	for id in ids: l.append_array(CardFace.pics(A.data.cards[id]))
	await A.want(l)
	if me != _asked: await _never
func name_of(k: String) -> String: return main._class(k) if k != "neutral" else A.L("Neutral", "กลาง")

# ---------- the library, with the deck on the bench ----------
func shelf() -> Array:
	var l: Array = A.data.cards.keys().filter(func(id): return Save.collectible(id) and A.data.cards[id].get("cardClass", "neutral") == tab and (mana_ < 0 or mini(7, int(A.data.cards[id].get("cost", 0))) == mana_) and (Save.owned(id) > 0 or not A.data.cards[id].get("overlordDrop")))
	l.sort_custom(func(a, b): return [int(A.data.cards[a].get("cost", 0)), str(A.data.cards[a].name)] < [int(A.data.cards[b].get("cost", 0)), str(A.data.cards[b].name)]); return l
func library(d := {}) -> void:
	if d and not Save.reached(d.classId, "build"): Road.track(self, d.classId); return # a finished deck is played as it is until six wins
	edit = d
	if d: tab = d.classId if not tab in [d.classId, "neutral"] else tab
	elif tab == "": tab = "swordsman"
	var ks: Array = [d.classId, "neutral"] if d else Save.classes() + ["neutral"]; var all := shelf(); var pages := maxi(1, ceili(all.size() / 10.0)); leaf = clampi(leaf, 0, pages - 1); var ids := all.slice(leaf * 10, leaf * 10 + 10)
	await want(["ui/night_archive"] + (Save.classes() as Array).map(func(k): return A.face(k)), ids); room("ui/night_archive", 0.62); head(A.L("Library", "การ์ดและเด็ค"), func(): (library if edit else main._menu).call())
	var two := ks.size() > 4; var ew := 84.0 if two else 150.0; var eh := 94.0 if two else 164.0
	for i in ks.size(): # whose cards: the signs hang on the right, two beside each other
		var k: String = ks[i]; var r := Rect2(1408 + (i % 2) * 90, 84 + (i / 2) * 97, ew, eh) if two else Rect2(1418, 150 + i * 190, ew, eh); var on := k == tab; var z := minf(r.size.x, r.size.y) - 4.0
		var sq := Panel.new(); var sb := A.painted("sq_on" if on else "sq", 34.0); sq.add_theme_stylebox_override("panel", sb); sq.position = r.position; sq.size = r.size; sq.mouse_filter = Control.MOUSE_FILTER_IGNORE; sq.modulate = Color.WHITE if on else Color(0.66, 0.70, 0.80); box.add_child(sq)
		picture("res://art/kit/%s.webp" % ("ic_stair" if k == "neutral" else "sign_" + k), Rect2(r.get_center() - Vector2(z, z) * 0.5, Vector2(z, z)).grow(-5), box, false).modulate = Color.WHITE if on else Color(0.80, 0.80, 0.86)
		if k != "neutral" and not Save.opened(k): Road.lock(box, r.position + Vector2(64, 74), 20.0)
		touch(r, func(): A.sound("card_brush", 0.7); tab = k; leaf = 0; library(edit))
	for i in ids.size():
		var id: String = ids[i]; var at := Vector2(552 + (i % 5) * 188, 236 + (i / 5) * 368); var c := face(id, at, 180, box, _has_gold(id)); var n := Save.owned(id)
		if n == 0: c.modulate = Color(0.5, 0.5, 0.62)
		var used := int(edit.cards.get(id, 0)) if edit else 0; plate(Rect2(at.x - 44, at.y + 144, 88, 32)); text(at + Vector2(0, 160), 21, "%d / %d" % [used, n] if edit else "x%d" % n, A.GOLD if n else RED, 86)
		if Save.s.newCards.has(id): text(at + Vector2(50, -138), 20, A.L("NEW", "ใหม่"), Color("8dff7a"), 90)
		touch(Rect2(at - Vector2(93, 150), Vector2(186, 330)), _into.bind(id, c) if edit else press.bind(id), press.bind(id))
	if ids.is_empty(): text(Vector2(925, 430), 28, A.L("Nothing on this shelf", "ชั้นนี้ว่าง"))
	_flip_page(Rect2(790, 806, 80, 80), -1, pages); _flip_page(Rect2(980, 806, 80, 80), 1, pages); text(Vector2(925, 846), 27, "%d / %d" % [leaf + 1, pages], A.GOLD, 100)
	_cord()
	if edit: _bench()
	else: _booklets()
func _flip_page(r: Rect2, n: int, pages: int) -> void:
	var p := picture("res://art/kit/next.webp", r, box, false); p.flip_h = n < 0; p.modulate = Color.WHITE if leaf + n >= 0 and leaf + n < pages else Color(0.45, 0.47, 0.55); touch(r.grow(8), func(): _turn(n, pages))
# What a card costs: a cord with nine lanterns beside the cards, and each can be pressed. With a deck on the bench every lantern burns as high as the deck has cards of that cost, the same light as the mana in a match.
func _cord() -> void:
	var curve := []; curve.resize(8); curve.fill(0)
	if edit:
		for id in edit.cards: curve[mini(7, int(A.data.cards[id].get("cost", 0)))] += int(edit.cards[id])
	var line := Line2D.new(); line.points = PackedVector2Array([Vector2(414, 74), Vector2(414, 850)]); line.width = 4.0; line.default_color = Color("5d4634"); box.add_child(line); var t: Texture2D = load("res://art/ln/lit.webp"); var z := t.get_size()
	for i in 9:
		var v := i - 1; var on := v == mana_; var h := 84.0 if on else 74.0; var w := h * z.x / z.y; var r := Rect2(414 - w * 0.5, 130 + i * 88 - h * 0.5, w, h); var q: float = curve[v] / maxf(1.0, curve.max()) if edit and v >= 0 else 0.0
		if on: A.sprite(Unit.soft(), r.get_center(), Vector2(190, 190), box).modulate = Color(1.0, 0.64, 0.26, 0.75)
		picture("res://art/ln/lit.webp", r, box, false).modulate = Color.WHITE if on else Color(0.40, 0.44, 0.62)
		if not on and q > 0.0: var k := 0.10 + 0.86 * q; var u := picture("res://art/ln/lit.webp", Rect2(r.position + Vector2(0, h * (1.0 - k)), Vector2(w, h * k)), box, false); var at := AtlasTexture.new(); at.atlas = t; at.region = Rect2(0, z.y * (1.0 - k), z.x, z.y * k); u.texture = at; u.stretch_mode = TextureRect.STRETCH_SCALE; u.modulate = Color(0.92, 0.86, 0.80)
		text(r.get_center() + Vector2(0, 2), 20 if v < 0 else 31, A.L("All", "ทั้งหมด") if v < 0 else "7+" if v == 7 else str(v), Color.WHITE if on else A.GOLD, 84)
		if edit and v >= 0 and curve[v]: text(r.get_center() + Vector2(24, 29), 17, "x%d" % curve[v], Color.WHITE, 50)
		touch(Rect2(372, 130 + i * 88 - 43, 84, 86), func(): A.sound("knock", 0.5, 0.85 + i * 0.05); mana_ = v; leaf = 0; library(edit))
func _turn(n: int, pages: int) -> void:
	if leaf + n >= 0 and leaf + n < pages: leaf += n; A.sound("card_riffle", 0.6); library(edit)
func _booklets() -> void:
	plate(Rect2(20, 84, 350, 806)); text(Vector2(195, 116), 25, A.L("Your decks", "เด็คของคุณ") + "  %d / %d" % [Save.s.deckList.size(), Save.MAX_DECKS])
	var sc := _scroll(Rect2(34, 142, 322, 654)); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 8); sc.add_child(v)
	for d in Save.s.deckList: booklet(v, d, 322, func(): leaf = 0; (library(d.duplicate(true)) if Save.opened(d.classId) else Road.track(self, d.classId)))
	btn(Rect2(40, 806, 310, 66), A.L("New deck", "สร้างเด็คใหม่"), new_deck, 25)
func _scroll(r: Rect2) -> ScrollContainer: var sc := ScrollContainer.new(); sc.position = r.position; sc.size = r.size; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER; box.add_child(sc); return sc
func booklet(p: Node, d: Dictionary, w: float, f: Callable, on := false) -> Control: # a deck on the shelf
	var c := Control.new(); c.custom_minimum_size = Vector2(w, 74); c.mouse_filter = Control.MOUSE_FILTER_PASS; p.add_child(c); var ok := Save.playable(d); plate(Rect2(0, 0, w, 74), LAMP if on else SLATE, c); picture(A.face(d.classId), Rect2(6, 6, 62, 62), c)
	var l := A.label(c, Vector2(76 + (w - 86) * 0.5, 26), 23, str(d.name), A.GOLD, w - 86); l.clip_text = true; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; var s := A.label(c, Vector2(76 + (w - 86) * 0.5, 54), 21, name_of(d.classId) + ("" if ok else A.L("  not complete %d/30", "  ยังไม่ครบ %d/30") % Save.count(d) if Save.usable(d.classId) else A.L("  locked", "  ล็อคอยู่")), Color("d8c8a8") if ok else RED, w - 86); s.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	touch(Rect2(0, 0, w, 74), func(): A.sound("card_brush", 0.7); f.call(), Callable(), c); return c
func tome(p: Node, d: Dictionary, w: float, f: Callable, on: bool) -> void: # a deck to play with: the Hero as a wide flag, the sign of the class, how many cards
	var c := Control.new(); c.custom_minimum_size = Vector2(w, 180); c.mouse_filter = Control.MOUSE_FILTER_PASS; p.add_child(c); var ok := Save.playable(d); var n := Save.count(d); c.set_meta("deck", d.id)
	var t := A.pic(A.face(d.classId)); var a := AtlasTexture.new(); a.atlas = t; var z := t.get_size(); a.region = Rect2(0, z.y * 0.08, z.x, z.x * 164.0 / 270.0); var pc := TextureRect.new(); pc.texture = a; pc.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pc.position = Vector2(w - 278, 8); pc.size = Vector2(270, 164); pc.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; pc.mouse_filter = Control.MOUSE_FILTER_IGNORE; pc.modulate = Color.WHITE if on else Color(0.78, 0.76, 0.80); var un := ColorRect.new(); un.color = Color(0.06, 0.08, 0.13); un.position = Vector2(8, 8); un.size = Vector2(w - 16, 164); un.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(un); c.add_child(pc)
	var g := GradientTexture2D.new(); g.gradient = Gradient.new(); g.gradient.set_color(0, Color(0.06, 0.08, 0.13, 1.0)); g.gradient.set_color(1, Color(0.06, 0.08, 0.13, 0.0)); g.fill_from = Vector2(0.02, 0); g.fill_to = Vector2(0.42, 0); var sh := TextureRect.new(); sh.texture = g; sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sh.position = pc.position; sh.size = pc.size; sh.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(sh)
	var fr := Panel.new(); fr.add_theme_stylebox_override("panel", A.box(Color(0, 0, 0, 0), Color("ffd36b") if on else EDGE, 6 if on else 3, 12)); fr.position = Vector2(4, 4); fr.size = Vector2(w - 8, 172); fr.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(fr)
	picture("res://art/kit/sign_%s.webp" % d.classId, Rect2(20, 24, 108, 108), c, false)
	var l := A.label(c, Vector2(142 + 165, 52), 27, str(d.name), A.GOLD, 330); l.clip_text = true; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; var s := A.label(c, Vector2(142 + 130, 90), 23, name_of(d.classId), Color("f0e2c4"), 260); s.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var q := Panel.new(); q.add_theme_stylebox_override("panel", A.pill()); q.position = Vector2(138, 114); q.size = Vector2(120 if ok else 236, 44); q.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(q); A.label(q, q.size * 0.5, 22, "%d/30" % n + ("" if ok else (A.L("  not ready", "  ยังไม่พร้อม") if Save.opened(d.classId) else A.L("  locked", "  ล็อคอยู่"))), Color("8dff7a") if ok else RED, q.size.x)
	if on: picture("res://art/kit/ic_lamp.webp", Rect2(w - 70, 116, 50, 50), c, false)
	if Save.lent(d.classId): A.label(c, Vector2(w - 76, 30), 22, A.L("ON LOAN", "ยืมลอง"), Color("ffcf5a"), 170)
	if not Save.usable(d.classId): Road.lock(c, Vector2(w - 140, 86), 56.0)
	touch(Rect2(0, 0, w, 180), func(): A.sound("card_brush", 0.7); f.call(), Callable(), c)
func _slot(p: Node, w: float, open: bool) -> void: # the empty places of the shelf; the first one makes a deck
	var c := Control.new(); c.custom_minimum_size = Vector2(w, 180 if not open else 150); c.mouse_filter = Control.MOUSE_FILTER_PASS; p.add_child(c); var h := c.custom_minimum_size.y
	c.draw.connect(func():
		var r := Rect2(8, 6, w - 16, h - 12); var col := Color(0.92, 0.74, 0.40, 0.85 if open else 0.20); c.draw_rect(r, Color(0.02, 0.01, 0.02, 0.45 if open else 0.22))
		for e in [[r.position, Vector2(r.end.x, r.position.y)], [Vector2(r.end.x, r.position.y), r.end], [r.end, Vector2(r.position.x, r.end.y)], [Vector2(r.position.x, r.end.y), r.position]]: c.draw_dashed_line(e[0], e[1], col, 3.0, 16.0))
	if not open: return
	A.label(c, Vector2(w * 0.5, h * 0.36), 64, "+", A.GOLD, 120); A.label(c, Vector2(w * 0.5, h * 0.72), 27, A.L("New deck", "สร้างเด็คใหม่"), A.GOLD, w - 40); touch(Rect2(0, 0, w, h), func(): A.sound("tap", 0.62); new_deck(), Callable(), c)
func new_deck() -> void:
	if Save.s.deckList.size() >= Save.MAX_DECKS: say(A.L("No room for another deck", "ที่เก็บเด็คเต็มแล้ว"), RED); return
	await want(["ui/night_landing"]); room("ui/night_landing", 0.72); head(A.L("New deck: whose?", "เด็คใหม่ของใคร?"), func(): library()); var ks := Save.classes()
	for i in ks.size():
		var k: String = ks[i]; var r := Rect2(130 + (i % 7) * 194, 120 + (i / 7) * 262, 178, 244); plate(r); picture(A.face(k), Rect2(r.position + Vector2(8, 8), Vector2(162, 180))); text(r.position + Vector2(89, 214), 21, name_of(k), Color.WHITE, 170); touch(r, func(): (_style(k) if Save.opened(k) else Road.track(self, k)))
		if not Save.opened(k): Road.lock(box, r.position + Vector2(89, 98), 50.0)
	text(Vector2(800, 720), 24, A.L("Then choose: a finished deck, or an empty one", "แล้วเลือกว่าจะเอาเด็คสำเร็จ หรือเด็คเปล่า"), A.GOLD, 1000)
func _style(k: String) -> void:
	A.sound("card_brush", 0.7); room("ui/night_landing", 0.72); head(name_of(k), new_deck); picture(A.face(k), Rect2(620, 120, 360, 360)); var all := [["balanced", A.L("Balanced", "สมดุล")], ["aggro", A.L("Fast attack", "บุกเร็ว")], ["control", A.L("Control", "คุมกระดาน")], ["", A.L("Empty deck", "เด็คเปล่า")]].filter(func(q): return q[0] == "" or Save.recipes(k).has(q[0]))
	for i in all.size():
		var q: String = all[i][0] if all[i][0] else "build"; var x := 800 - all.size() * 150 + i * 300 + 10; var ok := Save.reached(k, q); btn(Rect2(x, 540, 280, 90), all[i][1], func(): tab = k; leaf = 0; var nd := Save.new_deck(k, all[i][0]); (library(nd.duplicate(true)) if Save.reached(k, "build") else play()), 28).disabled = not ok
		if not ok: Road.lock(box, Vector2(x + 268, 548), 32.0); text(Vector2(x + 140, 656), 22, A.L("%d of %d wins", "ชนะ %d จาก %d") % [Save.wins(k), Save.STEPS[q]], Color("e6d6b8"), 280)
func _into(id: String, c: CardFace) -> void: # a card is tucked into the book
	var no := Save.why_not(edit, id)
	if no: say(no, RED); A.sound("latch", 0.4, 0.8); return
	edit.cards[id] = int(edit.cards.get(id, 0)) + 1; _keep(); A.sound("card_slide", 0.9); var g := face(id, c.position + CardFace.SIZE * 0.5, 196); g.z_index = 30; var w := g.create_tween().set_parallel(); w.tween_property(g, "position", Vector2(195, 480) - CardFace.SIZE * 0.5, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); w.tween_property(g, "scale", Vector2.ONE * 0.12, 0.2); w.chain().tween_callback(func(): library(edit))
func _keep() -> void:
	for i in Save.s.deckList.size():
		if Save.s.deckList[i].id == edit.id: Save.s.deckList[i] = edit.duplicate(true); Save.s.deckList[i].erase("starter")
	Save.write()
func _bench() -> void:
	plate(Rect2(20, 84, 350, 806)); var n := Save.count(edit); picture(A.face(edit.classId), Rect2(40, 104, 72, 72)); var nm := LineEdit.new(); nm.text = str(edit.name); nm.max_length = 24; nm.position = Vector2(120, 104); nm.size = Vector2(234, 40); nm.add_theme_font_override("font", A.title); nm.add_theme_font_size_override("font_size", 21); nm.add_theme_color_override("font_color", A.GOLD); nm.add_theme_stylebox_override("normal", _line(EDGE)); nm.add_theme_stylebox_override("focus", _line(Color("ffc45e"))); box.add_child(nm); nm.text_changed.connect(func(t): edit["name"] = t if t.strip_edges() else name_of(edit.classId); _keep())
	text(Vector2(237, 160), 24, "%d / 30" % n, Color("8dff7a") if n == 30 else RED, 276)
	var sc := _scroll(Rect2(34, 188, 322, 608)); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 3); sc.add_child(v); var ids: Array = edit.cards.keys(); ids.sort_custom(func(a, b): return [int(A.data.cards[a].get("cost", 0)), str(A.data.cards[a].name)] < [int(A.data.cards[b].get("cost", 0)), str(A.data.cards[b].name)])
	for id in ids:
		var r := Control.new(); r.custom_minimum_size = Vector2(322, 40); r.mouse_filter = Control.MOUSE_FILTER_PASS; v.add_child(r); plate(Rect2(0, 0, 322, 40), SLATE, r); A.label(r, Vector2(22, 19), 22, str(int(A.data.cards[id].get("cost", 0))), Color("8fd0ff"), 40); var l := A.label(r, Vector2(164, 20), 21, str(A.data.cards[id].name).replace("&amp;", "&"), CardFace.GEMS.get(Save.rarity(id), Color.WHITE), 244); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; l.clip_text = true
		A.label(r, Vector2(300, 20), 22, "x%d" % edit.cards[id], A.GOLD, 40); touch(Rect2(0, 0, 322, 40), _out.bind(id), press.bind(id), r)
	btn(Rect2(32, 806, 104, 66), A.L("Delete", "ลบ"), func(): _ask(A.L("Delete this deck?", "ลบเด็คนี้?"), func(): Save.drop_deck(edit.id); library()), 24); btn(Rect2(141, 806, 106, 66), A.L("Fill up", "เติมให้"), func(): Save.fill(edit); _keep(); A.sound("card_riffle", 0.8); library(edit), 24).disabled = n >= 30; btn(Rect2(252, 806, 106, 66), A.L("Done", "เสร็จ"), func(): A.sound("seal_stamp", 0.8); library(), 22)
func _line(c: Color) -> StyleBoxFlat: var s := A.box(Color(0.03, 0.04, 0.08, 0.9), c, 2, 8); s.shadow_size = 0; s.set_content_margin_all(4); s.content_margin_left = 12; return s # a place to write in
func _out(id: String) -> void:
	edit.cards[id] -= 1
	if edit.cards[id] < 1: edit.cards.erase(id)
	_keep(); A.sound("card_brush", 0.7); library(edit)
func _ask(t: String, yes: Callable) -> void:
	var o := ColorRect.new(); o.color = Color(0, 0, 0, 0.6); o.position = Vector2(-2000, -1000); o.size = Vector2(5600, 2900); o.z_index = 60; box.add_child(o); var c := Control.new(); c.position = Vector2(2000, 1000); o.add_child(c); plate(Rect2(500, 320, 600, 240), INKY, c); text(Vector2(800, 390), 30, t, A.GOLD, 580, c); btn(Rect2(530, 460, 250, 74), A.L("Yes", "ใช่"), yes, 26, c); btn(Rect2(820, 460, 250, 74), A.L("No", "ไม่"), o.queue_free, 26, c)

# ---------- the oil press: one card, made out of lamp oil or pressed into it (in the save the oil is still called dust) ----------
func _has_gold(id: String) -> bool: var e = Save.s.collection.get(id); return e != null and int(e.golden) > 0
func press(id: String, gold = null) -> void:
	if gold == null: gold = _has_gold(id)
	await want(["ui/night_terrace"], [id]); Save.s.newCards.erase(id); room("ui/night_terrace", 0.72); picture("res://art/kit/oilpress.webp", Rect2(160, 300, 240, 336), box, false); var d: Dictionary = A.data.cards[id]; var n := Save.owned(id); head(A.L("The oil press", "เครื่องบีบน้ำมันตะเกียง"), func(): library(edit))
	btn(Rect2(690, 812, 220, 62), A.L("See it golden", "ดูแบบใบทอง") if not gold else A.L("See it plain", "ดูแบบธรรมดา"), func(): A.sound("card_slide", 0.7); press(id, not gold), 22)
	var c := face(id, Vector2(800, 440), 440, box, gold); c.modulate = Color.WHITE if n else Color(0.5, 0.5, 0.66); var e = Save.s.collection.get(id); var info := "%s · %s\n%s" % [name_of(str(d.get("cardClass", "neutral"))), {"common": A.L("Common", "ธรรมดา"), "rare": A.L("Rare", "หายาก"), "epic": A.L("Epic", "มหากาพย์"), "legend": A.L("Legendary", "ตำนาน")}[Save.rarity(id)], A.L("You own %d of %d", "มี %d จาก %d ใบ") % [n, Save.cap(id)]]
	var ws := CardFace.words_of(id)
	if ws.size(): var nt := CardFace.notes(ws, d, 440.0); box.add_child(nt); nt.position = Vector2(1100, 272)
	if e and e.golden: info += "\n" + A.L("%d golden", "ใบทอง %d ใบ") % e.golden
	plate(Rect2(1100, 130, 440, 130)); lines(Rect2(1114, 142, 412, 116), 24, info); plate(Rect2(60, 122, 440, 150)); lines(Rect2(84, 142, 392, 116), 21, A.L("Cards you no longer need give lamp oil, and oil makes new cards. Cards of the ready-made decks stay.", "การ์ดที่ไม่ใช้แลกเป็นน้ำมันตะเกียง แล้วใช้น้ำมันสร้างใบใหม่ การ์ดในเด็คสำเร็จรูปแลกไม่ได้"))
	if gold: # the golden one: the same press, more oil
		var gm := lead(btn(Rect2(1130, 640, 380, 110), A.L("MAKE IT GOLDEN  -%d", "ทำเป็นใบทอง  -%d") % Save.gold_price(id), _make.bind(id, c, true), 28)); gm.disabled = not Save.can_gild(id); var gy := A.L("Only a boss drops this card", "ใบนี้ได้จากบอสเท่านั้น") if d.get("overlordDrop") else A.L("All your copies are golden", "เป็นใบทองครบแล้ว") if Save.gilded(id) >= Save.cap(id) else A.L("Not enough oil", "น้ำมันไม่พอ") if gm.disabled else A.L("A plain copy is melted down for it", "ใบธรรมดา 1 ใบจะถูกหลอมรวมไปด้วย") if n >= Save.cap(id) else ""
		if gy: text(Vector2(1320, 774), 21, gy, Color("e8d8b8"), 420)
		return
	var g := btn(Rect2(90, 640, 380, 110), A.L("TURN INTO OIL  +%d", "แลกเป็นน้ำมัน  +%d") % (Save.worth(id) if n else 0), _grind.bind(id, c), 27); g.disabled = not Save.can_grind(id)
	var m := lead(btn(Rect2(1130, 640, 380, 110), A.L("MAKE THE CARD  -%d", "สร้างการ์ด  -%d") % Save.price(id), _make.bind(id, c), 28)); m.disabled = not Save.can_make(id)
	var why := A.L("Only a boss drops this card", "ใบนี้ได้จากบอสเท่านั้น") if d.get("overlordDrop") else A.L("You own all copies", "มีครบแล้ว") if n >= Save.cap(id) else A.L("Not enough oil", "น้ำมันไม่พอ") if m.disabled else ""
	if why: text(Vector2(1320, 774), 21, why, Color("e8d8b8"), 420)
	if n and g.disabled: text(Vector2(280, 774), 21, A.L("Belongs to a ready-made deck", "เป็นการ์ดของเด็คสำเร็จรูป"), Color("e8d8b8"), 420)
func _make(id: String, c: CardFace, gold := false) -> void: # drops of oil gather behind it, the light goes on, and the card stands there
	if not (Save.gild(id) if gold else Save.make(id)): return
	var g := A.sprite(Unit.soft(), Vector2(800, 440), Vector2(300, 460), box); box.move_child(g, c.get_index()); g.modulate = Color(1.0, 0.72, 0.28, 0.0); var s := c.scale; _drops(Vector2(280, 520), Vector2(800, 440), 14)
	var w := c.create_tween(); w.tween_property(g, "modulate:a", 0.9, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); w.parallel().tween_property(c, "modulate", Color(0.30, 0.26, 0.34), 0.30); w.tween_callback(func(): A.sound("burst_light", 0.9); A.sound("seal_stamp", 0.6); c.modulate = Color(2.3, 1.9, 1.2); c.scale = s * 1.06; _dots(Vector2(800, 450), Color("ffc45e"), 22, 480.0))
	w.tween_property(c, "modulate", Color.WHITE, 0.42); w.parallel().tween_property(c, "scale", s, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); w.parallel().tween_property(g, "scale", g.scale * 2.4, 0.42); w.parallel().tween_property(g, "modulate:a", 0.0, 0.42); w.tween_callback(func(): press(id, gold); (A.sound("fanfare_rare", 0.6) if gold else null))
func _drops(from: Vector2, to: Vector2, n: int) -> void: # oil on its way
	for i in n: var p := A.sprite(Unit.soft(), from, Vector2(26, 26), box); p.modulate = Color(1.0, 0.80, 0.30, 0.0); p.z_index = 8; var w := p.create_tween(); w.tween_interval(i * 0.02); w.tween_property(p, "modulate:a", 1.0, 0.05); w.tween_property(p, "position", to + Vector2(randf_range(-90, 90), randf_range(-150, 150)), 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); w.tween_callback(p.queue_free)
func _grind(id: String, c: CardFace) -> void: # the card goes soft and bright and runs into the press
	var g := Save.grind(id)
	if g == 0: return
	A.sound("crunch", 0.7); var w := c.create_tween(); w.tween_property(c, "modulate", Color(1.9, 1.45, 0.7), 0.16); w.tween_callback(func(): A.sound("glitter", 0.8); _drops(Vector2(800, 440), Vector2(280, 500), 18)); w.tween_property(c, "scale", c.scale * 0.1, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); w.parallel().tween_property(c, "modulate:a", 0.0, 0.24); w.tween_interval(0.40); w.tween_callback(func(): press(id); say("+%d %s" % [g, A.L("lamp oil", "น้ำมันตะเกียง")], Color("ffd879")))
func _dots(at: Vector2, c: Color, n: int, far: float) -> void:
	for i in n:
		var p := ColorRect.new(); p.color = c; p.size = Vector2.ONE * randf_range(5, 13); p.position = at + Vector2(randf_range(-150, 150), randf_range(-240, 240)); p.rotation = randf() * 3; p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.z_index = 8; box.add_child(p); var to := p.position + (p.position - at).normalized() * far * randf_range(0.3, 1.0); var w := p.create_tween().set_parallel(); w.tween_property(p, "position", to, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); w.tween_property(p, "modulate:a", 0.0, 0.6); w.chain().tween_callback(p.queue_free)

# ---------- the lantern market and the terrace: five cards lie folded in a sky lantern; it is lit, it rises, and five small lights come down the stair of the sky ----------
func _lantern(at: Vector2, h: float, lit := false, p: Node = box, glow := 0.5) -> Control: # at = the middle
	var c := Control.new(); c.position = at; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(c); var g := A.sprite(Unit.soft(), Vector2(0, h * 0.06), Vector2(h * 1.7, h * 1.7), c); g.name = "glow"; g.modulate = Color(1.0, 0.66, 0.28, glow if lit else 0.0)
	picture("res://art/ln/%s.webp" % ("lit" if lit else "shut"), Rect2(-h * 0.5, -h * 0.5, h, h), c, false).name = "paper"; return c
func _float(c: Control, far := 7.0, t := 1.5, late := 0.0) -> void: var y := c.position.y; var w := c.create_tween().set_loops(); w.tween_interval(0.01 + late); w.tween_property(c, "position:y", y - far, t).set_trans(Tween.TRANS_SINE); w.tween_property(c, "position:y", y, t).set_trans(Tween.TRANS_SINE)
func stall() -> void:
	await want(["ui/night_market"]); room("ui/night_market", 0.92); head(A.L("The lantern market", "ตลาดโคม"), main._menu); var cost: int = A.data.econ.pack
	for i in 2: # one hangs alone, five hang like steps
		var n: int = [1, 5][i]; var x := 420 + i * 420
		for j in n: var k := j - (n - 1) * 0.5; _float(_lantern(Vector2(x + k * 78, 500 - k * 34), 250 if n == 1 else 190), 6.0, 1.4 + j * 0.13, j * 0.1)
		var b := btn(Rect2(x - 150, 700, 300, 90), "%s · %d" % [A.L("%d lantern", "โคม %d ดวง") % n if n == 1 else A.L("%d lanterns", "โคม %d ดวง") % n, cost * n], _buy.bind(n), 26); b.disabled = Save.s.gold < cost * n
		text(Vector2(x, 814), 21, A.L("%d cards", "การ์ด %d ใบ") % (n * 5), Color("f3e6cd"), 300)
	var o := lead(btn(Rect2(1110, 690, 430, 116), A.L("LIGHT ONE (%d)", "จุดโคม (%d)") % Save.s.packs, parcel, 34)); o.disabled = Save.s.packs < 1
	plate(Rect2(1080, 100, 490, 210)); text(Vector2(1325, 136), 24, A.L("Today's errands", "ภารกิจวันนี้"))
	for i in Save.s.quests.size(): var q: Dictionary = Save.s.quests[i]; var l := text(Vector2(1325, 180 + i * 42), 22, "%s  %d/%d  +%d" % [Save.quest_name(q), q.prog, q.goal, q.reward], Color("8dff7a") if q.done else Color("f3e6cd"), 430); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
func _buy(n: int) -> void:
	for i in n: Save.buy_pack()
	A.sound("coin_ring", 1.0); stall()
func parcel() -> void:
	await want(["ui/night_terrace"]); room("ui/night_terrace", 0.95); head(A.L("The terrace", "ลานปล่อยโคม"), stall); var p := _lantern(Vector2(800, 430), 470); p.name = "parcel"; _float(p, 9.0, 1.6)
	text(Vector2(800, 740), 30, A.L("Tap the lantern to light it", "แตะเพื่อจุดโคม"), Color.WHITE); var t := {"b": null}; t.b = touch(Rect2(520, 150, 560, 640), func(): t.b.disabled = true; _cut(p))
func _cut(p: Control) -> void: # lit, a breath, and up
	var l := Save.open_pack()
	if l.is_empty(): stall(); return
	await want([], l.map(func(x): return x.id)); A.sound("glitter", 0.9); A.sound("el_fire", 0.45, 1.3)
	var q := p.duplicate() as Control; q.position = Vector2(800, 430); box.add_child(q); p.queue_free(); var old: TextureRect = q.get_node("paper"); var new := picture("res://art/ln/lit.webp", Rect2(-235, -235, 470, 470), q, false); new.modulate.a = 0.0; var g: Node2D = q.get_node("glow"); var w := q.create_tween()
	w.tween_property(new, "modulate:a", 1.0, 0.30); w.parallel().tween_property(old, "modulate:a", 0.0, 0.30).set_delay(0.10); w.parallel().tween_property(g, "modulate:a", 0.75, 0.34); w.tween_property(q, "scale", Vector2(1.05, 0.95), 0.10); w.tween_callback(func(): A.sound("harp_up", 0.7)); w.tween_property(q, "position:y", -420.0, 0.62).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); w.parallel().tween_property(q, "scale", Vector2(0.62, 0.70), 0.62); await w.finished
	if not is_instance_valid(q): return
	A.sound("burst_light", 0.7); room("ui/night_terrace", 0.95); head(A.L("Tap a light", "แตะแสงทีละดวง"), stall); var left := [5]; var open := {}
	for i in 5: # five small lanterns, each one step higher than the one before
		var x: Dictionary = l[i]; var at := step_at(i); var b := _lantern(Vector2(at.x, -160), 200, true, box, 0.55); b.name = "light%d" % i; var r := b.create_tween(); r.tween_interval(i * 0.09); r.tween_property(b, "position", at, 0.52).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT); r.tween_callback(_float.bind(b, 7.0, 1.3 + i * 0.1))
		if x.rarity != "common": var gl: Node2D = b.get_node("glow"); gl.modulate = Color(CardFace.GEMS[x.rarity], 0.95); gl.scale *= {"rare": 1.0, "epic": 1.15, "legend": 1.35}[x.rarity] # its light tells a little
		var tb := touch(Rect2(at - Vector2(130, 190), Vector2(260, 380)), _turn_card.bind(b, x, at, i, open, left)); tb.name = "turn%d" % i
func step_at(i: int) -> Vector2: return Vector2(230 + i * 285, 500 - i * 44)
func _turn_card(b: Control, x: Dictionary, at: Vector2, i: int, open: Dictionary, left: Array) -> void:
	if open.has(i): return
	open[i] = true; await _flip(b, x, at, i); left[0] -= 1
	if left[0] == 0: _done()
func _flip(b: Control, x: Dictionary, at: Vector2, i: int) -> void: # the light grows, and there is a card in it
	A.sound("card_slide", 0.9); var w := b.create_tween().set_parallel(); w.tween_property(b, "scale", Vector2(1.45, 1.45), 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); w.tween_property(b, "modulate", Color(2.2, 2.0, 1.6, 0.0), 0.16); var c := face(x.id, at, 250, box, bool(x.golden)); var s := c.scale; c.scale = s * 0.55; c.modulate = Color(2.6, 2.2, 1.6, 0.0); var col: Color = CardFace.GEMS[x.rarity]
	w = c.create_tween(); w.set_parallel(); w.tween_property(c, "modulate:a", 1.0, 0.08); w.tween_property(c, "scale", s, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); w.tween_property(c, "modulate", Color.WHITE, 0.30).set_delay(0.08); w.chain()
	if x.rarity != "common":
		c.glow.visible = true; var g: StyleBoxFlat = c.glow.get_theme_stylebox("panel"); g.shadow_color = Color(col, 0.9); g.shadow_size = {"rare": 20, "epic": 34, "legend": 48}[x.rarity]; A.sound({"rare": "sparkle", "epic": "harp_up", "legend": "fanfare_rare"}[x.rarity], 0.9)
		if x.rarity != "rare": _dots(at, col, 22, 260.0)
	var t := A.L("NEW", "ใหม่") if x.new else "+%d %s" % [x.dust, A.L("oil", "น้ำมัน")] if x.dust else ""
	if x.golden: t = A.L("GOLDEN ", "ใบทอง ") + t
	if t: text(at + Vector2(0, 222), 23, t, Color("8dff7a") if x.new else Color("ffd879"), 280)
	await get_tree().create_timer(0.24).timeout
	if is_instance_valid(b): b.queue_free()
func _done() -> void:
	btn(Rect2(290, 790, 320, 84), A.L("To the library", "ดูการ์ด"), func(): tab = ""; library(), 26); btn(Rect2(640, 790, 320, 84), A.L("Back to the market", "กลับตลาดโคม"), stall, 26); btn(Rect2(990, 790, 320, 84), A.L("Another (%d)", "จุดอีก (%d)") % Save.s.packs, parcel, 28).disabled = Save.s.packs < 1

# ---------- choosing a deck, then the enemy ----------
var goal := "" # "" = an ordinary duel, "climb" = the weekly climb, else the boss to practise against
func play(to := "") -> void:
	A.music(A.lobby)
	goal = to; var ks := Save.classes(); await want(["ui/night_landing"] + ks.map(func(k): return A.face(k))); room("ui/night_landing", 0.72); head(A.L("Choose your deck", "เลือกเด็ค"), main._menu if to == "" else stair); plate(Rect2(40, 90, 560, 790)); var sc := _scroll(Rect2(54, 104, 532, 762)); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 8); sc.add_child(v); var cur := Save.deck()
	for d in Save.s.deckList: tome(v, d, 526, (func(): Save.pick(d.id); play(goal)) if Save.usable(d.classId) else func(): Road.track(self, d.classId), d.id == cur.id)
	var room_left: int = Save.MAX_DECKS - Save.s.deckList.size()
	if room_left > 0: _slot(v, 526, true)
	for i in mini(room_left - 1, 3 - Save.s.deckList.size()): _slot(v, 526, false)
	Road.portrait(self, cur.classId, Rect2(647, 107, 216, 216)); touch(Rect2(640, 100, 230, 230), func(): Road.track(self, cur.classId)); lines(Rect2(890, 108, 510, 42), 30, cur.name, A.GOLD); var ok := Save.playable(cur); var goes := Save.next_step(cur.classId)
	lines(Rect2(890, 158, 510, 40), 23, A.L("On loan: win once to keep it", "ยืมลองอยู่: ชนะ 1 ครั้งได้เลย") if Save.lent(cur.classId) else A.L("Next, %s: %d of %d wins", "ต่อไป %s: ชนะ %d จาก %d") % [Road.stop_name(goes), Save.wins(cur.classId), Save.STEPS[goes]] if goes else A.L("Golden Hero", "ฮีโร่ทองแล้ว"), Color("e6d6b8")); btn(Rect2(640, 12, 250, 58), A.L("Heroes", "ฮีโร่ทั้งหมด"), func(): Road.heroes(self), 23)
	var may := Save.reached(cur.classId, "build"); btn(Rect2(890, 236, 260, 70), A.L("Change cards", "แก้การ์ด"), func(): leaf = 0; library(cur.duplicate(true)), 24).disabled = not may
	if not may: Road.lock(box, Vector2(1140, 244), 30.0)
	picture(Save.back_pic(Save.back()), Rect2(1420, 100, 150, 200), box, false); touch(Rect2(1400, 90, 180, 220), backs); btn(Rect2(1170, 236, 230, 70), A.L("Card back", "หลังการ์ด"), backs, 24)
	if to == "":
		plate(Rect2(632, 346, 962, 380)); text(Vector2(1110, 376), 27, A.L("Who stands on the other side?", "เจอกับใครดี?"), A.GOLD, 800)
		for i in 15: # the first one: anybody
			var k: String = "" if i == 0 else ks[i - 1]; var r := Rect2(650 + (i % 8) * 116, 412 + (i / 8) * 150, 108, 140); var on: bool = k == main.foe or (k == "" and not main.foe in ks); plate(r, LAMP if on else INKY)
			if k: picture(A.face(k), Rect2(r.position + Vector2(6, 6), Vector2(96, 96))).modulate = Color.WHITE if Save.usable(k) else Color(0.85, 0.80, 0.86) if Save.may_meet(k) else Color(0.32, 0.30, 0.40)
			if k and not Save.usable(k): Road.lock(box, r.position + Vector2(86, 22), 24.0)
			if k == "": text(r.position + Vector2(54, 54), 60, "?", A.GOLD, 90)
			var nm := name_of(k) if k else A.L("Anybody", "สุ่ม"); var two := " " in nm; var nl := text(r.position + Vector2(54, 121), 16 if two else 18, nm.replace(" ", "\n"), Color.WHITE, 108); nl.add_theme_constant_override("line_spacing", -7)
			while A.title.get_string_size(nm, 0, -1, nl.get_theme_font_size("font_size")).x > 102.0 and not two: nl.add_theme_font_size_override("font_size", nl.get_theme_font_size("font_size") - 1)
			touch(r, func(): (_pick_foe(k) if k == "" or Save.may_meet(k) else say(A.L("Shut until you have %d Heroes", "ตัวนี้รออยู่จนกว่าคุณมีฮีโร่ครบ %d ตัว") % Save.LATE_AT, RED)))
		if Save.beginner(): text(Vector2(900, 790), 22, A.L("Win once with this deck and it is yours", "ใช้เด็คนี้ชนะ 1 ครั้ง แล้วเป็นของคุณ") if Save.lent(cur.classId) else A.L("Beat a locked Hero to borrow that deck", "ชนะฮีโร่ที่มีแม่กุญแจ แล้วยืมเด็คมาลองได้"), Color("ffe9b0"), 520)
	else: var b: String = Save.next_floor() if to == "climb" else to; await A.want([A.face(b)]); picture(A.face(b), Rect2(960, 390, 300, 300)); text(Vector2(1110, 366), 28, "%s · %s" % [A.data.heroes[b].etFloorLabel, A.data.heroes[b].name], A.GOLD, 800)
	lead(btn(Rect2(1180, 752, 390, 120), A.L("TO THE STAIR", "เริ่มเล่น") if to != "climb" or Save.climb().state == "active" else A.L("START CLIMBING", "เริ่มไต่บันได"), _sit, 34)).disabled = not ok
	if not ok: text(Vector2(860, 812), 24, A.L("This deck is not complete", "เด็คนี้ยังไม่ครบ"), RED, 560)
# ---------- the training hall: one small table for every word (lesson.gd) ----------
const GROUPS := [["attack", "Attack", "โจมตี"], ["guard", "Guard", "ป้องกัน"], ["magic", "Magic", "เวทและสถานะ"], ["cards", "Cards", "การ์ดพิเศษ"], ["jobs", "Jobs", "แต้มประจำอาชีพ"]]
var group := "attack"
func _pick_foe(k: String) -> void: A.sound("tap", 0.55); main.foe = k; play(goal)
const FACE := {"taunt": "sw_loud_insult", "contract": "clk_archivist_of_what_ifs", "souls": "cnd_first_violin"} # their own lesson card already stands for another word
func sample(l: Dictionary) -> String: # the card that stands for the word: one that has it
	if FACE.has(l.k): return FACE[l.k]
	var ids: Array = []
	for r in [l.get("hand", []), l.get("board", []).map(func(c): return c[0]), l.get("foes", []).map(func(c): return c[0])]: ids.append_array(r)
	for id in ids:
		if l.k in A.data.thai.kws.get(id, []): return id
	return ids[0]
func hall(g := "") -> void:
	if g: group = g
	var ls: Array = A.data.lessons; var mine: Array = ls.filter(func(l): return l.g == group); await want(["ui/night_yard"] + mine.map(func(l): return A.art_of(_def(sample(l))))); room("ui/night_yard", 0.6)
	var got: int = ls.filter(func(l): return A.learnt.has(l.k)).size(); head(A.L("Training hall  %d/%d", "ห้องฝึก  %d/%d") % [got, ls.size()], main._menu); btn(Rect2(640, 12, 420, 62), A.L("Chapter 1: the lantern", "บทที่ 1: คืนที่โคมดับ"), func(): Tale.intro(self), 24)
	for i in GROUPS.size():
		var q: Array = GROUPS[i]; var of: Array = ls.filter(func(l): return l.g == q[0]); var b := btn(Rect2(40 + i * 306, 92, 296, 66), "%s  %d/%d" % [A.L(q[1], q[2]), of.filter(func(l): return A.learnt.has(l.k)).size(), of.size()], func(): A.sound("card_slide", 0.6); hall(q[0]), 24)
		if q[0] == group: lead(b)
	var cols := 5 if mine.size() <= 10 else 6; var w := 1516.0 / cols - 14.0 + 14.0 / cols; var h := 306.0; var rows := ceili(mine.size() / float(cols)); var y0 := 176.0 + (2 - rows) * 160.0
	for i in mine.size():
		var l: Dictionary = mine[i]; var in_row: int = cols if i / cols < rows - 1 else mine.size() - (rows - 1) * cols; var x := 800.0 - (in_row * (w + 14.0) - 14.0) * 0.5 + (i % cols) * (w + 14.0); var r := Rect2(x, y0 + (i / cols) * (h + 14.0), w, h); var ok: bool = A.learnt.has(l.k)
		plate(r, Color(0.06, 0.08, 0.13, 0.94)).get_theme_stylebox("panel").border_color = Color("8dff7a") if ok else EDGE; var tp := picture(A.art_of(_def(sample(l))), Rect2(r.position + Vector2(8, 8), Vector2(w - 16, h - 66))); heads(tp); var tm := ShaderMaterial.new(); tm.shader = load("res://shaders/cardart.gdshader"); tm.set_shader_parameter("box", tp.size); tm.set_shader_parameter("day", A.day(_def(sample(l)))); tp.material = tm # the same night as on the cards
		text(Vector2(r.get_center().x, r.end.y - 30), 27, Lesson.title(l.k), Color("fff6de"), w - 20)
		if ok: picture("res://art/kit/ic_lamp.webp", Rect2(r.end.x - 62, r.position.y + 10, 52, 52), box, false)
		touch(r, func(): main.lesson(l.k))
	var first: Array = ls.filter(func(l): return not A.learnt.has(l.k))
	if first.size(): lead(btn(Rect2(620, 822, 360, 68), A.L("Go on: %s", "เรียนต่อ: %s") % Lesson.title(first[0].k), func(): main.lesson(first[0].k), 26))
func _def(id: String) -> Dictionary: return A.data.cards[id] if A.data.cards.has(id) else A.data.heroes[id.trim_prefix("job_")] if A.data.heroes.has(id.trim_prefix("job_")) else {}
func backs() -> void:
	await want(["ui/night_landing"]); room("ui/night_landing", 0.72); head(A.L("Card back", "หลังการ์ด"), func(): (main._menu if goal == "menu" else play.bind(goal)).call())
	for i in Save.BACKS.size():
		var k: String = Save.BACKS[i]; var ok := Save.back_open(k); var r := Rect2(180 + (i % 4) * 320 + (160 if i > 3 else 0), 90 + (i / 4) * 396, 262, 350); var p := picture(Save.back_pic(k), r, box, false); p.modulate = Color.WHITE if ok else Color(0.32, 0.32, 0.4)
		if k == Save.back(): p.scale = Vector2.ONE * 1.04; p.position -= r.size * 0.02; text(Vector2(r.get_center().x, r.end.y + 12), 23, A.L("In use", "ใช้อยู่"), Color("8dff7a"), 260)
		if not ok: picture("res://art/kit/ic_lock.webp", Rect2(r.get_center() - Vector2(45, 80), Vector2(90, 90)), box, false); text(r.get_center() + Vector2(0, 50), 21, A.wrap(Save.back_how(k), 240, 21), A.GOLD, 256)
		else: touch(r, func(): A.sound("card_slide", 0.8); Save.s["back"] = k; Save.write(); backs())
func _sit() -> void:
	var d := Save.deck(); var foe: String = main.foe
	if goal == "climb":
		if Save.climb().state == "ready": Save.start_climb(d)
		foe = Save.climb().boss
	elif goal: foe = goal
	elif not foe in Save.classes() or not Save.may_meet(foe): foe = Save.classes().filter(func(k): return Save.may_meet(k)).pick_random()
	main.duel(d, foe, goal)

# ---------- the Long Stair ----------
var floor_ := ""
func stair() -> void:
	A.music(A.lobby)
	var o := Save.floors(); var c := Save.climb(); var done: Dictionary = Save.s.etCleared
	if floor_ == "": floor_ = Save.next_floor()
	await want(["ui/night_tower"] + o.map(func(k): return A.face(k))); room("ui/night_tower", 0.75); head(A.L("The Long Stair", "บันไดไร้สิ้นสุด"), main._menu)
	var sc := _scroll(Rect2(60, 84, 770, 806)); var v := Control.new(); v.custom_minimum_size = Vector2(740, o.size() * 112 + 40); v.mouse_filter = Control.MOUSE_FILTER_PASS; sc.add_child(v)
	for i in o.size(): # from the bottom up, left and right in turn, like steps
		var k: String = o[i]; var h: Dictionary = A.data.heroes[k]; var y: float = v.custom_minimum_size.y - 130 - i * 112; var x := 0.0 if i % 2 == 0 else 270.0; var on := k == floor_; var far: bool = not (done.has(k) or on or i == 0 or done.has(o[i - 1])); var n := plate(Rect2(x, y, 484, 104), INKY, v); n.add_theme_stylebox_override("panel", A.wood(104, on)); n.modulate = Color(0.6, 0.6, 0.7) if far else Color.WHITE
		picture(A.face(k), Rect2(22, 18, 68, 68), n).show_behind_parent = false; picture("res://art/kit/%s.webp" % ("ic_lamp" if done.has(k) else "ic_dark"), Rect2(406, 20, 62, 62), n, false); var l := A.label(n, Vector2(250, 40), 23, str(h.name).trim_prefix("Overlord "), A.GOLD, 300); l.clip_text = true; A.label(n, Vector2(250, 75), 21, str(h.etFloorLabel) + (A.L("  cleared", "  ผ่านแล้ว") if done.has(k) else ""), Color("8dff7a") if done.has(k) else Color("d9b878"), 300); touch(Rect2(x, y, 484, 104), func(): A.sound("knock", 0.6); floor_ = k; stair(), Callable(), v)
	await get_tree().process_frame; sc.scroll_vertical = int(v.custom_minimum_size.y - 130 - o.find(floor_) * 112 - 350); var h: Dictionary = A.data.heroes[floor_]; plate(Rect2(860, 90, 700, 560)); picture(A.face(floor_), Rect2(880, 110, 250, 250)); lines(Rect2(1150, 116, 396, 250), 27, "%s\n%s\n%s" % [str(h.name).trim_prefix("Overlord "), h.etFloorLabel, A.L("Health %d", "เลือด %d") % h.get("bossHp", 30) + (A.L(" · Armor %d", " · เกราะ %d") % h.bossArmor if h.get("bossArmor") else "")], A.GOLD)
	lines(Rect2(884, 380, 652, 130), 24, A.L("At half Health: ", "เมื่อเลือดเหลือครึ่ง: ") + "%s. %s" % [h.get("p2Name", ""), A.L(str(h.get("p2Desc", "")), str(h.get("p2DescTH", "")))]); lines(Rect2(884, 524, 652, 120), 23, {"active": A.L("Your climb goes on. Gold for every floor, until you lose.", "กำลังไต่อยู่ ได้ทองทุกชั้น จนกว่าจะแพ้"), "ready": A.L("One climb a week: floor after floor until you lose. Gold for every floor.", "ไต่ได้สัปดาห์ละครั้ง ขึ้นทีละชั้นจนกว่าจะแพ้ ได้ทองทุกชั้น"), "rest": A.L("The stair opens again in %s. Until then you can practice.", "บันไดเปิดอีกครั้งใน %s ระหว่างนี้ซ้อมได้") % left_(int(c.get("left", 0)))}[c.state], Color("ffe2a0"))
	btn(Rect2(860, 676, 330, 110), A.L("PRACTICE", "ซ้อมกับตัวนี้"), func(): play(floor_), 28); lead(btn(Rect2(1210, 676, 350, 110), A.L("CLIMB ON", "ไต่ต่อ") if c.state == "active" else A.L("CLIMB", "ไต่บันได"), func(): play("climb"), 34)).disabled = c.state == "rest"
	text(Vector2(1210, 830), 22, A.L("Cleared %d of %d", "ผ่านแล้ว %d จาก %d ชั้น") % [o.filter(func(k): return done.has(k)).size(), o.size()], A.GOLD, 600)
func left_(ms: int) -> String: var m := ceili(ms / 60000.0); return A.L("%dd %dh", "%d วัน %d ชม.") % [m / 1440, m % 1440 / 60] if m >= 1440 else A.L("%dh %dm", "%d ชม. %d นาที") % [m / 60, m % 60]

# ---------- the landing after a match ----------
func landing(won: int, r: Dictionary) -> void: # won: 0 = my side
	for q in r.get("open", []):
		if q[0] == "hero": await Road.yours(self, q[1])
	if won == 0: await Tale.light(self, main.foe)
	var k := "ui/night_dawn" if won == 0 else "ui/night_out"; await want([k] + r.get("open", []).map(func(q): return A.face(q[1])), [r.card] if r.get("card") else []); room(k, 0.95); var t := text(Vector2(800, 190), 92, A.L("VICTORY", "ชนะ!") if won == 0 else A.L("DEFEAT", "แพ้") if won == 1 else A.L("DRAW", "เสมอ"), A.GOLD if won == 0 else Color("c8d4ee"), 1100); t.scale = Vector2.ONE * 1.5; t.modulate.a = 0.0; var w := t.create_tween().set_parallel(); w.tween_property(t, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); w.tween_property(t, "modulate:a", 1.0, 0.2); A.sound("gate", 0.0 if won == 0 else 0.7)
	var y := 330.0
	for q in r.get("items", []): var rw := Panel.new(); rw.add_theme_stylebox_override("panel", A.pill()); rw.position = Vector2(490, y - 32); rw.size = Vector2(620, 62); rw.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(rw); text(Vector2(800, y), 28, "%s   +%d %s" % [q[0], q[1], A.L("gold", "ทอง")], Color("ffd35a"), 600); y += 72
	if won == 0 and r.get("items", []).is_empty(): _lamps(Vector2(800, y + 4), int(Save.s.winsTowardBonus), 3, 88.0); text(Vector2(800, y + 76), 27, A.L("Every third win brings gold", "ชนะครบทุก 3 ครั้งได้ทอง"), Color("f3e6cd"), 900); y += 142.0
	if won == 1: Gate.stone(box, Rect2(330, y - 40, 940, 168)); lines(Rect2(400, y - 18, 800, 124), 31, hint(), Color("fff0d0")).vertical_alignment = VERTICAL_ALIGNMENT_CENTER; y += 170.0
	for q in r.get("tasks", []): var tw := Panel.new(); tw.add_theme_stylebox_override("panel", A.pill()); tw.position = Vector2(490, y - 32); tw.size = Vector2(620, 62); tw.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(tw); text(Vector2(800, y), 25, "%s   +%s" % [q.name, "%d %s" % [q.packs, A.L("lantern" if q.packs == 1 else "lanterns", "โคม")] if q.packs else "%d %s" % [q.gold, A.L("gold", "ทอง")]], Color("8dff7a"), 600); y += 72
	Road.opened(self, r)
	if r.get("card"): face(r.card, Vector2(1360, 420), 300); text(Vector2(1360, 690), 24, A.L("The boss left this behind!", "บอสทิ้งการ์ดนี้ไว้!"), Color("8dff7a"))
	y = clampf(y + 20.0, 560.0, 740.0); btn(Rect2(470, y + 8, 300, 108), A.L("Menu", "เมนู"), main._menu, 31); back_ = main._menu
	var loan: Array = r.get("open", []).filter(func(q): return q[0] == "lend")
	if goal == "" and not loan and r.get("open", []).any(func(q): return q[0] == "hero") and Road.rival(): main.foe = Road.rival() # the next one worth beating is already waiting
	var next: bool = won == 0 and goal == "climb" and Save.climb().state == "active"; lead(btn(Rect2(790, y, 370, 124), A.L("TRY THE DECK", "ลองเด็คนี้เลย") if loan and not goal else A.L("NEXT FLOOR", "ชั้นต่อไป") if next else A.L("THE STAIR", "กลับบันได") if goal else A.L("NEXT: ", "ต่อไป: ") + name_of(main.foe) if r.get("open", []).any(func(q): return q[0] == "hero") else A.L("AGAIN", "เล่นอีก"), (func(): Road.trial(self, loan[0][1])) if loan and not goal else _onward.bind(next), 34 if loan and not goal else 38))
func _lamps(at: Vector2, n: int, of: int, z := 70.0) -> void: # wins are lamps
	for i in of: picture("res://art/kit/%s.webp" % ("ic_lamp" if i < n else "ic_dark"), Rect2(at + Vector2((i - of * 0.5) * (z + 8.0) + 4.0, -z * 0.5), Vector2(z, z)), box, false)
func _onward(next: bool) -> void:
	floor_ = ""
	if next: play("climb")
	elif goal: stair()
	else: _sit()
func hint() -> String: # one thing that can be done better, from what this class does
	var f: String = main.foe; var h: Dictionary = A.data.heroes.get(f, {})
	if h.get("boss"): return A.L("At half Health this boss: ", "เมื่อเลือดเหลือครึ่ง บอสตัวนี้: ") + A.L(str(h.get("p2Desc", "")), str(h.get("p2DescTH", "")))
	return [A.L("Attack minions with what you can afford to lose, the Hero with the rest.", "ใช้ตัวที่เสียได้ตีมินเนี่ยน ที่เหลือตีฮีโร่"), A.L("Unused mana is lost at the end of the turn.", "มานาที่ไม่ใช้จะหายไปตอนจบเทิร์น"), A.L("Hold a card or a minion to read what it does.", "กดค้างที่การ์ดหรือมินเนี่ยนเพื่ออ่านว่าทำอะไร")].pick_random()

# ---------- the save as a code (the web game reads the same one) ----------
# Who made what is not ours. The voices ask for it (CC BY 4.0: name, licence, what was changed), the engine and the fonts too. Keep in step with CREDITS.md.
const CREDITS := [["Voices", "เสียงคน", "Super Dialogue Audio Pack v1, Dillon Becker (dillonbecker.com)", "With Alex Brodie, Ian Lampert, Sean Lenhart, Karen Cenon, Meghan Christian", "CC BY 4.0. Shortened, evened out, pitch changed", "https://creativecommons.org/licenses/by/4.0/"],
	["Thai voices", "เสียงพากย์ไทย", "Made with ElevenLabs (elevenlabs.io)", "", "Free plan: non-commercial use", "https://elevenlabs.io/terms-of-use"],
	["Sounds", "เสียงประกอบ", "Card Game Sound Pack, Olex Mazur (c) 2019", "Essentials Series, Nox Sound (CC0)", "Free for commercial use. Cut, mixed and evened out", "https://creativecommons.org/publicdomain/zero/1.0/"],
	["Engine", "เอนจิน", "Godot Engine, by Juan Linietsky, Ariel Manzur and contributors", "", "MIT License", "https://godotengine.org/license/"],
	["Fonts", "ฟอนต์", "Bitter, by The Bitter Project Authors", "Loma, by NECTEC and TLWG", "SIL Open Font License 1.1 / GNU GPL", "https://openfontlicense.org"]]
func credits() -> void:
	room("ui/scene_hub", 0.32); head(A.L("Credits", "เครดิต"), main._menu); var y := 104.0
	for q in CREDITS:
		text(Vector2(430, y + 20), 32, A.L(q[0], q[1]), A.GOLD, 400).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; var n := 0
		for i in [2, 3, 4]:
			if q[i] != "": lines(Rect2(230, y + 40 + n * 32, 900, 32), 22, q[i], Color("f3e6cd") if i < 4 else Color("cfc3ad")).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; n += 1
		btn(Rect2(1170, y + 40, 200, 62), A.L("Licence", "สัญญาอนุญาต"), func(): OS.shell_open(q[5]), 22); y += 50 + n * 32 + 16
func codes() -> void:
	room("ui/scene_hub", 0.4); head(A.L("Save code", "โค้ดเซฟ"), main._menu); lines(Rect2(300, 130, 1000, 80), 24, A.L("Copy this code to take your cards to another device, or paste a code here.", "คัดลอกโค้ดนี้ไปใช้อีกเครื่อง หรือวางโค้ดที่นี่")); var t := TextEdit.new(); t.text = Save.code(); t.position = Vector2(300, 230); t.size = Vector2(1000, 330); t.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY; box.add_child(t)
	btn(Rect2(300, 590, 320, 90), A.L("Copy", "คัดลอก"), func(): DisplayServer.clipboard_set(Save.code()); say(A.L("Copied", "คัดลอกแล้ว")), 28); btn(Rect2(640, 590, 320, 90), A.L("Clear", "ล้างช่อง"), func(): t.text = ""; t.grab_focus(), 28)
	btn(Rect2(980, 590, 320, 90), A.L("Use this code", "ใช้โค้ดนี้"), func(): _ask(A.L("Replace your save?", "แทนที่เซฟเดิม?"), _take.bind(t)), 28)
func _take(t: TextEdit) -> void:
	if Save.take_code(t.text): main._menu()
	else: codes(); say(A.L("This is not a save code", "ไม่ใช่โค้ดเซฟ"), RED)
