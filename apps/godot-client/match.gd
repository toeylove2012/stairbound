class_name Match
extends Node2D
# One duel. The rules (SB, made from the JavaScript engine) change the state `g` at once and leave a list of events; this scene plays that list and then compares itself with the state (`sync`).
signal finished(winner: int)
signal quit
signal ready_now # everything is warm, the loading picture may go
# the match of 2 Jan 2027 (the owner's picture, tools/look/owner/match.jpg): a stair seen from above, his landing over mine, four steps between. The Heroes stand without frames in two corners, the middle belongs to the minions.
const SLOTS := ["aldermere", "the_long_stair", "candlewick_court", "ember_forge", "frost_lake", "market_roof", "night_garden"]
const HERO := [Rect2(8, 578, 270, 270), Rect2(1322, -14, 236, 236)] # where the two portraits stand
const DECK := [Vector2(254, 858), Vector2(1560, 226)] # the small deck beside the Health (the owner's choice B)
const ROW := [566.0, 318.0]; const POWER := [Vector2(352, 758), Vector2(1256, 96)]; const WEAPON := [Vector2(478, 786), Vector2(1136, 112)]; const TURN := 60.0; const MID := 442.0; const HAND_Y := 852.0 # the middle of a card that rests in the hand, with a mouse: high enough to read Attack and Health in the foot of its picture
var practice := false # no mulligan: the table is already set
var open_ := false; var ext := 0.0 # open_: the hand is spread out over the table; ext: how much wider than 16:9 the screen is, on each side
var g := {}; var board := "aldermere"; var root: Node2D; var low: Node2D; var mid: Node2D; var hand_l: Node2D; var fx: Node2D; var top: CanvasLayer; var modal: Control
var units := {}; var hand := {}; var foe_hand: Array[Sprite2D] = []; var hero := [{}, {}]; var busy := true; var auto := false; var over := false
var end_btn: Button; var hud: Hud; var mana: Node2D; var timer_bar: ColorRect; var left := TURN; var shake := 0.0; var clock := 0.0
var stage: Stage; var film := {}; var log_: CombatLog; var spoke := A.th
var slide = null; var said: Node; var tip: Control; var tip_of = null; var tip_x := 0.0; var held := {}; var press_at := Vector2.ZERO; var moved := false; var aim: Node2D; var hot := {}; var peek: Node; var src := {}

func start(me: String, foe: String, seed_ := 0, where := "", deck := []) -> void:
	for k in A._pics.keys(): if k.begins_with("fx/"): A._pics.erase(k) # the large layers of the last match go; who is drawn again brings his own
	board = where if where != "" else SLOTS.pick_random(); A.air(board); A.pick_match_tracks(me, SB.T(A.data.heroes[foe].get("boss")))
	g = SB.createGame({"calm": true, "cards": A.data.cards, "heroes": A.data.heroes, "quests": A.data.quests, "lodestar": A.data.lodestar, "hero0": me, "hero1": foe, "seed": seed_ if seed_ else randi() % 2000000000, "first": randi() % 2, "deck0": deck if deck.size() else null})
	g["human1"] = false; _words(me)
func _words(me: String) -> void: # what some cards say depends on who holds them
	var coin: Dictionary = g.cards.ember_coin
	if not coin.has("full"): coin["full"] = [coin.text, coin.textTH] # Coins are said only to who may have a use for them: a new player asked himself what they are
	var plain: bool = not me in ["merchant", "novice", "thief"]; coin["text"] = "Gain 1 Mana this turn." if plain else coin.full[0]; coin["textTH"] = "รับ 1 มานาในเทิร์นนี้" if plain else coin.full[1]
	for k in A.data.thai.jobs: g.cards[k]["text"] = A.data.thai.jobs[k][0]; g.cards[k]["textTH"] = A.data.thai.jobs[k][1]
# A match that was cut off (the phone rang, the browser was shut) goes on where it was. Written after every deed, gone when the match is over; only ever the one that is being played, no history.
var tag := {}; var going := false # tag: who, where and what for, from main.gd; empty = not kept (lessons, trying, tests)
func keep() -> void:
	if tag.is_empty(): return
	if SB.T(g.get("over")) or over: Save.drop_match(); return
	Save.keep_match(tag.merged({"v": 1, "board": board, "story": story, "g": SB.saveGame(g)}))
func resume(d: Dictionary) -> bool:
	var was = SB.loadGame(d.g, {"cards": A.data.cards, "heroes": A.data.heroes, "quests": A.data.quests, "lodestar": A.data.lodestar}) if d.get("g") is Dictionary and SLOTS.has(d.get("board", "")) else null
	if was == null: return false
	g = was; for p in g.players: p["coins"] = int(p.get("coins", 0)) + int(p.get("crowns", 0)); p.erase("crowns") # two purses before 2 Jan 2027
	g["human1"] = false; board = d.board; going = true; risen = SB.T(g.players[1].get("enraged")); story = d.story if d.get("story") is Array else []; A.air(board); A.pick_match_tracks(g.players[0].baseHeroId, SB.T(A.data.heroes[g.players[1].baseHeroId].get("boss"))); _words(g.players[0].baseHeroId); return true
func _again() -> void:
	turn_lead = lead(); keep(); await _banner(A.L("WHERE WE WERE", "เล่นต่อจากเดิม"), 0.9); _feel()
	if g.active == 1: await _foe_turn()
	elif g.get("pending"): _choice()
	else: left = TURN; busy = false; sync(); _aim_lock()
# a lesson of the training hall: its own small table, one step at a time
var lesson: Lesson; var lesson_ := {}
func start_lesson(l: Dictionary) -> void:
	board = {"jobs": "candlewick_court", "tale": "the_long_stair"}.get(l.g, "aldermere"); A.air(board); g = SB.lessonGame(A.data, l); lesson_ = l; practice = true
	for k in A.data.thai.jobs: g.cards[k]["text"] = A.data.thai.jobs[k][0]; g.cards[k]["textTH"] = A.data.thai.jobs[k][1]
func main_look(b: Button) -> void: b.add_theme_stylebox_override("normal", A.wood(b.custom_minimum_size.y, true)); b.add_theme_stylebox_override("hover", A.wood(b.custom_minimum_size.y, true, Color(1.15, 1.12, 1.05))); b.add_theme_color_override("font_color", Color("fff6de"))
func _not_now() -> bool: _cancel(); _say(A.L("Follow the hand first", "ลองทำตามมือที่ชี้ก่อนนะ")); return false
# the table for trying a big move: he stands there with his last skill open, the enemy has a full row
func set_table(id: String) -> void:
	practice = true; g["active"] = 0; g["events"] = []; g["pending"] = null
	for s in 2: g.players[s].board.clear(); g.players[s].maxMana = 10; g.players[s].mana = 10
	if g.cards[id].type == "minion" and not Stage.CARDS.has(id): var x = SB.makeMinion(g, id, 0); x["titanUsed"] = 3; x["sick"] = false; g.players[0].board.append(x)
	else: g.players[0].hand.push_front(SB.mk(g, id)); g.players[0].board.append(SB.makeMinion(g, "sw_orc_warrior", 0)); g.players[0]["memory"] = int(g.cards[id].get("memory", 0)); g.players[1]["memory"] = g.players[0].memory
	for k in ["neu_ice_colossus", "sw_haunted_armor", "sw_crimson_knight", "neu_ghoul", "sw_orc_warrior"]: g.players[1].board.append(SB.makeMinion(g, k, 1))
	g.players[1].deck.append(SB.mk(g, id)) # his own copy, for the return match
# every picture this match can need at once: both decks, both Heroes, the board
func pics() -> Array:
	var l := ["stage_%s" % board]
	for p in g.players:
		l.append(bust(p.heroId)); l.append(A.art_of(A.data.heroes[p.heroId].power))
		for c in p.deck + p.hand + p.board + p.secrets + ([p.weapon] if p.get("weapon") else []):
			_need(c.id, l, 0)
			if SB.T(c.get("golden")): l.append_array(CardFace.pics(g.cards[c.id], true))
	return l
func _need(id: String, l: Array, deep: int) -> void:
	var d = g.cards.get(id)
	if d == null: return
	l.append_array(CardFace.pics(d))
	if deep < 2: _tokens(d, l, deep)
func _tokens(v, l: Array, deep: int) -> void:
	if v is Dictionary:
		for k in v: _tokens(v[k], l, deep)
	elif v is Array:
		for x in v: _tokens(x, l, deep)
	elif v is String and g.cards.has(v): _need(v, l, deep + 1)

func _ready() -> void:
	root = Node2D.new(); add_child(root); low = _layer(root); low.z_index = -2; mid = _layer(root); hand_l = _layer(root); aim = Node2D.new(); aim.draw.connect(_draw_aim); root.add_child(aim); anvil = Node2D.new(); anvil.draw.connect(_draw_anvil); anvil.visible = false; anvil.z_index = 39; root.add_child(anvil); fx = _layer(root); top = CanvasLayer.new(); top.layer = 5; add_child(top)
	_table(); get_viewport().size_changed.connect(_fit); _fit(); stage = Stage.new(); add_child(stage); stage.setup(self); sync()
	for p in g.players: # a Colossus with a big move in this match: get it ready behind the loading picture
		var need := {}
		for c in p.deck + p.hand + p.board:
			for f in Stage.films(c.id, g.cards[c.id]): need[f] = true
		for f in need: await stage.warm(f, [p.side])
	ready_now.emit()
	if practice: busy = false; sync()
	if not lesson_.is_empty(): lesson = Lesson.make(self, lesson_)
	if practice: return
	if going: _again()
	else: _mulligan()
func _layer(p: Node) -> Node2D: var n := Node2D.new(); p.add_child(n); return n
func _fit() -> void: ext = maxf(0.0, (get_viewport().get_visible_rect().size.x - 1600.0) * 0.5); root.position = (get_viewport().get_visible_rect().size - Vector2(1600, 900)) * 0.5; if zoom != root.scale.x or zoom != 1.0 or roll != root.rotation: root.scale = Vector2.ONE * zoom; root.rotation = roll; root.position += zoom_at - (zoom_at * zoom).rotated(roll)

# ---------- the table ----------
const NIGHT := Color(0.50, 0.58, 0.92) # the story begins at night
func _table() -> void:
	A.sprite(A.pic("stage_%s" % board), Vector2(800, 450), Vector2(2100, 900), low).modulate = NIGHT if lesson_.get("g") == "tale" else Color.WHITE
	for s in 2: _hero(s)
	_info()
	mana = Node2D.new(); mana.draw.connect(_draw_mana); mid.add_child(mana)
	timer_bar = ColorRect.new(); timer_bar.color = Color("ffb347"); timer_bar.position = Vector2(500, MID - 2); timer_bar.size = Vector2(600, 5); timer_bar.visible = false; mid.add_child(timer_bar)
	end_btn = A.button(mid, A.L("END TURN", "จบเทิร์น"), Vector2(172, 212), func(): _end_turn(), 27); end_btn.size = Vector2(172, 212); end_btn.position = Vector2(1410, 684); end_btn.add_theme_constant_override("outline_size", 9); end_btn.add_theme_color_override("font_outline_color", Color(0.16, 0.07, 0.02, 0.95)) # the bell of the stair: it is rung at the end of a turn
	for c in ["font_color", "font_hover_color", "font_pressed_color"]: end_btn.add_theme_color_override(c, Color("fff3d0"))
	end_btn.add_theme_color_override("font_disabled_color", Color("b9c2bd")); hud = Hud.make(self)
func _log() -> void: # opens and shuts; the game goes on beside it
	if log_: log_.queue_free(); log_ = null; _fan(); return
	log_ = CombatLog.make(story, Rect2(20 + Hud.inset(), 112, 480, 444)); top.add_child(log_); log_.show_all(); _fan()
func tongue() -> void: # the other language, in the middle of a match
	if not busy: sync()
func _side() -> float: return 1135.0 if lesson else 330.0 if log_ == null else maxf(330.0, 640.0 - ext) # where a card is shown large: beside the log, and never under the words of a lesson
func back(s: int) -> String: # mine is the one I chose; everybody else has his own, always the same one
	if s == 0: return Save.back_pic(Save.back())
	var h: Dictionary = A.data.heroes[g.players[1].baseHeroId]; return Save.back_pic(["stair", "rose", "ember", "frost", "summit"][int(h.get("etSec", 4))] if h.get("boss") else Save.BACKS[A.data.heroes.keys().find(g.players[1].baseHeroId) % 6])
static func bust(id: String) -> String: var f: String = A.face(id).get_file(); return "bust/" + f + ("_c" if f in A.data.cut else "") # _c: cut anew on 2 Jan 2027, nothing of the old background (a published picture never changes under its name)
func _glass(n: CanvasItem, s: int) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/bust.gdshader"); m.set_shader_parameter("mirror", s == 1); m.set_shader_parameter("rim", Color(1.0, 0.81, 0.53, 0.55) if s == 0 else Color(0.50, 0.64, 1.0, 0.6)); n.material = m; return m
func _hero(s: int) -> void:
	var b: Rect2 = HERO[s]; var n := Node2D.new(); n.position = b.get_center(); low.add_child(n); var h: Dictionary = hero[s]; h["node"] = n; h["home"] = n.position; h["box"] = b; var c := b.size * 0.5
	h["ring"] = Node2D.new(); h["light"] = _glass(h.ring, s); h.ring.draw.connect(_draw_ring.bind(s)); n.add_child(h.ring)
	h["pic"] = Sprite2D.new(); h.pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; _glass(h.pic, s).set_shader_parameter("gold", 1.0 if SB.T(g.players[s].get("goldenHero")) else 0.0); n.add_child(h.pic); _face(s, g.players[s].heroId)
	var y := c.y - (40.0 if s == 0 else 34.0); var k := 1.0 if s == 0 else 0.9; A.sprite(load("res://art/ui/name.webp"), Vector2(0, y), Vector2(246, 76) * k, n); h["name"] = A.label(n, Vector2(0, y - 1.0), int(25 * k), "", Color("fff0d2"), 184 * k); _called(s)
	h["elem"] = _layer(n); h.elem.position = Vector2(-112 * k, y - 2.0); _sign(s)
	h["hp_s"] = A.sprite(load("res://art/ui/bar_h.webp"), Vector2(-4, y + 52 * k), Vector2(140, 66) * k, n); h["hp"] = A.label(n, Vector2(21 * k, y + 51 * k), int(38 * k), "30", Color.WHITE, 90); h["armor"] = A.label(n, Vector2(-49 * k - 4.0, y + 51 * k), int(30 * k), "0", Color.WHITE, 90); h["armor_s"] = Node2D.new(); n.add_child(h.armor_s)
	A.sprite(load("res://art/ui/deck.webp"), DECK[s], Vector2(48, 50), low); h["count"] = A.label(low, DECK[s] + (Vector2(44, 2) if s == 0 else Vector2(0, 40)), 27 if s == 0 else 23, "30", Color("f5e9ce"), 80)
	h["weapon"] = _layer(low); h.weapon.position = WEAPON[s]; var pw := _layer(low); pw.position = POWER[s]; h["power"] = pw
	h["info"] = A.label(low, Vector2(212, 556) if s == 0 else Vector2(1012, 88), 22, "", A.GOLD, 340); h.info.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; var pt := Points.new(false); low.add_child(pt); h["points"] = pt; h["secrets"] = _layer(low); h.secrets.position = Vector2(300, 640) if s == 0 else Vector2(1318, 36); _power(s)
func _called(s: int) -> void: # his name on the plate
	var l: Label = hero[s].name; l.text = str(A.data.heroes[hero[s].id].name).trim_prefix("Overlord "); var fs := 25 if s == 0 else 22
	var own: bool = A.ELEM.has(A.data.heroes[hero[s].id].get("elem")); var wide := l.size.x - (26.0 if own else 0.0); l.pivot_offset = Vector2.ZERO; l.position.x = -l.size.x * 0.5 + (13.0 if own else 0.0) # his element sits on the left end of the plate
	while fs > 13 and A.title.get_string_size(l.text, 0, -1, fs).x > wide: fs -= 1
	l.add_theme_font_size_override("font_size", fs)
func _meter(s: int) -> void: # the meter stands where the words stood; the quest stands over it
	var h: Dictionary = hero[s]; if not h.has("points"): return
	var l: Label = h.info; var at := l.position - Vector2(0, 52.0 if l.text != "" else 0.0); (h.points as Points).position = at + Vector2(0.0, l.size.y * 0.5)
var told_: Panel
func _tell_points(k: String, s: int, full := true, hold := 7.0) -> void:
	_hush_points(); var p := Points.note(k, full); told_ = p; fx.add_child(p); var at: Vector2 = (hero[s].points as Points).position; p.position = Vector2(at.x, at.y - 40.0 - p.size.y if s == 0 else at.y + 40.0); p.modulate.a = 0.0; var w := p.create_tween(); w.tween_property(p, "modulate:a", 1.0, 0.12); w.tween_interval(hold); w.tween_property(p, "modulate:a", 0.0, 0.3); w.tween_callback(p.queue_free); A.sound("card_brush", 0.5, 1.2)
func _hush_points() -> void:
	if is_instance_valid(told_): told_.queue_free()
	told_ = null
func _first_points(k: String) -> void: # said once in a save, when the first one comes in
	if lesson or auto or not g.players[0].baseHeroId in Points.OF or Save.s.get("met", {}).has(k): return
	if not Save.s.get("met") is Dictionary: Save.s["met"] = {}
	Save.s.met[k] = 1; Save.write(); _tell_points(k, 0, false, 5.0)
func _backing(l: Label) -> void: # words on a bright board lie on a small plate
	if not l.has_node("p"): var p := Panel.new(); p.name = "p"; p.show_behind_parent = true; p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_theme_stylebox_override("panel", A.pill()); l.add_child(p)
	var n: Panel = l.get_node("p"); n.visible = l.text != ""; var fs: int = l.get_theme_font_size("font_size"); var w := A.title.get_string_size(l.text, 0, -1, fs).x + 44.0; n.size = Vector2(w, fs * 1.95); n.position = Vector2({HORIZONTAL_ALIGNMENT_LEFT: -22.0, HORIZONTAL_ALIGNMENT_RIGHT: l.size.x - w + 22.0}.get(l.horizontal_alignment, (l.size.x - w) * 0.5), (l.size.y - n.size.y) * 0.5)
