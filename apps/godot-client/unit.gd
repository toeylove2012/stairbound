class_name Unit
extends Node2D
# A minion (or Location) on the board. It shows what it is told: `show_state` copies the numbers of the rules, `set_hp` only what an event has told so far.
var uid := 0; var side := 0; var id := ""; var d := {}; var home := Vector2.ZERO; var mats := []; var atk_l: Label; var hp_l: Label; var back: Node2D; var over: Node2D; var state := {}; var ready_ := false; var dead := false; var hot := false
static var shader: Shader
static func make(m: Dictionary, cards: Dictionary) -> Unit: var u := Unit.new(); u.uid = m.uid; u.side = m.side; u.id = m.id; u.d = cards[m.id]; u._build(m); return u
func _mat(n: Sprite2D, oval: bool) -> void:
	if shader == null: shader = load("res://shaders/card.gdshader")
	var m := ShaderMaterial.new(); m.shader = shader; m.set_shader_parameter("noise", load("res://art/noise.png")); m.set_shader_parameter("oval", oval); var t := n.texture.get_size(); var k := 0.94; m.set_shader_parameter("crop", Vector2(k * minf(1.0, t.y * 103.0 / 142.0 / t.x), k)); m.set_shader_parameter("mid", Vector2(0.5, 0.5)); n.material = m; mats.append(m)
const K := 1.1 # how big a minion stands on the table; the frame is painted 134 x 168
var body_: Node2D; var rings := {}; var charms: Node2D
# the painted signs of the web game (assets/ui/state and charms), in the same order from back to front
const RINGS := [["taunt", "taunt", Vector2(158, 184)], ["reborn", "reborn_wreath", Vector2(164, 196)], ["stealth", "stealth", Vector2(158, 182)], ["elusive", "elusive", Vector2(158, 182)], ["bleed", "bleed", Vector2(158, 182)], ["frozen", "frozen", Vector2(158, 182)], ["silenced", "silenced", Vector2(158, 182)]]
func _build(m: Dictionary) -> void:
	var loc: bool = SB.T(m.get("isLocation")); body_ = Node2D.new(); body_.scale = Vector2.ONE * K; add_child(body_); back = Node2D.new(); back.draw.connect(_draw_back); body_.add_child(back); behind = Node2D.new(); behind.z_index = -1; back.z_index = -1; body_.add_child(behind); # under every minion: it never hides a neighbour's numbers
	_wind(false)
	var fr: Texture2D = load("res://art/location_frame.webp" if loc else "res://art/frame_golden.webp" if SB.T(m.get("golden")) else "res://art/frame_legend.webp" if CardFace.rarity(d, id) == "legend" else "res://art/frame.webp")
	for q in [[Vector2(7, 80), Vector2(206, 74), 0.42], [Vector2(3, 80), Vector2(158, 40), 0.72]]: var g := A.sprite(soft(), q[0], q[1], behind); g.modulate = Color(0.08, 0.055, 0.03, q[2]) # he stands on the stone: a tight shadow where he touches it, a wide one around
	var sh := A.sprite(fr, Vector2(5, 10), Vector2(138, 173), body_); sh.modulate = Color(0, 0, 0, 0.5); _ring("taunt", body_)
	_mat(A.sprite(A.pic(A.art_of(d)), Vector2(0, 2 if not loc else 6), Vector2(103, 142) if not loc else Vector2(96, 138), body_), not loc); _mat(A.sprite(fr, Vector2.ZERO, Vector2(134, 168), body_), false)
	if loc: mats[0].set_shader_parameter("oval", false); var sp := body_.get_child(-2) as Sprite2D; var t := sp.texture.get_size(); var w := t.y * 96.0 / 138.0; sp.region_enabled = true; sp.region_rect = Rect2((t.x - w) * 0.5, 0, w, t.y); sp.scale = Vector2(96.0 / w, 138.0 / t.y)
	if SB.T(m.get("golden")) and not loc: _gild(body_.get_child(-2), body_.get_child(-1))
	var el = SB.elementOf(d)
	if A.ELEM.has(el): var li := Node2D.new(); li.draw.connect(_draw_element.bind(li, A.ELEM[el])); body_.add_child(li)
	for k in RINGS:
		if k[0] != "taunt":
			_ring(k[0], body_)
	_wind(true); before = Node2D.new(); body_.add_child(before); over = Node2D.new(); over.draw.connect(_draw_over); body_.add_child(over); charms = Node2D.new(); body_.add_child(charms)
	if A.ELEM.has(el): A.sprite(load("res://art/el9_%s.webp" % el), Vector2(-45, -56), Vector2(46, 46), body_) # the same sign as on its card
	if not loc: A.sprite(load("res://art/badge_atk2.webp"), Vector2(-47, 62), Vector2(56, 56), body_); atk_l = A.label(body_, Vector2(-46, 60), 29, "", Color.WHITE, 90)
	A.sprite(load("res://art/badge_dur.webp" if loc else "res://art/badge_hp.webp"), Vector2(48, 60), Vector2(50, 56), body_); hp_l = A.label(body_, Vector2(48, 61), 29, "", Color.WHITE, 90); show_state(m)
