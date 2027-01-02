class_name CardFace
extends Control
# One card as it is held in the hand: 453 x 720 units (the size of the painted frame). Scale the node, never the parts.
const SIZE := Vector2(453, 720)
const TEXT_W := 312.0
const TEXT_H := 152.0
const TRIBE_TH := {"Minion": "มินเนี่ยน", "Spell": "เวทมนตร์", "Secret": "กับดักลับ", "Weapon": "อาวุธ", "Location": "สถานที่", "Job Card": "การ์ดอาชีพ", "Job Quest": "เควสต์อาชีพ"}
# one colour for each class: the frame is painted once, in silver (shaders/cardtint.gdshader)
const GEMS := {"common": Color("e8eef4"), "rare": Color("2f8dff"), "epic": Color("b23df0"), "legend": Color("ffc23a")}
const DYE := {"neutral": Color(0.36, 0.31, 0.47), "swordsman": Color(0.50, 0.27, 0.16), "magician": Color(0.17, 0.35, 0.62), "archer": Color(0.24, 0.42, 0.22), "thief": Color(0.42, 0.22, 0.52), "acolyte": Color(0.62, 0.54, 0.34), "merchant": Color(0.58, 0.40, 0.16), "novice": Color(0.36, 0.44, 0.48), "striker": Color(0.60, 0.24, 0.20), "ninja": Color(0.24, 0.27, 0.34), "gunslinger": Color(0.46, 0.36, 0.28), "clockwright": Color(0.52, 0.42, 0.22), "glasswright": Color(0.20, 0.50, 0.52), "infernal_chef": Color(0.62, 0.28, 0.12), "grave_conductor": Color(0.28, 0.40, 0.36), "overlord": Color(0.40, 0.10, 0.16)}
var id := ""; var uid := -1; var d := {}; var glow: Panel; var cost_l: Label; var _fs := 34; var gold := false; var nums := Rect2()
static func make(card: String, cards: Dictionary, inst := {}) -> CardFace: var c := CardFace.new(); c.id = card; c.d = cards[card]; c.uid = inst.get("uid", -1); c._build(inst); return c
static func pics(x: Dictionary, golden := false) -> Array: return [A.art_of(x)] + ([A.motion(A.art_of(x))] if golden else [])
static func skin(x: Dictionary) -> String: return "overlord" if x.get("overlordDrop") or x.get("overlordPower") else str(x.get("cardClass", "neutral")) if DYE.has(x.get("cardClass", "")) else "neutral"
func _tex(t: Texture2D, r: Rect2, cover := false) -> TextureRect:
	var n := TextureRect.new(); n.texture = t; n.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; n.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED; n.position = r.position; n.size = r.size; n.clip_contents = cover; n.mouse_filter = MOUSE_FILTER_IGNORE; n.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; add_child(n); return n