func _face(s: int, id: String) -> void:
	var h: Dictionary = hero[s]; h["id"] = id; var k := bust(id)
	if not A._pics.has(k): _face_late(s, k) # a job change brings a portrait nobody could foresee
	else: h.pic.texture = A.pic(k); h.pic.scale = (h.box as Rect2).size / h.pic.texture.get_size()
	if h.has("elem"): _sign(s); _called(s)
func _face_late(s: int, k: String) -> void:
	await A.want([k])
	if is_instance_valid(hero[s].pic) and bust(hero[s].id) == k: _face(s, hero[s].id)
func _sign(s: int) -> void: # bosses have an element too
	for q in hero[s].elem.get_children(): q.queue_free()
	var el = A.data.heroes[hero[s].id].get("elem")
	if A.ELEM.has(el): A.sprite(load("res://art/el9_%s.webp" % el), Vector2.ZERO, Vector2(50, 50), hero[s].elem)
func _power(s: int) -> void:
	var n: Node2D = hero[s].power; var pw: Dictionary = SB.heroPower(g, s)
	if hero[s].get("pw") == pw.name: return
	hero[s]["pw"] = pw.name
	for c in n.get_children(): c.queue_free()
	# a diamond with two sides: the picture, and once it is used this turn the back of my cards
	var coin := Node2D.new(); n.add_child(coin); hero[s]["coin"] = coin; var used: bool = g.players[s].powerUsed; hero[s]["used"] = used; var k := 1.0 if s == 0 else 0.86
	var ring := Node2D.new(); ring.draw.connect(func():
		if s == 0 and not busy and SB.T(SB.powerUsable(g, 0)):
			for i in 5: var r := 74.0 - i * 4.0; ring.draw_colored_polygon(PackedVector2Array([Vector2(0, -r), Vector2(r, 0), Vector2(0, r), Vector2(-r, 0)]), Color(0.3, 1.0, 0.4, 0.16 + i * 0.07))); coin.add_child(ring); hero[s]["pring"] = ring
	var front := _gem(coin, A.pic(A.art_of(pw)), 0.96, 84.0 * k); var bk := _gem(coin, load(back(s)), 0.70, 84.0 * k); bk.modulate = Color(0.62, 0.62, 0.72); hero[s]["psprite"] = front; hero[s]["pback"] = bk; A.sprite(load("res://art/ui/talis.webp"), Vector2.ZERO, Vector2(124, 124) * k, coin)
	var cost := Node2D.new(); coin.add_child(cost); hero[s]["pcost"] = cost; A.sprite(load("res://art/cd/price.webp"), Vector2(0, -52 * k), Vector2(48, 54) * k, cost); A.label(cost, Vector2(0, -53 * k), int(23 * k), str(int(pw.cost)), Color.WHITE, 60)
	front.visible = not used; cost.visible = not used; bk.visible = used
	var name_ := A.label(n, Vector2(0, 72 * k), 18 if s == 0 else 16, str(pw.name), Color("fff3d6"), 240); hero[s]["pname"] = name_; _info()
func _gem(at: Node2D, t: Texture2D, crop: float, wide: float) -> Polygon2D: # the picture of a power behind its diamond frame
	var p := Polygon2D.new(); var r := wide * 0.5; p.polygon = PackedVector2Array([Vector2(0, -r), Vector2(r, 0), Vector2(0, r), Vector2(-r, 0)]); var ts := t.get_size(); var m := minf(ts.x, ts.y) * crop * 0.5; p.uv = PackedVector2Array([ts * 0.5 + Vector2(0, -m), ts * 0.5 + Vector2(m, 0), ts * 0.5 + Vector2(0, m), ts * 0.5 + Vector2(-m, 0)]); p.texture = t; p.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; at.add_child(p); return p
func _flip(s: int, used: bool) -> void:
	var h: Dictionary = hero[s]
	if h.used == used: return
	h.used = used; var c: Node2D = h.coin; A.sound("card_slide", 0.7, 1.25)
	_to(c, "scale", Vector2(0.03, 1.12), 0.13, Tween.TRANS_SINE).tween_callback(func():
		if not is_instance_valid(c): return
		h.psprite.visible = not h.used; h.pcost.visible = not h.used; h.pback.visible = h.used; h.pring.queue_redraw(); _to(c, "scale", Vector2.ONE, 0.24, Tween.TRANS_BACK))
func _draw_ring(s: int) -> void:
	var hot_: bool = hot.get("kind") == "hero" and hot.get("side") == s; var on: bool = s == 0 and not busy and SB.T(SB.canHeroAttack(g, 0))
	if hot_ or on: (hero[s].light as ShaderMaterial).set_shader_parameter("ring", Color("ff4a2c") if hot_ else Color("4dff5e")); var z: Vector2 = (hero[s].box as Rect2).size; (hero[s].ring as Node2D).draw_texture_rect(hero[s].pic.texture, Rect2(-z * 0.5, z), false)
var wick: Texture2D = load("res://art/ln/lit.webp") # held: a picture that is only loaded while drawing is gone before it is seen
var oil := [0.0, 0.0] # how high the light stands in the two lanterns; it runs after the number
func _draw_mana() -> void: # mana is the light in a sky lantern: full at the start of my turn, lower with every card. No row of crystals.
	for s in 2:
		var p: Dictionary = g.players[s]; var t := "%d/%d" % [p.mana, p.maxMana]; var z := wick.get_size(); var h := 168.0 if s == 0 else 62.0; var w := h * z.x / z.y; var at := Vector2(1492, 584) if s == 0 else Vector2(1066, 31); var r := Rect2(at - Vector2(w, h) * 0.5, Vector2(w, h)); var q: float = oil[s]
		if q > 0.0: var b := h * (1.25 + 0.5 * q); mana.draw_texture_rect(dot(), Rect2(at - Vector2(b, b) * 0.5 + Vector2(0, h * 0.06), Vector2(b, b)), false, Color(1.0, 0.62, 0.24, 0.16 + 0.30 * q))
		mana.draw_texture_rect(wick, r, false, Color(0.30, 0.34, 0.52)); var k := 0.10 + 0.86 * q # the paper between the lower and the upper ring of the frame
		if q > 0.0: mana.draw_texture_rect_region(wick, Rect2(r.position + Vector2(0, h * (1.0 - k)), Vector2(w, h * k)), Rect2(0, z.y * (1.0 - k), z.x, z.y * k), Color(1.12, 1.08, 1.0))
		var fs := 44 if s == 0 else 24; var c := Vector2(at.x - 80.0, at.y + 18.0) if s == 0 else Vector2(1094, 39); var al := HORIZONTAL_ALIGNMENT_CENTER if s == 0 else HORIZONTAL_ALIGNMENT_LEFT; mana.draw_string_outline(A.title, c, t, al, 160, fs, int(fs * 0.30), Color(0.06, 0.05, 0.11, 0.95)); mana.draw_string(A.title, c, t, al, 160, fs, Color("fff6e2"))
func _oil(dt: float) -> void: # the light follows
	var new := false
	for s in 2:
		var to: float = clampf(float(g.players[s].mana) / maxf(1.0, maxf(g.players[s].maxMana, g.players[s].mana)), 0.0, 1.0) if g.players[s].maxMana > 0 or g.players[s].mana > 0 else 0.0
		if oil[s] != to: oil[s] = move_toward(oil[s], to, dt * (0.35 + 3.0 * absf(oil[s] - to))); new = true
	if new: mana.queue_redraw()

# ---------- the scene follows the state ----------
func sync() -> void:
	for s in 2:
		var p: Dictionary = g.players[s]; var h: Dictionary = hero[s]; h.hp.text = str(maxi(0, p.hp)); h.hp.add_theme_color_override("font_color", Color("ffd95a") if p.hp < p.maxHp else Color.WHITE); h.armor.text = str(int(p.armor)); h.armor.visible = p.armor > 0; h.armor_s.visible = p.armor > 0; h.count.text = str(p.deck.size())
		if h.id != p.heroId: _face(s, p.heroId)
		_power(s); _flip(s, p.powerUsed); h.pring.queue_redraw(); h.ring.queue_redraw(); h.node.modulate = Color(0.65, 0.85, 1.25) if SB.T(p.frozen) else Color.WHITE
		var inf := []; var q = p.get("quest")
		if q: inf.append("%s %d/%d" % [A.L("Quest", "เควสต์"), q.progress, g.quests[q.id].goal])
		var pk: String = Points.OF.get(p.baseHeroId, "")
		for k in Points.T:
			if pk == "" and k != "crowns" and p.get(k, 0) and Points.needs(k, p): pk = k
		var pt: Points = h.points; var had: int = pt.n if pt.key == pk else Points.have(p, pk); pt.put(pk, Points.have(p, pk) if pk else 0)
		if p.get("domain"): inf.append("Barrier %d" % p.domain.barrier)
		h.info.text = "   ".join(PackedStringArray(inf)); _backing(h.info); _meter(s); (_first_points(pk) if pk and s == 0 and pt.n > had else null); _weapon(s); _secrets(s)
		var here := {}
		for m in p.board:
			here[m.uid] = true
			if not units.has(m.uid): _spawn(m, false)
			units[m.uid].show_state(m); units[m.uid].side = s
		for u in units.keys():
			if units[u].side == s and not here.has(u): units[u].queue_free(); units.erase(u)
		_row(s)
	if spoke != A.th:
		spoke = A.th
		for u in hand.keys():
			var o: CardFace = hand[u]; var i := hi(u)
			if i < 0: continue
			_add_card(g.players[0].hand[i]); var f: CardFace = hand[u]; f.position = o.position; f.scale = o.scale; f.rotation = o.rotation; o.queue_free()
		if tip: tip.queue_free(); tip = null
		tip_of = null
	_sync_hand(); mana.queue_redraw(); _ready_marks()
func _ready_marks() -> void:
	var mine: bool = not busy and g.active == 0 and not over
	for u in units.values():
		var m = _m(u.uid); u.set_ready(mine and u.side == 0 and m != null and (SB.T(SB.minionCanAttack(g, m)) or SB.T(SB.titanReady(g, m)) or _loc_ready(m)), hot.get("uid") == u.uid, hurt.has(u.uid))
	for i in g.players[0].hand.size():
		var c = g.players[0].hand[i]
		if hand.has(c.uid): hand[c.uid].glow.visible = mine and SB.T(SB.canPlay(g, 0, i)); hand[c.uid].set_cost(SB.effectiveCost(g, 0, c)); hand[c.uid].light(SB.effectiveCost(g, 0, c) <= (g.players[0].mana if g.active == 0 else mini(10, int(g.players[0].maxMana) + 1)))
	end_btn.disabled = not mine; end_btn.text = A.L("END TURN", "จบเทิร์น") if g.active == 0 else A.L("ENEMY TURN", "ตาศัตรู"); if hud: hud.light()
	for s in 2: hero[s].pring.queue_redraw(); hero[s].ring.queue_redraw()
func can_act() -> bool: # is there anything left to do this turn
	if SB.T(SB.powerUsable(g, 0)) or SB.T(SB.canHeroAttack(g, 0)): return true
	for i in g.players[0].hand.size():
		if SB.T(SB.canPlay(g, 0, i)) or _can_forge(i): return true
	return g.players[0].board.any(func(m): return SB.T(SB.minionCanAttack(g, m)) or SB.T(SB.titanReady(g, m)) or _loc_ready(m))
func _m(uid) -> Variant: var f = SB.findMinion(g, uid); return f.m if f else null
func _loc_ready(m: Dictionary) -> bool:
	if not SB.T(m.get("isLocation")) or m.durability <= 0 or m.cooldown != 0: return false
	var spec = SB.locationTargetSpec(g, m); return spec == null or SB.validTargets(g, 0, spec).size() > 0
func _weapon(s: int) -> void:
	var w = g.players[s].get("weapon"); var n: Node2D = hero[s].weapon; var k := "" if w == null else "%s %d %d" % [w.id, w.atk, w.durability]
	if hero[s].get("wk") == k: return
	if w != null and str(hero[s].get("wk", "")).get_slice(" ", 0) != str(w.id) and busy: A.sound("steel_scrape" if A.steel(w.id) else "latch", 0.8)
	if w != null: hero[s]["last_w"] = {"id": w.id, "atk": w.atk}
	hero[s]["wk"] = k
	for c in n.get_children(): c.queue_free()
	if w == null: return
	var t := A.pic(A.art_of(g.cards[w.id])); var sp := A.sprite(t, Vector2.ZERO, Vector2(74, 74), n); var m := ShaderMaterial.new(); m.shader = load("res://shaders/card.gdshader"); m.set_shader_parameter("noise", load("res://art/noise.png")); m.set_shader_parameter("crop", Vector2(0.96 * minf(1.0, float(t.get_height()) / t.get_width()), 0.96)); sp.material = m; A.sprite(load("res://art/ui/medal.webp"), Vector2.ZERO, Vector2(108, 109), n)
	A.sprite(load("res://art/ui/bar.webp"), Vector2(0, 46), Vector2(92, 37), n); A.label(n, Vector2(-20, 45), 24, str(int(w.atk)), Color.WHITE, 60); A.label(n, Vector2(22, 45), 24, str(int(w.durability)), Color.WHITE, 60)
func _secrets(s: int) -> void:
	var n: Node2D = hero[s].secrets; var l: Array = g.players[s].secrets
	if n.get_child_count() == l.size() * 1: return
	for c in n.get_children(): c.free()
	for i in l.size(): A.sprite(load("res://art/ui/secret.webp"), Vector2(0, i * 25.0), Vector2(74, 23), n) # a sealed scroll for every trap
func order(s: int) -> Array: # as the rules have it; whoever already fell but is still seen keeps its place
	var l := units.values().filter(func(u): return u.side == s); var ids: Array = g.players[s].board.map(func(m): return m.uid)
	l.sort_custom(func(a, b): var i := ids.find(a.uid); var j := ids.find(b.uid); return i < j if i >= 0 and j >= 0 else a.home.x < b.home.x); return l
func _row(s: int, gap := -1) -> void:
	var l := order(s); var n := l.size() + (1 if gap >= 0 else 0); var w := minf(166.0, 1110.0 / maxf(1, n)); var k := 0
	for i in l.size():
		if k == gap: k += 1
		var at := Vector2(800 + (k - (n - 1) * 0.5) * w, ROW[s]); k += 1
		if l[i].home != at: l[i].home = at; _to(l[i], "position", at, 0.18)
func _to(n: Object, p: String, v: Variant, t: float, tr := Tween.TRANS_QUAD, ea := Tween.EASE_OUT) -> Tween: var w := create_tween(); w.tween_property(n, p, v, t).set_trans(tr).set_ease(ea); return w
func _seat(m: Dictionary) -> Vector2: # where it will stand
	var ids: Array = g.players[m.side].board.map(func(x): return x.uid); var at := ids.find(m.uid); var l := order(m.side); var n := l.size() + 1; var i := l.size() if at < 0 else l.filter(func(u): return ids.find(u.uid) < at).size()
	return Vector2(800 + (i - (n - 1) * 0.5) * minf(166.0, 1110.0 / n), ROW[m.side])
func _spawn(m: Dictionary, show_: bool) -> Unit:
	var u := Unit.make(m, g.cards); units[m.uid] = u; mid.add_child(u); var i := -1
	for k in g.players[m.side].board.size():
		if g.players[m.side].board[k].uid == m.uid: i = k
	u.home = Vector2(800 + (i - 3) * 100.0 if i >= 0 else 1200.0, ROW[m.side] + 0.1); u.position = u.home; _row(m.side)
	if show_: u.position = u.home; u.scale = Vector2.ONE * 1.5; u.modulate.a = 0.0; var a := 0.6 if SB.T(m.get("stealth")) else 1.0; _to(u, "modulate:a", a, 0.12); var w := _to(u, "scale", Vector2.ONE, 0.2, Tween.TRANS_QUART, Tween.EASE_IN); w.tween_callback(func(): A.voices(A.landing(u.d, u.id, Stage.made_for(u.id)), u.home); _greet(u.id, u.home); _dust(u.home); _chips(u.home); shake = maxf(shake, 0.12 + 0.05 * m.get("atk", 0)); (_gold_land(u) if SB.T(m.get("golden")) else null))
	return u
func _gold_land(u: Unit) -> void: # a golden one comes down in its own light: a ring runs out, gold dust stays in the air, and a flash goes over it
	A.sound("sparkle", 0.7); _burst(u.home, Color("ffd36a"), 34); var r := Node2D.new(); r.position = u.home; r.material = add_mat(); mid.add_child(r); mid.move_child(r, 0); r.scale = Vector2.ONE * 0.35
	r.draw.connect(func():
		for i in 5: u._oval(r, 104.0 - i * 5.0, 126.0 - i * 6.0, Color(1.0, 0.76, 0.32, 0.75 - i * 0.14), 7.0)
		r.draw_texture_rect(dot(), Rect2(-190, -210, 380, 420), false, Color(1.0, 0.62, 0.2, 0.75)))
	_to(r, "scale", Vector2.ONE * 1.75, 0.75, Tween.TRANS_EXPO); _to(r, "modulate:a", 0.0, 0.95).tween_callback(r.queue_free); u.par("flash", 0.85); var w := create_tween(); w.tween_method(func(v: float): u.par("flash", v), 0.85, 0.0, 0.5)
	var p := CPUParticles2D.new(); p.texture = dot(); p.material = add_mat(); p.position = u.home + Vector2(0, 40); p.one_shot = true; p.explosiveness = 0.35; p.amount = 26; p.lifetime = 1.6; p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE; p.emission_rect_extents = Vector2(70, 60); p.direction = Vector2(0, -1); p.spread = 25.0; p.gravity = Vector2(0, -30); p.initial_velocity_min = 20; p.initial_velocity_max = 90; p.scale_amount_min = 0.06; p.scale_amount_max = 0.2; p.color = Color(1.0, 0.85, 0.45); fx.add_child(p); p.emitting = true; p.finished.connect(p.queue_free)