func _ring(k: String, p: Node) -> void:
	for x in RINGS:
		if x[0] == k: var s := A.sprite(load("res://art/state/%s.webp" % x[1]), Vector2(0, 2), x[2], p); s.visible = false; rings[k] = s
func _gild(pc: Sprite2D, fr: Sprite2D) -> void:
	var a := A.art_of(d)
	if not A._pics.has(A.motion(a)): await A.want([A.motion(a)])
	if not is_instance_valid(pc): return
	fr.scale *= 1.07; pc.material = A.living(a, Vector2(103, 142), true); fr.material = A.gilt(id); mats[0] = pc.material; mats[1] = fr.material
# ---------- what it can do is seen on its body (the owner: "understood at the first glance"); what cannot be guessed from the body (poison, drinking life, dodging, throwing spells back) keeps its badge as well
var behind: Node2D; var before: Node2D; var looks := {}
const GEAR := {"thorns": "thorns", "cleave": "cleave", "parry": "parry", "freezeAttacker": "frost"} # painted pieces behind the frame
const FILM := {"poison": 0, "lifesteal": 1, "deflect": 2, "spellDmg": 3, "shield": 4} # moving ones (shaders/trait.gdshader)
func _film(mode: int, near: bool, many: float, p: Node2D) -> Sprite2D:
	var q := Sprite2D.new(); q.texture = load("res://art/noise.png"); q.scale = Vector2(250, 250) / q.texture.get_size(); var w := ShaderMaterial.new(); w.shader = load("res://shaders/trait.gdshader")
	for v in [["noise", q.texture], ["mode", mode], ["front", near], ["seed", fmod(uid * 0.37, 1.0)], ["many", many], ["burst", 0.0]]: w.set_shader_parameter(v[0], v[1])
	q.material = w; p.add_child(q); return q
func _look(k: String, m: Dictionary) -> Array:
	if GEAR.has(k): var g := A.sprite(load("res://art/gear/%s.webp" % GEAR[k]), Vector2.ZERO, Vector2(260, 264), behind); return [g]
	if FILM.has(k): return [_film(FILM[k], true, minf(4.0, float(m.get(k, 1)) if m.get(k) is int else 1.0), before)] + ([_film(3, false, minf(4.0, float(m.get(k, 1))), behind)] if k == "spellDmg" else [])
	var l := [] # dodge: it is already half elsewhere
	for s in [-1.0, 1.0]:
		var n := Node2D.new(); behind.add_child(n); var a := A.sprite(A.pic(A.art_of(d)), Vector2(0, 2), Vector2(103, 142), n); a.material = (mats[0] as ShaderMaterial).duplicate(); A.sprite(load("res://art/frame.webp"), Vector2.ZERO, Vector2(134, 168), n); n.modulate = Color(0.75, 1.6, 1.4, 0.0); l.append(n)
		var w := n.create_tween().set_loops(); w.tween_property(n, "position", Vector2(33 * s, -3), 0.9).set_trans(Tween.TRANS_SINE); w.parallel().tween_property(n, "modulate:a", 0.62, 0.9); w.tween_property(n, "position", Vector2(12 * s, 0), 1.1).set_trans(Tween.TRANS_SINE); w.parallel().tween_property(n, "modulate:a", 0.12, 1.1)
	return l
