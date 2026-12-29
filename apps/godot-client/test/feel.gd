extends Node
# -- --feel --out=/dir [--clip] : drawing, playing, heavy blows, magic of every element; checks that nothing hangs in the air afterwards and that the sound desk holds its limits
var main: Node; var bad := 0; var m: Match; var g: Dictionary
func _shot(n: String) -> void:
	if not main.arg.has("clip"): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/feel_%s.jpg" % [main.arg.out, n], 0.9)
func _ok(v: bool, t: String) -> void:
	if not v: bad += 1; print("FEEL wrong: ", t)
func _idle() -> void:
	await get_tree().process_frame
	while m.busy: await get_tree().process_frame
	await m.wait(0.55)
func _ready() -> void:
	main.table = "mg_fire_ball"; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	m = main.m; await m.ready_now; g = m.g; var me: Dictionary = g.players[0]; var he: Dictionary = g.players[1]
	for u in m.units.keys(): m.units[u].queue_free(); m.units.erase(u)
	me.hand = ["ar_wolf_rider", "neu_ice_colossus", "sw_haunted_armor"].map(func(k): return SB.mk(g, k)); me.board = [SB.makeMinion(g, "sw_orc_warrior", 0)]; he.board = [SB.makeMinion(g, "neu_ice_colossus", 1), SB.makeMinion(g, "sw_haunted_armor", 1)]; me.board[0].atk = 7; me.board[0].hp = 9; me.board[0].sick = false; me.mana = 10; me.maxMana = 10; me.quest = null
	var need := []
	for c in me.hand + me.deck + he.hand: need.append_array(CardFace.pics(g.cards[c.id]))
	await A.want(need); m.busy = false; m.sync(); await m.wait(0.8)
	for i in 2: m.do(func(): SB.draw(g, 0, null); return true, ["draw"]); await get_tree().create_timer(0.17).timeout; await _shot("draw%d" % i); await _idle()
	for c in me.hand: _ok(m.hand.has(c.uid) and not m.hand[c.uid].has_meta("fly") and m.hand[c.uid].get_child_count() > 0, "a drawn card hangs in the air")
	var n: int = me.board.size(); var o := m.root.position; var f: CardFace = m.hand[me.hand[0].uid]; m._place(f, Vector2(1000, 520)); m.do(func(): return SB.playCard(g, 0, 0, null, 1), ["play"]); await get_tree().process_frame; await get_tree().process_frame; await get_tree().create_timer(0.07).timeout; await _shot("play"); await get_tree().create_timer(0.3).timeout; await _shot("land"); await _idle(); _ok(me.board.size() > n, "the card was not played"); _ok(m.ghost == null or not is_instance_valid(m.ghost), "the played card hangs in the air")
	if me.board.size(): m.do(func(): return SB.attack(g, 0, SB.MR(me.board[0]), SB.MR(he.board[0])), ["attack"]); await get_tree().create_timer(0.29).timeout; await _shot("blow"); await _idle(); _ok(he.board.size() == 1 or he.board[0].hp < 7, "the blow did not land")
	if main.arg.has("clip"): # a look and a sound at the magic of every element
		var hp := 30
		for q in [["fire", "ไฟ · Fire"], ["water", "น้ำ/น้ำแข็ง · Water"], ["wind", "ลม · Wind"], ["holy", "แสง · Holy"], ["shadow", "เงา · Shadow"], ["clock", "นาฬิกา · Clockwright"], ["", "เวททั่วไป · Plain magic"]]:
			var l := A.label(m.top, Vector2(800, 830), 40, q[1], A.GOLD, 900); hp -= 3; m.cast = {"from": SB.R(0), "d": {"elem": q[0]} if q[0] in A.ELEM else {"cardClass": "clockwright"} if q[0] else {}}
			await m.wait(0.35); await m._damage([{"type": "dmg", "ref": SB.R(1), "amt": 3 if q[0] else 7, "hp": hp}]); await m.wait(0.85); l.queue_free()
		m.cast = {}; A.sound("mend", 0.65); m._number(m.pos(SB.R(0)), "+5", Color("8dff7a")); m._burst(m.pos(SB.R(0)), Color("8dff7a"), 14); await m.wait(1.4); print("FEEL bad ", bad); get_tree().quit(); return
	_ok(Engine.time_scale == A.speed, "the time stands still"); _ok(m.root.position.distance_to(o) < 1.0, "the table did not swing back")
	for el in ["fire", "water", "wind", "holy", "shadow", "clock", "none", "big"]: _ok(A._sounds.has("el_" + el), "no sound for " + el)
	await get_tree().create_timer(1.0).timeout; A._heard.clear(); var before := A._players.filter(func(p): return p.playing).size()
	for i in 12: A.any(["hit_body", "hit_body2", "hit_body3"], 1.0)
	_ok(A._players.filter(func(p): return p.playing).size() - before <= 1, "twelve blows in one moment are heard twelve times")
	for i in 8: await get_tree().create_timer(0.06).timeout; A.any(["hit_body", "hit_body2", "hit_body3"], 1.0)
	_ok(A._players.filter(func(p): return p.playing and p.get_meta("kin", "") == "hit_body").size() <= 4, "more than four of a kind")
	print("FEEL bad ", bad); get_tree().quit()
