class_name CardFace
extends Control
# One card as it is held in the hand: 453 x 720 units (the size of the painted frame). Scale the node, never the parts.
const SIZE := Vector2(453, 720)
const FRAME_V2 := ["merchant", "gunslinger", "striker", "ninja", "grave_conductor", "clockwright"] # tools/tint_frames.py
const TEXT_W := 306.0
const TEXT_H := 146.0
const TRIBE_TH := {"Minion": "มินเนี่ยน", "Spell": "เวทมนตร์", "Secret": "กับดักลับ", "Weapon": "อาวุธ", "Location": "สถานที่", "Job Card": "การ์ดอาชีพ", "Job Quest": "เควสต์อาชีพ"}
const GEMS := {"common": Color("e8eef4"), "rare": Color("2f8dff"), "epic": Color("b23df0"), "legend": Color("ff9c1a")}
var id := ""; var uid := -1; var d := {}; var glow: Panel; var cost_l: Label; var _name := ""; var _fs := 34; var gold := false
static func make(card: String, cards: Dictionary, inst := {}) -> CardFace: var c := CardFace.new(); c.id = card; c.d = cards[card]; c.uid = inst.get("uid", -1); c._build(inst); return c
static func pics(x: Dictionary, golden := false) -> Array: return [A.art_of(x), frame(x)] + ([A.motion(A.art_of(x)), "frames/frame_golden"] if golden else [])
static func frame(x: Dictionary) -> String: var k := skin(x); return "frames/frame_%s%s" % [k, "_v2" if k in FRAME_V2 else ""]
static func skin(x: Dictionary) -> String: return "overlord" if x.get("overlordDrop") or x.get("overlordPower") else str(x.get("cardClass", "neutral")) if A.data.heroes.has(x.get("cardClass", "")) else "neutral"
func _tex(t: Texture2D, r: Rect2, cover := false) -> TextureRect:
	var n := TextureRect.new(); n.texture = t; n.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; n.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED; n.position = r.position; n.size = r.size; n.clip_contents = cover; n.mouse_filter = MOUSE_FILTER_IGNORE; n.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; add_child(n); return n