func _looks(m: Dictionary) -> void:
	for k in GEAR.keys() + FILM.keys() + ["dodge"]:
		var on: bool = SB.T(m.get(k)) and (k == "shield" or not SB.T(m.get("silenced"))) and not SB.T(m.get("isLocation")); var id_ := "%s%s" % [k, m.get(k) if k == "spellDmg" else ""]
		if on and looks.get(k, [""])[0] == id_: continue
		if looks.has(k): # used up: it falls off
			for n in looks[k][1]:
				if is_inside_tree():
					var w := create_tween()
					if k == "shield": w.tween_property(n.material, "shader_parameter/burst", 1.0, 0.45).from(0.01) # the glass flies apart
					else: w.tween_property(n, "modulate:a", 0.0, 0.3)
					w.tween_callback(n.queue_free)
				else: n.queue_free()
			looks.erase(k)
		if on:
			looks[k] = [id_, _look(k, m)]
			if k == "shield" and is_inside_tree(): var b: Sprite2D = looks[k][1][0]; var full := b.scale; b.scale = full * 0.35; b.modulate.a = 0.0; var w := create_tween(); w.tween_property(b, "scale", full, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); w.parallel().tween_property(b, "modulate:a", 1.0, 0.2)
	if m.get("titan"): over.queue_redraw()
var winds := []; var blow := Vector2.ZERO # Flurry is wind round the body: two strands, one for each blow it still has this turn
func _wind(near: bool) -> void:
	var q := Sprite2D.new(); q.texture = load("res://art/noise.png"); q.scale = Vector2(250, 250) / q.texture.get_size(); var w := ShaderMaterial.new(); w.shader = load("res://shaders/wind.gdshader"); w.set_shader_parameter("noise", q.texture); w.set_shader_parameter("front", near); w.set_shader_parameter("seed", fmod(uid * 1.7, 6.28)); q.material = w; q.visible = false; body_.add_child(q); winds.append(q)
func _strands(m: Dictionary) -> void:
	var on: bool = SB.T(m.get("windfury")) and not SB.T(m.get("isLocation")); var n: int = 2 if not on or side != 0 or SB.T(m.get("sick")) else int(m.get("attacks", 2)); var to := Vector2(1.0 if n > 0 else 0.22, 1.0 if n > 1 else 0.0) if on else Vector2.ZERO
	if to == blow: return
	for q in winds: q.visible = true
	var w := create_tween() if is_inside_tree() else null; var put := func(v: Vector2):
		blow = v
		for q in winds: (q.material as ShaderMaterial).set_shader_parameter("strands", v); q.visible = v != Vector2.ZERO
	if w: w.tween_method(put, blow, to, 0.5)
	else: put.call(to)
func signs(m: Dictionary) -> Array: # the charms of what it can do now
	var l := []
	if SB.T(m.get("silenced")) or SB.T(m.get("isLocation")): return l
	if SB.T(m.get("sick")) and SB.T(m.get("charge")): l.append("charge") # only on the turn it comes; later it means nothing
	elif SB.T(m.get("sick")) and SB.T(m.get("rush")): l.append("rush")
	for k in [["poison", "poison"], ["lifesteal", "lifesteal"], ["dodge", "dodge"], ["deflect", "deflect"], ["dr", "deathrattle"], ["block", "block"], ["spellGrow", "spellGrow"], ["overheal", "overheal"]]:
		if SB.T(m.get(k[0])): l.append(k[1])
	if SB.T(d.get("pierceAttack")): l.append("piercing")
	for k in ["afterAttack", "endTurn", "adapt", "armorOnHit", "feast", "floodKeeper", "spellShuriken"]:
		if SB.T(d.get(k)): l.append("passive"); break
	return l
