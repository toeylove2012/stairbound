class_name Unit
extends Node2D
# A minion (or Location) on the board. It shows what it is told: `show_state` copies the numbers of the rules, `set_hp` only what an event has told so far.
# Its look is the owner's picture of 2 Jan 2027 (tools/look/owner/match.jpg): each one in the frame of its own world, its element on the crown, one plate at the foot.
var uid := 0; var side := 0; var id := ""; var d := {}; var home := Vector2.ZERO; var mats := []; var atk_l: Label; var hp_l: Label; var back: Node2D; var over: Node2D; var state := {}; var ready_ := false; var dead := false; var hot := false
static var shader: Shader
static func make(m: Dictionary, cards: Dictionary) -> Unit: var u := Unit.new(); u.uid = m.uid; u.side = m.side; u.id = m.id; u.d = cards[m.id]; u._build(m); return u
const K := 1.1 # how big a minion stands on the table
const H := 169.0 # a frame is 169 high, as wide as it was painted
const FR := "res://art/fr/%s.webp"
var body_: Node2D; var rings := {}; var charms: Node2D; var theme := "bolt"; var box := Vector2(132, 169); var art: Sprite2D; var frame_: Sprite2D; var plate: Sprite2D; var plate_k := ""
# which world is it from? Its element, then its tribe, then its class. A legend (and only a legend) wears the iron with the four stars, in gold light.
const WORLD := {"fire": "forge", "water": "sea", "wood": "forest", "holy": "holy", "wind": "storm", "lightning": "storm", "earth": "stone", "shadow": "shadow"}
const PEOPLE := {"Undead": "crypt", "Plant": "forest", "Angel": "holy", "Insect": "forest"}
const CLASS := {"magician": "rune", "glasswright": "rune", "acolyte": "holy", "archer": "forest", "ninja": "shadow", "thief": "shadow", "grave_conductor": "crypt", "infernal_chef": "forge", "novice": "stone", "striker": "stone"}
const COLD := ["ice", "frost", "glacier", "hail", "winter", "frozen", "stopped lake"]
const KNIGHT := ["armor", "aldous", "guard", "sentinel", "knight", "doorman", "sentry"]
static func world(x: Dictionary, k: String) -> String:
	if x.get("type") == "location": return "stone"
	if CardFace.rarity(x, k) == "legend": return "iron"
	var n := str(x.get("name", "")).to_lower(); var e = x.get("elem"); var t = x.get("tribe")
	if e == "water" and COLD.any(func(w): return w in n): return "ice"
	if t == "Undead" and e in [null, "shadow"]: return "crypt"
	if e in [null, "shadow", "holy"] and KNIGHT.any(func(w): return w in n): return "rune"
	return WORLD[e] if WORLD.has(e) else PEOPLE[t] if PEOPLE.has(t) else CLASS.get(x.get("cardClass", ""), "bolt")
func _mat(n: Sprite2D, window := "") -> void: # window: the mask of the frame whose picture this is
	if shader == null: shader = load("res://shaders/card.gdshader")
	var m := ShaderMaterial.new(); m.shader = shader; m.set_shader_parameter("noise", load("res://art/noise.png")); m.set_shader_parameter("oval", false); m.set_shader_parameter("cut", window != ""); m.set_shader_parameter("lamp", 0.7 if window != "" else 0.0); m.set_shader_parameter("day", A.day(d) if window != "" else 0.0)
	if window != "": var t := n.texture.get_size(); var k := 0.96; var r := box.x / box.y; m.set_shader_parameter("window", load(FR % (window + "_in"))); m.set_shader_parameter("crop", Vector2(k * minf(1.0, t.y * r / t.x), k * minf(1.0, t.x / r / t.y))); m.set_shader_parameter("mid", Vector2(0.5, 0.5))
	n.material = m; mats.append(m)
