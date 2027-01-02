extends Node
# Menu -> loading -> match -> menu. Workshop: -- --me=archer --foe=ninja --board=aldermere --auto --seed=5 --shot=6,12 --out=/dir
var layer: CanvasLayer; var ui: Control; var m: Match; var me := "swordsman"; var foe := "magician"; var arg := {}; var over := false; var table := ""
func _ready() -> void:
	layer = CanvasLayer.new(); layer.layer = 8; add_child(layer); pages = Pages.new(); pages.main = self; add_child(pages)
	for a in OS.get_cmdline_user_args(): var q := a.trim_prefix("--").split("="); arg[q[0]] = q[1] if q.size() > 1 else "1"
	me = arg.get("me", me); foe = arg.get("foe", foe)
	if arg.has("mouse") or arg.has("touch") or arg.has("open"): Match.fixed = true; Match.desk = arg.has("mouse")
	Match.know()
	if arg.has("shot"): _shots()
	if arg.has("th"): A.th = true; A.say_th = true
	if arg.has("nosong"): A.loud("Music", 0.0)
	if arg.has("lines"): var y16: Node = load("res://test/lines.gd").new(); y16.main = self; add_child(y16); return
	if arg.has("entry"): var y17: Node = load("res://test/entry.gd").new(); y17.main = self; add_child(y17); return
	if arg.has("voice"): var y15: Node = load("res://test/voice.gd").new(); y15.main = self; add_child(y15); return
	if arg.has("points"): var y19: Node = load("res://test/points.gd").new(); y19.main = self; add_child(y19); return
	if arg.has("ways"): var y18: Node = load("res://test/ways.gd").new(); y18.main = self; add_child(y18); return
	if arg.has("drag"): var y14: Node = load("res://test/drag.gd").new(); y14.main = self; add_child(y14); return
	if arg.has("depth"): var yd: Node = load("res://test/depth.gd").new(); yd.main = self; add_child(yd); return
	if arg.has("promo"): var y13: Node = load("res://test/promo.gd").new(); y13.main = self; add_child(y13); return
	if arg.has("peek"): # reads a minion (--peek=m) or the first card in the hand (--peek=h), for a picture
		get_tree().create_timer(float(arg.get("after", "5"))).timeout.connect(func():
			if arg.peek == "m": m._peek({"kind": "minion", "uid": m.units.keys()[0]})
			else: m.open_ = true; m.src = {"read": m.g.players[0].hand[int(arg.get("i", "0"))].uid}; m._fan())
	if arg.has("small"): var z: Node = load("res://test/legible.gd").new(); z.main = self; add_child(z)
	if arg.has("ronin") or arg.has("bake_ronin"): var v: Node = load("res://test/ronin.gd").new(); v.main = self; add_child(v); return
	if arg.has("gold"): var y6: Node = load("res://test/gold.gd").new(); y6.main = self; add_child(y6); return
	if arg.has("wind"): var y5: Node = load("res://test/wind.gd").new(); y5.main = self; add_child(y5); return
	if arg.has("mood"): var y4: Node = load("res://test/mood.gd").new(); y4.main = self; add_child(y4); return
	if arg.has("parry"): var y12: Node = load("res://test/parry.gd").new(); y12.main = self; add_child(y12); return
	if arg.has("show"): var y11: Node = load("res://test/show.gd").new(); y11.main = self; add_child(y11); return
	if arg.has("clip_shot"): var y13c: Node = load("res://test/clip.gd").new(); y13c.main = self; add_child(y13c); return
	if arg.has("events"): var y12: Node = load("res://test/events.gd").new(); y12.main = self; add_child(y12); return
	if arg.has("fx"): var y10: Node = load("res://test/fx.gd").new(); y10.main = self; add_child(y10); return
	if arg.has("fall"): var y14: Node = load("res://test/fall.gd").new(); y14.main = self; add_child(y14); return
	if arg.has("slash"): var y9: Node = load("res://test/slash.gd").new(); y9.main = self; add_child(y9); return
	if arg.has("feel"): var y8: Node = load("res://test/feel.gd").new(); y8.main = self; add_child(y8); return
	if arg.has("gate"): var y7: Node = load("res://test/gate.gd").new(); y7.main = self; add_child(y7); return
	if arg.has("hud"): var y5: Node = load("res://test/hud.gd").new(); y5.main = self; add_child(y5); return
	if arg.has("hero"): var y4: Node = load("res://test/hero.gd").new(); y4.main = self; add_child(y4); return
	if arg.has("signs"): var y3: Node = load("res://test/signs.gd").new(); y3.main = self; add_child(y3); return
	if arg.has("tale"): var y3: Node = load("res://test/tale.gd").new(); y3.main = self; add_child(y3); return
	if arg.has("keep"): var y4: Node = load("res://test/keep.gd").new(); y4.main = self; add_child(y4); return
	if arg.has("lessons"): var y2: Node = load("res://test/lessons.gd").new(); y2.main = self; add_child(y2); return
	if arg.has("elements"): var y1: Node = load("res://test/elements.gd").new(); y1.main = self; add_child(y1); return
	if arg.has("economy"):
		var e: Node = load("res://test/economy.gd").new(); e.main = self; add_child(e); return
	if arg.has("cast"):
		var q: Node = load("res://test/cast.gd").new(); q.main = self; add_child(q); return
	if arg.has("blows"):
		var q2: Node = load("res://test/blows.gd").new(); q2.main = self; add_child(q2); return
	if arg.has("cards"):
		var q3: Node = load("res://test/cards.gd").new(); q3.main = self; add_child(q3); return
	if arg.has("wall"): var cw: Node = load("res://test/wall.gd").new(); cw.main = self; add_child(cw); return
	if arg.has("look"):
		var k: Node = load("res://test/look.gd").new(); k.main = self; add_child(k); return
	if arg.has("hands") or arg.has("soak"):
		var t: Node = load("res://test/player.gd").new(); t.main = self; add_child(t); return
	table = arg.get("table", "")
	if table != "": _go(); return
	if arg.has("me") or arg.has("auto"): _go()
	elif arg.has("remote"): var y: Node = load("res://test/remote.gd").new(); y.main = self; add_child(y)
	elif arg.has("moves"): _moves()
	elif arg.has("tiles"): var w: Node = load("res://test/tiles.gd").new(); w.main = self; add_child(w)
	elif arg.has("rooms"): var w: Node = load("res://test/rooms.gd").new(); w.main = self; add_child(w)
	else: Title.open(self)