# ---------- the hand ----------
func _sync_hand() -> void:
	var l: Array = g.players[0].hand; var here := {}
	for c in l:
		here[c.uid] = true
		if hand.has(c.uid) and hand[c.uid].id != c.id: hand[c.uid].queue_free(); hand.erase(c.uid)
		if not hand.has(c.uid): _add_card(c); A.bring_lines(c.id)
	for u in hand.keys():
		if not here.has(u): hand[u].queue_free(); hand.erase(u)
	_fan(); _foe_fan(g.players[1].hand.size())
func _add_card(c: Dictionary) -> void:
	A.want(Entry.pics(c.id))
	var f := CardFace.make(c.id, g.cards, c); hand_l.add_child(f); hand[c.uid] = f; f.scale = Vector2.ONE * 0.16; _place(f, DECK[0])
	if CardFace.pics(f.d, f.gold).any(func(k): return not A._pics.has(k)): _late(c) # its frame can be missing too
func _soar(f: CardFace) -> void: # out of the well, up in an arc, turned over on the way, down into the hand
	f.set_meta("fly", [DECK[0], 0.0, 0.36]); f.z_index = 25; var b := A.sprite(load(back(0)), CardFace.SIZE * 0.5, Vector2(CardFace.SIZE.x, CardFace.SIZE.x * 1.36), f); var w := f.create_tween()
	w.tween_method(func(t: float):
		var to: Array = f.get_meta("fly"); var a: Vector2 = DECK[0] + Vector2(0, -20); var c: Vector2 = Vector2(lerpf(a.x, to[0].x, 0.25) - 60.0, minf(a.y, to[0].y) - 230.0); var p := a.lerp(c, t).lerp(c.lerp(to[0], t), t); var k := minf(1.0, t / 0.72); b.visible = k < 0.5
		var z := lerpf(0.17, 0.46, sin(minf(1.0, t * 1.35) * PI * 0.5)) if t < 0.74 else lerpf(0.46, to[2], (t - 0.74) / 0.26); f.scale = Vector2(z * maxf(0.04, absf(cos(PI * k))), z); f.rotation = lerpf(-0.25, to[1], t); f.position = p - CardFace.SIZE * 0.5, 0.0, 1.0, 0.46).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	w.tween_callback(func(): f.remove_meta("fly"); b.queue_free(); A.at(f.position + CardFace.SIZE * 0.5).sound("put", 0.34, 1.15); _fan())
var ghost: CardFace # the played card on its way to its place on the table
func _ghost(f: CardFace) -> void:
	if ghost and is_instance_valid(ghost): ghost.queue_free()
	ghost = f; f.z_index = 30; f.glow.visible = false; var w := f.create_tween(); w.tween_interval(1.4); w.tween_property(f, "modulate:a", 0.0, 0.15); w.tween_callback(f.queue_free) # nothing came of it
func _glide(to: Vector2) -> void: # returns when the card is over its place; the minion then comes down out of it
	if ghost == null or not is_instance_valid(ghost): return
	var f := ghost; ghost = null; var a := f.position + CardFace.SIZE * 0.5; var z := f.scale.x; var c := Vector2((a.x + to.x) * 0.5, minf(a.y, to.y) - 110.0); var w := f.create_tween().set_parallel()
	w.tween_method(func(t: float): f.position = a.lerp(c, t).lerp(c.lerp(to + Vector2(0, -26), t), t) - CardFace.SIZE * 0.5; f.scale = Vector2.ONE * lerpf(z, 0.27, t); f.rotation = sin(t * PI) * 0.10 * signf(to.x - a.x), 0.0, 1.0, 0.17).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN); w.tween_property(f, "modulate:a", 0.0, 0.10).set_delay(0.16); w.chain().tween_callback(f.queue_free); A.sound("swish_quick", 0.35); await wait(0.15)
func _chips(at: Vector2) -> void: # a few sparks at the foot of what has landed
	var p := CPUParticles2D.new(); p.texture = dot(); p.material = add_mat(); p.position = at + Vector2(0, 66); p.one_shot = true; p.explosiveness = 1.0; p.amount = 10; p.lifetime = 0.42; p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE; p.emission_rect_extents = Vector2(52, 4); p.direction = Vector2(0, -1); p.spread = 70; p.gravity = Vector2(0, 520); p.initial_velocity_min = 90; p.initial_velocity_max = 240; p.scale_amount_min = 0.05; p.scale_amount_max = 0.13; p.color = Color(1.0, 0.82, 0.48); fx.add_child(p); p.emitting = true; get_tree().create_timer(0.8).timeout.connect(p.queue_free)
func _late(c: Dictionary) -> void: # a card nobody could foresee: its picture arrives a moment later
	await A.want(CardFace.pics(g.cards[c.id], SB.T(c.get("golden"))))
	if hand.has(c.uid): hand[c.uid].queue_free(); hand.erase(c.uid); _sync_hand()
func _place(f: CardFace, center: Vector2) -> void: f.position = center - CardFace.SIZE * 0.5
# With a mouse the hand lies along the lower edge and the card under the pointer comes up; with fingers it waits small at the lower right and a tap spreads it out.
# Whichever is used last decides, so a machine that has both changes by itself.
static var desk := false; static var fixed := false; var hov := -1
static func know() -> void:
	if fixed: return
	desk = bool(JavaScriptBridge.eval("matchMedia('(hover: hover) and (pointer: fine)').matches", true)) if OS.has_feature("web") else not OS.has_feature("mobile") and not DisplayServer.is_touchscreen_available()
func _input(e: InputEvent) -> void:
	if fixed: return
	var to := desk
	if e is InputEventScreenTouch: to = false
	elif e is InputEventMouseMotion and e.device != InputEvent.DEVICE_ID_EMULATION and e.relative.length() > 1.0: to = true
	if to != desk: desk = to; open_ = false; hov = -1; _info(); _fan()
func _info() -> void: # what stands low beside my Hero makes room for the hand along the edge
	_meter(0)
func _lane() -> Array: # [middle, step] of the hand along the lower edge
	var n: int = g.players[0].hand.size(); var lo := 640.0 if g.players[0].get("weapon") else 596.0; var w := minf(128.0, (1310.0 - lo) / maxf(1, n - 1)); var half := (n - 1) * w * 0.5 # it never lies over the weapon and its numbers, nor over the bell
	return [maxf(minf(910.0, 1310.0 - half), lo + half), w]
func _under(p: Vector2) -> int: # the card whose place the pointer is on; the raised card does not count, or it would flicker
	var l: Array = g.players[0].hand; var q := _lane(); if p.y < HAND_Y - 142.0: return -1
	for i in range(l.size() - 1, -1, -1): # a later card lies over the one before it
		if absf(p.x - q[0] - (i - (l.size() - 1) * 0.5) * q[1]) < 95.0: return l[i].uid
	return -1
func _trap_at(p: Vector2) -> int: # my own sealed scroll under the pointer: who set it may read it again (the enemy's stays shut)
	var n: int = g.players[0].secrets.size(); var q: Vector2 = p - (hero[0].secrets as Node2D).position
	return -1 if n == 0 or absf(q.x) > 50.0 or q.y < -22.0 or q.y > (n - 1) * 25.0 + 22.0 else clampi(roundi(q.y / 25.0), 0, n - 1)
var trap_ := -1
func _hover(p: Vector2) -> void:
	var t := -1 if modal or not src.is_empty() else _trap_at(p)
	if t != trap_:
		trap_ = t; _close_peek()
		if t >= 0: A.at(p).sound("pick", 0.18); _peek({"kind": "trap", "i": t})
	if t >= 0: return
	var u := -1 if modal or src.has("targets") or src.has("card") else _under(p)
	if u == hov: return
	hov = u; _close_peek(); _fan()
	if u >= 0: A.at(Vector2(p.x, 880)).sound("pick", 0.18, lerpf(0.94, 1.10, p.x / 1600.0))
func _fan_desk() -> void:
	var l: Array = g.players[0].hand.duplicate(); var n := l.size(); var q := _lane(); var k := hi(hov)
	for i in n:
		var f: CardFace = hand.get(l[i].uid)
		if f == null or held.get("uid") == l[i].uid and src.has("card"): continue
		var x := i - (n - 1) * 0.5; var up := i == k; f.z_index = 30 if up else i; var part := 0.0 if k < 0 or up else signf(i - k) * 46.0 / absf(i - k) # the others make room
		if f.has_meta("fly"): f.set_meta("fly", [Vector2(q[0] + x * q[1] + part, HAND_Y + x * x * 0.6), x * 0.018, 0.42]); continue
		var at := Vector2(clampf(q[0] + x * q[1], 200, 1400), 646) if up else Vector2(q[0] + x * q[1] + part, HAND_Y + x * x * 0.6)
		if up: tip_x = at.x
		_lay(f, at, 0.0 if up else x * 0.018, 0.69 if up else 0.42, 0.14)
	_tip()
func _fan() -> void:
	if desk: _fan_desk(); return
	var l: Array = g.players[0].hand.duplicate(); var n := l.size(); var w := minf(206.0, 1190.0 / maxf(1, n)) if open_ else minf(108.0, 670.0 / maxf(1, n - 1)); var aside := maxf(0.0, 250.0 - ext) if log_ else 0.0 # beside the open log
	if open_ and aside > 0.0: w = minf(w, (1180.0 - aside * 1.2) / maxf(1, n))
	var cx := 800.0 + aside if open_ else 1310.0 - (n - 1) * w * 0.5 # between my corner and the bell, whole cards: cost, Attack and Health are seen without a tap
	for i in n:
		var f: CardFace = hand.get(l[i].uid)
		if f == null or held.get("uid") == l[i].uid and src.has("card"): continue
		var x := i - (n - 1) * 0.5; var up: bool = open_ and src.get("read") == l[i].uid; f.z_index = 30 if up else i
		var at := Vector2(clampf(cx + x * w, 200, 1400), 596) if up else Vector2(cx + x * w, (706 + x * x * 1.5) if open_ else (806 + x * x * 0.8))
		if f.has_meta("fly"): f.set_meta("fly", [at, x * (0.02 if open_ else 0.035), 0.52 if open_ else 0.34]); continue
		if up: tip_x = at.x
		_lay(f, at, 0.0 if up else x * (0.02 if open_ else 0.035), 0.8 if up else 0.52 if open_ else 0.34, 0.18)
	_tip()
func _lay(f: CardFace, at: Vector2, rot: float, k: float, t: float) -> void: # one move at a time: an older one would pull against it, or against the finger
	if f.has_meta("lay"): (f.get_meta("lay") as Tween).kill()
	var w := f.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); w.tween_property(f, "position", at - CardFace.SIZE * 0.5, t); w.tween_property(f, "rotation", rot, t); w.tween_property(f, "scale", Vector2.ONE * k, t); f.set_meta("lay", w)
func _tip() -> void: # the card I am reading: its words are explained beside it
	var u = (hov if hov >= 0 else null) if desk and not src.has("card") and not src.has("targets") else src.get("read") if open_ and not src.has("card") and not src.has("targets") else null
	if u == tip_of: return
	tip_of = u
	if tip: tip.queue_free(); tip = null
	if u == null or not hand.has(u): return
	var ws := CardFace.words_of(hand[u].id)
	if ws.is_empty(): return
	tip = CardFace.notes(ws, hand[u].d); tip.z_index = 40; hand_l.add_child(tip); var x: float = tip_x; tip.position = Vector2(x + 196.0 if x < 1000.0 else x - 196.0 - tip.size.x, 320); tip.modulate.a = 0.0; _to(tip, "modulate:a", 1.0, 0.15)
func _foe_fan(n: int) -> void:
	while foe_hand.size() < n: var s := A.sprite(load(back(1)), DECK[1], Vector2(62, 83), mid); foe_hand.append(s)
	while foe_hand.size() > n: foe_hand.pop_back().queue_free()
	for i in n: var x := i - (n - 1) * 0.5; _to(foe_hand[i], "position", Vector2(640 + x * minf(30.0, 210.0 / n), 8 - x * x * 1.2), 0.2); foe_hand[i].rotation = -x * 0.05

# ---------- playing the events ----------
var kick_v := Vector2.ZERO; var kick_t := 9.0
func kick(way: Vector2, far: float) -> void: kick_v = (way if way != Vector2.ZERO else Vector2(0, 1)) * far; kick_t = 0.0 # the table is pushed the way of the blow and swings back
func wait(t: float) -> void: await get_tree().create_timer(t).timeout
func pos(r) -> Vector2:
	if r == null: return Vector2(800, MID)
	if r.kind == "hero": return hero[r.side].home
	return units[r.uid].home if units.has(r.uid) else graves[r.uid].home if graves.has(r.uid) else Vector2(800, ROW[r.get("side", 0)])
var cast := {}
var swing := {} # the blow that is being struck: { steel, foe, atk }
# ---------- the story of the match: one row for every deed, for the log ----------
var story := [] # {"turn": side, "n"} | {"say": text} | {"side", "id", "verb", "back": its own hits, "hits": [{"key", "side", "id", "n", "el", "dead", "word"}]}
var _who := {} # uid -> [id, side]: also of those who have left the table
func _tell(ev: Array) -> void:
	for s in 2: for m in g.players[s].board: _who[int(m.uid)] = [m.id, s]
	for e in ev: if e.type == "summon": _who[int(e.uid)] = [e.id, e.side]
	var row := {}; var own := -1
	for e in ev:
		var fresh := {}
		match e.type:
			"turn": story.append({"turn": e.side, "n": int(g.get("turn", 0))}); row = {}; own = -1
			"play": if not (e.get("id") and g.cards[e.id].type == "hero"): fresh = {"side": e.side, "id": e.id if e.get("id") else "", "verb": "secret" if not e.get("id") else str(g.cards[e.id].type)}
			"cast", "secret": fresh = {"side": e.side, "id": e.id, "verb": "spell" if e.type == "cast" else "trap"}
			"power": fresh = {"side": e.side, "id": "power", "hero": g.players[e.side].heroId, "verb": "power"}
			"titan": fresh = {"side": e.side, "id": e.id, "verb": "power"}
			"attack": fresh = {"side": e.from.side, "id": "hero" if e.from.kind == "hero" else _who.get(int(e.from.uid), ["", 0])[0], "hero": g.players[e.from.side].heroId, "verb": "attack", "by": _key(e.from)}
			"dmg", "heal":
				var by := _whose(e)
				if by >= 0 and by != own and _who.has(by) and (row.is_empty() or row.get("id") != _who[by][0]): row = {"side": _who[by][1], "id": _who[by][0], "verb": "itself", "hits": []}; story.append(row)
				if by >= 0: own = by
				if row.is_empty(): row = {"side": e.ref.side, "id": "", "verb": "itself", "hits": []}; story.append(row)
				var h := _told(row, e.ref); h.n += e.amt if e.type == "heal" else -e.amt
				if e.get("adv"): h["el"] = [e.adv.ae, e.adv.te, e.adv.amt - e.adv.base if e.adv.has("amt") else 0]
			"die": if _who.has(int(e.uid)) and row: _told(row, {"kind": "minion", "uid": e.uid, "side": e.side})["dead"] = true
			"dodge", "parry", "deflect", "pop", "freeze", "silence": if row: _told(row, e.ref if e.get("ref") else {"kind": "minion", "uid": e.uid, "side": _who.get(int(e.uid), ["", 0])[1]})["word"] = {"dodge": A.L("dodged", "หลบ"), "parry": A.L("parried", "ปัดสวน"), "deflect": A.L("deflected", "ปัดเวท"), "pop": A.L("Ward", "บาเรีย"), "freeze": A.L("frozen", "แช่แข็ง"), "silence": A.L("silenced", "ใบ้")}[e.type]
			"questdone": story.append({"say": A.L("Quest complete", "เควสต์สำเร็จ")})
			"jobchange": story.append({"say": A.L("Job change", "เปลี่ยนอาชีพ")})
			"phase2": story.append({"say": A.L("The boss grows stronger!", "บอสเข้าสู่เฟส 2!")})
			"forged": story.append({"say": A.L("Forged a Weapon", "หลอมอาวุธแล้ว") if e.side == 0 else A.L("The enemy forged a Weapon", "ศัตรูหลอมอาวุธ")})
			"fatigue": story.append({"say": A.L("No cards left: -%d", "การ์ดหมดเด็ค: -%d") % e.dmg})
		if fresh: fresh["hits"] = []; row = fresh; own = -1; story.append(row)
	while story.size() > 90: story.pop_front()
	if log_: log_.show_all()
func _told(row: Dictionary, ref: Dictionary) -> Dictionary: # what happened to one of them in this row
	var k := _key(ref)
	for h in row.hits: if h.key == k: return h
	var h := {"key": k, "side": ref.side, "id": "hero" if ref.kind == "hero" else _who.get(int(ref.uid), ["", 0])[0], "hero": g.players[ref.side].heroId, "n": 0}; row.hits.append(h); return h
