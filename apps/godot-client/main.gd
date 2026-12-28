extends Node
# Menu -> loading -> match -> menu. Workshop: -- --me=archer --foe=ninja --board=aldermere --auto --seed=5 --shot=6,12 --out=/dir
var layer: CanvasLayer; var ui: Control; var m: Match; var me := "swordsman"; var foe := "magician"; var arg := {}; var over := false; var table := ""
func _ready() -> void:
	layer = CanvasLayer.new(); layer.layer = 8; add_child(layer)
	for a in OS.get_cmdline_user_args(): var q := a.trim_prefix("--").split("="); arg[q[0]] = q[1] if q.size() > 1 else "1"
	me = arg.get("me", me); foe = arg.get("foe", foe)
	if arg.has("shot"): _shots()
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
	elif arg.has("moves"): _moves()
	else: _menu()
func _clear() -> void:
	if ui:
		ui.queue_free()
		ui = null
func _page(p: String) -> Control:
	_clear(); ui = Control.new(); ui.set_anchors_preset(Control.PRESET_FULL_RECT); layer.add_child(ui); var t := TextureRect.new(); t.texture = A.pic(p); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; t.set_anchors_preset(Control.PRESET_FULL_RECT); t.modulate = Color(0.42, 0.4, 0.5); ui.add_child(t); return ui
func _heroes() -> Array: return A.data.heroes.keys().filter(func(k): return A.data.heroes[k].get("selectable"))
func _menu() -> void:
	var keys := _heroes(); await A.want(["ui/scene_hub"] + keys.map(func(k): return A.face(k))); _page("ui/scene_hub"); var v := VBoxContainer.new(); v.set_anchors_preset(Control.PRESET_FULL_RECT); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 12); ui.add_child(v)
	var lo := TextureRect.new(); lo.texture = load("res://art/logo_stairbound.webp"); lo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; lo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; lo.custom_minimum_size = Vector2(0, 130); v.add_child(lo)
	_pickers(v, keys, A.L("Your class", "อาชีพของคุณ"), true); _pickers(v, keys, A.L("Your opponent", "คู่ต่อสู้"), false)
	var r := HBoxContainer.new(); r.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_theme_constant_override("separation", 20); v.add_child(r); A.button(r, A.L("PLAY", "เล่น"), Vector2(280, 84), _go, 36); A.button(r, A.L("BIG MOVES", "ลองท่าใหญ่"), Vector2(300, 84), _moves, 30); A.button(r, "ไทย" if not A.th else "English", Vector2(140, 84), func(): A.th = not A.th; A.save(); _menu(), 24)
# every big move on a practice table, to try and to check
const MOVES := {"lord_nameless_ronin": "", "chf_last_cut": "infernal_chef", "chf_flambe_for_everyone": "infernal_chef", "chf_grand_banquet": "infernal_chef", "gls_white_light_prism": "glasswright", "gls_grand_kaleidoscope": "glasswright", "gls_master_of_measures": "glasswright", "cnd_midnight_symphony": "grave_conductor", "clk_queen_of_the_stopped_lake": "clockwright", "clk_minute_hand_duelist": "clockwright",
	"sig_all_in_punch": "striker", "mg_fire_ball": "magician", "sig_four_element_vortex": "magician", "th_eightfold_slash": "thief", "lord_lord_of_the_last_candle": "", "lord_ifrit": "", "lord_blade_of_nightfall": "", "lord_thorn_lich": ""}