func _charms(m: Dictionary) -> void: # what it does: at most three charms on the lower edge, the rest is a number
	for c in charms.get_children(): c.queue_free()
	var l := signs(m)
	var n := mini(3, l.size()); var gap := 30.0 if n < 3 else 25.0; var big := 38.0 if n < 3 else 31.0
	for i in n: A.sprite(load("res://art/charms/%s.webp" % l[i]), Vector2((i - (n - 1) * 0.5) * gap, (76 if side == 0 else 67) + (0.0 if n < 3 or i == 1 else -3.0)), Vector2(big, big), charms)
	var bk := l.find("block")
	if bk >= 0 and bk < n: A.label(charms, Vector2((bk - (n - 1) * 0.5) * gap, (77 if side == 0 else 68)), 21, str(int(m.block)), Color.WHITE, 40)
	if SB.T(m.get("thorns")): A.label(charms, Vector2(58, -52), 24, str(int(m.thorns)), Color("ffb8a0"), 40)
	if l.size() > 3: A.label(charms, Vector2(0, 98), 15, "+%d" % (l.size() - 3), A.GOLD, 60)
func show_state(m: Dictionary) -> void:
	if home != Vector2.ZERO and not dead and state.has("atk") and is_inside_tree(): # what he gains is heard where he stands
		if m.atk > state.atk: A.at(home).sound("up_atk", 0.34)
		elif m.atk < state.atk: A.at(home).sound("down_atk", 0.30)
		elif m.get("maxHp", 0) > state.get("maxHp", 0): A.at(home).sound("up_hp", 0.30)
	state = m.duplicate()
	if atk_l: atk_l.text = str(int(m.atk)); atk_l.add_theme_color_override("font_color", Color("a6ee84") if m.atk > d.get("atk", 0) else Color.WHITE)
	set_hp(m.durability if m.get("isLocation") else m.hp); modulate.a = 0.8 if SB.T(m.get("stealth")) else 1.0; _charms(m); _strands(m); _looks(m)
	for k in rings: rings[k].visible = SB.T(m.get(k))
	back.queue_redraw(); over.queue_redraw()
func set_hp(n: int) -> void: hp_l.text = str(maxi(0, n)); hp_l.add_theme_color_override("font_color", Color("ffb59c") if n < state.get("maxHp", n) and not state.get("isLocation") else Color("a6ee84") if n > d.get("hp", n) else Color.WHITE)
func par(k: String, v: Variant) -> void:
	for m in mats: m.set_shader_parameter(k, v)
func set_ready(on: bool, hot_ := false) -> void:
	if on != ready_ or hot_ != hot: ready_ = on; hot = hot_; back.queue_redraw()
func _oval(c: Node2D, rx: float, ry: float, col: Color, w := 0.0, at := Vector2.ZERO) -> void:
	var p := PackedVector2Array()
	for i in 41: p.append(at + Vector2(cos(TAU * i / 40.0) * rx, sin(TAU * i / 40.0) * ry))
	if w > 0.0: c.draw_polyline(p, col, w, true)
	else: p.remove_at(40); c.draw_colored_polygon(p, col)
static var soft_: GradientTexture2D
static func soft() -> Texture2D:
	if soft_ == null: soft_ = GradientTexture2D.new(); soft_.width = 128; soft_.height = 128; soft_.fill = GradientTexture2D.FILL_RADIAL; soft_.fill_from = Vector2(0.5, 0.5); soft_.fill_to = Vector2(1.0, 0.5); var r := Gradient.new(); r.offsets = PackedFloat32Array([0.0, 0.45, 1.0]); r.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.62), Color(1, 1, 1, 0.0)]); soft_.gradient = r
	return soft_
