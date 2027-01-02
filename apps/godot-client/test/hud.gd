extends Node
# -- --hud [--touch] --out=/dir : what lies over the table: ribbon, folding menu, the three looks of END TURN, the hand, the other language in the middle of a match
var main: Node; var bad := 0
func _shot(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/hud_%s.jpg" % [main.arg.out, n], 0.92)
func _ok(v: bool, t: String) -> void:
	if not v: bad += 1; print("HUD wrong: ", t)
func _tap(q: Vector2) -> void:
	var p := q * (get_window().size.x / get_viewport().get_visible_rect().size.x)
	for on in [true, false]: var e := InputEventMouseButton.new(); e.position = p; e.global_position = p; e.button_index = MOUSE_BUTTON_LEFT; e.pressed = on; Input.parse_input_event(e); await get_tree().process_frame; await get_tree().process_frame
func _mid(b: Control) -> Vector2: return b.get_global_rect().get_center()
func _ready() -> void:
	main.table = "mg_fire_ball"; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; var g: Dictionary = m.g; var me: Dictionary = g.players[0]
	me.hand = ["mg_fire_ball", "neu_ice_colossus", "ar_wolf_rider", "lord_ifrit", "sw_haunted_armor"].map(func(k): return SB.mk(g, k)); var need := []
	for c in me.hand: need.append_array(CardFace.pics(g.cards[c.id]))
	await A.want(need)
	m.busy = false; m.sync(); await m.wait(0.7); await _shot("more"); _ok(m.hud.state == "more", "END TURN with things to do is " + m.hud.state)
	for b in [m.hud.open_btn, m.hud.speed_btn]: _ok(b.size.x >= 84 and b.size.y >= 84, "a button smaller than a finger")
	for c in me.hand: _ok(m.hand[c.uid].position.y + CardFace.SIZE.y * 0.5 * (1.0 + m.hand[c.uid].scale.y) < 932 or Match.desk, "a card hangs below the edge") # the foot of the text may dip under it, every number stands on the spine above
	await _tap(_mid(m.hud.open_btn)); await m.wait(0.3); _ok(m.hud.drawer != null, "the menu did not open"); await _shot("menu")
	var was: bool = A.th; var said: String = m.end_btn.text; await _tap(_mid(m.hud.drawer.get_child(3))); await m.wait(0.3); _ok(A.th != was and m.end_btn.text != said and m.hud.drawer == null, "the language did not change"); await _shot("tongue"); A.th = was; m.sync(); m.hud._build(); await m.wait(0.1)
	await _tap(_mid(m.hud.open_btn)); await m.wait(0.2); await _tap(Vector2(1100, 420)); _ok(m.hud.drawer == null, "a tap beside the menu did not shut it")
	await _tap(_mid(m.hud.open_btn)); await m.wait(0.2); await _tap(_mid(m.hud.drawer.get_child(2))); await m.wait(0.3); _ok(m.log_ != null, "no log"); await _shot("log"); await _tap(_mid(m.hud.open_btn)); _ok(m.log_ == null, "the cross did not shut the log")
	if not Match.desk: m.open_ = true; m._fan(); await m.wait(0.4); await _shot("open"); m.src = {"read": me.hand[1].uid}; m._fan(); await m.wait(0.4); await _shot("read"); m._cancel(); m.open_ = false; m._fan()
	# Attack and Health of every card in the hand are seen without touching it (the numbers stand in the picture since 2 Jan 2027)
	var was_: Array = me.hand; me.hand = range(7).map(func(i): return SB.mk(g, ["sw_orc_warrior", "neu_ice_colossus", "lord_ifrit"][i % 3])); await A.want(CardFace.pics(g.cards.sw_orc_warrior) + CardFace.pics(g.cards.neu_ice_colossus) + CardFace.pics(g.cards.lord_ifrit)); m.sync(); m._fan(); await m.wait(0.8); await _shot("numbers")
	for i in 7:
		var f: CardFace = m.hand[me.hand[i].uid]; var r: Rect2 = f.get_transform() * f.nums; _ok(r.size.x > 0.0 and r.end.y < 898.0, "card %d: its numbers hang below the edge (%d)" % [i, r.end.y])
		if i < 6: var nx: CardFace = m.hand[me.hand[i + 1].uid]; _ok(r.end.x < (nx.get_transform() * Rect2(Vector2(4, 300), Vector2(10, 100))).position.x + 4.0, "card %d: the next one lies over its numbers" % i)
	me.hand = was_; m.sync(); m._fan(); await m.wait(0.5)
	if Match.desk: # the hand keeps off the weapon and the bell, however many cards there are
		me["weapon"] = {"id": "wpn_claymore", "name": "Claymore", "atk": 3, "durability": 2}; var few: Array = me.hand
		for n in range(1, 11): me.hand = range(n).map(func(_i): return few[0]); var q := m._lane(); _ok(q[0] - (n - 1) * q[1] * 0.5 - 95.0 >= 540.0 and q[0] + (n - 1) * q[1] * 0.5 + 95.0 <= 1410.0, "%d cards lie over the weapon or the bell" % n)
		me.hand = range(7).map(func(i): return SB.mk(g, few[i % few.size()].id)); m.sync(); await m.wait(0.7); await _shot("seven"); me.hand = few; me["weapon"] = null; m.sync(); await m.wait(0.4)
	# before I let go it is said who falls and who else is hurt, and it comes true
	var mine_: Array = me.board; var his: Array = g.players[1].board; var put := func(k: String, sd: int, a: int, h: int) -> Dictionary: var x: Dictionary = SB.makeMinion(g, k, sd); x.atk = a; x.hp = h; x.maxHp = maxi(h, x.maxHp); x.sick = false; x.attacks = 1; x.taunt = false; x.shield = false; x.block = 0; x.dodge = false; x.parry = false; return x
	me.board = [put.call("sw_rider_of_the_deep", 0, 3, 4), put.call("neu_ghoul", 0, 3, 9)]; g.players[1].board = [put.call("neu_ghoul", 1, 1, 2), put.call("neu_ghoul", 1, 1, 3), put.call("neu_ghoul", 1, 1, 8), put.call("neu_ghoul", 1, 1, 8)]; me.board[0].cleave = true; await A.want(CardFace.pics(g.cards.sw_rider_of_the_deep) + CardFace.pics(g.cards.neu_ghoul)); m.sync(); await m.wait(0.5)
	var foe_: Array = g.players[1].board.map(func(x): return x.uid); var at_: Dictionary = SB.MR(me.board[0]); m._aim_with({"kind": "attack", "ref": at_, "at": m.units[at_.uid].home}, SB.minionTargets(g, me.board[0])); m._hot(SB.MR(g.players[1].board[1])); m.aim.visible = true; await m.wait(0.3); await _shot("foresee")
	var left := {}; for x in m.then_: left[x.ref.uid] = x.hp
	_ok(left.get(foe_[1]) == 0 and left.get(foe_[0]) == 0 and left.get(foe_[2], 0) > 0 and not left.has(foe_[3]), "foreseen wrongly: %s" % left); _ok(m.hurt.has(foe_[0]) and m.hurt.has(foe_[2]) and not m.hurt.has(foe_[3]), "the neighbours of a Cleave are not marked")
	m._cancel(); await m.wait(0.1); _ok(m.hurt.is_empty() and not m.units[foe_[0]].hit_, "the marks stay"); m.do(func(): return SB.attack(g, 0, at_, SB.MR(g.players[1].board[1])))
	while m.busy: await get_tree().process_frame
	for u in left: if u in foe_: var now = m._m(u); _ok((0 if now == null else int(now.hp)) == left[u], "it came differently %s" % left[u])
	me.board = mine_; g.players[1].board = his; m.sync(); await m.wait(0.5)
	me["secrets"] = [{"id": "ar_land_mine"}, {"id": "ar_sleep_dust_trap"}]; g.players[1]["secrets"] = [{"id": "gs_mine_trap"}]; await A.want(CardFace.pics(g.cards.ar_land_mine) + CardFace.pics(g.cards.ar_sleep_dust_trap)); m.sync(); await m.wait(0.3) # my own trap may be read again, his may not
	for i in 2: m._hover((m.hero[0].secrets as Node2D).position + Vector2(0, i * 25.0)); await m.wait(0.35); _ok(m.trap_ == i and m.peek != null, "my trap %d does not show its card" % i); (await _shot("trap") if i == 1 else null)
	m._hover((m.hero[1].secrets as Node2D).position); await m.wait(0.1); _ok(m.trap_ == -1 and m.peek == null, "the enemy's trap can be read"); m._hover(Vector2(800, 430)); me.secrets = []; g.players[1].secrets = []; m.sync()
	me.mana = 5; m.sync(); await m.wait(0.5); await _shot("lanterns") # the lantern of the price burns only on what can be paid
	for c in me.hand: _ok(m.hand[c.uid].lit == (int(SB.effectiveCost(g, 0, c)) <= 5), "the lantern of %s lies" % c.id)
	me.mana = 0; me.powerUsed = true; me.board = []; me.heroAttacks = 0; m.sync(); await m.wait(0.5); _ok(m.hud.state == "none", "END TURN with nothing to do is " + m.hud.state); m._banner(A.L("YOUR TURN", "ตาคุณ"), 0.42); await m.wait(0.4); await _shot("none")
	g.active = 1; m.sync(); m._banner(A.L("ENEMY TURN", "ตาศัตรู"), 0.42, Color(0.86, 0.72, 0.70), 0.8); await m.wait(0.7); _ok(m.hud.state == "foe", "END TURN in his turn is " + m.hud.state); await _shot("foe")
	await m.wait(0.6); m._banner(A.L("DEFEAT", "แพ้"), 1.0, Color(0.72, 0.80, 1.0), 1.35); await m.wait(0.6); await _shot("defeat")
	print("HUD bad ", bad); get_tree().quit()