func _at(k: String, at: Vector2, big: Vector2, p: Node2D) -> Sprite2D: return A.sprite(load("res://art/%s.webp" % k), at, big, p)
func _build(m: Dictionary) -> void:
	var loc: bool = SB.T(m.get("isLocation")); theme = world(d, id); var fr: Texture2D = load(FR % theme); box = Vector2(fr.get_width() * H / fr.get_height(), H)
	body_ = Node2D.new(); body_.scale = Vector2.ONE * K; add_child(body_); back = Node2D.new(); back.draw.connect(_draw_back); body_.add_child(back); behind = Node2D.new(); behind.z_index = -1; back.z_index = -1; body_.add_child(behind); # under every minion: it never hides a neighbour's numbers
	_wind(false)
	for q in [[Vector2(7, 84), Vector2(212, 70), 0.42], [Vector2(3, 86), Vector2(160, 36), 0.72]]: var g := A.sprite(soft(), q[0], q[1], behind); g.modulate = Color(0.02, 0.02, 0.06, q[2]) # he stands on the stone: a tight shadow where he touches it, a wide one around
	rings["reborn"] = _at("st/reborn", Vector2(0, 1), box * Vector2(1.24, 1.16), behind); var el_ := A.sprite(fr, Vector2.ZERO, box * 1.09, behind); el_.modulate = Color(0.55, 0.30, 1.0, 0.75); rings["elusive"] = el_
	var sh := A.sprite(fr, Vector2(5, 9), box * 1.02, body_); sh.modulate = Color(0, 0, 0, 0.5)
	art = A.sprite(A.pic(A.art_of(d)), Vector2.ZERO, box, body_); _mat(art, theme); frame_ = A.sprite(fr, Vector2.ZERO, box, body_); _mat(frame_)
	if theme == "iron": mats[1].set_shader_parameter("tone", Vector3(1.34, 1.10, 0.78))
	if SB.T(m.get("golden")) and not loc: _gild()
	rings["bleed"] = _at("st/bleed", Vector2(2, 2), Vector2(66, 97), body_); rings["silenced"] = _at("st/silenced", Vector2(0, -2), box * Vector2(0.98, 0.92), body_)
	var smoke := Node2D.new(); body_.add_child(smoke); rings["stealth"] = smoke
	for q in [[Vector2(0, 8), Vector2(196, 196), 0.95], [Vector2(0, 30), Vector2(-206, 170), 0.8]]: _at("st/smoke", q[0], q[1], smoke).modulate.a = q[2]
	rings["frozen"] = _at("st/frozen", Vector2(0, 0), box * Vector2(1.10, 1.07), body_); rings["taunt"] = _at("st/taunt", Vector2(0, -1), box * Vector2(1.13, 1.05), body_)
	_wind(true); before = Node2D.new(); body_.add_child(before); over = Node2D.new(); over.draw.connect(_draw_over); body_.add_child(over); charms = Node2D.new(); body_.add_child(charms)
	var e = SB.elementOf(d)
	if A.ELEM.has(e): var c := Vector2(box.x * 0.5 - 6.0, -box.y * 0.5 + 8.0); A.sprite(soft(), c, Vector2(76, 76), body_).modulate = Color(0, 0, 0, 0.6); A.sprite(load("res://art/el9_%s.webp" % e), c, Vector2(48, 48), body_) # its element: large (the owner: "too small"), on the upper right corner as on its card, never over its face (2 Jan 2027 13:53)
	if loc: plate = _at("ui/bar_loc", Vector2(0, 77), Vector2(74, 48), body_)
	else: plate = Sprite2D.new(); plate.position = Vector2(0, 80); plate.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; body_.add_child(plate); atk_l = A.label(body_, Vector2(-25, 79), 30, "", Color.WHITE, 90)
	hp_l = A.label(body_, Vector2(0 if loc else 27, 79), 30, "", Color.WHITE, 90); show_state(m)