func _draw_element(c: Node2D, col: Color) -> void: # its element shines along the inside of the frame
	# like coloured glass set in old metal, not like a neon tube: the colour is mixed with the warm light of the table, a dark seam holds it, it runs out softly into the picture, and a little light lies on it from above
	var warm := col.lerp(Color("a8814e"), 0.34); _oval(c, 46.0, 61.0, Color(0.08, 0.05, 0.03, 0.75), 2.4, Vector2(0, 2))
	for i in 10: _oval(c, 44.4 - i * 1.25, 59.4 - i * 1.25, Color(warm.darkened(0.10) if i < 2 else warm, 0.62 * pow(1.0 - i / 10.0, 1.7)), 2.0, Vector2(0, 2))
	c.draw_polyline(PackedVector2Array(range(0, 17).map(func(i): var a: float = PI * (1.14 + 0.045 * i); return Vector2(cos(a) * 44.0, sin(a) * 59.0 + 2.0))), Color(1.0, 0.95, 0.82, 0.34), 1.6, true)
func _draw_back() -> void:
	if looks.has("shield"): (looks.shield[1][0].material as ShaderMaterial).set_shader_parameter("many", 0.0 if ready_ or hot else 1.0) # its own light makes room for green and red
	if SB.T(state.get("golden")) and not (ready_ or hot): # a golden one has a light of its own
		for i in 7: _oval(back, 60 + i * 2.6, 75 + i * 2.6, Color(1.0, 0.78, 0.25, 0.42 - i * 0.055), 4.0)
	if ready_ or hot:
		var c := Color("ff6a3c") if hot else Color("9be34a")
		var out := 7.0 if looks.has("shield") else 0.0 # outside the dome
		for i in 6: _oval(back, 66 + out + i * 3.0, 83 + out + i * 3.0, Color(c, 0.75 - i * 0.12), 5.0)
func _draw_over() -> void:
	if SB.T(state.get("titan")) and not SB.T(state.get("silenced")): # a Colossus: three gems over its head, a used skill goes dark
		for i in 3:
			var c := Vector2((i - 1) * 23.0 + 3.0, -67.0 - (7.0 if i == 1 else 0.0)); var used: bool = int(state.get("titanUsed", 0)) & (1 << i) != 0; var r := 10.5; var P := PackedVector2Array([c + Vector2(0, -r * 1.25), c + Vector2(r, 0), c + Vector2(0, r * 1.25), c + Vector2(-r, 0)])
			if not used: over.draw_circle(c, 16.0, Color(0.72, 0.35, 1.0, 0.30))
			over.draw_colored_polygon(PackedVector2Array(Array(P).map(func(v): return c + (v - c) * 1.28)), Color("4a3312")); over.draw_colored_polygon(PackedVector2Array(Array(P).map(func(v): return c + (v - c) * 1.14)), Color("d9a850")); over.draw_colored_polygon(P, Color("2a2233") if used else Color("9a4dff"))
			over.draw_colored_polygon(PackedVector2Array([P[0], c, P[3]]), Color(1, 1, 1, 0.06 if used else 0.42)); over.draw_colored_polygon(PackedVector2Array([P[2], c, P[1]]), Color(0, 0, 0, 0.28))
	if SB.T(state.get("sick")) and not SB.T(state.get("charge")) and not SB.T(state.get("rush")) and not SB.T(state.get("isLocation")) and side == 0: # still asleep
		for i in 3: over.draw_string(A.title, Vector2(20 + i * 13, -46 - i * 13), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 20 + i * 5, Color(0.05, 0.04, 0.10, 0.55)); over.draw_string(A.title, Vector2(18 + i * 13, -48 - i * 13), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 20 + i * 5, Color(0.96, 0.92, 0.80, 0.95 - i * 0.16)) # breath, not a comic
