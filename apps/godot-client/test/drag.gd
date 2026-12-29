extends Node
# -- --drag --out=/dir : seven open cards, one of them is carried (a spell for my minion, then a minion); then arrows that must leave the minion that shoots
var main: Node; var bad := 0
func _ready() -> void:
	main.me = "swordsman"; main.foe = "infernal_chef"; main.table = "mg_fire_ball"; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; var g := m.g; var ids := ["sw_blazing_sweep", "sw_sword_drill", "sw_orc_warrior", "neu_kobold_archer", "neu_kobold_archer", "sw_crimson_knight", "sw_loud_insult"].filter(func(k): return g.cards.has(k))
	var need := []; for k in ids + ["neu_ghoul"]: need.append_array(CardFace.pics(g.cards[k]))
	await A.want(need)
	for u in m.units.keys(): m.units[u].queue_free(); m.units.erase(u)
	g.players[0].board = [SB.makeMinion(g, "sw_orc_warrior", 0)]; g.players[1].board = [SB.makeMinion(g, "neu_ghoul", 1), SB.makeMinion(g, "sw_crimson_knight", 1)]; g.players[0].hand = ids.map(func(k): return SB.mk(g, k)); g.players[0].mana = 10; g.players[0].maxMana = 10; g.active = 0; m.busy = false; m.sync(); m._sync_hand(); m.open_ = true; m._fan(); await _w(0.6)
	var mine: Vector2 = m.units[g.players[0].board[0].uid].home
	for k in [1, 3]:
		if not m.open_: m.open_ = true; m._fan(); await _w(0.4)
		var c = g.players[0].hand[k]; var f: CardFace = m.hand[c.uid]; var a := f.position + CardFace.SIZE * 0.5; var b := mine if k == 1 else Vector2(1000, 575); _ev(m, a, 1)
		for i in 10: _ev(m, a.lerp(b, (i + 1) / 10.0), 2); await _w(0.03)
		await _w(0.35); await _shot("drag_%d" % k)
		for u in m.hand: if (k == 1 or u != c.uid) and m._over(m.hand[u], b): bad += 1; print("DRAG covered by ", m.hand[u].id)
		_ev(m, b, 0); await get_tree().process_frame
		if k == 3:
			for i in 40: await _w(0.05); (await _shot("arrow_%02d" % i) if i % 2 == 0 else null)
		while m.busy: await get_tree().process_frame
		await _w(0.4)
	print("DRAG hand ", g.players[0].hand.size(), " board ", g.players[0].board.size(), " bad ", bad); get_tree().quit()
func _w(t: float) -> void: await get_tree().create_timer(t).timeout
func _ev(m: Match, p: Vector2, kind: int) -> void:
	var at := (p + m.root.position) * (Vector2(get_window().size) / get_viewport().get_visible_rect().size); var e: InputEvent
	if kind == 2: e = InputEventMouseMotion.new(); e.button_mask = MOUSE_BUTTON_MASK_LEFT
	else: e = InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = kind == 1
	e.position = at; e.global_position = at; Input.parse_input_event(e)
func _shot(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [main.arg.get("out", "."), n], 0.9)