func _build(inst: Dictionary) -> void: # the owner's card (2 Jan 2027, tools/look/owner/cards.jpg): the price hangs at the corner, the numbers of the body stand in the picture (_stats)
	size = SIZE; pivot_offset = SIZE * 0.5; mouse_filter = MOUSE_FILTER_IGNORE
	glow = Panel.new(); var g := StyleBoxFlat.new(); g.bg_color = Color(0.3, 1.0, 0.35, 0.0); g.set_corner_radius_all(26); g.shadow_color = Color(0.25, 1.0, 0.35, 0.85); g.shadow_size = 26; glow.add_theme_stylebox_override("panel", g); glow.position = Vector2(4, 6); glow.size = Vector2(445, 708); glow.mouse_filter = MOUSE_FILTER_IGNORE; glow.visible = false; add_child(glow)
	gold = SB.T(inst.get("golden")); var rare := rarity(d, id); var rich := rare == "legend" or gold; var body: bool = d.type in ["minion", "weapon", "location"]
	var pc := _tex(A.pic(A.art_of(d)), Rect2(88, 18, 348, 430), true); var fr := _tex(load("res://art/cd/%s.webp" % ("legend" if rich else "weapon" if d.type == "weapon" else "minion" if body else "spell")), Rect2(Vector2.ZERO, SIZE)); fr.stretch_mode = TextureRect.STRETCH_SCALE
	if not rich: var m := ShaderMaterial.new(); m.shader = load("res://shaders/cardtint.gdshader"); var k: Color = DYE[skin(d)]; m.set_shader_parameter("col", Vector3(k.r, k.g, k.b)); fr.material = m
	art_ = ShaderMaterial.new(); art_.shader = load("res://shaders/cardart.gdshader"); art_.set_shader_parameter("day", A.day(d)); art_.set_shader_parameter("seed_", fmod(absf(float(id.hash())), 100.0)); pc.material = art_
	if gold: _gild(pc, fr)
	var many: int = {"common": 1, "rare": 2, "epic": 3, "legend": 3}.get(rare, 1)
	for i in many: _tex(load("res://art/cd/gem_%s.webp" % (rare if rare in ["rare", "epic", "legend"] else "common")), Rect2(33, 514 - i * 50, 49, 53))
	_name()
	var cut := A.pieces(A.text_of(d), A.bold); var tw := TEXT_W - (18.0 if rich else 0.0); _fs = 44 # as large as fits into the dark panel
	while _fs > 18 and (A.fold(cut, tw, _fs).size() * (A.bold.get_height(_fs) - 1.0) > TEXT_H or cut.any(func(q): return q != null and q[2] * _fs > tw * 100.0)): _fs -= 1
	var t := "\n".join(A.fold(cut, tw, _fs))
	var r := RichTextLabel.new(); r.bbcode_enabled = true; r.scroll_active = false; r.fit_content = false; r.mouse_filter = MOUSE_FILTER_IGNORE; r.add_theme_font_override("normal_font", A.body); r.add_theme_font_override("bold_font", A.bold); r.add_theme_font_size_override("normal_font_size", _fs); r.add_theme_font_size_override("bold_font_size", _fs); r.add_theme_color_override("default_color", Color("f4f2ee")); r.add_theme_constant_override("line_separation", -1); r.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8)); r.add_theme_constant_override("shadow_offset_y", 2); r.add_theme_constant_override("shadow_offset_x", 0)
	r.text = A.drawn(t, _fs).replace("[b]", "[b][color=#ffc46b]").replace("[/b]", "[/color][/b]"); r.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; r.autowrap_mode = TextServer.AUTOWRAP_OFF; r.position = Vector2(108, 529 - (5 if rich else 0)); r.size = Vector2(340, 160); add_child(r)
	if body: # the foot of the picture lies in the shade, for the numbers
		var sh := _tex(shade(), Rect2(88, 296, 348, 152)); sh.stretch_mode = TextureRect.STRETCH_SCALE
	var what := kind(d) # a tribe, a trap, a place: what the other cards speak of
	if what != "" and not what in ["Minion", "Spell", "Weapon", TRIBE_TH.Minion, TRIBE_TH.Spell, TRIBE_TH.Weapon] and not (d.type == "spell" and not d.get("isSecret") and sign_of(d) != null): var kl := A.label(self, Vector2(263, 424), 23, what, Color("ffe9c0"), 320); kl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	price = _tex(load("res://art/cd/price.webp"), Rect2(-22, -32, 126, 142)); cost_l = A.label(self, Vector2(41, 43), 54, str(int(d.get("cost", 0))), Color.WHITE, 130)
	var a: int = d.get("atk", 0) + inst.get("bonusAtk", 0) + inst.get("atkBuff", 0); var h: int = d.get("hp", d.get("durability", 2)) + inst.get("bonusDur", 0) + inst.get("hpBuff", 0)
	if d.type in ["minion", "weapon", "location"]: _stats(a, h)
	else: _tex(load("res://art/cd/spellbook.webp"), Rect2(10, 126, 95, 107))
	var e = sign_of(d)
	if A.ELEM.has(e): _tex(load("res://art/el9_%s.webp" % e), Rect2(344, 30, 84, 84))