func _clear() -> void:
	if ui:
		ui.queue_free()
		ui = null
func _page(p: String) -> Control:
	_clear(); ui = Control.new(); ui.set_anchors_preset(Control.PRESET_FULL_RECT); layer.add_child(ui); var t := TextureRect.new(); t.texture = A.pic(p); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; t.set_anchors_preset(Control.PRESET_FULL_RECT); t.modulate = Color(0.42, 0.4, 0.5); ui.add_child(t); return ui
func _heroes() -> Array: return A.data.heroes.keys().filter(func(k): return A.data.heroes[k].get("selectable"))
var logo: Control; var pages: Pages; var purpose := "" # purpose: what the match is for (Pages.goal)
# The painting is the menu (the owner and a friend, 1 Jan 2027: "like a Y8 game"; eleven wooden boards stood in front of it). One way to play is big and lies under the right thumb, the rest is a quiet shelf, what is set once sits behind the wheel.
func _spot(b: Control, n: String, r: Rect2, f: Callable) -> Button: # a place on the painting that can be pressed: no board, it grows a little under the finger
	var k := A.button(b, "", r.size, f); k.name = n; k.position = r.position; k.pivot_offset = r.size * 0.5
	for z in ["normal", "hover", "pressed", "disabled", "focus"]: k.add_theme_stylebox_override(z, StyleBoxEmpty.new())
	for z in [[k.mouse_entered, 1.06], [k.mouse_exited, 1.0], [k.button_down, 0.95], [k.button_up, 1.0]]: z[0].connect(func(): k.create_tween().tween_property(k, "scale", Vector2.ONE * z[1], 0.10))
	return k