func play() -> void:
	busy = true; hot = {}; hurt = {}; then_ = []; _ready_marks(); var ev: Array = g.events; g["events"] = []; _tell(ev); cast = {}; arrive = {}; var i := 0
	for u in units.values(): # a Location says nothing when it is used: it is seen by its rest
		if u.d.type == "location": var lm = _m(u.uid); (_cast({"kind": "minion", "side": u.side, "uid": u.uid}, u.id, u.side) if lm and lm.get("cooldown", 0) == 2 and u.state.get("cooldown", 0) == 0 else null)
	while i < ev.size():
		var e: Dictionary = ev[i]; i += 1
		if not film.is_empty() and film.film in Stage.FROST and e.type in ["domain", "freeze", "dmg"]:
			await _frost_film(ev, i - 1); e = ev[i - 1] if i <= ev.size() else {"type": ""}
		match e.type:
			"dmg": # everything that is hit at the same moment falls together
				var all := [e]; var seen := {_key(e.ref): true}
				while i < ev.size() and ev[i].type == "dmg" and not seen.has(_key(ev[i].ref)) and _whose(ev[i]) == _whose(e): seen[_key(ev[i].ref)] = true; all.append(ev[i]); i += 1
				if swing.get("far") and film.is_empty(): await _answered(all, ev[i] if i < ev.size() else {})
				elif film.is_empty(): await _from(_whose(e), all)
				else: await _film(all, ev, i)
			"attack": await _lunge(e, ev[i].type if i < ev.size() and ev[i].type in ["parry", "dodge"] and ev[i].uid == e.to.get("uid") else "")
			"duel": await _duel(e)
			"duelround": swing = {"duel": true}; await _round(e)
			"duelend":
				for u in units.values(): u.z_index = 0
				_row(0); _row(1); await wait(0.2)
			"heal":
				if e.amt > 0:
					_number(pos(e.ref), "+%d" % e.amt, Color("8dff7a"))
					_burst(pos(e.ref), Color("8dff7a"), 14)
					_hp(e.ref, e.hp)
					A.at(pos(e.ref)).sound("mend", 0.6); A.at(pos(e.ref)).sound("up_hp", 0.30)
					await wait(0.22)
			"turn":
				left = TURN; _foe_fan(g.players[1].hand.size())
				if e.side == 0: A.sound("turn_mine", 0.5); _crystals(); await _banner(A.L("YOUR TURN", "ตาคุณ"), 0.42)
				else: A.at(Vector2(800, 120)).sound("turn_theirs", 0.34); _banner(A.L("ENEMY TURN", "ตาศัตรู"), 0.42, Color(0.86, 0.72, 0.70), 0.8) # nobody waits for it
			"draw":
				A.at(DECK[e.side]).sound("draw", 0.62 if e.side == 0 else 0.34, lerpf(1.28, 0.94, clampf(g.players[e.side].deck.size() / 25.0, 0.0, 1.0))) # a thin pile sounds thinner
				if e.side == 0:
					for c in g.players[0].hand:
						if c.uid == e.get("uid") and not hand.has(c.uid): _add_card(c); _soar(hand[c.uid]); _fan(); await wait(0.28)
				else: _foe_fan(mini(10, foe_hand.size() + 1)); await wait(0.1)
			"play":
				A.bot = auto or e.side == 1
				for u in hand.keys(): # the card leaves the hand at once
					if e.side == 0 and hi(u) < 0:
						if u == e.get("card", u) and e.get("id") != null and g.cards[e.id].type == "minion" and hand[u].id == e.id and not Stage.made_for(e.id): _ghost(hand[u])
						else: hand[u].queue_free()
						hand.erase(u)
				A.at(Vector2(800, 800) if e.side == 0 else Vector2(800, 60)).sound("put", 0.12 if Entry.has(str(e.get("id"))) else 0.6 if e.side == 0 else 0.34); _fan(); await _played(e)
			"cast": await _reveal(e.id, e.side, 0.6); _cast(e.from, e.id, e.side, e.get("target"), not (i < ev.size() and ev[i].type == "deflect"))
			"power": _cast(SB.R(e.side), "power:" + str(g.players[e.side].heroId), e.side, e.get("target")); A.sound("charge", 0.6); var pn: Node2D = hero[e.side].power; pn.scale = Vector2.ONE * 1.3; _to(pn, "scale", Vector2.ONE, 0.3, Tween.TRANS_BACK); await wait(0.2); _flip(e.side, true)
			"summon":
				var m = _m(e.uid)
				if not film.is_empty() and film.uid < 0: film.uid = e.uid
				if m == null: m = SB.makeMinion({"uid": e.uid, "cards": g.cards}, e.id, e.side); m["uid"] = e.uid
				if not units.has(e.uid):
					var a := A.art_of(g.cards[e.id])
					if not A._pics.has(a): await A.want([a])
					if ghost and is_instance_valid(ghost) and ghost.id == e.id: await _glide(_seat(m))
					if fresh_from_hand == e.id and Entry.has(e.id) and film.is_empty(): fresh_from_hand = ""; arrive = {}; await Entry.enter(self, m)
					else: _spawn(m, true); await wait(0.24)
					if arrive.get("id") == e.id and arrive.side == e.side: _sign_of(Vfx.of(e.id).sign, e.side, arrive.target, e.uid); arrive = {}
			"die":
				await _die(ev, i - 1)
				while i < ev.size() and ev[i].type == "die":
					i += 1
			"exile":
				if units.has(e.uid):
					var u: Unit = units[e.uid]
					units.erase(e.uid)
					_burst(u.home, Color("cfe0ff"), 20)
					_to(u, "scale", Vector2.ZERO, 0.25).tween_callback(u.queue_free)
					await wait(0.25)
			"secret": await _reveal(e.id, e.side, 1.0, A.L("TRAP!", "กับดัก!")); _cast(SB.R(e.side), e.id, e.side, e.get("target"))
			"titan":
				var sk: Dictionary = g.cards[e.id].titan[e.k]; cast = {"from": {"side": e.side, "kind": "minion", "uid": e.uid}, "d": g.cards[e.id]}
				if Stage.FILMS.has(sk.get("film", "")): film = {"film": sk.film, "side": e.side, "uid": e.uid, "name": sk.name}
				await _banner(str(sk.name), 0.7 if film.is_empty() else 0.35)
			"questdone": await _banner(A.L("QUEST COMPLETE", "เควสต์สำเร็จ"), 0.7)
			"forged":
				if e.side == 0: _burst(DECK[0], Color("ffb347"), 60); A.sound("clash_heavy", 0.8); shake = 0.5; _sync_hand(); _number(DECK[0], A.L("Forged!", "หลอมแล้ว!"), A.GOLD); await wait(0.5)
			"jobchange": await A.want([A.face(e.to), A.art_of(A.data.heroes[e.to].power)]); A.sound("fanfare_win", 0.7); _burst(hero[e.side].home, A.GOLD, 50); _face(e.side, e.to); _power(e.side); await _banner(A.L("JOB CHANGE: ", "เปลี่ยนอาชีพ: ") + str(A.data.heroes[e.to].name), 1.0)
			"phase2": risen = true; (A.music("boss2") if mood == "" else null); A.sound("quake_far", 1.0); shake = 0.9; await _banner(str(A.data.heroes[g.players[1].heroId].get("p2Name", "PHASE 2")), 1.1)
			"domain":
				if e.on:
					A.sound("bell_toll", 0.8)
					shake = 0.5
					await _banner(str(g.cards[SB.DOMAIN_CARD[e.id]].name), 1.0)
			"freeze": Vfx.hit(self, pos(e.ref), {"mark": "ice", "paint": cast.fx.paint if cast.get("fx") and cast.fx.paint in ["ice", "water", "moon", "spirit", "storm"] else "ice", "chip": "snow"}, 1, Vector2.UP, e.ref.kind == "hero"); _word(e.ref, A.L("Frozen", "แช่แข็ง"), Color("9fe0ff")); A.at(pos(e.ref)).sound("glint", 0.7, 0.8); A.at(pos(e.ref)).sound("surf_ice", 0.45, 0.8); _state(e.ref)
			"pop": _word({"kind": "minion", "uid": e.uid, "side": 0}, A.L("Ward", "บาเรีย"), Color("ffe58a")); A.at(pos({"kind": "minion", "uid": e.uid, "side": 0})).sound("ward_break", 0.8); A.at(pos({"kind": "minion", "uid": e.uid, "side": 0})).sound("glitter", 0.18, 1.5); _state({"kind": "minion", "uid": e.uid}); await wait(0.15)
			"parry", "dodge" when swing.has("seen"): if e.type == "dodge": swing = {} # it was seen: _parried, _dodged
			"dodge": _word(e.merged({"kind": "minion"}), A.L("Dodge", "หลบหลีก"), Color("dfe7f2")); A.sound("slash_wind", 0.5, 1.4)
			"parry": _word(e.merged({"kind": "minion"}), A.L("Parry", "ปัดสวน"), Color("ffb25a")); A.sound("clash_parry", 1.0)
			"deflect": await _deflected(e)
			"silence": _word(e.ref, A.L("Silence", "ใบ้"), Color("c79bff")); A.sound("hush", 0.8); _state(e.ref)
			"poison": _word(e.ref, A.L("Poison", "พิษ"), Color("7be04a"))
			"block": _word(e.merged({"kind": "minion"}), "-%d" % e.by, Color("c9ced8"))
			"bleedhit": _burst(pos(e.merged({"kind": "minion"})), Color("d1182b"), 18)
			"burn": await _reveal(e.id, e.side, 0.6, A.L("Hand is full", "มือเต็ม"))
			"fatigue": await _banner(A.L("Out of cards: %d damage", "เด็คหมด: %d ดาเมจ") % e.dmg, 0.6)
			"weaponbreak":
				A.sound("clash_heavy", 0.8, 0.85); var wb: Vector2 = (hero[e.side].weapon as Node2D).position; Vfx.hit(self, wb, {"mark": "smash", "paint": "steel", "chip": "shard"}, 6, Vector2.UP, false, 1.1); _burst(wb, Color("dfe7f2"), 30); _number(wb, A.L("Broken", "อาวุธพัง"), Color("dfe7f2"), 0.5); await wait(0.25)
			_: if QUIET.has(e.type): await _quiet(e)
			"reborn": _word(e.merged({"kind": "minion"}), A.L("Reborn", "คืนชีพ"), Color("ffd35a"))
	film = {}; sync()
	if SB.T(g.over) and not over: over = true; await _finish()
# the big move of this action: everything that is hit by it is hit at one moment of the move
func _film(all: Array, ev: Array, i: int) -> void:
	var f := film; film = {}; var dies := {}; var me: int = f.side
	for k in range(i, ev.size()):
		if ev[k].type == "die":
			dies[ev[k].uid] = true
	if f.film in Stage.MANY: # every bolt on its own, also when it strikes the same one again
		var k := i
		while k < ev.size() and ev[k].type in ["dmg", "die"]:
			if ev[k].type == "dmg": all.append(ev[k]); ev.remove_at(k)
			else: k += 1
		await stage.play(f.film, me, f.uid, dies, func(n: int): cast = {}; _damage([all[n]], true), all.map(func(e): return e.ref))
		return
	var rest := all.duplicate()
	stage.amt = all[0].amt
	await stage.play(f.film, me, f.uid, dies, func(u, last := true):
		cast = {}; var now := rest.filter(func(e): return u != null and e.ref.kind == "minion" and e.ref.uid == u.uid)
		if last: now = rest.duplicate()
		for e in now: rest.erase(e)
		if now.size(): _damage(now, true), all.map(func(e): return e.ref))
	if rest.size(): _damage(rest, true)
# a move that freezes: all that freezes or hurts in this action happens at its one moment
func _frost_film(ev: Array, i: int) -> void:
	var f := film; film = {}; var all := []; var ice := []; var dies := {}; var k := i
	while k < ev.size() and not ev[k].type in ["play", "turn"]:
		if ev[k].type == "die": dies[ev[k].uid] = true
		if ev[k].type == "dmg": all.append(ev[k]); ev.remove_at(k)
		elif ev[k].type == "freeze": ice.append(ev[k]); ev.remove_at(k)
		else: k += 1
	await stage.play(f.film, f.side, f.uid, dies, func(_u, _last := true):
		cast = {}
		for e in ice: _word(e.ref, A.L("Frozen", "แช่แข็ง"), Color("9fe0ff")); _state(e.ref)
		if all.size(): _damage(all, true), all.map(func(e): return e.ref))
func _key(r) -> String: return "h%d" % r.side if r.kind == "hero" else "m%d" % r.uid
func _hp(r, n: int) -> void:
	if r.kind == "hero": hero[r.side].hp.text = str(maxi(0, n))
	elif units.has(r.uid): units[r.uid].set_hp(n)
func _state(r) -> void:
	var m = _m(r.uid) if r.kind == "minion" else null
	if m and units.has(r.uid):
		units[r.uid].show_state(m)
var graves := {} # where the fallen stood: what a Last Breath does comes from there
func _whose(e: Dictionary) -> int: return int(e.by.uid) if e.get("by") else int(e.dr) if e.get("dr") else -1 # the minion whose own effect this is
func _from(uid: int, all: Array) -> void: # what a minion does by itself flies from the minion; afterwards the spell that is still going on has its say again
	var id: String = units[uid].id if units.has(uid) else graves[uid].id if graves.has(uid) else ""
	if id == "" or (not cast.is_empty() and cast.from.get("uid", -1) == uid): await _damage(all); return
	var old := cast; swing = {}; _cast({"kind": "minion", "side": all[0].by.side if all[0].get("by") else units[uid].side if units.has(uid) else graves[uid].side, "uid": uid}, id, 0, null, false); await _damage(all); cast = old
func _damage(all: Array, quiet := false) -> void:
	if not cast.is_empty(): # a spell flies from whoever cast it
		if not cast.has("fx"): cast["fx"] = Vfx.plain(cast.d)
		var fx_: Dictionary = cast.fx; var from := pos(cast.from); var t := 0.0; var big := 0
		for e in all: big = maxi(big, e.amt)
		if fx_.way == "sweep" and all.size() > 1: Vfx.sweep(self, fx_, all.map(func(e): return pos(e.ref)), big, from)
		var one: Dictionary = fx_ if fx_.way != "sweep" or all.size() > 1 else fx_.merged({"way": "dart"}, true)
		for e in all: t = maxf(t, Vfx.fly(self, from, pos(e.ref), one, e.amt))
		A.at(from).sound("cast_out", 0.4 + 0.05 * mini(6, big), {"fire": 0.85, "shadow": 0.7, "water": 1.15, "holy": 1.25}.get(Vfx.SOUND.get(fx_.paint, ""), 1.0)); await wait(t)
	var most := 0; var way := Vector2.ZERO # from where the blow comes
	if swing.has("dir"): way = swing.dir
	elif not cast.is_empty(): way = (pos(all[0].ref) - pos(cast.from)).normalized()
	for e in all:
		var at := pos(e.ref); most = maxi(most, e.amt); var x = cast.get("fx") if not cast.is_empty() else swing.get("back") if swing.has("by") and _key(e.ref) == swing.by else swing.get("fx") # its own look: what a spell is made of, how he strikes, how the other strikes back
		if e.ref.kind == "hero" and e.hp <= 0: last_blow[e.ref.side] = (x if x else {"mark": "cut" if swing.get("steel") else "smash", "paint": "steel"}).merged({"dir": way}, true)
		if x: Vfx.hit(self, at, x, e.amt, -way if swing.get("by") == _key(e.ref) else way, e.ref.kind == "hero", 0.86 if swing.get("by") == _key(e.ref) else 1.0)
		_number(at + Vector2(0, 30 if x else 0), "-%d" % e.amt, Color("ffcf5a") if SB.T(e.get("weak")) else Color("ff5a48"), (0.98 if e.get("adv") else 0.78 if e.amt <= 2 else 0.92 if e.amt <= 4 else 1.0 + minf(0.6, e.amt * 0.05)), 0.09 if x else 0.0, e.adv.ae if e.get("adv") else ""); _hp(e.ref, e.hp); _burst(at, Vfx.paint(x.paint)[3] if x else Color("ffd9a0"), (3 if x else 10) + mini(24, e.amt * 3))
		if e.ref.kind == "hero": hero[e.ref.side].armor.text = str(int(e.get("armor", 0))); _knock(hero[e.ref.side].node, hero[e.ref.side].home, e.amt, way)
		elif units.has(e.ref.uid): var u: Unit = units[e.ref.uid]; var tw := create_tween(); tw.tween_method(func(v: float): u.par("flash", v), 0.85 if not x else minf(0.7, 0.14 + e.amt * 0.06), 0.0, 0.28 if not x else 0.12); _knock(u, u.home, e.amt, way)
	var hurt := all.filter(func(e): return e.ref.kind == "minion" and e.hp > 0 and e.amt >= 2 and units.has(e.ref.uid) and A.PEOPLE.has(units[e.ref.uid].id)); hurt.sort_custom(func(a, b): return a.amt > b.amt)
	if hurt: A.at(units[hurt[0].ref.uid].home).speak(units[hurt[0].ref.uid].id, "ow", 0.46 + 0.03 * mini(6, hurt[0].amt))
	if quiet: return
	var hot_: Dictionary = swing.get("fx", {}) if swing.get("fx") else {"paint": "blood"}
	if most > 0 and (not cast.is_empty() or swing.has("fx")): Vfx.night(self, most)
	_impact(most, all); var ends: bool = all.any(func(e): return e.ref.kind == "hero" and e.hp <= 0); var heavy: bool = most >= 5 or all.any(func(e): return (e.ref.kind == "hero" and e.amt >= 3) or e.hp <= 0) # the look grows with the damage: 1-2 a scratch, 3-4 a blow, 5-6 the ground cracks, 7 and more the picture stops
	if most >= 7 and not ends and all.filter(func(e): return e.amt >= 7).size() == 1: (func(q): Slash._ink(self, pos(q.ref), Vfx.paint((cast if not cast.is_empty() else {"fx": hot_}).fx.paint)[2])).call(all.filter(func(e): return e.amt >= 7)[0])
	shake = maxf(shake, minf(1.0, most * (0.02 if most <= 2 else 0.06 if way != Vector2.ZERO else 0.10)))
	if heavy and most > 0: kick(way, minf(15.0, 3.0 + most * 1.3)); await get_tree().process_frame; await A.hitch(60 if ends else 52 if most >= 5 else 40) # the flash is on the picture, then it stands
	await wait(0.24 if most < 6 else 0.36)
func _impact(most: int, all: Array) -> void:
	var v := clampf(0.5 + most * 0.06, 0.0, 1.0); var s := swing; swing = {}; var last: bool = all.any(func(e): return e.ref.kind == "hero" and e.hp <= 0)
	if last: A.sound("clash_finish" if s.get("steel") else "hit_big", 1.0); A.sound("shock_debris", 0.8); A.blow(12, Vector2(800, 450), true); return # the blow that ends the match
	if s.has("duel"): return
	var p := pos(all.reduce(func(a, b): return b if b.amt > a.amt else a, all[0]).ref); A.blow(most, p, SB.T(s.get("steel")) and cast.is_empty())
	if not cast.is_empty(): # magic does not sound like a fist
		var el: String = "clock" if cast.d.get("cardClass") == "clockwright" else Vfx.SOUND.get(cast.fx.paint, "none"); var f := "el_" + el
		A.at(p).sound(f if A._sounds.has(f) else "el_none", clampf(0.6 + most * 0.05, 0.0, 1.0)); (A.at(p).sound("el_big", 0.7) if most >= 7 else null); return
	if s.get("steel") and s.get("foe"): A.at(p).any(A.CLASH, 0.55 + 0.05 * mini(6, most)) # steel on steel
	if most >= 8: A.at(p).sound("blade_ground" if s.get("steel") else "shock_debris", 0.9)
	elif most >= 6: A.at(p).sound("hit_big", v)
	else: A.at(p).any(["hit_body", "hit_body2", "hit_body3"], v)