func _gild() -> void: # its own frame turns to gold, its picture lives
	frame_.material = A.gilt(id); frame_.material.set_shader_parameter("all", true); mats[1] = frame_.material; var a := A.art_of(d)
	if not A._pics.has(A.motion(a)): await A.want([A.motion(a)])
	if not is_instance_valid(art): return
	var m := A.living(a, box, false); m.set_shader_parameter("whole", false); m.set_shader_parameter("cut", true); m.set_shader_parameter("window", load(FR % (theme + "_in"))); m.set_shader_parameter("crop", mats[0].get_shader_parameter("crop")); art.material = m; mats[0] = m; _mood()
# ---------- what it can do is seen on its body (the owner: "understood at the first glance"); what cannot be guessed from the body keeps its badge as well
var behind: Node2D; var before: Node2D; var looks := {}
const GEAR := ["thorns", "cleave", "parry", "freezeAttacker"] # painted pieces round the frame
const FILM := {"deflect": 2, "spellDmg": 3, "shield": 4} # moving ones (shaders/trait.gdshader)
func _film(mode: int, near: bool, many: float, p: Node2D) -> Sprite2D:
	var q := Sprite2D.new(); q.texture = load("res://art/noise.png"); q.scale = Vector2(250, 250) / q.texture.get_size(); var w := ShaderMaterial.new(); w.shader = load("res://shaders/trait.gdshader")
	for v in [["noise", q.texture], ["mode", mode], ["front", near], ["seed", fmod(uid * 0.37, 1.0)], ["many", many], ["burst", 0.0]]: w.set_shader_parameter(v[0], v[1])
	q.material = w; p.add_child(q); return q
func _look(k: String, m: Dictionary) -> Array:
	match k:
		"thorns": return [_at("st/thorns", Vector2(0, 0), box * Vector2(1.17, 1.10), before)]
		"freezeAttacker": var f := _at("st/frozen", Vector2(0, 2), box * Vector2(1.24, 1.16), behind); f.modulate = Color(0.85, 0.95, 1.1, 0.95); return [f]
		"parry": var g := _at("st/sword", Vector2(4, 44), Vector2(206, 58), before); g.rotation = -0.16; return [g]
		"cleave":
			var o := []
			for s in [-1.0, 1.0]: var x := _at("st/axe", Vector2(s * (box.x * 0.5 + 17.0), -4), Vector2(s * 92.0, 164), behind); x.rotation = s * 0.14; o.append(x)
			return o
	if FILM.has(k): return [_film(FILM[k], true, minf(4.0, float(m.get(k, 1)) if m.get(k) is int else 1.0), before)] + ([_film(3, false, minf(4.0, float(m.get(k, 1))), behind)] if k == "spellDmg" else [])
	var l := [] # dodge: it is already half elsewhere
	for s in [-1.0, 1.0]:
		var n := Node2D.new(); behind.add_child(n); var a := A.sprite(art.texture, Vector2.ZERO, box, n); a.material = (mats[0] as ShaderMaterial).duplicate(); A.sprite(frame_.texture, Vector2.ZERO, box, n); n.modulate = Color(0.75, 1.6, 1.4, 0.0); l.append(n)
		var w := n.create_tween().set_loops(); w.tween_property(n, "position", Vector2(33 * s, -3), 0.9).set_trans(Tween.TRANS_SINE); w.parallel().tween_property(n, "modulate:a", 0.62, 0.9); w.tween_property(n, "position", Vector2(12 * s, 0), 1.1).set_trans(Tween.TRANS_SINE); w.parallel().tween_property(n, "modulate:a", 0.12, 1.1)
	return l