func _menu() -> void:
	trying = false; var d := Save.deck(); await pages.want(["ui/scene_hub", "ui/night_tower"]); var b: Control = pages.room("ui/scene_hub", 0.98); pages.home = true; A.music(A.lobby)
	for q in [[Rect2(-700, -200, 3000, 350), 0.66, 0.0], [Rect2(-700, 640, 3000, 460), 0.0, 1.0]]:
		var gt := GradientTexture2D.new(); gt.gradient = Gradient.new(); gt.fill_from = Vector2.ZERO; gt.fill_to = Vector2(0, 1); gt.gradient.set_color(0, Color(0.03, 0.02, 0.07, q[1])); gt.gradient.set_color(1, Color(0.03, 0.02, 0.07, q[2]))
		var t := TextureRect.new(); t.texture = gt; t.stretch_mode = TextureRect.STRETCH_SCALE; t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.position = q[0].position; t.size = q[0].size; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(t)
	logo = Title.living(b, HOME)
	var own := Control.new(); own.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(own); var x := 1478.0 # what I own: no boxes, only the thing and its number
	for q in [["shut", int(Save.s.packs)], ["oil", int(Save.s.dust)], ["coin", int(Save.s.gold)]]:
		var w: float = A.title.get_string_size(str(q[1]), 0, -1, 27).x; pages.text(Vector2(x - w * 0.5, 44), 27, str(q[1]), Color("f6e7c6"), 160, own); pages.picture("res://art/kit/ic_%s.webp" % q[0], Rect2(x - w - 66, 13, 60, 60), own, false); x -= w + 92
	var wheel := _spot(b, "wheel", Rect2(1500, 0, 92, 88), _wheel); pages.picture("res://art/kit/ic_wheel.webp", Rect2(14, 10, 66, 66), wheel, false)
	var i := 0
	for q in [["book", A.L("Cards, decks", "การ์ดและเด็ค"), "", func(): pages.tab = ""; pages.library()], ["shut", A.L("Lanterns", "โคมการ์ด"), str(int(Save.s.packs)) if Save.s.packs > 0 else "", pages.stall], ["dummy", A.L("Training", "ห้องฝึก"), "%d/%d" % [A.data.lessons.filter(func(l): return A.learnt.has(l.k)).size(), A.data.lessons.size()], func(): pages.hall()], ["comet", A.L("Big moves", "ลองท่าใหญ่"), "", _moves], ["cards", A.L("Card back", "หลังการ์ด"), "", func(): pages.goal = "menu"; pages.backs()]]:
		var k := _spot(b, "shelf_" + q[0], Rect2(36 + i * 172, 738, 168, 156), q[3]); var sh := A.sprite(Unit.soft(), Vector2(84, 104), Vector2(130, 34), k); sh.modulate = Color(0, 0, 0, 0.7); pages.picture("res://art/kit/ic_%s.webp" % q[0], Rect2(36, 8, 96, 96), k, false); pages.text(Vector2(84, 126), 24, q[1], Color("f3e3c0"), 168, k)
		if q[2] != "": var w: float = maxf(34.0, A.title.get_string_size(q[2], 0, -1, 21).x + 20.0); pages.plate(Rect2(106, 6, w, 34), INK, k).add_theme_stylebox_override("panel", A.box(Color("9a5a12") if q[0] == "shut" else Color("1c2638"), Color("c98a52"), 2, 17)); pages.text(Vector2(106 + w * 0.5, 23), 21, q[2], Color.WHITE, 90, k)
		i += 1
	var up := _spot(b, "stair", Rect2(1157, 557, 406, 138), func(): pages.floor_ = ""; pages.stair()); pages.plate(Rect2(0, 0, 406, 138), INK, up).add_theme_stylebox_override("panel", A.wood(138)); var tw := pages.picture("ui/night_tower", Rect2(24, 22, 358, 94), up); Pages.notch(tw, 20.0); var ta := AtlasTexture.new(); ta.atlas = tw.texture; var tz := ta.atlas.get_size(); ta.region = Rect2(tz.x * 0.05, tz.y * 0.30, tz.x * 0.62, tz.x * 0.62 * 94.0 / 358.0); tw.texture = ta; tw.modulate = Color(0.86, 0.86, 0.95)
	pages.text(Vector2(203, 55), 33, A.L("The Long Stair", "บันไดไร้สิ้นสุด"), Color("fff0cf"), 390, up); pages.text(Vector2(203, 99), 22, A.L("%d of %d floors", "ผ่านแล้ว %d จาก %d ชั้น") % [Save.floors().filter(func(k): return Save.s.etCleared.has(k)).size(), Save.floors().size()], Color("e6d6b4"), 390, up)
	var go := _spot(b, "go", Rect2(1140, 712, 440, 168), func(): pages.play()); pages.picture("res://art/kit/go.webp", Rect2(-6, -12, 452, 190), go, false).stretch_mode = TextureRect.STRETCH_SCALE; pages.text(Vector2(228 if d.has("classId") else 220, 72), 60, A.L("PLAY", "เล่น"), Color("fff6de"), 400, go)
	if d.has("classId"): pages.picture("res://art/kit/sign_%s.webp" % d.classId, Rect2(70, 38, 88, 88), go, false); pages.text(Vector2(242, 116), 20, pages.name_of(d.classId), Color("fff0c8"), 250, go)
	if Save.beginner():
		if A.learnt.size() >= 5: var q := Save.task("words"); (pages.say("%s  +%d %s" % [q.name, q.packs, A.L("lantern", "โคม")], Color("8dff7a")) if q else null)
		if Save.s.road.done.size() < Save.TASKS.size(): pages.lead(pages.sign_("lamp", Rect2(1157, 452, 406, 92), A.L("First steps  %d/%d", "เส้นทางผู้เริ่มต้น  %d/%d") % [Save.s.road.done.size(), Save.TASKS.size()], func(): Road.steps(pages), 25))
	if not A.held: tell() # behind the dark of the opening nobody would read it: title.gd says it when the menu is there
	Rest.watch(self)