func _knock(n: Node2D, home: Vector2, amt: int, way := Vector2.ZERO) -> void: var o := (way.rotated(randf_range(-0.2, 0.2)) if way != Vector2.ZERO else Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()) * minf(16.0, 5.0 + amt * 1.5); var w := create_tween(); w.tween_property(n, "position", home + o, 0.04); w.tween_property(n, "position", home, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
var seen_cut := {}
func _lunge(e: Dictionary, guard := "") -> void: # guard: the blow will not land
	cast = {}; var n: Node2D = hero[e.from.side].node if e.from.kind == "hero" else units.get(e.from.uid)
	if n == null: return
	var home := pos(e.from)
	var to := pos(e.to)
	var dir := (to - home).normalized()
	n.z_index = 20
	var u: Unit = units.get(e.from.uid) if e.from.kind == "minion" else null
	var t: Unit = units.get(e.to.uid) if e.to.kind == "minion" else null
	var wp = g.players[e.from.side].get("weapon")
	if wp == null and hero[e.from.side].has("last_w"):
		wp = hero[e.from.side].last_w
	swing = {"steel": A.steel(u.id) if u else wp != null and A.steel(wp.id), "foe": t != null and A.steel(t.id) and t.state.get("atk", 0) > 0, "atk": int(u.state.get("atk", 1)) if u else int(wp.atk) if wp else 1, "dir": dir}
	var own: Dictionary = Vfx.of(u.id if u else str(wp.id) if wp else ""); var other: Dictionary = Vfx.of(t.id) if t else {}
	if not (u and Slash.has(u.id)): swing["fx"] = own.get("hit", {"mark": "fist", "paint": "bone", "chip": ""})
	if t: swing["by"] = _key(e.from); swing["back"] = other.get("hit"); swing["far"] = own.has("shot"); swing["pair"] = [e.from, e.to]
	if u and not Slash.has(u.id): A.at(u.home).speak(u.id, "go", 0.52 + 0.02 * mini(6, swing.atk), not u.has_meta("struck")); u.set_meta("struck", true)
	if guard and t: await (_parried if guard == "parry" else _dodged).call(e, n, t, own, home, to, dir); return
	if u and Slash.has(u.id): 
		var whole: bool = t == null or not seen_cut.has(u.uid) or (_m(t.uid) == null); seen_cut[u.uid] = true; await Slash.tide(self, u, t if t else hero[e.to.side].node, home, to, whole); return # all of it the first time, for a kill and against a Hero
	if own.has("shot"): # who shoots stays where he is: a step back, and it flies
		var k := create_tween(); k.tween_property(n, "position", home + dir * 12.0, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); k.parallel().tween_property(n, "scale", Vector2.ONE * 1.10, 0.10); k.tween_property(n, "position", home - dir * 20.0, 0.04); k.tween_property(n, "position", home, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); k.parallel().tween_property(n, "scale", Vector2.ONE, 0.25); k.tween_callback(func(): n.z_index = 0)
		await wait(0.11); A.sound("cast_out", 0.5, 1.3); await wait(Vfx.fly(self, home + dir * 40.0, to, own.hit.merged({"way": "dart", "thing": own.shot}), int(swing.atk))); return
	var end_: bool = e.to.kind == "hero" and g.players[e.to.side].hp <= 0
	if end_: # he lifts himself, everything bright goes away, and then he strikes
		_zoom(home.lerp(to, 0.35), 1.16, 0.55); A.hollow(0.70); var q := create_tween(); q.tween_property(n, "position", home - dir * 46.0, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT); q.parallel().tween_property(n, "scale", Vector2.ONE * 1.22, 0.55); await wait(0.55); get_tree().create_timer(0.45).timeout.connect(_zoom.bind(to, 1.0, 0.4))
	elif int(swing.atk) >= 4: A.suck(0.25 / A.speed, clampf(0.30 + int(swing.atk) * 0.05, 0.0, 0.8), to)
	if swing.steel: get_tree().create_timer(0.12).timeout.connect(_slash.bind(int(swing.atk), u != null and SB.T(u.state.get("windfury")), u != null and SB.T(u.state.get("cleave"))))
	else: A.at(home.lerp(to, 0.5)).sound("swing_air", 0.5)
	A.at(home).sound("cloth", 0.30, 1.1)
	var w := create_tween(); w.tween_property(n, "position", home - dir * 26.0, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); w.parallel().tween_property(n, "scale", Vector2.ONE * 1.12, 0.15); w.tween_property(n, "position", to - dir * 84.0, 0.1).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN); await w.finished
	var b: Tween = n.create_tween(); b.tween_interval(0.08); b.tween_property(n, "position", home, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); b.parallel().tween_property(n, "scale", Vector2.ONE, 0.3); b.tween_callback(func(): n.z_index = 0)
# Who shoots from afar is answered all the same. First his shot is seen to land, then the other strikes back: he leaps over, or he shoots too.
func _answered(all: Array, next: Dictionary) -> void:
	var s := swing; s["far"] = false; var mine := all.filter(func(e): return _key(e.ref) == s.by); var rest := all.filter(func(e): return _key(e.ref) != s.by); var t: Unit = units.get(s.pair[1].uid)
	if rest.size(): await _damage(rest)
	if t == null or (mine.is_empty() and not (next.get("type") == "pop" and next.get("uid") == s.pair[0].get("uid"))): return
	var a := pos(s.pair[0]); var b := t.home; var d := (a - b).normalized(); var own := Vfx.of(t.id); t.z_index = 20; await wait(0.10); var w := t.create_tween(); swing = {"steel": A.steel(t.id), "foe": false, "atk": int(t.state.get("atk", 1)), "dir": d, "fx": s.back if s.back else {"mark": "fist", "paint": "bone", "chip": ""}}
	if own.has("shot"):
		w.tween_property(t, "position", b - d * 18.0, 0.05); w.tween_property(t, "position", b, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); A.sound("cast_out", 0.5, 1.15); await wait(Vfx.fly(self, b + d * 40.0, a, own.hit.merged({"way": "dart", "thing": own.shot}), swing.atk))
	else:
		A.sound("swing_air", 0.5, 1.1); w.tween_property(t, "position", b - d * 16.0, 0.07); w.tween_property(t, "position", a - d * 84.0, 0.12).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN); w.tween_interval(0.07); w.tween_property(t, "position", b, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); await wait(0.19)
	if mine.size(): await _damage(mine)
	else: swing = {}
	if is_instance_valid(t): t.z_index = 0
	var u0 = units.get(s.pair[0].get("uid"))
	if u0: u0.z_index = 0
# Parry may never be mistaken for that: the table goes dark, the eye goes in, the blow (or the bullet) crawls the last bit, steel rings, and the very same blow flies back.
var zoom := 1.0; var roll := 0.0; var zoom_at := Vector2(800, 450)
func _parried(e: Dictionary, n: Node2D, t: Unit, own: Dictionary, home: Vector2, to: Vector2, dir: Vector2) -> void:
	swing["seen"] = true; swing["far"] = false; swing["back"] = swing.get("fx", swing.get("back")); var shot: bool = own.has("shot"); var at := to - dir * 58.0; var look := {"way": "dart", "thing": own.get("shot", ""), "mark": "dart", "paint": "gold", "chip": "spark"}; if shot: look = own.hit.merged({"way": "dart", "thing": own.shot})
	t.z_index = 21; zoom_at = at.lerp(Vector2(800, 450), 0.25); create_tween().tween_property(self, "zoom", 1.5, 0.20).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT); Vfx.night(self, 9); var w := n.create_tween(); w.tween_property(n, "position", home - dir * 24.0, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); await wait(0.13)
	var long_ := 0.12
	if shot: A.sound("cast_out", 0.5, 1.2); w = n.create_tween(); w.tween_property(n, "position", home, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); long_ = Vfx.fly(self, home + dir * 40.0, at, look, int(swing.atk))
	else: A.sound("swing_air", 0.6); w = n.create_tween(); w.tween_property(n, "position", at - dir * 62.0, long_)
	await wait(long_ * 0.45); Engine.time_scale = A.speed * 0.16; A.sound("glint", 0.8, 1.2); var g_ := t.create_tween(); g_.tween_property(t, "rotation", -0.16 if dir.x >= 0 else 0.16, long_ * 0.3); g_.parallel().tween_property(t, "position", t.home + dir * 10.0, long_ * 0.3); await wait(long_ * 0.55)
	Engine.time_scale = A.speed; A.sound("clash_parry", 1.0); A.sound("clash_heavy", 0.55, 1.3); g_ = t.create_tween(); g_.tween_property(t, "rotation", 0.10 if dir.x >= 0 else -0.10, 0.05); g_.parallel().tween_property(t, "position", t.home - dir * 30.0, 0.05); g_.tween_property(t, "position", t.home, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); g_.parallel().tween_property(t, "rotation", 0.0, 0.3); g_.tween_callback(func(): t.z_index = 0)
	Vfx.hit(self, at, {"mark": "cut", "paint": "gold", "chip": "spark"}, 8, -dir, false, 1.5); Vfx.hit(self, at, {"mark": "ring", "paint": "gold", "chip": ""}, 5, -dir, false, 1.2); _burst(at, Color("ffe9a0"), 70); kick(-dir, 12.0); _state(e.to); _shout(at, A.L("PARRY!", "ปัดสวน!"), A.L("The blow goes back", "การโจมตีเด้งกลับ"), Color("ffd75e"), 58)
	await get_tree().process_frame; await A.hitch(110); create_tween().tween_property(self, "zoom", 1.0, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if shot: A.sound("cast_out", 0.6, 1.4); await wait(Vfx.fly(self, at, home, look, int(swing.atk))); n.z_index = 0
	else: w = n.create_tween(); w.tween_property(n, "position", home, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); w.tween_callback(func(): n.z_index = 0); await wait(0.13)
func _shout(at: Vector2, t: String, why: String, c: Color, fs: int, side_ := 0.0) -> void: # what became of my attack: the word, and below it what that means. It stands beside, never on the two
	if side_ == 0.0: side_ = 1.0 if at.x < 960 else -1.0
	var o := Node2D.new(); o.position = at + Vector2(side_ * (fs * 4.1), -10); o.z_index = 40; fx.add_child(o); var a := A.label(o, Vector2.ZERO, fs, t, c, 700); a.add_theme_constant_override("outline_size", 14); var b := A.label(o, Vector2(0, fs * 0.82), int(fs * 0.46), why, Color("fff6de"), 700); b.add_theme_constant_override("outline_size", 9)
	o.scale = Vector2.ONE * 1.7; var q := o.create_tween(); q.tween_property(o, "scale", Vector2.ONE, 0.10); q.tween_interval(0.80); q.tween_property(o, "modulate:a", 0.0, 0.25); q.tween_callback(o.queue_free)
func _zoom(at: Vector2, to: float, long_: float) -> void: zoom_at = at.lerp(Vector2(800, 450), 0.25) if to != 1.0 else zoom_at; create_tween().tween_property(self, "zoom", to, long_).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
func _echo(t: Unit, at: Vector2, c: Color) -> void: # what he leaves behind for a moment
	var n := Node2D.new(); n.position = at; n.modulate = c; low.add_child(n); var a := A.sprite(t.art.texture, Vector2.ZERO, t.box * Unit.K, n); a.material = (t.mats[0] as ShaderMaterial).duplicate(); A.sprite(t.frame_.texture, Vector2.ZERO, t.box * Unit.K, n)
	var w := n.create_tween(); w.tween_interval(0.12); w.tween_property(n, "modulate:a", 0.0, 0.45); w.tween_callback(n.queue_free)
# Dodge: he is not there any more. The blow goes through his shadow; nobody is hurt.
func _dodged(e: Dictionary, n: Node2D, t: Unit, own: Dictionary, home: Vector2, to: Vector2, dir: Vector2) -> void:
	swing["seen"] = true; swing["far"] = false; var shot: bool = own.has("shot"); var off := Vector2(-88.0 if t.home.x > 800 else 88.0, 0) - dir * 0.0; t.z_index = 21; _zoom(to, 1.18, 0.16); var w := n.create_tween(); w.tween_property(n, "position", home - dir * 26.0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); await wait(0.14)
	var long_ := 0.16; w = n.create_tween()
	if shot: A.sound("cast_out", 0.5, 1.2); w.tween_property(n, "position", home, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); long_ = Vfx.fly(self, home + dir * 40.0, to + dir * 230.0, own.hit.merged({"way": "dart", "thing": own.shot}), int(swing.atk)) * 0.75
	else: A.sound("swing_air", 0.6); w.tween_property(n, "position", to - dir * 14.0, long_).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN); w.tween_interval(0.10); w.tween_property(n, "position", home, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await wait(long_ * 0.40); Engine.time_scale = A.speed * 0.35; A.sound("slash_wind", 0.8, 1.35); var g_ := t.create_tween()
	for k in 3: get_tree().create_timer(long_ * 0.12 * k).timeout.connect(func(): _echo(t, t.home + off * k * 0.3, Color(0.75, 0.90, 1.0, 0.62 - k * 0.14)))
	g_.tween_property(t, "position", t.home + off, long_ * 0.42).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT); g_.parallel().tween_property(t, "rotation", signf(off.x) * 0.20, long_ * 0.42); await wait(long_ * 0.60)
	Engine.time_scale = A.speed; _state(e.to); _shout(to, A.L("DODGE!", "หลบ!"), A.L("It missed: nobody is hurt", "ตีไม่โดน ไม่มีใครเจ็บ"), Color("e4f3ff"), 50, -signf(off.x)); await wait(0.42); g_ = t.create_tween(); g_.tween_property(t, "position", t.home, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); g_.parallel().tween_property(t, "rotation", 0.0, 0.2); _zoom(to, 1.0, 0.24); await wait(0.28); t.z_index = 0; n.z_index = 0
# Deflect: the spell breaks its flight on a pane of light and is gone to the side.
func _deflected(e: Dictionary) -> void:
	var r_ := {"kind": "minion", "side": e.side, "uid": e.uid}; var to := pos(r_); var from := pos(cast.from) if not cast.is_empty() else Vector2(800, 450); var dir := (to - from).normalized(); if dir == Vector2.ZERO: dir = Vector2.UP
	var look: Dictionary = (cast.fx if not cast.is_empty() and cast.get("fx") else Vfx.plain({})).duplicate(); look["way"] = "dart"; if str(look.get("thing", "")) == "": look["thing"] = "star"
	var at := to - dir * 70.0; _zoom(to, 1.18, 0.16); Vfx.night(self, 5); A.sound("cast_out", 0.6); var long_ := Vfx.fly(self, from, at, look, 4); await wait(long_ * 0.55); Engine.time_scale = A.speed * 0.35; await wait(long_ * 0.45); Engine.time_scale = A.speed
	A.sound("clash_parry", 0.8, 1.25); A.sound("ward_break", 0.45, 1.4); Vfx.hit(self, at, {"mark": "ring", "paint": "glass", "chip": "shard"}, 5, -dir, false, 0.9); _burst(at, Color("9fe0ff"), 36); kick(dir, 6.0); _state(r_); Vfx.fly(self, at, at + (-dir).rotated(1.05 if to.x < 800 else -1.05) * 620.0, look, 4)
	_shout(to, A.L("DEFLECT!", "ปัดสกิล!"), A.L("The spell does nothing", "เวทไม่เข้า"), Color("8fdcff"), 50); await get_tree().process_frame; await A.hitch(60); await wait(0.50); _zoom(to, 1.0, 0.24); await wait(0.24)
func _slash(atk: int, twice: bool, wide: bool) -> void: # steel sounds like the weight behind it
	if twice: A.sound("slash_rapid", 0.8, 1.15)
	elif wide or atk >= 7: A.sound("slash_cleave", 0.95)
	elif atk >= 5: A.any(["slash_impact", "slash_ring"], 0.9)
	elif atk >= 4: A.any(["slash_metal", "slash_crisp"], 0.8)
	else: A.any(A.LIGHT, 0.7, 1.06)
func _duel(e: Dictionary) -> void: # the two step out and stand eye to eye
	var a: Unit = units.get(e.a.uid); var b: Unit = units.get(e.b.uid)
	if a == null or b == null: return
	A.sound("steel_scrape", 0.8); a.z_index = 20; b.z_index = 20; var y := 453.0; a.home = Vector2(712, y); b.home = Vector2(888, y); _to(a, "position", a.home, 0.3, Tween.TRANS_BACK); _to(b, "position", b.home, 0.3, Tween.TRANS_BACK); await wait(0.42)
func _round(_e: Dictionary) -> void:
	for u in units.values():
		if u.z_index == 20: var w := create_tween(); w.tween_property(u, "position:x", 800.0 + (u.home.x - 800.0) * 0.72, 0.07).set_ease(Tween.EASE_IN); w.tween_property(u, "position:x", u.home.x, 0.16).set_ease(Tween.EASE_OUT)
	A.any(A.DUEL, 0.8, randf_range(0.95, 1.1)); await wait(0.07)
func _die(ev: Array, i: int) -> void:
	var heard := 0; var last := 0
	while i < ev.size() and ev[i].type == "die":
		var u: Unit = units.get(ev[i].uid); i += 1
		if u == null: continue
		units.erase(u.uid); u.dead = true; graves[u.uid] = {"home": u.home, "id": u.id, "side": u.side}
		if Entry.has(u.id) and not u.has_meta("gone") and not SB.T(u.state.get("silenced")): last += 1; A.at(u.home).speak(u.id, "end", 0.7); Entry.leave(self, u); continue
		if heard < 3: heard += 1; A.voices(A.falling(u.d, u.id), u.home) # many at once: three voices are enough
		if last < 2 and (A.PEOPLE.has(u.id) or A.LINES.has(u.id)): last += 1; A.at(u.home).speak(u.id, "end", 0.7 if last == 1 else 0.45)
		if u.has_meta("gone"): u.queue_free(); continue
		var w := create_tween(); w.tween_method(func(v: float): u.par("burn", v), 0.0, 1.0, 0.5); w.parallel().tween_property(u, "modulate:a", 0.0, 0.2).set_delay(0.3); w.tween_callback(u.queue_free)
		u.back.visible = false; u.over.visible = false; _burst(u.home, Color("ff8a3a"), 16)
	await wait(0.34); _row(0); _row(1); await wait(0.1)
