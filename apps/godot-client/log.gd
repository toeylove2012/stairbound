class_name CombatLog
extends Control
# What happened in this match, in words: the lines the rules write (g.log), newest at the bottom. Nothing of it is ever saved.
const TURN := "^(Your turn · Turn \\d+|.+'s turn)$"; const QUEST := " POWER UP! |^(JOB CHANGE!|NEW QUEST:|QUEST )"; const LOUD := "^(The duel begins!|Overlord BOSS|TRAP ACTIVATED!|Refine )|is out of cards!|hand is full —"
const MINE := "ffd98a"; const FOE := "ff9c86"; const CARD := "bfe2ff"; const FS := 24
var g := {}; var list: VBoxContainer; var sc: ScrollContainer; var seen := 0; var names: RegEx; var kinds := {}; var _rx := {}
func rx(p: String) -> RegEx:
	if not _rx.has(p): _rx[p] = RegEx.create_from_string(p)
	return _rx[p]
static func make(game: Dictionary, r: Rect2) -> CombatLog: var c := CombatLog.new(); c.g = game; c.position = r.position; c.size = r.size; c._build(); return c
func _build() -> void:
	mouse_filter = MOUSE_FILTER_STOP; var bg := Panel.new(); bg.set_anchors_preset(PRESET_FULL_RECT); bg.add_theme_stylebox_override("panel", A.leather()); bg.mouse_filter = MOUSE_FILTER_IGNORE; add_child(bg)
	A.label(self, Vector2(size.x * 0.5, 42), 27, A.L("Combat log", "บันทึกการต่อสู้"), A.GOLD, size.x - 80)
	sc = ScrollContainer.new(); sc.position = Vector2(30, 74); sc.size = size - Vector2(52, 104); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; add_child(sc)
	list = VBoxContainer.new(); list.add_theme_constant_override("separation", 6); list.custom_minimum_size.x = sc.size.x - 14; list.mouse_filter = MOUSE_FILTER_PASS; sc.add_child(list)
	for c in g.cards.values(): kinds[str(c.name)] = CARD
	for s in [1, 0]: kinds[str(g.players[s].name)] = MINE if s == 0 else FOE
	var l := kinds.keys().filter(func(n): return n.length() > 2); l.sort_custom(func(a, b): return a.length() > b.length())
	names = RegEx.create_from_string("(?<![A-Za-z0-9_])(" + "|".join(PackedStringArray(l.map(func(n): return rx("([.*+?^${}()|\\[\\]\\\\])").sub(n, "\\$1", true)))) + ")(?![A-Za-z0-9_])")
static func thai(t: String, find: Callable) -> String:
	if " POWER UP! " in t: # a boss at half Health
		for h in A.data.heroes.values():
			if h.get("p2Desc") and t.ends_with(h.p2Desc) and h.name in t: return "%s: %s เข้าสู่เฟส 2! %s" % [h.p2Name, h.name, h.p2DescTH]
	for r in A.data.thai.log:
		if find.call(r[0]).search(t): t = find.call(r[0]).sub(t, r[1]); break
	for r in A.data.thai.logEnd: t = find.call(r[0]).sub(t, r[1], true)
	return t
func show_all() -> void: # only what is new: a finished line never changes
	var lines: Array = g.log; var seq: int = g.get("logSeq", lines.size()); var fresh := mini(seq - seen, lines.size())
	if fresh <= 0: return
	for s in [1, 0]: kinds[str(g.players[s].name)] = MINE if s == 0 else FOE # a Hero who changed his job has a new name
	var stick: bool = seen == 0 or sc.scroll_vertical >= sc.get_v_scroll_bar().max_value - sc.size.y - 30.0; seen = seq
	for t in lines.slice(lines.size() - fresh): _line(rx("<[^>]+>").sub(str(t), "", true))
	while list.get_child_count() > 140: var o := list.get_child(0); list.remove_child(o); o.queue_free()
	if stick:
		for i in 2: await get_tree().process_frame
		sc.scroll_vertical = int(sc.get_v_scroll_bar().max_value)
func _line(raw: String) -> void:
	var turn := rx(TURN).search(raw) != null; var sub := raw.begins_with("↳"); raw = raw.trim_prefix("⚠ "); var hits: bool = sub or " attacks " in raw or " strikes " in raw
	var t := (thai(raw, rx) if A.th else raw).replace("[", "\u0001").replace("]", "\u0002")
	if turn: var h := A.label(list, Vector2.ZERO, 24, t, Color("a9f0a0") if raw.begins_with("Your") else Color(FOE), 300); h.custom_minimum_size = Vector2(0, 40); h.add_theme_stylebox_override("normal", A.box(Color(1, 1, 1, 0.07), Color(0, 0, 0, 0), 0, 8)); return
	var out := ""; var at := 0
	for m in names.search_all(t): out += t.substr(at, m.get_start() - at) + "[b][color=#%s]%s[/color][/b]" % [kinds[m.get_string()], m.get_string()]; at = m.get_end()
	out += t.substr(at)
	if hits: out = rx("(?<=[ (])(-\\d+)(?=[,).!]| \u0001|$)").sub(out, "[b][color=#ff7d6a]$1[/color][/b]", true); out = rx("(?<=[ (])(\\+\\d+)(?=[,).!]| \u0001|$)").sub(out, "[b][color=#8dff7a]$1[/color][/b]", true)
	var r := RichTextLabel.new(); r.bbcode_enabled = true; r.fit_content = true; r.scroll_active = false; r.mouse_filter = MOUSE_FILTER_PASS; r.add_theme_font_override("normal_font", A.body); r.add_theme_font_override("bold_font", A.bold)
	for k in ["normal_font_size", "bold_font_size"]: r.add_theme_font_size_override(k, FS)
	r.add_theme_color_override("default_color", Color("ffd36b") if rx(QUEST).search(raw) else Color("ffb27a") if rx(LOUD).search(raw) else Color("e4dccb") if sub else Color("fff8ea")); r.autowrap_mode = TextServer.AUTOWRAP_OFF; r.text = A.wrap(rx(" (?=(\\[b\\]\\[color=#[0-9a-f]+\\])?[-+]\\d)").sub(out, "\u00a0", true), list.custom_minimum_size.x - (24 if sub else 8), FS, A.bold).replace("\u0001", "[lb]").replace("\u0002", "[rb]")
	var b := MarginContainer.new(); b.mouse_filter = MOUSE_FILTER_PASS; b.add_theme_constant_override("margin_left", 20 if sub else 4); b.add_child(r); list.add_child(b)