func tell() -> void: # a word about the save, once
	var told: Array = {"restored": [A.L("The save could not be read. The last good one is back.", "อ่านเซฟไม่ได้ กู้เซฟล่าสุดที่ใช้ได้กลับมาแล้ว"), Color("ff9a80")], "new": [A.L("The save could not be read. A new one was started.", "อ่านเซฟไม่ได้ เริ่มเซฟใหม่ให้แล้ว"), Color("ff9a80")], "road": [A.L("New: beat a Hero to try that deck. Yours are still here.", "ใหม่: ชนะฮีโร่ตัวไหน ได้ลองเด็คตัวนั้น ของเดิมยังอยู่"), Color("8dff7a")]}.get(Save.note, [])
	if told: pages.say(told[0], told[1], 4.0); Save.note = ""
const HOME := Rect2(28, 16, 560, 147) # where the name stands on the menu: the opening brings it here (title.gd)
func dusk(q: float) -> void: # the painting lies in blue shade while the name stands in the middle of it
	if is_instance_valid(pages.bg): pages.bg.modulate = Color(0.98, 0.98, 0.98).lerp(Color(0.44, 0.49, 0.76), q)
const INK := Color(0.03, 0.02, 0.06, 0.12)
func _wheel() -> void: # what is set once: language, music, sounds, save code, credits
	var old := pages.box.get_node_or_null("drawer")
	if old: pages.box.remove_child(old); old.queue_free()
	var o := ColorRect.new(); o.name = "drawer"; o.color = Color(0, 0, 0, 0.45); o.position = Vector2(-2000, -1000); o.size = Vector2(5600, 2900); o.z_index = 60; pages.box.add_child(o); o.gui_input.connect(func(e: InputEvent): if e is InputEventMouseButton and e.pressed: o.queue_free())
	var c := Panel.new(); c.add_theme_stylebox_override("panel", A.leather()); c.position = Vector2(3180, 1096); c.size = Vector2(392, 735); o.add_child(c); var y := 28.0
	for q in [["ภาษาไทย" if not A.th else "English", func(): A.th = not A.th; A.save(); await _menu(); _wheel()], [A.L("Save code", "โค้ดเซฟ"), pages.codes], [A.L("Credits", "เครดิต"), pages.credits]]:
		pages.btn(Rect2(26, y, 340, 84), q[0], q[1], 27, c); y += 97.0
		if y < 200.0:
			for z in [["Music", "เพลง", "Music"], ["Effects", "เอฟเฟกต์", "Effects"], ["Voices", "เสียงพูด", "Voices"]]: A.fader(c, A.L(z[0], z[1]), z[2], 340).position = Vector2(26, y); y += 97.0
			var vb: Button = pages.btn(Rect2(26, y, 340, 84), A.L("Spoken: %s", "เสียงพากย์: %s") % (A.L("Thai", "ไทย") if A.say_th else A.L("English", "อังกฤษ")), func(): A.hush(); A.say_th = not A.say_th; A.save(); _wheel(); A.tell(["tale_1_say"]), 27, c); vb.name = "spoken"; y += 97.0 # one sentence of Old Wick to hear it
