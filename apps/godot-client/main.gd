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
	if arg.has("th"): A.th = true
	if arg.has("nosong"): A.tune = false
	if arg.has("lines"): var y16: Node = load("res://test/lines.gd").new(); y16.main = self; add_child(y16); return
	if arg.has("entry"): var y17: Node = load("res://test/entry.gd").new(); y17.main = self; add_child(y17); return
	if arg.has("voice"): var y15: Node = load("res://test/voice.gd").new(); y15.main = self; add_child(y15); return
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
	if arg.has("fx"): var y10: Node = load("res://test/fx.gd").new(); y10.main = self; add_child(y10); return
	if arg.has("slash"): var y9: Node = load("res://test/slash.gd").new(); y9.main = self; add_child(y9); return
	if arg.has("feel"): var y8: Node = load("res://test/feel.gd").new(); y8.main = self; add_child(y8); return
	if arg.has("gate"): var y7: Node = load("res://test/gate.gd").new(); y7.main = self; add_child(y7); return
	if arg.has("hud"): var y5: Node = load("res://test/hud.gd").new(); y5.main = self; add_child(y5); return
	if arg.has("hero"): var y4: Node = load("res://test/hero.gd").new(); y4.main = self; add_child(y4); return
	if arg.has("signs"): var y3: Node = load("res://test/signs.gd").new(); y3.main = self; add_child(y3); return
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
func _menu() -> void:
	trying = false; await A.want(["ui/scene_hub"]); var b: Control = pages.room("ui/scene_hub", 0.72); A.music(A.lobby); pages.purse(); var sc := GradientTexture2D.new(); sc.fill = GradientTexture2D.FILL_RADIAL; sc.fill_from = Vector2(0.5, 0.5); sc.fill_to = Vector2(1.0, 0.5); sc.gradient = Gradient.new(); sc.gradient.set_color(0, Color(0.03, 0.02, 0.09, 0.75)); sc.gradient.set_color(1, Color(0.03, 0.02, 0.09, 0.0)); var sh := TextureRect.new(); sh.texture = sc; sh.stretch_mode = TextureRect.STRETCH_SCALE; sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sh.position = Vector2(300, 20); sh.size = Vector2(1000, 310); sh.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(sh); logo = Title.living(b, Rect2(400, 70, 800, 210))
	pages.lead(pages.sign_("sword", Rect2(540, 320, 520, 130), A.L("PLAY", "เล่น"), func(): pages.play(), 52)); pages.sign_("stair", Rect2(540, 464, 520, 104), A.L("THE LONG STAIR", "บันไดไร้สิ้นสุด"), func(): pages.floor_ = ""; pages.stair(), 36)
	pages.sign_("library", Rect2(540, 582, 254, 90), A.L("Library", "การ์ดและเด็ค"), func(): pages.tab = ""; pages.library(), 25); pages.sign_("pack", Rect2(806, 582, 254, 90), A.L("Stall (%d)", "ซองการ์ด (%d)") % Save.s.packs, pages.stall, 27)
	pages.sign_("star", Rect2(540, 686, 254, 78), A.L("Big moves", "ลองท่าใหญ่"), _moves, 23); pages.sign_("key", Rect2(806, 686, 254, 78), A.L("Card back", "หลังการ์ด"), func(): pages.goal = "menu"; pages.backs(), 23)
	pages.sign_("check", Rect2(540, 778, 520, 74), A.L("Training hall: every word, %d/%d", "ห้องฝึก: เรียนทุกคำ %d/%d") % [A.data.lessons.filter(func(l): return A.learnt.has(l.k)).size(), A.data.lessons.size()], func(): pages.hall(), 25)
	pages.btn(Rect2(20, 824, 150, 58), "ไทย" if not A.th else "English", func(): A.th = not A.th; A.save(); _menu(), 22); pages.btn(Rect2(184, 824, 190, 58), A.L("Music: on", "เพลง: เปิด") if A.tune else A.L("Music: off", "เพลง: ปิด"), func(): A.tune = not A.tune; A.save(); A.music(A.lobby); _menu(), 20); pages.btn(Rect2(388, 824, 138, 58), A.L("Credits", "เครดิต"), pages.credits, 20); pages.btn(Rect2(1390, 824, 190, 58), A.L("Save code", "โค้ดเซฟ"), pages.codes, 20)
	if Save.beginner():
		if A.learnt.size() >= 5: var q := Save.task("words"); (pages.say("%s  +%d %s" % [q.name, q.packs, A.L("pack", "ซอง")], Color("8dff7a")) if q else null)
		if Save.s.road.done.size() < Save.TASKS.size(): pages.lead(pages.sign_("star", Rect2(60, 464, 420, 104), A.L("First steps  %d/%d", "เส้นทางผู้เริ่มต้น  %d/%d") % [Save.s.road.done.size(), Save.TASKS.size()], func(): Road.steps(pages), 27))
	if Save.note: pages.say(A.L("The save could not be read. The last good one is back.", "อ่านเซฟไม่ได้ กู้เซฟล่าสุดที่ใช้ได้กลับมาแล้ว") if Save.note == "restored" else A.L("The save could not be read. A new one was started.", "อ่านเซฟไม่ได้ เริ่มเซฟใหม่ให้แล้ว"), Color("ff9a80")); Save.note = ""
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
		var b := A.button(grid, "", Vector2(236, 214), func(): me = MOVES[k] if MOVES[k] != "" else me; mine = []; purpose = ""; foe = foe if foe in _heroes() else "magician"; table = k; _go()); var t := TextureRect.new(); t.texture = A.pic(A.art_of(A.data.cards[k])); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; t.position = Vector2(8, 8); t.size = Vector2(220, 152); t.clip_contents = true; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(t)
		A.label(b, Vector2(118, 186), 17, str(A.data.cards[k].name), Color.WHITE, 224)
	A.button(v, A.L("Back", "กลับ"), Vector2(220, 70), func(): trying = false; _menu(), 26).size_flags_horizontal = Control.SIZE_SHRINK_CENTER