var fresh_from_hand := "" # only who is played from the hand says his line, not every copy that is called
func _greet(id: String, where := Vector2.INF) -> void:
	if id != fresh_from_hand: A.bring_lines(id); return
	fresh_from_hand = ""; get_tree().create_timer(0.22, true, false, true).timeout.connect(func(): A.at(where).line(id, "play"))
func _played(e: Dictionary) -> void:
	cast = {}
	if e.get("id") == null: await _reveal("", e.side, 0.7, A.L("Secret", "กับดักลับ")); return
	var d: Dictionary = g.cards[e.id]; A.bring_lines(e.id); A.want(Entry.pics(e.id)); fresh_from_hand = e.id if d.type == "minion" else ""
	if e.side == 1:
		foe_hand_out()
		await _reveal(e.id, 1, 0.95, "", d.type == "minion" and not Stage.made_for(e.id))
	elif d.type != "minion": A.sound("card_brush", 0.9); await _reveal(e.id, 0, 0.3)
	if Stage.made_for(e.id): film = {"film": Stage.CARDS[e.id], "side": e.side, "uid": e.get("uid", -1), "name": d.name}
	if d.type == "minion" and Vfx.of(e.id).has("sign") and film.is_empty(): arrive = {"id": e.id, "side": e.side, "target": e.get("target")}
	if d.type == "spell" or d.get("battlecry"): _cast(SB.R(e.side), e.id, e.side, e.get("target"), d.type != "minion" and film.is_empty())
var arrive := {} # a minion on its way to the table whose Arrival has a sign
func _cast(from: Dictionary, id: String, side: int, target = null, show_ := true) -> void: # from now on what is hurt is hurt by this
	var o := Vfx.of(id); var pw := id.begins_with("power:"); var d: Dictionary = SB.heroPower(g, side) if pw else g.cards[id]; cast = {"from": from, "d": d, "fx": o.get("cast", Vfx.plain(d))}
	if show_ and o.has("sign"): _sign_of(o.sign, side, target, from.uid if from.kind == "minion" else -1); A.sound("mend" if o.sign.paint in ["holy", "leaf", "gold", "volt", "cream"] else "glint", 0.4, 0.9)
func _sign_of(x: Dictionary, side: int, target, uid: int) -> void: # nothing is hurt: a sign over whom it is for
	var row := func(s: int) -> Array: return units.values().filter(func(u): return u.side == s and u.d.type == "minion")
	match x.whom:
		"mine", "foes":
			var l: Array = row.call(side if x.whom == "mine" else 1 - side); l.sort_custom(func(a, b): return a.home.x < b.home.x)
			for i in l.size(): Vfx.sign_(self, l[i].home, x.thing, x.paint, 23.0, i * 0.05)
			if l.is_empty(): Vfx.sign_(self, pos(SB.R(side)), x.thing, x.paint, 34.0)
		"foe": pass # whom chance picked is seen when it is frozen
		"deck": Vfx.sign_(self, DECK[side] + Vector2(0, -10), x.thing, x.paint, 30.0)
		_:
			var r = target if x.whom == "target" and target else {"kind": "minion", "side": side, "uid": uid} if x.whom in ["self", "target"] and units.has(uid) else SB.R(side)
			if r.kind == "hero" or units.has(r.uid): Vfx.sign_(self, pos(r), x.thing, x.paint, 34.0 if r.kind == "hero" else 28.0)
func foe_hand_out() -> void:
	if foe_hand.size():
		foe_hand.pop_back().queue_free()
func _reveal(id: String, side: int, t: float, note := "", goes := false) -> void: # the card is shown to both players
	var at := Vector2(_side(), 420); var n: Node; A.at(at).sound("put", 0.5, 0.9)
	if id == "": n = A.sprite(load("res://art/back_nightstair.webp"), at, Vector2(190, 254), fx)
	else:
		await A.want(CardFace.pics(g.cards[id])); n = CardFace.make(id, g.cards); fx.add_child(n); _place(n, at); n.scale = Vector2.ONE * 0.64
	if note != "": var l := A.label(fx, at + Vector2(0, -262), 30, note, A.GOLD); get_tree().create_timer(t + 0.1).timeout.connect(l.queue_free)
	n.modulate.a = 0.0; _to(n, "modulate:a", 1.0, 0.1); var y: float = n.position.y; n.position.y = y + (-160 if side == 1 else 160); _to(n, "position:y", y, 0.18, Tween.TRANS_BACK); await wait(t + 0.15)
	if goes: _ghost(n); return # it flies to its place by itself
	_to(n, "modulate:a", 0.0, 0.18).tween_callback(n.queue_free)

# ---------- effects ----------
func _number(at: Vector2, t: String, c: Color, k := 1.0, late := 0.0, el := "") -> void: # late: first one sees the blow, then what it did
	var l := A.label(fx, at, 58, t, c); l.z_index = 40
	if el: A.sprite(load("res://art/el9_%s.webp" % el), l.size * 0.5 - Vector2(A.title.get_string_size(t, 0, -1, 58).x * 0.5 + 34, 0), Vector2(56, 56), l) # more than the card says: this is why
	l.scale = Vector2.ONE * 2.1 * k; var w := l.create_tween(); (func(): l.visible = false; w.tween_interval(late); w.tween_callback(l.show)).call() if late > 0.0 else null; w.tween_property(l, "scale", Vector2.ONE * k, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); w.tween_interval(0.5); w.tween_property(l, "position:y", l.position.y - 36, 0.3); w.parallel().tween_property(l, "modulate:a", 0.0, 0.3); w.tween_callback(l.queue_free)
func _word(r, t: String, c: Color) -> void: var l := A.label(fx, pos(r) + Vector2(0, -30), 30, t, c); var w := create_tween(); w.tween_property(l, "position:y", l.position.y - 44, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); w.tween_property(l, "modulate:a", 0.0, 0.2); w.tween_callback(l.queue_free)
# What the rules do beside blows and heals. Until 2 Jan 2027 these went by without a picture (the owner: "check whether some animations are missing"): all that the old web client showed is here again. test/events.gd keeps it so.
const QUIET := ["deathrattle", "bleed", "weaken", "thorns", "overheal", "adapt", "feast", "judged", "handbuff", "shuffle", "tempered", "guard", "burnt", "barrier", "clash", "banquet", "weaponfx", "queststart", "reveal"]
func _quiet(e: Dictionary) -> void:
	var r: Dictionary = {"kind": "minion", "uid": e.uid, "side": e.side} if e.has("uid") else e.ref if e.has("ref") else {"kind": "hero", "side": e.side}; var at := pos(r); var up := Vector2.UP
	match e.type:
		"deathrattle": Vfx.hit(self, at, {"mark": "ghost", "paint": "spirit", "chip": "spark"}, 3, up, false, 1.1); _word(r, A.L("Last Breath", "เสียงสุดท้าย"), Color("bfe3ff")); A.at(at).sound("hush", 0.5, 1.2); await wait(0.28)
		"bleed": _burst(at, Color("d1182b"), 14); _word(r, A.L("Bleed %d", "เลือดออก %d") % e.x, Color("ff8a8a")); A.at(at).sound("slash_wind", 0.35, 0.8); _state(r); await wait(0.12)
		"weaken": Vfx.hit(self, at, {"mark": "gas", "paint": "shadow", "chip": ""}, 2, -up, false, 0.9); _word(r, A.L("-%d Attack", "-%d พลังโจมตี") % e.n, Color("c9b3ff")); A.at(at).sound("hush", 0.5, 0.85); _state(r); await wait(0.15)
		"thorns": Vfx.hit(self, at, {"mark": "spikes", "paint": "leaf", "chip": "leaf"}, 2, up, false, 0.9); _word(r, A.L("Thorns %d", "หนาม %d") % e.by, Color("a8e07a")); await wait(0.1)
		"overheal": _burst(at, Color("b8ffb0"), 18); _word(r, A.L("Overheal", "ฮีลเกิน"), Color("b8ffb0")); await wait(0.12)
		"adapt", "feast": _burst(at, A.GOLD, 24); _number(at, "+%d/+%d" % [e.n, e.n], A.GOLD, 0.8); A.at(at).sound("up_atk", 0.5); _state(r); await wait(0.22)
		"judged": Vfx.hit(self, at, {"mark": "ray", "paint": "gold", "chip": "spark"}, 3, -up, false, 1.0); _word(r, A.L("Next damage x2", "ดาเมจถัดไป x2"), Color("ffe58a")); A.at(at).sound("glint", 0.5, 0.8); await wait(0.2)
		"handbuff":
			var t := "+%d/+%d" % [e.atk, e.hp]; A.sound("up_atk", 0.45)
			if e.side == 0:
				for u in hand: if u in e.get("uids", []): var f: CardFace = hand[u]; var c: Vector2 = f.position + Vector2(CardFace.SIZE.x * 0.5, CardFace.SIZE.y * 0.5 * (1.0 - f.scale.y)); _burst(c, A.GOLD, 16); _number(c, t, A.GOLD, 0.6)
			else: _burst(Vector2(640, 30), A.GOLD, 30); _number(Vector2(640, 90), t, A.GOLD, 0.6)
			await wait(0.2)
		"shuffle": _burst(DECK[e.side], Color("9fd0ff"), 18); _number(DECK[e.side] + Vector2(0, -40), "+%d" % e.get("count", 1), Color("cfe7ff"), 0.6); A.at(DECK[e.side]).sound("shuffle", 0.5); await wait(0.15)
		"tempered":
			if e.on: Vfx.hit(self, at, {"mark": "seal", "paint": "glass", "chip": ""}, 4, up, false, 1.4); _word(r, A.L("Tempered Glass", "กระจกนิรภัย"), Color("9fe0ff")); A.at(at).sound("glint", 0.6, 1.2)
			else: Vfx.hit(self, at, {"mark": "smash", "paint": "glass", "chip": "shard"}, 6, up, false, 1.4); _word(r, A.L("Glass breaks", "กระจกแตก"), Color("9fe0ff")); A.at(at).sound("ward_break", 0.9)
			await wait(0.25)
		"guard": Vfx.hit(self, at, {"mark": "seal", "paint": "glass", "chip": ""}, 3, up, false, 1.2); _word(r, A.L("Prevents 3", "กัน 3"), Color("9fe0ff")); await wait(0.15)
		"burnt": _burst(at, Color("ff8a4a"), 20); _word(r, A.L("Next Spell: 3 Mana less", "เวทถัดไป -3 มานา"), Color("ffb25a")); await wait(0.2)
		"barrier": _burst(at, Color("9fd0ff"), 14); _word(r, A.L("Spectacle %d", "มหกรรม %d") % maxi(0, int(e.value)), Color("cfe7ff")); await wait(0.1)
		"clash": A.sound("clash_heavy", 1.0); shake = 0.8; await _banner(A.L("SPECTACLES CLASH  %d : %d", "มหกรรมปะทะกัน  %d : %d") % [e.a, e.b], 0.9)
		"banquet": _cast(SB.R(e.side), "chf_grand_banquet", e.side); await _banner(A.L("GRAND BANQUET  (%d left)", "GRAND BANQUET  (เหลือ %d ครั้ง)") % e.left, 0.5)
		"weaponfx": _cast(SB.R(e.side), e.id, e.side); var w: Node2D = hero[e.side].weapon; w.scale = Vector2.ONE * 1.25; _to(w, "scale", Vector2.ONE, 0.3); _burst(w.position, Color("ffe0a0"), 16); await wait(0.15)
		"queststart": (await _banner(A.L("NEW QUEST: %s", "เควสต์ใหม่: %s") % g.quests[e.id].name, 0.7) if e.side == 0 else null)
		"reveal": for k in e.ids: await _reveal(k, 1 - int(e.side), 0.7, A.L("In the other hand", "ในมืออีกฝ่าย"))
static var _dot: GradientTexture2D
func dot() -> Texture2D:
	if _dot == null: _dot = GradientTexture2D.new(); _dot.fill = GradientTexture2D.FILL_RADIAL; _dot.fill_from = Vector2(0.5, 0.5); _dot.fill_to = Vector2(0.5, 0.0); _dot.width = 64; _dot.height = 64; var gr := Gradient.new(); gr.offsets = PackedFloat32Array([0.0, 0.3, 1.0]); gr.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)]); _dot.gradient = gr
	return _dot
static var _add: CanvasItemMaterial
func add_mat() -> Material:
	if _add == null: _add = CanvasItemMaterial.new(); _add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _add
func _burst(at: Vector2, c: Color, n: int) -> void:
	var p := CPUParticles2D.new(); p.texture = dot(); p.material = add_mat(); p.position = at; p.one_shot = true; p.explosiveness = 1.0; p.amount = n; p.lifetime = 0.5; p.spread = 180; p.initial_velocity_min = 120; p.initial_velocity_max = 420; p.damping_min = 300; p.damping_max = 500; p.gravity = Vector2(0, 260); p.scale_amount_min = 0.08; p.scale_amount_max = 0.3; p.color = c; fx.add_child(p); p.emitting = true
	var s := Sprite2D.new(); s.texture = dot(); s.material = add_mat(); s.position = at; s.modulate = c; s.scale = Vector2.ONE * 1.5; fx.add_child(s); var w := create_tween(); w.tween_property(s, "scale", Vector2.ONE * 4.2, 0.2).set_ease(Tween.EASE_OUT); w.parallel().tween_property(s, "modulate:a", 0.0, 0.2); w.tween_callback(s.queue_free); get_tree().create_timer(0.8).timeout.connect(p.queue_free)
func _dust(at: Vector2) -> void: var p := CPUParticles2D.new(); p.texture = dot(); p.position = at + Vector2(0, 70); p.one_shot = true; p.explosiveness = 1.0; p.amount = 18; p.lifetime = 0.55; p.direction = Vector2(0, -1); p.spread = 88; p.initial_velocity_min = 60; p.initial_velocity_max = 190; p.damping_min = 200; p.damping_max = 300; p.gravity = Vector2.ZERO; p.scale_amount_min = 0.3; p.scale_amount_max = 0.8; p.color = Color(0.85, 0.78, 0.66, 0.35); low.add_child(p); p.emitting = true; get_tree().create_timer(0.8).timeout.connect(p.queue_free)
func _banner(t: String, hold: float, tint := Color.WHITE, big := 1.0) -> void: await Hud.ribbon(self, t, hold, tint, big)

# ---------- turns ----------
func think(f: Callable) -> Variant: # on a phone the bot thinks beside the picture; the web version has one thread only
	if OS.has_feature("web") or not OS.has_feature("threads"): await get_tree().process_frame; return f.call()
	var out := [null]; var t := WorkerThreadPool.add_task(func(): out[0] = f.call())
	while not WorkerThreadPool.is_task_completed(t): await get_tree().process_frame
	WorkerThreadPool.wait_for_task_completion(t); return out[0]
# ---------- whose hour it is: the music turns when the match does (tuned on 160 duels: it comes in 105 of 107 won ones, about the sixth turn, and who hears it wins 84 of 100)
var mood := ""; var lowest := 0.0; var halo: Node2D; var embers: CPUParticles2D
func _power_of(p: Dictionary) -> float:
	var n: float = p.hand.size() * 1.1 + (g.cards[p.weapon.id].get("atk", 0) if p.weapon else 0)
	for x in p.board: n += 2.0 if SB.T(x.isLocation) else (0.6 if SB.T(x.frozen) else 1.0) * x.atk + 0.7 * x.hp + (1.5 if SB.T(x.shield) else 0.0)
	return n
func lead() -> float: var a: Dictionary = g.players[0]; var b: Dictionary = g.players[1]; return _power_of(a) - _power_of(b) + (a.hp + a.armor - b.hp - b.armor) * 0.35
func in_reach() -> bool: # my minions could end it with their next blows
	var n := 0
	for x in g.players[1].board:
		if SB.T(x.taunt) and not SB.T(x.stealth): return false
	for x in g.players[0].board: n += 0 if SB.T(x.isLocation) else int(x.atk) * (2 if SB.T(x.windfury) else 1)
	return n >= (g.players[1].hp + g.players[1].armor) * 0.85
func _feel() -> void:
	if practice or lesson or g.over: return
	var l := lead(); var near := in_reach(); lowest = minf(lowest, l); var want := mood
	if mood == "" and g.turn >= 5 and (l >= 10.0 or near): want = "turn" if lowest <= -8.0 else "climax" if near else "hero"
	elif mood == "hero" and near: want = "climax"
	elif mood != "" and l <= -2.0 and not near: want = ""; lowest = l
	var strong := mood != "" and l >= (22.0 if might else 30.0); if strong != might: might = strong; _mighty()
	if want == mood: return
	var swing := l - turn_lead if g.active == 0 else 0.0; var over_ := mood == "" and (swing >= 10.0 if want == "turn" else swing >= 18.0) # in one turn from behind to the front: about every third match (tuned on 260)
	mood = want; print("MOOD ", mood, " turn ", g.turn, " lead ", snappedf(l, 0.1), " SNAP" if over_ else "")
	if over_: _shine(); _flash(); A.snap(mood); return
	A.music(mood if mood != "" else _ground()); _shine()
var turn_lead := 0.0; var might := false # how the match stood when my turn began; far ahead
func _flash() -> void: # one soft warm light over the table: no hard white, never twice in a row (it must not hurt the eyes)
	var f := ColorRect.new(); f.color = Color(1.0, 0.9, 0.72); f.modulate.a = 0.0; f.mouse_filter = Control.MOUSE_FILTER_IGNORE; f.size = Vector2(2800, 1500); f.position = Vector2(-600, -300); top.add_child(f); f.name = "Flash"; A.hitch(60)
	var w := create_tween().set_ignore_time_scale(); w.tween_property(f, "modulate:a", 0.34, 0.07); w.tween_property(f, "modulate:a", 0.0, 0.5).set_trans(Tween.TRANS_SINE); w.tween_callback(f.queue_free)
func _mighty() -> void: # far ahead: my light grows and the other side turns pale
	_shine(); embers.speed_scale = 1.6 if might else 1.0; _to(hero[1].node, "modulate", Color(0.78, 0.8, 0.9) if might else Color.WHITE, 0.8)