func duel(d: Dictionary, f: String, why: String) -> void: me = d.classId; foe = f; purpose = why; mine = Save.table(d); _go()
var mine := [] # my own thirty cards; empty = the class's ready-made deck
# every big move on a practice table, to try and to check
const MOVES := {"lord_nameless_ronin": "", "chf_last_cut": "infernal_chef", "chf_flambe_for_everyone": "infernal_chef", "chf_grand_banquet": "infernal_chef", "gls_white_light_prism": "glasswright", "gls_grand_kaleidoscope": "glasswright", "gls_master_of_measures": "glasswright", "cnd_midnight_symphony": "grave_conductor", "clk_queen_of_the_stopped_lake": "clockwright", "clk_minute_hand_duelist": "clockwright",
	"sig_all_in_punch": "striker", "mg_fire_ball": "magician", "sig_four_element_vortex": "magician", "th_eightfold_slash": "thief", "lord_lord_of_the_last_candle": "", "lord_ifrit": "", "lord_blade_of_nightfall": "", "lord_thorn_lich": ""}
var trying := false
func _moves() -> void:
	var ids: Array = MOVES.keys(); await A.want(["ui/scene_hub"] + ids.map(func(k): return A.art_of(A.data.cards[k]))); _page("ui/scene_hub"); trying = true
	var v := VBoxContainer.new(); v.set_anchors_preset(Control.PRESET_FULL_RECT); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 12); ui.add_child(v); A.label(v, Vector2.ZERO, 34, A.L("Choose a big move", "เลือกท่าใหญ่ที่จะลอง"), A.GOLD, 900).custom_minimum_size = Vector2(0, 50)
	var grid := GridContainer.new(); grid.columns = 6; grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; grid.add_theme_constant_override("h_separation", 12); grid.add_theme_constant_override("v_separation", 12); v.add_child(grid)
	for k in ids:
		var b := A.button(grid, "", Vector2(236, 214), func(): me = MOVES[k] if MOVES[k] != "" else me; mine = []; purpose = ""; foe = foe if foe in _heroes() else "magician"; table = k; _go()); var t := TextureRect.new(); t.texture = A.pic(A.art_of(A.data.cards[k])); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; t.position = Vector2(18, 16); t.size = Vector2(200, 182); t.clip_contents = true; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(t); Pages.notch(t, 24.0, 42.0)
		var nm := A.label(b, Vector2(118, 178), 18, str(A.data.cards[k].name), Color.WHITE, 200)
		while A.title.get_string_size(nm.text, 0, -1, nm.get_theme_font_size("font_size")).x > 186.0: nm.add_theme_font_size_override("font_size", nm.get_theme_font_size("font_size") - 1)
	A.button(v, A.L("Back", "กลับ"), Vector2(220, 70), func(): trying = false; _menu(), 26).size_flags_horizontal = Control.SIZE_SHRINK_CENTER
func _class(k: String) -> String: var h: Dictionary = A.data.heroes[k]; return str(h.get("className", h.name)) # names are the same in both languages; every class by its class name, also those whose Hero has a name of his own
func _go() -> void:
	A.sound("latch", 0.6); A.music("boss" if A.data.heroes[foe].get("boss") else "battle"); over = false; m = Match.new(); m.start(me, foe, int(arg.get("seed", "0")), ["", "night_garden", "ember_forge", "frost_lake", "the_long_stair"][int(A.data.heroes[foe].get("etSec", 4))] if A.data.heroes[foe].get("boss") else arg.get("board", ""), mine); m.auto = arg.has("auto"); m.g.players[0]["goldenHero"] = Save.reached(me, "golden") and not trying
	if table != "": m.set_table(table); table = ""
	elif not trying and (arg.is_empty() or arg.has("keep")): m.tag = {"me": me, "foe": foe, "purpose": purpose, "day": Save.today()}
	await _way()