func _build(inst: Dictionary) -> void:
	size = SIZE; pivot_offset = SIZE * 0.5; mouse_filter = MOUSE_FILTER_IGNORE
	glow = Panel.new(); var g := StyleBoxFlat.new(); g.bg_color = Color(0.3, 1.0, 0.35, 0.0); g.set_corner_radius_all(30); g.shadow_color = Color(0.25, 1.0, 0.35, 0.85); g.shadow_size = 26; glow.add_theme_stylebox_override("panel", g); glow.position = Vector2(14, 34); glow.size = Vector2(425, 660); glow.mouse_filter = MOUSE_FILTER_IGNORE; glow.visible = false; add_child(glow)
	gold = SB.T(inst.get("golden")); var pc := _tex(A.pic(A.art_of(d)), Rect2(38, 50, 377, 356), true); var fr := _tex(A.pic("frames/frame_golden" if gold else frame(d)), Rect2(Vector2.ZERO, SIZE))
	if gold: _gild(pc, fr)
	var gem := Panel.new(); var s := StyleBoxFlat.new(); s.bg_color = GEMS.get(rarity(d, id), Color.WHITE); s.set_corner_radius_all(20); s.border_color = Color("e8c476"); s.set_border_width_all(5); s.shadow_size = 5; s.shadow_color = Color(0, 0, 0, 0.7); gem.add_theme_stylebox_override("panel", s); gem.size = Vector2(34, 34); gem.position = Vector2(209, 446); gem.mouse_filter = MOUSE_FILTER_IGNORE; add_child(gem)
	var cut := A.pieces(A.text_of(d), A.bold); var tw := TEXT_W if d.type in ["minion", "weapon", "location"] else TEXT_W + 20.0; tw = tw if not SB.T(inst.get("golden")) else 288.0; _fs = 44 # as large as fits between the ornaments, the plate below and the two badges
	while _fs > 18 and (A.fold(cut, tw, _fs).size() * (A.bold.get_height(_fs) - 1.0) > TEXT_H or cut.any(func(q): return q != null and q[2] * _fs > tw * 100.0)): _fs -= 1
	var t := "\n".join(A.fold(cut, tw, _fs))
	var r := RichTextLabel.new(); r.bbcode_enabled = true; r.scroll_active = false; r.fit_content = false; r.mouse_filter = MOUSE_FILTER_IGNORE; r.add_theme_font_override("normal_font", A.body); r.add_theme_font_override("bold_font", A.bold); r.add_theme_font_size_override("normal_font_size", _fs); r.add_theme_font_size_override("bold_font_size", _fs); r.add_theme_color_override("default_color", Color("f7ecd2") if gold else A.INK); r.add_theme_constant_override("line_separation", -1)
	r.text = "[center]" + A.drawn(t, _fs).replace("[b]", "[b][color=#ffd36a]" if gold else "[b][color=#6e1606]").replace("[/b]", "[/color][/b]") + "[/center]"; r.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; r.autowrap_mode = TextServer.AUTOWRAP_OFF; r.position = Vector2(226.5 - 190, 483); r.size = Vector2(380, 154); add_child(r)
	A.label(self, Vector2(226, 666), 28, kind(d), A.GOLD, 200)
	_tex(load("res://art/badge_mana2.webp"), Rect2(-18, -4, 104, 118)); cost_l = A.label(self, Vector2(34, 54), 62, str(int(d.get("cost", 0))), Color.WHITE, 130)
	var a: int = d.get("atk", 0) + inst.get("bonusAtk", 0) + inst.get("atkBuff", 0); var h: int = d.get("hp", d.get("durability", 2)) + inst.get("bonusDur", 0) + inst.get("hpBuff", 0)
	if d.type in ["minion", "weapon"]: _tex(load("res://art/badge_atk2.webp"), Rect2(-32, 590, 132, 132)); _n(A.label(self, Vector2(36, 652), 58, str(a), Color.WHITE, 130), a, d.get("atk", 0))
	if d.type == "minion": _tex(load("res://art/badge_hp.webp"), Rect2(362, 588, 122, 136)); _n(A.label(self, Vector2(423, 664), 58, str(h), Color.WHITE, 130), h, d.get("hp", 0))
	elif d.type in ["weapon", "location"]: _tex(load("res://art/badge_dur.webp"), Rect2(362, 590, 124, 132)); A.label(self, Vector2(424, 658), 58, str(h), Color.WHITE, 130)
	var e = sign_of(d)
	if A.ELEM.has(e): _tex(load("res://art/el9_%s.webp" % e), Rect2(376, 6, 92, 92))
	_name = str(d.name).replace("&amp;", "&")
	var over := Control.new(); over.size = SIZE; over.mouse_filter = MOUSE_FILTER_IGNORE; over.draw.connect(_draw_name.bind(over)); add_child(over)
func _gild(pc: TextureRect, fr: TextureRect) -> void: # at once when its map is here, else as soon as it has come
	var a := A.art_of(d); var need := pics(d, true)
	if need.any(func(k): return not A._pics.has(k)): await A.want(need)
	if is_instance_valid(pc): pc.material = A.living(a, pc.size); fr.texture = A.pic("frames/frame_golden"); fr.material = A.gilt(id)
func _n(l: Label, now: int, was: int) -> void: l.add_theme_color_override("font_color", Color("8dff7a") if now > was else Color.WHITE)
func _draw_name(o: Control) -> void: # the letters follow the painted ribbon
	var f := A.title; var fs := 38
	while fs > 21 and f.get_string_size(_name, 0, -1, fs).x > 330: fs -= 1
	var w := f.get_string_size(_name, 0, -1, fs).x; var x := -w * 0.5
	for pass_ in 2:
		x = -w * 0.5
		for i in _name.length():
			var cw := f.get_string_size(_name.substr(i, 1), 0, -1, fs).x; var m := x + cw * 0.5; var y := 414.0 + m * m * 0.00072
			o.draw_set_transform(Vector2(226.0 + m, y), m * 0.00144 * 0.9)
			if pass_ == 0: o.draw_char_outline(f, Vector2(-cw * 0.5, 0), _name[i], fs, 12, Color(0.12, 0.06, 0.02))
			else: o.draw_char(f, Vector2(-cw * 0.5, 0), _name[i], fs, Color("fff3d6"))
			x += cw
	o.draw_set_transform(Vector2.ZERO)