func _looks(m: Dictionary) -> void:
	for k in GEAR + FILM.keys() + ["dodge"]:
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
func _charms(m: Dictionary) -> void: # what it does: at most two charms on the left edge, the rest is a number (a long press tells everything)
	for c in charms.get_children(): c.queue_free()
	var l := signs(m); var n := mini(2, l.size()); var x := -box.x * 0.5 + 1.0
	for i in n:
		var at := Vector2(x, 36 - i * 41); A.sprite(soft(), at + Vector2(1, 3), Vector2(58, 58), charms).modulate = Color(0, 0, 0, 0.75); A.sprite(load("res://art/charms/%s.webp" % l[i]), at, Vector2(40, 40), charms)
		if l[i] == "block": A.label(charms, at + Vector2(0, 1), 21, str(int(m.block)), Color.WHITE, 40)
	if SB.T(m.get("thorns")) and not SB.T(m.get("silenced")): A.label(charms, Vector2(box.x * 0.5 - 2.0, 24), 25, str(int(m.thorns)), Color("ffb8a0"), 40)
	if l.size() > 2: A.label(charms, Vector2(x + 1.0, 62), 16, "+%d" % (l.size() - 2), A.GOLD, 60)
func _mood() -> void: # asleep, frozen or silenced: seen in the light on its picture, not in letters
	if mats.size() < 2: return
	var mute := SB.T(state.get("silenced")); var ice := SB.T(state.get("frozen")); var asleep: bool = SB.T(state.get("sick")) and not SB.T(state.get("charge")) and not SB.T(state.get("rush")) and not SB.T(state.get("isLocation")) and side == 0
	mats[0].set_shader_parameter("pale", 0.85 if mute else 0.55 if ice else 0.40 if asleep else 0.0); var t := Vector3(0.62, 0.62, 0.68) if mute else Vector3(0.72, 1.0, 1.42) if ice else Vector3(0.66, 0.70, 0.86) if asleep else Vector3.ONE; t *= 0.66 if SB.T(state.get("stealth")) else 1.0; mats[0].set_shader_parameter("tone", t)
func _plate(m: Dictionary) -> void: # green half: poison; pink half: it drinks life; riveted: Taunt
	if atk_l == null: return
	var mute := SB.T(m.get("silenced")); var k := "bar" + ("_t" if SB.T(m.get("taunt")) else "") + ("_" + ("p" if SB.T(m.get("poison")) else "") + ("l" if SB.T(m.get("lifesteal")) else "") if not mute and (SB.T(m.get("poison")) or SB.T(m.get("lifesteal"))) else "")
	if k == plate_k: return
	plate_k = k; plate.texture = load("res://art/ui/%s.webp" % k); plate.scale = (Vector2(122, 60) if "_t" in k else Vector2(112, 45)) / plate.texture.get_size()
func show_state(m: Dictionary) -> void:
	if home != Vector2.ZERO and not dead and state.has("atk") and is_inside_tree(): # what he gains is heard where he stands
		if m.atk > state.atk: A.at(home).sound("up_atk", 0.34)
		elif m.atk < state.atk: A.at(home).sound("down_atk", 0.30)
		elif m.get("maxHp", 0) > state.get("maxHp", 0): A.at(home).sound("up_hp", 0.30)
	state = m.duplicate()
	if atk_l: atk_l.text = str(int(m.atk)); atk_l.add_theme_color_override("font_color", Color("9dff7a") if m.atk > d.get("atk", 0) else Color.WHITE)
	set_hp(m.durability if m.get("isLocation") else m.hp); modulate.a = 0.8 if SB.T(m.get("stealth")) else 1.0; _charms(m); _strands(m); _looks(m); _plate(m); _mood()
	for k in rings: rings[k].visible = SB.T(m.get(k))
	back.queue_redraw(); over.queue_redraw()
func set_hp(n: int) -> void: hp_l.text = str(maxi(0, n)); hp_l.add_theme_color_override("font_color", Color("ffd95a") if n < state.get("maxHp", n) and not state.get("isLocation") else Color("9dff7a") if n > d.get("hp", n) else Color.WHITE)
func par(k: String, v: Variant) -> void:
	for m in mats: m.set_shader_parameter(k, v)