func _resume(d: Dictionary) -> void: # the match that was cut off
	me = str(d.get("me", me)); foe = str(d.get("foe", foe)); purpose = str(d.get("purpose", "")); mine = []; trying = false; over = false; m = Match.new()
	if not A.data.heroes.has(me) or not A.data.heroes.has(foe) or not m.resume(d): m.free(); m = null; Save.drop_match(); await _menu(); pages.say(A.L("That match is from an older version and cannot go on.", "แมตช์ที่ค้างมาจากเวอร์ชันเก่า เล่นต่อไม่ได้แล้ว"), Color("ff9a80"), 3.0); return
	m.tag = {"me": me, "foe": foe, "purpose": purpose, "day": d.get("day", "")}; A.music("boss" if A.data.heroes[foe].get("boss") else "battle"); await _way()
func waiting(d: Dictionary) -> void: # the first page after the opening, when a match lies there
	var h: Dictionary = A.data.heroes; var a: String = str(d.get("me", "")); var b: String = str(d.get("foe", ""))
	if not h.has(a) or not h.has(b) or not d.get("g") is Dictionary: Save.drop_match(); return
	await pages.want(["ui/scene_stair", A.face(a), A.face(b)]); pages.room("ui/scene_stair", 0.32); pages.text(Vector2(800, 130), 50, A.L("Your match is waiting", "แมตช์ของคุณยังค้างอยู่"), A.GOLD, 1200)
	for i in 2: var r := Rect2(440 + i * 420, 210, 300, 300); pages.plate(r.grow(8), INK).add_theme_stylebox_override("panel", A.box(Color("172030"), Color("c98a52"), 4, 12)); pages.heads(pages.picture(A.face([a, b][i]), r)); pages.text(Vector2(r.get_center().x, 548), 30, str(h[[a, b][i]].name).trim_prefix("Overlord "), Color("f3e3c0"), 400)
	A.sprite(load("res://art/badge_duel.webp"), Vector2(800, 360), Vector2(150, 150), pages.box); var p: Array = d.g.get("players", [{}, {}]); pages.text(Vector2(800, 606), 25, A.L("Turn %d   Health %d : %d", "เทิร์น %d   เลือด %d : %d") % [int(d.g.get("turn", 1)), int(p[0].get("hp", 0)), int(p[1].get("hp", 0))], Color("cfc3ad"), 700)
	pages.lead(pages.btn(Rect2(800, 668, 380, 116), A.L("Go on", "เล่นต่อ"), func(): _resume(d), 38)); pages.btn(Rect2(420, 676, 340, 100), A.L("Give up", "ยอมแพ้"), func(): _give_up(d), 30); A.music(A.lobby)
func _give_up(d: Dictionary) -> void:
	Save.drop_match()
	if str(d.get("purpose", "")) == "climb" and SB.T(Save.climb().get("state") == "active"): Save.climbed(false)
	_menu()
func _way() -> void:
	A.bring_tale([foe + "_meet", foe + "_lit"])
	var pic := "ui/load_" + m.board; await pages.want([pic, A.face(me), A.face(foe)]); var r: Control = pages.room(pic) # the way to the place of the match, the two Heroes at its sides
	var bar := Gate.meet(r, me, foe); var since := Time.get_ticks_msec(); var quick := arg.has("soak") or arg.has("hands")
	await A.want(m.pics(), func(x: float): bar.size.x = 500.0 * x)
	bar.size.x = 500.0
	var stay := 1150.0 if Tale.says(foe) == "" else 1150.0 + 46.0 * Tale.says(foe).replace("\u200b", "").length() * (0.45 if Tale.lit(foe) else 1.0); stay = maxf(stay, 0.0 if Tale.lit(foe) else A.told_s(foe + "_meet") * 1000.0 + 900.0); var hurry := [false]; r.mouse_filter = Control.MOUSE_FILTER_STOP; r.gui_input.connect(func(e: InputEvent): if e is InputEventMouseButton and e.pressed: hurry[0] = true; A.hush(foe))
	while not quick and Time.get_ticks_msec() - since < (1150.0 if hurry[0] else stay) / A.speed: await get_tree().process_frame # both have arrived, and what he says can be read; a tap goes on
	if not is_instance_valid(r) or not r.is_inside_tree(): return # somebody has left
	m.ready_now.connect(func(): var u := ui; ui = null; Gate.clash(u, r), CONNECT_ONE_SHOT); add_child(m); (m._log() if arg.has("log") else null); m.open_ = arg.has("open"); m.finished.connect(_end); m.quit.connect(_leave)
