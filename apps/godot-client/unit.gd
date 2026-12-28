class_name Unit
extends Node2D
# A minion (or Location) on the board. It shows what it is told: `show_state` copies the numbers of the rules, `set_hp` only what an event has told so far.
var uid := 0; var side := 0; var id := ""; var d := {}; var home := Vector2.ZERO; var mats := []; var atk_l: Label; var hp_l: Label; var back: Node2D; var over: Node2D; var state := {}; var ready_ := false; var dead := false; var hot := false
static var shader: Shader
static func make(m: Dictionary, cards: Dictionary) -> Unit: var u := Unit.new(); u.uid = m.uid; u.side = m.side; u.id = m.id; u.d = cards[m.id]; u._build(m); return u
func _mat(n: Sprite2D, oval: bool) -> void:
	if shader == null: shader = load("res://shaders/card.gdshader")
	var m := ShaderMaterial.new(); m.shader = shader; m.set_shader_parameter("noise", load("res://art/noise.png")); m.set_shader_parameter("oval", oval); var t := n.texture.get_size(); var k := 0.94; m.set_shader_parameter("crop", Vector2(k * minf(1.0, t.y * 103.0 / 142.0 / t.x), k)); m.set_shader_parameter("mid", Vector2(0.5, 0.5)); n.material = m; mats.append(m)
func _build(m: Dictionary) -> void:
	back = Node2D.new(); back.draw.connect(_draw_back); add_child(back)
	var sh := A.sprite(load("res://art/frame.webp"), Vector2(5, 9), Vector2(140, 175), self); sh.modulate = Color(0, 0, 0, 0.42)
	_mat(A.sprite(A.pic(A.art_of(d)), Vector2(0, 2), Vector2(103, 142), self), true)
	_mat(A.sprite(load("res://art/frame_legend.webp" if CardFace.rarity(d, id) == "legend" else "res://art/frame.webp"), Vector2.ZERO, Vector2(134, 168), self), false)
	over = Node2D.new(); over.draw.connect(_draw_over); add_child(over)
	if not SB.T(m.get("isLocation")): A.sprite(load("res://art/mf_atk.webp"), Vector2(-46, 64), Vector2(50, 50), self); atk_l = A.label(self, Vector2(-45, 62), 25, "", Color.WHITE, 90)
	A.sprite(load("res://art/badge_dur.webp" if SB.T(m.get("isLocation")) else "res://art/mf_hp.webp"), Vector2(47, 64), Vector2(43, 48), self); hp_l = A.label(self, Vector2(47, 62), 25, "", Color.WHITE, 90); show_state(m)
func show_state(m: Dictionary) -> void:
	state = m.duplicate()
	if atk_l: atk_l.text = str(int(m.atk)); atk_l.add_theme_color_override("font_color", Color("8dff7a") if m.atk > d.get("atk", 0) else Color.WHITE)
	set_hp(m.durability if m.get("isLocation") else m.hp); modulate.a = 0.6 if SB.T(m.get("stealth")) else 1.0; back.queue_redraw(); over.queue_redraw()
func set_hp(n: int) -> void: hp_l.text = str(n); hp_l.add_theme_color_override("font_color", Color("ff7766") if n < state.get("maxHp", n) and not state.get("isLocation") else Color("8dff7a") if n > d.get("hp", n) else Color.WHITE)
func par(k: String, v: Variant) -> void:
	for m in mats: m.set_shader_parameter(k, v)
func set_ready(on: bool, hot_ := false) -> void:
	if on != ready_ or hot_ != hot: ready_ = on; hot = hot_; back.queue_redraw()
func _oval(c: Node2D, rx: float, ry: float, col: Color, w := 0.0, at := Vector2.ZERO) -> void:
	var p := PackedVector2Array()
	for i in 41: p.append(at + Vector2(cos(TAU * i / 40.0) * rx, sin(TAU * i / 40.0) * ry))
	if w > 0.0: c.draw_polyline(p, col, w, true)
	else: p.remove_at(40); c.draw_colored_polygon(p, col)
func _draw_back() -> void:
	if ready_ or hot:
		var c := Color("ff5a3c") if hot else Color("4dff5e")
		for i in 6: _oval(back, 66 + i * 3.0, 83 + i * 3.0, Color(c, 0.75 - i * 0.12), 5.0)
	if SB.T(state.get("taunt")): # Taunt: a stone shield behind the frame
		var p := PackedVector2Array([Vector2(-76, -66), Vector2(-44, -92), Vector2(0, -98), Vector2(44, -92), Vector2(76, -66), Vector2(76, 30), Vector2(58, 72), Vector2(0, 108), Vector2(-58, 72), Vector2(-76, 30)]); back.draw_colored_polygon(Transform2D(0.0, Vector2(4, 8)) * p, Color(0, 0, 0, 0.35)); back.draw_polygon(p, PackedColorArray([Color("8c94a3"), Color("a9b1be"), Color("c3cad6"), Color("a9b1be"), Color("8c94a3"), Color("5d6472"), Color("4a505d"), Color("3b404b"), Color("4a505d"), Color("5d6472")])); p.append(p[0]); back.draw_polyline(p, Color("23262e"), 10.0, true); back.draw_polyline(p, Color("d9b468"), 4.0, true)
func _draw_over() -> void:
	if SB.T(state.get("frozen")): _oval(over, 52, 71, Color(0.35, 0.75, 1.0, 0.26)); _oval(over, 54, 73, Color(0.85, 0.97, 1.0, 0.9), 4.0)
	if SB.T(state.get("shield")): _oval(over, 70, 88, Color(1.0, 0.88, 0.45, 0.26)); _oval(over, 70, 88, Color(1.0, 0.93, 0.6, 0.95), 3.5)
	if SB.T(state.get("silenced")): _oval(over, 51, 70, Color(0.32, 0.2, 0.45, 0.42))
	var marks := []
	for k in [["dr", Color("9b6bff")], ["poison", Color("5fd13a")], ["lifesteal", Color("ff5b6e")], ["windfury", Color("9fe9ff")], ["reborn", Color("ffd35a")], ["elusive", Color("ff9ae0")], ["dodge", Color("dfe7f2")], ["parry", Color("ffb25a")], ["spellDmg", Color("5aa8ff")], ["bleed", Color("d1182b")]]:
		if SB.T(state.get(k[0])): marks.append(k[1])
	for i in marks.size(): var x := (i - (marks.size() - 1) * 0.5) * 17.0; over.draw_circle(Vector2(x, 74), 8.5, Color("2a1a0c")); over.draw_circle(Vector2(x, 74), 6.0, marks[i])
	if SB.T(state.get("sick")) and not SB.T(state.get("charge")) and not SB.T(state.get("rush")) and not SB.T(state.get("isLocation")) and side == 0: over.draw_string(A.title, Vector2(14, -48), "z z", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1, 1, 1, 0.85))