var trying := false
func _moves() -> void:
	var ids: Array = MOVES.keys(); await A.want(["ui/scene_hub"] + ids.map(func(k): return A.art_of(A.data.cards[k]))); _page("ui/scene_hub"); trying = true
	var v := VBoxContainer.new(); v.set_anchors_preset(Control.PRESET_FULL_RECT); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 12); ui.add_child(v); A.label(v, Vector2.ZERO, 34, A.L("Choose a big move", "เลือกท่าใหญ่ที่จะลอง"), A.GOLD, 900).custom_minimum_size = Vector2(0, 50)
	var grid := GridContainer.new(); grid.columns = 6; grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; grid.add_theme_constant_override("h_separation", 12); grid.add_theme_constant_override("v_separation", 12); v.add_child(grid)
	for k in ids:
		var b := A.button(grid, "", Vector2(236, 214), func(): me = MOVES[k] if MOVES[k] != "" else me; table = k; _go()); var t := TextureRect.new(); t.texture = A.pic(A.art_of(A.data.cards[k])); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; t.position = Vector2(8, 8); t.size = Vector2(220, 152); t.clip_contents = true; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(t)
		A.label(b, Vector2(118, 186), 17, str(A.data.cards[k].name), Color.WHITE, 224)
	A.button(v, A.L("Back", "กลับ"), Vector2(220, 70), func(): trying = false; _menu(), 26).size_flags_horizontal = Control.SIZE_SHRINK_CENTER
func _class(k: String) -> String: var h: Dictionary = A.data.heroes[k]; return A.L(str(h.className), str(h.classNameTH)) if h.has("className") else str(h.name) # every class by its class name, also those whose Hero has a name of his own
func _pickers(v: Node, keys: Array, title: String, mine: bool) -> void:
	var l := A.label(v, Vector2.ZERO, 26, title, A.GOLD, 800); l.custom_minimum_size = Vector2(0, 36); var r := HBoxContainer.new(); r.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_theme_constant_override("separation", 7); v.add_child(r); var all := []
	var mark := func():
		for q in all: var on: bool = q[0] == (me if mine else foe); q[1].add_theme_stylebox_override("normal", A.box(Color("1c1428"), Color("ffd98a") if on else Color("5b4a35"), 5 if on else 2, 10)); q[1].modulate = Color.WHITE if on else Color(0.72, 0.7, 0.76)
	for k in keys:
		var b := Button.new(); b.focus_mode = Control.FOCUS_NONE; b.custom_minimum_size = Vector2(100, 134); r.add_child(b); all.append([k, b]); var t := TextureRect.new(); t.texture = A.pic(A.face(k)); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; t.position = Vector2(6, 6); t.size = Vector2(88, 96); t.clip_contents = true; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(t)
		var n := A.label(b, Vector2(50, 117), 13 if _class(k).length() > 11 else 15, _class(k), Color.WHITE, 100); n.clip_text = false; b.pressed.connect(_picked.bind(k, mine, mark))
	mark.call()
func _picked(k: String, mine: bool, mark: Callable) -> void:
	A.sound("click", 0.6)
	if mine: me = k
	else: foe = k
	mark.call()
func _go() -> void:
	A.sound("latch", 0.6); A.any(["clash_far_1", "clash_far_2", "clash_far_3"], 0.35); over = false; m = Match.new(); m.start(me, foe, int(arg.get("seed", "0")), arg.get("board", "")); m.auto = arg.has("auto")
	if table != "": m.set_table(table); table = ""
	await A.want(["ui/scene_stair"]); _page("ui/scene_stair"); var l := A.label(ui, get_viewport().get_visible_rect().size * 0.5, 44, "%s  vs  %s" % [A.data.heroes[me].name, A.data.heroes[foe].name], A.GOLD, 1200); var bar := ColorRect.new(); bar.color = Color("e2b765"); bar.size = Vector2(0, 6); bar.position = l.position + Vector2(350, 96); ui.add_child(bar)
	await A.want(m.pics(), func(x: float): bar.size.x = 500.0 * x); m.ready_now.connect(_clear, CONNECT_ONE_SHOT); add_child(m); m.finished.connect(func(_w): over = true; _leave()); m.quit.connect(_leave)
func _leave() -> void: m.queue_free(); Engine.time_scale = 1.0; A.speed = 1.0; (_moves if trying else _menu).call()
func _shots() -> void:
	var i := 0
	for s in (arg.shot as String).split(","): await get_tree().create_timer(float(s), true, false, true).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/m%02d.jpg" % [arg.get("out", "."), i], 0.88); i += 1
	get_tree().quit()