var hit_ := false # will be hurt if the player lets go now: a red edge, neighbours of a Cleave too
func set_ready(on: bool, hot_ := false, hit := false) -> void:
	if on != ready_ or hot_ != hot or hit != hit_: ready_ = on; hot = hot_; hit_ = hit; back.queue_redraw()
func _oval(c: Node2D, rx: float, ry: float, col: Color, w := 0.0, at := Vector2.ZERO) -> void:
	var p := PackedVector2Array()
	for i in 41: p.append(at + Vector2(cos(TAU * i / 40.0) * rx, sin(TAU * i / 40.0) * ry))
	if w > 0.0: c.draw_polyline(p, col, w, true)
	else: p.remove_at(40); c.draw_colored_polygon(p, col)
static var soft_: GradientTexture2D
static func soft() -> Texture2D:
	if soft_ == null: soft_ = GradientTexture2D.new(); soft_.width = 128; soft_.height = 128; soft_.fill = GradientTexture2D.FILL_RADIAL; soft_.fill_from = Vector2(0.5, 0.5); soft_.fill_to = Vector2(1.0, 0.5); var r := Gradient.new(); r.offsets = PackedFloat32Array([0.0, 0.45, 1.0]); r.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.62), Color(1, 1, 1, 0.0)]); soft_.gradient = r
	return soft_
static var glow_: StyleBoxFlat
func _halo(col: Color, n: int, step: float, first := 2.0) -> void:
	if glow_ == null: glow_ = StyleBoxFlat.new()
	for i in range(n - 1, -1, -1): glow_.bg_color = col if i == 0 else Color(col, col.a * 0.55 * pow(1.0 - float(i) / n, 1.3)); glow_.set_corner_radius_all(int(7 + i * step)); back.draw_style_box(glow_, Rect2(-box * 0.5 + Vector2(3, 5), box - Vector2(6, 6)).grow(first + i * step))
func _draw_back() -> void:
	if looks.has("shield"): (looks.shield[1][0].material as ShaderMaterial).set_shader_parameter("many", 0.0 if ready_ or hot or hit_ else 1.0) # its own light makes room for green and red
	if hit_: _halo(Color("ff2418"), 8, 3.4, 9.0 if looks.has("shield") else 4.0)
	elif ready_ or hot: _halo(Color("ff6a3c") if hot else Color("9be34a"), 7, 3.0, 9.0 if looks.has("shield") else 3.0)
	elif SB.T(state.get("golden")): _halo(Color(1.0, 0.78, 0.25, 0.6), 6, 2.8, 1.0) # a golden one has a light of its own
func _draw_over() -> void:
	if SB.T(state.get("titan")) and not SB.T(state.get("silenced")): # a Colossus: three gems over its head, a used skill goes dark
		for i in 3:
			var c := Vector2((i - 1) * 24.0 - 8.0, -66.0 - (6.0 if i == 1 else 0.0)); var used: bool = int(state.get("titanUsed", 0)) & (1 << i) != 0; var r := 10.5; var P := PackedVector2Array([c + Vector2(0, -r * 1.25), c + Vector2(r, 0), c + Vector2(0, r * 1.25), c + Vector2(-r, 0)])
			if not used: over.draw_circle(c, 16.0, Color(0.72, 0.35, 1.0, 0.30))
			over.draw_colored_polygon(PackedVector2Array(Array(P).map(func(v): return c + (v - c) * 1.28)), Color("4a3312")); over.draw_colored_polygon(PackedVector2Array(Array(P).map(func(v): return c + (v - c) * 1.14)), Color("d9a850")); over.draw_colored_polygon(P, Color("2a2233") if used else Color("9a4dff"))
			over.draw_colored_polygon(PackedVector2Array([P[0], c, P[3]]), Color(1, 1, 1, 0.06 if used else 0.42)); over.draw_colored_polygon(PackedVector2Array([P[2], c, P[1]]), Color(0, 0, 0, 0.28))