# ---------- the last blow is there: what stands on the table can end it now (only blows at the Hero; Spells in the hand are for the player to find)
var lock: Node2D; var lock_w: Tween; var locked := false; var lock_turn := -1
func can_end() -> bool: # played on a copy with the real rules, so it is never a false promise (a Secret stays a secret)
	if g.over or g.active != 0 or g.get("pending"): return false
	var most := int(g.players[0].weapon.atk) * 2 if g.players[0].weapon else 0
	for x in g.players[0].board: most += 0 if SB.T(x.isLocation) else int(x.atk) * maxi(1, int(x.attacks))
	if most * 2 < g.players[1].hp + g.players[1].armor: return false
	var c: Dictionary = SB.previewCopy(g, 0, 5); c["ai0"] = true; var foe_ = SB.R(1)
	for k in 24:
		var did := false
		if SB.T(SB.canHeroAttack(c, 0)) and SB.attackTargets(c, 0).any(func(r): return r.kind == "hero"): did = SB.T(SB.attack(c, 0, SB.R(0), foe_))
		else:
			for x in c.players[0].board:
				if SB.T(SB.minionCanAttack(c, x)) and SB.minionTargets(c, x).any(func(r): return r.kind == "hero"): did = SB.T(SB.attack(c, 0, SB.MR(x), foe_)); break
		if SB.T(c.over): return c.winner == 0
		if not did or c.get("pending"): return false
	return false
func _aim_lock() -> void:
	var now := not lesson and not auto and not over and can_end()
	if now == locked: return
	locked = now
	if lock_w: lock_w.kill()
	if now:
		if lock == null:
			lock = Node2D.new(); hero[1].node.add_child(lock); hero[1].node.move_child(lock, 0); lock.draw.connect(func():
				var r := 126.0 + 5.0 * sin(clock * 4.0) # behind the picture: his Health and his Power stay readable
				for i in 4:
					var a := clock * 0.35 + TAU * i / 4.0
					for q in [[17.0, Color(0.2, 0.02, 0.0, 0.85)], [10.0, Color("ff4a2e")], [3.5, Color("ffe0a0")]]: lock.draw_arc(Vector2.ZERO, r, a, a + 0.95, 20, q[1], q[0], true)
					var d := Vector2.from_angle(a + 0.475); lock.draw_colored_polygon([d * (r - 26.0), d * (r - 3.0) + d.orthogonal() * 13.0, d * (r - 3.0) - d.orthogonal() * 13.0], Color("ff4a2e")))
		lock.scale = Vector2.ONE * 1.9; lock.modulate.a = 0.0; _to(lock, "scale", Vector2.ONE, 0.32, Tween.TRANS_BACK); lock_w = _to(lock, "modulate:a", 1.0, 0.18)
		if lock_turn != g.turn: lock_turn = g.turn; print("LOCK turn ", g.turn); A.sound("ronin_click", 0.7)
	else: lock_w = _to(lock, "modulate:a", 0.0, 0.2)
var risen := false # the boss is in his second phase
func _ground() -> String: return "battle" if not A.data.heroes[g.players[1].baseHeroId].get("boss") else "boss2" if risen else "boss"
func _shine() -> void: # the hero of this hour stands in his own light
	if halo == null:
		var n: Node2D = hero[0].node; halo = Node2D.new(); halo.material = add_mat(); halo.modulate.a = 0.0; n.add_child(halo); n.move_child(halo, 0); halo.draw.connect(func():
			var b: Vector2 = hero[0].box.size * (3.3 + (0.5 if might else 0.0) + (0.34 * A.beat() if A.beat() > 0.0 else 0.12 * sin(clock * 2.6))); halo.draw_texture_rect(dot(), Rect2(-b * 0.5, b), false, Color(1.0, 0.55, 0.16, 0.45)); halo.draw_texture_rect(dot(), Rect2(-b * 0.32, b * 0.64), false, Color(1.0, 0.8, 0.4, 0.38)))
		embers = CPUParticles2D.new(); embers.texture = dot(); embers.material = add_mat(); embers.amount = 26; embers.lifetime = 2.4; embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE; embers.emission_rect_extents = Vector2(120, 20); embers.position = Vector2(0, 80); embers.direction = Vector2(0, -1); embers.spread = 14.0; embers.gravity = Vector2(0, -26); embers.initial_velocity_min = 40; embers.initial_velocity_max = 110; embers.scale_amount_min = 0.12; embers.scale_amount_max = 0.38; embers.color = Color(1.0, 0.75, 0.35, 0.9); embers.emitting = false; hero[0].node.add_child(embers); A.drop.connect(_drop)
	_to(halo, "modulate:a", 1.0 if mood != "" else 0.0, 1.2); embers.emitting = mood != ""
func _drop() -> void: # the great moment of the song: the table feels it
	if mood == "" or not is_inside_tree(): return
	shake = maxf(shake, 0.45); _burst(hero[0].home, Color("ffc766"), 70); var r := Node2D.new(); r.position = hero[0].home; r.material = add_mat(); fx.add_child(r); r.scale = Vector2.ONE * 0.2
	r.draw.connect(func():
		for i in 4: r.draw_arc(Vector2.ZERO, 300.0 - i * 9.0, 0, TAU, 96, Color(1.0, 0.72, 0.3, 0.5 - i * 0.11), 10.0, true))
	_to(r, "scale", Vector2.ONE * 3.6, 0.9, Tween.TRANS_EXPO); _to(r, "modulate:a", 0.0, 0.9).tween_callback(r.queue_free)
func after() -> void: # after anything that happened: play it, then whoever is next
	await play()
	if not is_inside_tree() or over: return
	keep(); _feel()
	if g.active == 1: _aim_lock(); await _foe_turn()
	elif g.get("pending") and not auto:
		if lesson: lesson.next()
		_choice()
	else:
		busy = false; sync(); _aim_lock()
		if lesson: lesson.next()
		_auto()
func _foe_turn() -> void:
	busy = true; var guard := 60
	if lesson:
		await wait(0.5)
		for a in lesson.foe_turn():
			SB.lessonDo(g, 1, a); await play(); await wait(0.5)
			if not is_inside_tree(): return
		SB.endTurn(g); await after(); return
	while not over and g.active == 1 and guard > 0:
		guard -= 1; var did = await think(func(): return SB.aiStep(g, 1))
		if not is_inside_tree(): return
		await play()
		if not SB.T(did): break
		await _pause()
	if over or not is_inside_tree(): return
	if g.active == 1: SB.endTurn(g)
	turn_lead = lead(); await after()
func _auto() -> void:
	if not auto or busy or over or g.active != 0: return
	busy = true; _cancel(); var did = await think(func(): return SB.aiStep(g, 0))
	if not is_inside_tree(): return
	if not SB.T(did) and not g.get("pending"): SB.endTurn(g)
	await play(); await _pause(); await after()
func _pause() -> void: # between two things that a bot or AUTO does: a breath, and as long as who has just come is still saying his line (not for ever)
	await wait(0.45); var t := 0.0
	while t < 1.5 and is_instance_valid(A._mouth) and A._mouth.playing and A._mouth_of == "play": await wait(0.1); t += 0.1
func _end_turn() -> void:
	if busy or g.active != 0 or over: return
	if lesson and not lesson.allows(["end"]): _not_now(); return
	open_ = false; _cancel(); busy = true; SB.endTurn(g); keep(); after()
func do(f: Callable, act := []) -> bool: # an action of the player; act: what it is, for a lesson
	if busy: return false
	if lesson and not lesson.allows(act): return _not_now()
	if not SB.T(f.call()): A.sound("latch", 0.5, 0.7); return false
	busy = true; keep(); after(); return true
var last_blow := [{}, {}] # what brought each Hero down: the look and the way of it (fall.gd)
func _finish() -> void:
	A.music("victory" if g.winner == 0 else "defeat"); A.sound("bell_toll", 0.0 if g.winner == 0 else 1.0); var l: int = 0 if g.winner == 1 else 1
	aim.visible = false; _hush_points()
	if g.winner >= 0: await Fall.scene(self, l, last_blow[l])
	else: Fall.scene(self, 0, last_blow[0], false); await Fall.scene(self, 1, last_blow[1], false)
	await wait(0.25); await _banner(A.L("VICTORY", "ชนะ!") if g.winner == 0 else A.L("DEFEAT", "แพ้") if g.winner == 1 else A.L("DRAW", "เสมอ"), 1.6, Color.WHITE if g.winner == 0 else Color(0.72, 0.80, 1.0), 1.35); finished.emit(g.winner)

# ---------- fingers ----------
func _process(dt: float) -> void:
	if mana and g: _oil(dt)
	clock += dt; kick_t += dt; shake = maxf(0.0, shake - dt * 2.8 * maxf(shake, 0.3)); _fit(); root.position += Vector2(sin(clock * 61.0), cos(clock * 47.0)) * 11.0 * shake * shake + kick_v * exp(-kick_t * 10.0) * cos(kick_t * 42.0)
	if aim.visible: aim.queue_redraw(); _pull()
	else: pulled = 0.0
	if anvil.visible: anvil.queue_redraw()
	if halo and halo.modulate.a > 0.0: halo.queue_redraw()
	if lock and lock.modulate.a > 0.0: lock.visible = not over; lock.queue_redraw()
	if not busy and g.active == 0 and not over and modal == null and lesson == null:
		left -= dt / Engine.time_scale; timer_bar.visible = left < 20.0; timer_bar.size.x = 600.0 * clampf(left / 20.0, 0.0, 1.0)
		if left <= 0.0: _end_turn()
	else: timer_bar.visible = false
func _unhandled_input(e: InputEvent) -> void:
	if stage and stage.on:
		if e is InputEventMouseButton and e.pressed: stage.tap()
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed: _down(e.position - root.position)
		else: _up(e.position - root.position)
	elif e is InputEventMouseMotion:
		if not held.is_empty(): _move(e.position - root.position)
		elif desk: _hover(e.position - root.position)
func ref_at(p: Vector2) -> Dictionary:
	for u in units.values():
		if Rect2(u.position - Vector2(76, 104), Vector2(152, 218)).has_point(p): return {"side": u.side, "kind": "minion", "uid": u.uid}
	for s in 2:
		if (hero[s].box as Rect2).grow(16).has_point(p): return {"side": s, "kind": "hero"}
	return {}
func card_at(p: Vector2) -> int:
	if desk: return _under(p)
	var l: Array = g.players[0].hand
	if src.get("read") != null and hand.has(src.read) and _over(hand[src.read], p): return src.read
	for i in range(l.size() - 1, -1, -1):
		if hand.has(l[i].uid) and _over(hand[l[i].uid], p): return l[i].uid
	return -1
func _over(f: CardFace, p: Vector2) -> bool: var z := CardFace.SIZE * f.scale; return Rect2(f.position + CardFace.SIZE * 0.5 - z * 0.5, z).has_point(p)
func hi(uid) -> int:
	var l: Array = g.players[0].hand.duplicate() # the rules may take a card out meanwhile (AUTO thinks beside the picture): count on a copy
	for i in l.size():
		if l[i].uid == uid: return i
	return -1
func _down(p: Vector2) -> void:
	press_at = p; moved = false; slide = null; _close_peek(); _hush_points()
	for s in 2:
		if (hero[s].points as Points).has(p): _tell_points(hero[s].points.key, s); return
	var mine: bool = not busy and g.active == 0 and not over
	if not src.is_empty() and src.has("targets"): # second tap: the target
		var r := _pick(p, src.targets)
		if not r.is_empty(): _fire(r); return
	var was = src.get("read"); _cancel(); var c := card_at(p)
	if c >= 0: held = {"kind": "card", "uid": c, "again": was == c, "shut": not open_ and not desk}; src = {"read": c} if open_ else {}; _fan(); A.sound("card_brush", 0.4, 1.3); return
	if open_: open_ = false; _fan(); return
	if p.distance_to(POWER[0]) < 54: 
		held = {"kind": "power"}
		if mine and SB.T(SB.powerUsable(g, 0)): _arm({"kind": "power", "at": POWER[0]}, SB.heroPower(g, 0).get("target"))
		return
	if p.distance_to(POWER[1]) < 54: held = {"kind": "power1"}; return
	for s in 2:
		if g.players[s].get("quest") and (hero[s].info as Label).text != "" and Rect2(hero[s].info.position - Vector2(10, 14), hero[s].info.size + Vector2(20, 28)).has_point(p): held = {"kind": "quest", "side": s}; return
	var tr := _trap_at(p)
	if tr >= 0: trap_ = tr; _peek({"kind": "trap", "i": tr}); return
	var r := ref_at(p)
	if r.is_empty(): return
	held = r.duplicate(); held["unit"] = true
	if not mine or r.side != 0: return
	if r.kind == "hero":
		if SB.T(SB.canHeroAttack(g, 0)):
			_aim_with({"kind": "attack", "ref": SB.R(0), "at": hero[0].home}, SB.attackTargets(g, 0))
	else:
		var m = _m(r.uid)
		if SB.T(SB.titanReady(g, m)): held["titan"] = true
		elif _loc_ready(m): _arm({"kind": "loc", "uid": r.uid, "at": units[r.uid].home}, SB.locationTargetSpec(g, m))
		elif SB.T(SB.minionCanAttack(g, m)): _aim_with({"kind": "attack", "ref": r, "at": units[r.uid].home}, SB.minionTargets(g, m))
func _arm(s: Dictionary, spec) -> void:
	if spec: _aim_with(s, SB.validTargets(g, 0, spec, s.kind == "power"))
	else: src = s
func _aim_with(s: Dictionary, t: Array) -> void: src = s; src["targets"] = t
func _pick(p: Vector2, t: Array) -> Dictionary:
	var r := ref_at(p)
	for x in t:
		if SB.T(SB.sameRef(x, r)): return x
	return {}
func _move(p: Vector2) -> void:
	if not moved and p.distance_to(press_at) < 16: return
	moved = true
	if held.kind == "card":
		var f: CardFace = hand.get(held.uid); var i := hi(held.uid)
		if f == null or i < 0: return
		var out: bool = not _in_hand(p) and not busy and g.active == 0 and (SB.T(SB.canPlay(g, 0, i)) or _can_forge(i)); anvil.visible = out and _can_forge(i); anvil.queue_redraw()
		if out and not src.has("card"):
			open_ = false # the others make room: nobody I could aim at may lie under my cards
			src = {"card": held.uid}; _fan(); if f.has_meta("lay"): (f.get_meta("lay") as Tween).kill()
			var spec = SB.needsTarget(g, 0, i)
			if spec: _aim_with({"card": held.uid, "kind": "play", "at": Vector2(560, 676)}, SB.validTargets(g, 0, spec, f.d.type == "spell"))
		if not out:
			if src.has("card"): src = {"read": held.uid}; aim.visible = false; _hot({}); _row(0)
			if slide == null and p.distance_to(press_at) > 40: slide = absf(p.y - press_at.y) < absf(p.x - press_at.x) * 0.15 # level = reading along the hand, any other way = this card is meant
			if open_ and slide and p.distance_to(press_at) > 60: # sliding along the hand reads the next card
				src = {}; var c := card_at(p); src = {"read": held.uid}
				if c >= 0 and c != held.uid: held.uid = c; src = {"read": c}; press_at = p
			_fan(); return
		f.z_index = 40; f.rotation = 0.0
		if src.has("targets"): f.scale = Vector2.ONE * 0.34; _place(f, Vector2(590, 800)); aim.visible = true; _hot(_pick(p, src.targets))
		else: f.scale = Vector2.ONE * 0.36; _place(f, p); _row(0, _slot(p.x) if f.d.type in ["minion", "location"] else -1)
	elif src.has("targets"): aim.visible = true; _hot(_pick(p, src.targets))
var anvil: Node2D # while a card that can be forged is carried: my deck takes it
func _can_forge(i: int) -> bool: return SB.T(SB.canForge(g, 0, i))
func _draw_anvil() -> void:
	var b := 0.5 + 0.5 * sin(clock * 6.0); var t := A.L("Forge: 2 Mana", "หลอม: 2 มานา"); var w := A.title.get_string_size(t, 0, -1, 24).x
	for i in 3: anvil.draw_arc(DECK[0], 88 + i * 7 + 5 * b, 0, TAU, 48, Color(1.0, 0.62, 0.2, 0.8 - i * 0.25), 6.0, true)
	anvil.draw_style_box(A.pill(), Rect2(DECK[0] - Vector2(w * 0.5 + 24, 24), Vector2(w + 48, 48))); anvil.draw_string(A.title, DECK[0] + Vector2(-w * 0.5, 9), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, A.GOLD)
func _hot(r: Dictionary) -> void:
	if r == hot: return
	hot = r; adv = []; then_ = []; hurt = {}
	if r.is_empty() or not src.has("kind"): _ready_marks(); return
	var a := {"type": src.kind, "target": r}; a.merge({"from": src.ref} if src.kind == "attack" else {"uid": src.uid} if src.kind == "loc" else {"hand": hi(src.card)} if src.kind == "play" else {}); var pv: Dictionary = SB.previewAction(g, 0, a); adv = pv.adv
	for x in pv.hp: # only what is sure: the rules play it three times on a copy, without his hidden traps
		var less: bool = x.ref.kind == "hero" and x.hp + x.armor < g.players[x.ref.side].hp + g.players[x.ref.side].armor or x.ref.kind == "minion" and _m(x.ref.uid) != null and x.hp < _m(x.ref.uid).hp
		if less:
			then_.append(x)
			if x.ref.kind == "minion" and not (src.get("ref", {}).get("uid") == x.ref.uid and x.hp > 0): hurt[x.ref.uid] = true # who strikes and lives keeps his own edge
	_ready_marks()