func _class(k: String) -> String: var h: Dictionary = A.data.heroes[k]; return str(h.get("className", h.name)) # names are the same in both languages; every class by its class name, also those whose Hero has a name of his own
func _go() -> void:
	A.sound("latch", 0.6); A.music("boss" if A.data.heroes[foe].get("boss") else "battle"); over = false; m = Match.new(); m.start(me, foe, int(arg.get("seed", "0")), ["", "night_garden", "ember_forge", "frost_lake", "the_long_stair"][int(A.data.heroes[foe].get("etSec", 4))] if A.data.heroes[foe].get("boss") else arg.get("board", ""), mine); m.auto = arg.has("auto"); m.g.players[0]["goldenHero"] = Save.reached(me, "golden") and not trying
	if table != "": m.set_table(table); table = ""
	var pic := "ui/load_" + m.board; await A.want([pic, A.face(me), A.face(foe)]); var r: Control = pages.room(pic) # the way to the place of the match, the two Heroes at its sides
	var bar := Gate.meet(r, me, foe); var since := Time.get_ticks_msec(); var quick := arg.has("soak") or arg.has("hands")
	await A.want(m.pics(), func(x: float): bar.size.x = 500.0 * x)
	bar.size.x = 500.0
	while not quick and Time.get_ticks_msec() - since < 1150 / A.speed: await get_tree().process_frame # both have arrived
	if not is_instance_valid(r) or not r.is_inside_tree(): return # somebody has left
	m.ready_now.connect(func(): var u := ui; ui = null; Gate.clash(u, r), CONNECT_ONE_SHOT); add_child(m); (m._log() if arg.has("log") else null); m.open_ = arg.has("open"); m.finished.connect(_end); m.quit.connect(_leave)
func lesson(k: String) -> void: # a small table is laid in a moment: no way there, no VS
	if m and is_instance_valid(m): m.queue_free()
	var l := Lesson.find(k); await A.want(["ui/room_training"]); pages.room("ui/room_training", 0.35); pages.text(Vector2(800, 430), 52, Lesson.title(k), A.GOLD, 900); over = false; m = Match.new(); m.start_lesson(l); await A.want(m.pics()); m.ready_now.connect(_clear, CONNECT_ONE_SHOT); add_child(m)
	m.quit.connect(_lesson_out.bind("hall"))
	while m.lesson == null: await get_tree().process_frame
	m.lesson.leave.connect(_lesson_out)
func _lesson_out(where: String) -> void:
	var k: String = m.lesson_.k; m.queue_free(); A.air(""); Engine.time_scale = 1.0; A.speed = 1.0; m = null
	if where == "hall": pages.hall(str(Lesson.find(k).g))
	elif where != "again" and Save.beginner() and not Save.s.road.done.has("first") and A.learnt.size() == 3: foe = Road.rival(); pages.goal = ""; await pages.play(); pages.say(A.L("That is enough for a start. Now a real match!", "พอเริ่มเล่นได้แล้ว ลองแมตช์จริงกันเลย!"), Color("8dff7a"))
	else: lesson(k if where == "again" else Lesson.after_(k))
func _end(won: int) -> void:
	over = true
	if trying or arg.has("soak") or arg.has("hands") or arg.has("auto"): _leave(); return
	m.queue_free(); A.air(""); Engine.time_scale = 1.0; A.speed = 1.0; var r := Save.reward(won == 0, foe, purpose != "climb", me)
	if purpose == "climb": Save.climbed(won == 0)
	pages.landing(won, r)
func _leave() -> void:
	m.queue_free(); A.air(""); Engine.time_scale = 1.0; A.speed = 1.0
	if purpose == "climb" and not over: Save.climbed(false) # walking out of a climb ends it
	(_moves if trying else _menu).call()
func _shots() -> void:
	var i := 0
	for s in (arg.shot as String).split(","): await get_tree().create_timer(float(s), true, false, true).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/m%02d.jpg" % [arg.get("out", "."), i], 0.88); i += 1
	get_tree().quit()