func _gild(pc: TextureRect, fr: TextureRect) -> void: # at once when its map is here, else as soon as it has come
	var a := A.art_of(d); var need := pics(d, true); fr.material = A.gilt(id)
	if need.any(func(k): return not A._pics.has(k)): await A.want(need)
	if is_instance_valid(pc): art_ = A.living(a, pc.size); pc.material = art_; _shine(1.0 if lit else 0.0)
const ATK := Color("a9d8ff"); const HP := Color("ff9a86"); const DUR := Color("dfe3ea"); const UP := Color("a6ee84")
static var _sh: GradientTexture2D
static func shade() -> GradientTexture2D:
	if _sh == null: var gr := Gradient.new(); gr.set_color(0, Color(0.02, 0.03, 0.07, 0.0)); gr.set_color(1, Color(0.02, 0.03, 0.07, 0.9)); _sh = GradientTexture2D.new(); _sh.gradient = gr; _sh.width = 4; _sh.height = 64; _sh.fill_from = Vector2(0, 0); _sh.fill_to = Vector2(0, 1)
	return _sh
func _stats(a: int, h: int) -> void: # the owner, 2 Jan 2027 ("E"): Attack / Health stand large in the foot of the picture, close to its left side, so a hand that overlaps still shows both
	var raised := UP; var bits := [] # text, colour, size
	if d.type != "location": bits.append([str(a), raised if a > int(d.get("atk", 0)) else ATK, 80]); bits.append(["/", A.GOLD, 48])
	bits.append([str(h), (raised if h > int(d.get("hp", 0)) else HP) if d.type == "minion" else DUR, 80]); var x := 108.0
	for b in bits: var w: float = A.title.get_string_size(b[0], 0, -1, b[2]).x; A.label(self, Vector2(x + w * 0.5, 402), b[2], b[0], b[1], w + 30.0); x += w + 8.0
	nums = Rect2(104, 364, x - 108.0, 76)
func _name() -> void:
	var t := str(d.name).replace("&amp;", "&"); var rich := gold or rarity(d, id) == "legend"; var wide := 262.0 if rich else 312.0; var fs := 38
	while fs > 19 and A.title.get_string_size(t, 0, -1, fs).x > wide: fs -= 1
	var l := A.label(self, Vector2(263, 481), fs, t, Color("ffe9c4"), wide + 20.0)
	if not rich: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; l.position.x = 108.0
static func rarity(x: Dictionary, id_ := "") -> String: var r = A.data.rarity.get(id_, x.get("rarity", "common")); return "legend" if x.get("overlordDrop") or r == "legendary" else str(r)
static func kind(x: Dictionary) -> String:
	var k: String = {"minion": x.get("tribe", "Minion") if x.get("tribe") else "Minion", "spell": "Secret" if x.get("isSecret") else A.ELEM_NAME[x.elem][0] if x.get("elem") else "Spell", "weapon": "Weapon", "location": "Location", "hero": "Job Card", "quest": "Job Quest"}.get(x.type, "")
	if A.th and x.type == "spell" and x.get("elem") and not x.get("isSecret"): return A.ELEM_NAME[x.elem][1] # the school of a Spell (the owner, 1 Jan 2027)
	return TRIBE_TH.get(k, A.data.thai.tribes.get(k, k)) if A.th else k
var art_: ShaderMaterial; var price: TextureRect; var lit := true; var _lit: Tween
func _shine(v: float) -> void: art_.set_shader_parameter("lit", v); if price: price.modulate = Color(0.46, 0.50, 0.66).lerp(Color.WHITE, v)
func light(on: bool) -> void: # the lantern of the price burns as long as the card can be paid, and its light falls on the picture
	if on == lit: return
	lit = on; (_lit.kill() if _lit else null); _lit = create_tween(); _lit.tween_method(_shine, 0.0 if on else 1.0, 1.0 if on else 0.0, 0.35)
func set_cost(now: int) -> void: var was: int = d.get("cost", 0); cost_l.text = str(now); cost_l.add_theme_color_override("font_color", Color("a6ee84") if now < was else Color("ff8a78") if now > was else Color.WHITE)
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