func _in_hand(p: Vector2) -> bool: return false if p.x < 440.0 and p.distance_to(DECK[0]) < 105.0 else p.y > 770.0 if desk else p.y > 530.0 and press_at.y - p.y < 70.0 if open_ else (p.y > 684.0 and p.x > 545.0) or (p.y > 770.0 and src.has("card") and not src.has("targets")) # the own Hero stands as low as the hand, but not where it is
func _slot(x: float) -> int: return g.players[0].board.size() if lesson else units.values().filter(func(u): return u.side == 0 and u.position.x < x).size() # a lesson counts its minions from the left
func _up(p: Vector2) -> void:
	var h := held; held = {}
	if h.is_empty(): return
	anvil.visible = false
	if h.kind == "card":
		if moved and hi(h.uid) >= 0 and p.distance_to(DECK[0]) < 105.0 and _can_forge(hi(h.uid)):
			var fi := hi(h.uid); src = {}
			if do(func(): return SB.forgeCard(g, 0, fi), ["forge", h.uid]): return
		if src.has("targets"):
			var r := _pick(p, src.targets)
			if not r.is_empty():
				_fire(r)
				return
			if lesson and moved and not ref_at(p).is_empty(): lesson.tried(["noplay", h.uid, ref_at(p)])
			if moved and ref_at(p).get("kind") == "minion": var em = _m(ref_at(p).uid); _say(A.L("Spells cannot choose this minion", "เวทเลือกตัวนี้เป็นเป้าไม่ได้") if em != null and (SB.T(em.get("elusive")) or SB.T(em.get("stealth"))) else A.L("This is not a target for the card", "ใบนี้ใช้กับเป้านี้ไม่ได้"))
		elif src.has("card") and moved:
			var i := hi(h.uid)
			var at := _slot(p.x)
			src = {}
			if do(func(): return SB.playCard(g, 0, i, null, at), ["play", h.uid]):
				return
			_say(_why(h.uid))
		elif moved and not _in_hand(p) and hi(h.uid) >= 0: _say(_why(h.uid))
		if h.shut and not moved: open_ = true; src = {}
		elif moved or h.again: _cancel()
		_fan(); _row(0); return
	if h.get("titan") and not moved: _titan(h.uid); return
	if src.has("targets") and moved:
		var r := _pick(p, src.targets)
		if not r.is_empty(): _fire(r)
		else:
			var no := ref_at(p); var att: bool = src.get("kind") == "attack"
			if lesson and att and not no.is_empty(): lesson.tried(["no", src.ref, no])
			_cancel()
			if att and no.get("side") == 1: _say(A.L("A minion with Taunt stands in the way", "ต้องตีตัวที่มียั่วยุก่อน") if g.players[1].board.any(func(m): return SB.T(m.get("taunt")) and not SB.T(m.get("stealth"))) else A.L("This cannot be attacked now", "ตีเป้านี้ตอนนี้ไม่ได้"))
		return
	if moved and h.get("unit") and h.side == 0 and h.kind == "minion": # it was pulled, but it cannot strike
		var m = _m(h.uid)
		if m != null: _say(_why_not(m))
		if lesson and not ref_at(p).is_empty(): lesson.tried(["no", SB.MR(m), ref_at(p)])
		return
	if h.kind == "power" and not moved and src.get("kind") == "power" and not src.has("targets"):
		src = {}
		if do(func(): return SB.usePower(g, 0, null), ["power"]):
			return
	if src.get("kind") == "loc" and not src.has("targets") and not moved:
		var uid = src.uid
		src = {}
		if do(func(): return SB.activateLocation(g, 0, uid, null)):
			return
	if not moved:
		_peek(h)
		if src.has("targets"):
			aim.visible = false
func _say(t: String) -> void: # why something did not happen
	if is_instance_valid(said): said.queue_free()
	var l := A.label(fx, Vector2(800, 512), 30, t, Color("ffe6b0"), 900); said = l; _backing(l); l.z_index = 60; A.sound("latch", 0.5, 0.7); var w := l.create_tween(); w.tween_interval(1.3); w.tween_property(l, "modulate:a", 0.0, 0.3); w.tween_callback(l.queue_free)
func _why(uid) -> String:
	if g.active != 0 or busy: return A.L("Not your turn yet", "ยังไม่ถึงตาคุณ")
	var c: Dictionary = g.players[0].hand[hi(uid)]; var d: Dictionary = g.cards[c.id]
	if SB.effectiveCost(g, 0, c) > g.players[0].mana: return A.L("Not enough mana", "มานาไม่พอ")
	if d.type in ["minion", "location"] and g.players[0].board.size() >= 7: return A.L("The board is full", "สนามเต็มแล้ว")
	if SB.needsTarget(g, 0, hi(uid)): return A.L("No target for this card", "ไม่มีเป้าหมายให้ใบนี้")
	return A.L("This card cannot be played now", "ตอนนี้เล่นใบนี้ไม่ได้")
func _why_not(m: Dictionary) -> String:
	if g.active != 0 or busy: return A.L("Not your turn yet", "ยังไม่ถึงตาคุณ")
	if SB.T(m.get("frozen")): return A.L("It is frozen", "ตัวนี้ถูกแช่แข็งอยู่")
	if SB.T(m.get("isLocation")): return A.L("Tap a location to use it", "แตะสถานที่เพื่อใช้งาน")
	if int(m.get("atk", 0)) <= 0: return A.L("It has no Attack", "ตัวนี้ไม่มีพลังโจมตี")
	if SB.T(m.get("titan")) and int(m.get("titanUsed", 0)) != 7: return A.L("It must use all 3 skills first", "ต้องใช้สกิลให้ครบ 3 ก่อน")
	if SB.T(m.get("sick")): return A.L("It can attack next turn", "เพิ่งลงสนาม โจมตีได้เทิร์นหน้า")
	return A.L("It has already attacked", "ตัวนี้โจมตีไปแล้ว")
func _fire(r: Dictionary) -> void:
	var s := src; src = {}; held = {}; aim.visible = false; hot = {}; hurt = {}; then_ = []
	match s.kind:
		"attack": do(func(): return SB.attack(g, 0, s.ref, r), ["hit", s.ref, r])
		"power": do(func(): return SB.usePower(g, 0, r), ["power", r])
		"loc": do(func(): return SB.activateLocation(g, 0, s.uid, r))
		"play":
			var i := hi(s.card)
			if not do(func(): return SB.playCard(g, 0, i, r), ["play", s.card, r]):
				_fan()
func _cancel() -> void: src = {}; aim.visible = false; hot = {}; hurt = {}; then_ = []; _ready_marks(); _fan(); _row(0)
var then_ := []; var hurt := {} # who is hurt if I let go now, and what is left of him (the owner, 2 Jan 2027: "show that this one will die, and that the neighbours are hit too")
func _draw_then(x: Dictionary) -> void:
	var at := pos(x.ref); var dies: bool = x.hp <= 0; var hero_: bool = x.ref.kind == "hero"
	if hero_ and not dies: return
	var z: Vector2 = Vector2(150, 150) if hero_ else units[x.ref.uid].box; var t := A.L("DIES", "ตาย") if dies else A.L("%d left", "เหลือ %d") % x.hp; var fs := 30 if dies else 24; var w := A.title.get_string_size(t, 0, -1, fs).x + 30.0
	if dies: # his lantern is out
		var b := StyleBoxFlat.new(); b.bg_color = Color(0.03, 0.02, 0.07, 0.52); b.set_corner_radius_all(16); aim.draw_style_box(b, Rect2(at - z * 0.5 + Vector2(6, 6), z - Vector2(12, 12))); aim.draw_texture_rect(out_, Rect2(at + Vector2(-32, -z.y * 0.5 + 2), Vector2(64, 77)), false)
	var p := StyleBoxFlat.new(); p.bg_color = Color("b3261a") if dies else Color(0.10, 0.05, 0.08, 0.92); p.border_color = Color("ffd9a0") if dies else Color("ff6a4a"); p.set_border_width_all(2); p.set_corner_radius_all(11); var q := at + Vector2(0, 12.0 if dies else -z.y * 0.5 + 22.0); aim.draw_style_box(p, Rect2(q - Vector2(w * 0.5, 19), Vector2(w, 38)))
	aim.draw_string(A.title, q + Vector2(-w * 0.5 + 15.0, fs * 0.36), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("fff4dc"))
var out_: Texture2D = load("res://art/ln/out.webp")
var adv := [] # who takes more damage because of the elements, if I let go now
func _draw_adv(at: Vector2, x: Dictionary) -> void:
	var mine: bool = x.ref.side == 0; var t := (A.L("Element disadvantage", "แพ้ธาตุ") if mine else A.L("Element advantage", "ชนะธาตุ")) + "  %d > %d" % [x.base, x.amt]; var w := A.title.get_string_size(t, 0, -1, 26).x; var c := Color("ff8a70") if mine else Color("ffe07a"); var q := Vector2(clampf(at.x, w * 0.5 + 60.0, 1540.0 - w * 0.5), maxf(40.0, at.y - 128.0))
	var b := StyleBoxFlat.new(); b.bg_color = Color(0.09, 0.05, 0.03, 0.94); b.border_color = c; b.set_border_width_all(2); b.set_corner_radius_all(12); aim.draw_style_box(b, Rect2(q - Vector2(w * 0.5 + 40, 24), Vector2(w + 80, 48))); aim.draw_string(A.title, q + Vector2(-w * 0.5, 9), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, c)
	for i in 2: aim.draw_texture_rect(load("res://art/el9_%s.webp" % [x.ae, x.te][i]), Rect2(q + Vector2((-w * 0.5 - 42) if i == 0 else (w * 0.5 + 4), -19), Vector2(38, 38)), false)
var pulled := 0.0
func _pull() -> void: # the longer the arrow, the tauter it sounds
	var a = src.get("at", null); var from: Vector2 = a if a is Vector2 else Vector2(800, 700); var l := root.get_local_mouse_position().distance_to(from)
	if absf(l - pulled) > 78.0: (A.at(root.get_local_mouse_position()).sound("creak", clampf(0.10 + l / 3600.0, 0.0, 0.34), lerpf(0.9, 1.7, clampf(l / 800.0, 0.0, 1.0))) if l > pulled else null); pulled = l
func _crystals() -> void: # the lantern fills
	var n := int(g.players[0].maxMana)
	for i in n: get_tree().create_timer(0.22 + i * 0.052, true, false, true).timeout.connect(func(): A.at(Vector2(1492, 584)).sound("ui_tick", 0.16, 0.9 + i * 0.09))
func _draw_aim() -> void:
	if not src.has("at"): return
	if not hot.is_empty():
		for x in then_: if x.ref.kind == "hero" or units.has(x.ref.uid): _draw_then(x)
		for x in adv: _draw_adv(pos(x.ref), x)
	var a: Vector2 = src.at; var b := root.get_local_mouse_position(); var c := Color("ff5a3c") if not hot.is_empty() else Color("ffd27a"); var n := maxi(5, int(a.distance_to(b) / 26.0)); var last := a
	for i in range(1, n): var t := i / float(n); var q := a.lerp(b, t) + Vector2(0, -90.0 * sin(t * PI)); var u := (q - last).normalized(); last = q; var v := u.orthogonal() * 9.0; aim.draw_colored_polygon(PackedVector2Array([q - u * 7.0 + v, q + u * 7.0, q - u * 7.0 - v]), c)
	aim.draw_arc(b, 26, 0, TAU, 32, c, 5.0, true); aim.draw_arc(b, 11, 0, TAU, 24, c, 4.0, true)
# a tap on anything: its card
func _close_peek() -> void:
	if peek:
		peek.queue_free()
		peek = null
func h_quest(s: int) -> String: var q: String = g.players[s].quest.id; return g.cards.keys().filter(func(k): return g.cards[k].get("questId") == q and g.cards[k].type == "quest")[0]
func _peek(h: Dictionary) -> void:
	var d: Dictionary
	if h.kind == "power" or h.kind == "power1": d = (SB.heroPower(g, 0 if h.kind == "power" else 1) as Dictionary).merged({"type": "spell", "rarity": "common", "cardClass": g.players[0 if h.kind == "power" else 1].baseHeroId})
	elif h.kind == "minion" and units.has(h.uid): d = units[h.uid].d
	elif h.kind == "quest": d = g.cards[h_quest(h.side)]
	elif h.kind == "trap": d = g.cards[g.players[0].secrets[h.i].id if g.players[0].secrets[h.i] is Dictionary else g.players[0].secrets[h.i]]
	else: return
	peek = Node2D.new(); fx.add_child(peek); var me := peek; await A.want(CardFace.pics(d))
	if me != peek: return
	var ws := CardFace.words_of(units[h.uid].id, _m(h.uid)) if h.kind == "minion" else CardFace.words_of(str(d.name))
	if ws.size(): var nt := CardFace.notes(ws, _m(h.uid) if h.kind == "minion" and _m(h.uid) != null else d); peek.add_child(nt); nt.position = Vector2(_side() + 188.0, 150)
	var c := CardFace.make("x", {"x": d}, {"golden": h.kind == "minion" and _m(h.uid) != null and SB.T(_m(h.uid).get("golden"))}); peek.add_child(c); _place(c, Vector2(_side(), 420)); c.scale = Vector2.ONE * 0.78
	if h.kind == "minion":
		var m = _m(h.uid)
		var y := 0
		for x in (m.get("ench") if m and m.get("ench") else []):
			A.label(peek, Vector2(_side(), 716 + y), 22, "%s  %+d/%+d" % [g.cards.get(x.n, {"name": x.n}).name if x.n != "*hand" else A.L("Buffed in hand", "บัฟในมือ"), x.a, x.h], Color("c8ffb8"), 500)
			y += 26

# ---------- choices ----------
func step_back() -> void: # the back button of the phone, Esc at the desk: whatever lies on top is put away first, then the menu opens; it never leaves the match by itself
	if stage and stage.on: stage.tap()
	elif peek: _close_peek()
	elif hud.drawer or log_: hud._press()
	elif open_ or not src.is_empty(): open_ = false; _cancel()
	else: top.move_child(hud, -1); hud._open()
func _dialog(title: String, sub := "") -> VBoxContainer:
	modal = ColorRect.new(); modal.color = Color(0.02, 0.02, 0.06, 0.74); modal.set_anchors_preset(Control.PRESET_FULL_RECT); top.add_child(modal); var v := VBoxContainer.new(); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.set_anchors_preset(Control.PRESET_FULL_RECT); v.add_theme_constant_override("separation", 18); modal.add_child(v)
	var l := A.label(v, Vector2.ZERO, 46, title, A.GOLD, 1000); l.custom_minimum_size = Vector2(0, 62)
	if sub != "": var q := A.label(v, Vector2.ZERO, 23, sub, Color("d8d4ea"), 1000); q.custom_minimum_size = Vector2(0, 32)
	return v
func _close() -> void:
	if modal:
		modal.queue_free()
		modal = null
func _cards_row(v: Node, list: Array, k: float, f: Callable) -> Array:
	var r := HBoxContainer.new(); r.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_theme_constant_override("separation", 34); v.add_child(r); var out := []
	for i in list.size():
		var b := Button.new(); b.flat = true; b.focus_mode = Control.FOCUS_NONE; b.custom_minimum_size = CardFace.SIZE * k
		for s in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
		var c := CardFace.make(list[i].id, g.cards, list[i]); c.pivot_offset = Vector2.ZERO; c.scale = Vector2.ONE * k; b.add_child(c); r.add_child(b); b.pressed.connect(f.bind(i)); out.append(c)
	return out
func _mulligan() -> void:
	busy = true; hand_l.visible = false; var h: Array = g.players[0].hand; var out := {}; var v := _dialog(A.L("Mulligan", "เปลี่ยนการ์ด"), A.L("Tap the cards you want to replace", "แตะใบที่อยากเปลี่ยน")); var x := {}
	x["f"] = _cards_row(v, h, 0.6, func(i: int):
		if not SB.T(SB.mulliganable(g, h[i])): return
		if out.has(i): out.erase(i)
		else: out[i] = true
		x.f[i].modulate = Color(0.42, 0.4, 0.5) if out.has(i) else Color.WHITE; A.sound("card_brush", 0.6); x.b.text = A.L("Replace %d", "เปลี่ยน %d ใบ") % out.size() if out.size() else A.L("Keep hand", "เก็บไว้ทั้งหมด"))
	var ok := func():
		_close(); hand_l.visible = true; SB.mulligan(g, 0, out.keys()); SB.mulligan(g, 1, _foe_mulligan()); g["events"] = [{"type": "turn", "side": g.active}]; after()
	var c := CenterContainer.new(); v.add_child(c); x["b"] = A.button(c, A.L("Keep hand", "เก็บไว้ทั้งหมด"), Vector2(260, 74), ok)
	if auto: await wait(0.4); ok.call()
func _foe_mulligan() -> Array: # the bot throws back what it cannot play early
	var r := []; var h: Array = g.players[1].hand
	for i in h.size():
		if g.cards[h[i].id].cost > 3 and SB.T(SB.mulliganable(g, h[i])): r.append(i)
	return r
func _choice() -> void:
	busy = true; var pd: Dictionary = g.pending; var ids: Array = []
	match pd.type:
		"discover": ids = pd.choices
		"predict": ids = pd.ids
		"branch": ids = pd.choices.map(func(b): return "job_" + b.evolveTo)
	var need := []
	for i in ids: need.append_array(CardFace.pics(g.cards[i]))
	await A.want(need); var v := _dialog(A.L(str(pd.get("title", {"predict": "Predict", "branch": "Choose your path"}.get(pd.type, ""))), str(pd.get("titleTH", {"predict": "ทำนาย", "branch": "เลือกสายอาชีพ", "discover": "เลือกการ์ด"}.get(pd.type, "")))), A.L("Choose one", "เลือก 1 ใบ"))
	_cards_row(v, ids.map(func(i): return {"id": i}), 0.66, func(i: int): _close(); SB.resolvePending(g, pd.choices[i] if pd.type == "discover" else i); after())
func _titan(uid) -> void:
	var m = _m(uid); var list: Array = SB.titanSkills(g, m); var v := _dialog(str(m.name), A.L("One skill each turn", "ใช้ได้เทิร์นละ 1 สกิล")); var r := HBoxContainer.new(); r.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_theme_constant_override("separation", 24); v.add_child(r)
	for k in list.size():
		var t: String = str(list[k].name) + "\n" + A.wrap(RegEx.create_from_string("\\[.*?\\]").sub(A.text_of(list[k], true), "", true), 300, 23); var b := A.button(r, t, Vector2(330, 190), func(): _close(); do(func(): return SB.useTitan(g, 0, uid, k), ["titan", uid, k]), 23); b.disabled = not SB.T(SB.titanReady(g, m, k))
	var c := CenterContainer.new(); v.add_child(c); A.button(c, A.L("Back", "กลับ"), Vector2(160, 62), func(): _close(), 22)