static func rarity(x: Dictionary, id_ := "") -> String: var r = A.data.rarity.get(id_, x.get("rarity", "common")); return "legend" if x.get("overlordDrop") or r == "legendary" else str(r)
static func kind(x: Dictionary) -> String:
	var k: String = {"minion": x.get("tribe", "Minion") if x.get("tribe") else "Minion", "spell": "Secret" if x.get("isSecret") else A.ELEM_NAME[x.elem][0] if x.get("elem") else "Spell", "weapon": "Weapon", "location": "Location", "hero": "Job Card", "quest": "Job Quest"}.get(x.type, "")
	if A.th and x.type == "spell" and x.get("elem") and not x.get("isSecret"): return A.ELEM_NAME[x.elem][1] # the school of a Spell (the owner, 1 Jan 2027)
	return TRIBE_TH.get(k, A.data.thai.tribes.get(k, k)) if A.th else k
func set_cost(now: int) -> void: var was: int = d.get("cost", 0); cost_l.text = str(now); cost_l.add_theme_color_override("font_color", Color("8dff7a") if now < was else Color("ff8a78") if now > was else Color.WHITE)
# ---------- what the words on the card mean: one line each, beside it ----------
const LIVE := ["taunt", "shield", "charge", "rush", "lifesteal", "cleave", "thorns", "block", "dodge", "parry", "deflect", "poison", "stealth", "windfury", "reborn", "elusive", "frozen", "bleed"]
static func sign_of(d: Dictionary) -> Variant: # its element; what it hits with is what the sign says
	if d.get("type") in ["minion", "weapon"]: return d.get("elem")
	for k in ["effect", "battlecry", "locEffect"]: if d.get(k) is Dictionary and d[k].get("elem"): return d[k].elem # a spell wears a sign only when its damage has an element
	return null
static func words_of(k: String, m = null) -> Array: # k: a card or the name of a Hero Power; m: the minion as it stands there now
	var l: Array = (A.data.thai.kws.get(k, []) as Array).duplicate()
	if m != null:
		if SB.T(m.get("silenced")): l.clear()
		l = l.filter(func(w): return not w in LIVE or SB.T(m.get(w)))
		for w in LIVE:
			if SB.T(m.get(w)) and not w in l: l.append(w)
	return l
static func notes(l: Array, x: Dictionary, w := 380.0) -> Control:
	var c := Control.new(); c.mouse_filter = MOUSE_FILTER_IGNORE; var bg := Panel.new(); bg.mouse_filter = MOUSE_FILTER_IGNORE; bg.add_theme_stylebox_override("panel", A.leather()); c.add_child(bg); var y := 26.0
	for k in l.slice(0, 6):
		var q: Array = A.data.thai.kw[k]; var v = x.get(k)
		var t: String = q[3] if A.th else q[1]
		if (v is int or v is float) and int(v) > 0: t = RegEx.create_from_string("\\bX\\b").sub(t, str(int(v)), true)
		for part in [[q[2] if A.th else q[0], A.title, 25, A.GOLD], [A.wrap(t, w - 58.0, 23, A.body), A.body, 23, Color("fff8ea")]]:
			var n := Label.new(); n.text = part[0]; n.add_theme_font_override("font", part[1]); n.add_theme_font_size_override("font_size", part[2]); n.add_theme_color_override("font_color", part[3]); n.add_theme_constant_override("line_spacing", 0); n.mouse_filter = MOUSE_FILTER_IGNORE; n.position = Vector2(29, y); c.add_child(n); y += (str(part[0]).count("\n") + 1) * maxf((part[1] as Font).get_height(part[2]), A.bold.get_height(part[2]))
		y += 10.0
	c.size = Vector2(w, y + 16.0); bg.size = c.size; return c