func lesson(k: String) -> void: # a small table is laid in a moment: no way there, no VS
	if m and is_instance_valid(m): m.queue_free()
	var l := Lesson.find(k); var hall_ := "ui/scene_stair" if l.g == "tale" else "ui/night_yard"; await pages.want([hall_]); pages.room(hall_, 0.35); pages.text(Vector2(800, 430), 52, Lesson.title(k), A.GOLD, 900); over = false; m = Match.new(); m.start_lesson(l); await A.want(m.pics() + (["tale/wick"] if l.g == "tale" else [])); m.ready_now.connect(_clear, CONNECT_ONE_SHOT); add_child(m)
	m.quit.connect(_lesson_out.bind("hall"))
	while m.lesson == null: await get_tree().process_frame
	m.lesson.leave.connect(_lesson_out)
func _lesson_out(where: String) -> void:
	var k: String = m.lesson_.k; m.queue_free(); A.air(""); Engine.time_scale = 1.0; A.speed = 1.0; m = null
	if Lesson.find(k).g == "tale": Tale.leave(pages, k, where)
	elif where == "hall": pages.hall(str(Lesson.find(k).g))
	elif where != "again" and Save.beginner() and not Save.s.road.done.has("first") and A.learnt.size() == 3: foe = Road.rival(); pages.goal = ""; await pages.play(); pages.say(A.L("That is enough for a start. Now a real match!", "พอเริ่มเล่นได้แล้ว ลองแมตช์จริงกันเลย!"), Color("8dff7a"))
	else: lesson(k if where == "again" else Lesson.after_(k))
func _end(won: int) -> void:
	over = true; (Save.drop_match() if m.tag else null)
	if trying or arg.has("soak") or arg.has("hands") or arg.has("auto"): _leave(); return
	m.queue_free(); A.air(""); Engine.time_scale = 1.0; A.speed = 1.0; var r := Save.reward(won == 0, foe, purpose != "climb", me)
	if purpose == "climb": Save.climbed(won == 0)
	pages.landing(won, r)
func _leave() -> void:
	if m.tag: Save.drop_match()
	m.queue_free(); A.air(""); Engine.time_scale = 1.0; A.speed = 1.0
	if purpose == "climb" and not over: Save.climbed(false) # walking out of a climb ends it
	(_moves if trying else _menu).call()
# the back button of the phone (and Esc): one step back, never out of the game by accident
var asked_out := -9999
func _notification(n: int) -> void: if n == NOTIFICATION_WM_GO_BACK_REQUEST: back()
func _unhandled_key_input(e: InputEvent) -> void: if e.is_action_pressed("ui_cancel"): back(); get_viewport().set_input_as_handled()
func back() -> void:
	if m and is_instance_valid(m) and m.is_inside_tree() and ui == null: m.step_back(); return
	if ui == null or not is_instance_valid(pages.box): return
	var d := pages.box.get_node_or_null("drawer")
	if d: pages.box.remove_child(d); d.queue_free()
	elif pages.back_.is_valid(): A.sound("ui_click", 0.38); pages.back_.call()
	elif pages.home and OS.has_feature("android"):
		if Time.get_ticks_msec() - asked_out < 2500: get_tree().quit()
		else: asked_out = Time.get_ticks_msec(); pages.say(A.L("Press back again to close the game", "กดย้อนกลับอีกครั้งเพื่อปิดเกม"))
func _shots() -> void:
	var i := 0
	for s in (arg.shot as String).split(","): await get_tree().create_timer(float(s), true, false, true).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/m%02d.jpg" % [arg.get("out", "."), i], 0.88); i += 1
	get_tree().quit()
