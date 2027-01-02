extends Node
# The fullest table there is, for pictures: seven minions on each side with every sign, then the open hand, then a card on its way.   -- --look --out=/dir
var main: Node
func _ready() -> void:
	main.arg["auto"] = "1"; await main._go(); var m: Match = main.m; m.auto = false; await get_tree().create_timer(3.0).timeout
	var t0 := Time.get_ticks_msec()
	while m.busy or m.g.active != 0:
		await get_tree().process_frame
		if m.modal: # the first hand is kept (the match was not ready yet when AUTO went off)
			var bs: Array = m.modal.find_children("*", "Button", true, false).filter(func(b): return not b.disabled)
			if bs.size(): bs[-1].pressed.emit()
			await get_tree().create_timer(0.4).timeout
		if Time.get_ticks_msec() - t0 > 20000: print("LOOK waits: busy ", m.busy, " active ", m.g.active, " modal ", m.modal, " pending ", m.g.get("pending"), " turn ", m.g.turn); break
		if not m.busy: m._end_turn()
	var g := m.g; var pool := ["neu_ice_colossus", "lord_nameless_ronin", "sw_crimson_knight", "sw_sir_aldous_lord_knight", "neu_ghoul", "sw_haunted_armor", "sw_orc_warrior"]; var need := []
	for id in pool: need.append_array(CardFace.pics(g.cards[id]))
	need.append_array(CardFace.pics(g.cards["loc_aldermere_cathedral"]) if g.cards.has("loc_aldermere_cathedral") else []); await A.want(need)
	for s in 2:
		g.players[s].board.clear()
		for i in 7: var x = SB.makeMinion(g, pool[i], s); x["sick"] = i == 5; g.players[s].board.append(x)
	var a: Array = g.players[1].board; a[1]["shield"] = true; a[2]["taunt"] = true; a[3]["frozen"] = true; a[4]["silenced"] = true; a[5]["stealth"] = true; a[6]["reborn"] = true; a[0]["elusive"] = true
	while g.players[0].hand.size() < 10: g.players[0].hand.append(SB.mk(g, pool[g.players[0].hand.size() % 7]))
	g.players[0].mana = 10; g.players[0].maxMana = 10; m.sync(); await _shot("full"); m.open_ = true; m._fan(); await _shot("hand"); m.src = {"read": g.players[0].hand[4].uid}; m._fan(); await _shot("read")
	m.src = {}; m.open_ = false; m._fan(); g.players[0].board.resize(4); m.sync(); await get_tree().create_timer(0.4).timeout; var u: Unit = m.order(0)[1]
	m._down(u.home); m.held = {"kind": "minion", "uid": u.uid, "side": 0}; m.src = {"kind": "attack", "ref": {"side": 0, "kind": "minion", "uid": u.uid}, "at": u.home, "targets": SB.minionTargets(g, m._m(u.uid))}; Input.warp_mouse(Vector2.ZERO); m._move(m.order(1)[2].home); await _shot("aim"); get_tree().quit()
func _shot(n: String) -> void: await get_tree().create_timer(0.6).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [main.arg.get("out", "."), n], 0.9)
