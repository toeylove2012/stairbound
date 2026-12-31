extends Node
# -- --promo=play|logo : pieces of the film that shows the game to others. Everything in it is the game itself, played by its own rules
var main: Node
func _ready() -> void:
	if main.arg.promo == "logo": await _logo()
	elif main.arg.promo == "units": await _units()
	elif main.arg.promo == "story": await _story()
	elif main.arg.promo == "hour": await _hour()
	else: await _play()
	print("FILMEND ", Engine.get_frames_drawn()); get_tree().quit()
func _logo() -> void: # the name is cut open and stays
	await A.want(["ui/scene_hub"]); var x := Title.open(main); print("FILM ", Engine.get_frames_drawn())
	while x.t < Title.HOME - 0.03: await get_tree().process_frame
	for q in main.pages.box.get_children(): if q is Control and q != main.pages.box.get_child(0): q.visible = false
	A.music(""); x.set_process(false); x.root.position = Vector2(0, -40); var l := A.label(x.root, Vector2(800, 690), 40, "เล่นฟรีบนเว็บ ไม่ต้องติดตั้ง", Color("fff0d8"), 1200); var u := A.label(x.root, Vector2(800, 750), 34, "toeylove2012.github.io/stairbound", A.GOLD, 1200)
	for y in [l, u]: y.modulate.a = 0.0; var w: Tween = y.create_tween(); w.tween_interval(0.9 if y == l else 1.3); w.tween_property(y, "modulate:a", 1.0, 0.4)
	await get_tree().create_timer(6.0).timeout
func _play() -> void:
	main.me = "magician"; main.foe = "swordsman"; main.table = "mg_fire_ball"; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; var g := m.g; var hand := ["mg_ysolde_high_wizard", "mg_lightning_bolt", "lord_ifrit", "neu_ice_colossus"]; var mine := ["neu_orc_veteran", "neu_ice_colossus"]; var foes := ["sw_orc_warrior", "sw_crimson_knight", "neu_ghoul"]; var need := []
	for k in hand + mine + foes: if g.cards.has(k): need.append_array(CardFace.pics(g.cards[k]))
	await A.want(need)
	for u in m.units.keys(): m.units[u].queue_free(); m.units.erase(u)
	g.players[0].board = mine.filter(func(k): return g.cards.has(k)).map(func(k): return SB.makeMinion(g, k, 0)); g.players[1].board = foes.map(func(k): return SB.makeMinion(g, k, 1)); g.players[0].hand = hand.map(func(k): return SB.mk(g, k))
	for s in 2:
		g.players[s].hp = 24 - s * 6; g.players[s].mana = 10; g.players[s].maxMana = 10
		for x in g.players[s].board: x.sick = false; x.taunt = false
	g.active = 0; g.over = false; g.events = []; m.busy = false; m.sync(); m._sync_hand(); m.zoom_at = Vector2(800, 400); m.zoom = 1.22; await m.wait(1.2); print("FILM ", Engine.get_frames_drawn())
	var p0: Dictionary = g.players[0]; var p1: Dictionary = g.players[1]
	await _act(m, func(): return SB.playCard(g, 0, 0, null)); await _act(m, func(): return SB.attack(g, 0, SB.MR(p0.board[0]), SB.MR(p1.board[0])))
	await _act(m, func(): return SB.playCard(g, 0, 0, SB.MR(p1.board.filter(func(x): return x.id == "sw_crimson_knight")[0]))); await _act(m, func(): return SB.playCard(g, 0, 0, null))
	var f: Array = p0.board.filter(func(x): return x.id == "lord_ifrit")
	if f and p1.board: await _act(m, func(): return SB.attack(g, 0, SB.MR(f[0]), SB.MR(p1.board[0])))
	elif p0.board.size() > 1: await _act(m, func(): return SB.attack(g, 0, SB.MR(p0.board[1]), SB.R(1)))
	await m.wait(0.5)
func _act(m: Match, f: Callable) -> void:
	m.g.players[0].mana = 10; print("ACT ", Engine.get_frames_drawn(), " ", m.do(f)); await get_tree().process_frame
	while m.busy:
		await get_tree().process_frame
		if m.stage.on and m.stage.move and m.stage.move.waiting and m.stage.move.held > 0.3: m.stage.tap()
	await m.wait(0.12)
func _units() -> void: # --promo=units --ids=a,b,c --out= : minions as they stand on the table, close and at their true size
	main.me = "magician"; main.foe = "swordsman"; main.table = "mg_fire_ball"; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; var g := m.g; var ids: Array = str(main.arg.ids).split(","); var need := []
	for k in ids: need.append_array(CardFace.pics(g.cards[k]))
	await A.want(need); g.players[0].hand = []; g.players[1].board = [SB.makeMinion(g, ids[1], 1), SB.makeMinion(g, ids[2], 1)]; g.players[0].board = ids.map(func(k): return SB.makeMinion(g, k, 0))
	for s in 2: for x in g.players[s].board: x.sick = false
	g["active"] = 1; m.busy = true; m.sync(); m._sync_hand(); await get_tree().create_timer(1.2).timeout
	for z in [1.0, 3.2]: m.zoom_at = Vector2(800, 575) if z > 1.0 else Vector2(800, 450); m.zoom = z; await get_tree().create_timer(0.3).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/units_%d.png" % [main.arg.out, int(z)])
func _story() -> void: # --promo=story --out= : elements on cards, on numbers and in the log
	main.me = "magician"; main.foe = "swordsman"; main.table = "mg_fire_ball"; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; var g := m.g; var hand := ["neu_kobold_archer", "mg_fire_ball", "mg_lightning_bolt", "mg_icy_grasp", "lord_ifrit"]; var foes := ["nv_fern_mossling", "neu_ice_colossus", "chf_pantry_raven", "nv_big_mossling"]; var need := []
	for k in hand + foes + ["gs_mine_ghoul"]: need.append_array(CardFace.pics(g.cards[k]))
	await A.want(need); g.players[0].board = [SB.makeMinion(g, "gs_mine_ghoul", 0)]; g.players[1].board = foes.map(func(k): return SB.makeMinion(g, k, 1)); g.players[0].hand = hand.map(func(k): return SB.mk(g, k)); g.players[0].board[0].sick = false
	g.players[1].board[0].hp = 7; g.active = 0; g.events = []; m.busy = false; m.sync(); m._sync_hand(); m.open_ = true; m._fan(); await m.wait(1.0); await _faces(m, ["mg_fire_ball", "mg_thunder_sphere", "mg_howling_blizzard", "ac_heal", "sig_reclaim_the_ground", "nj_petals_of_flame", "nv_second_bottle"]); m.open_ = false; m._fan(); m._tell([{"type": "turn", "side": 0}])
	var b: Array = g.players[1].board; await _act(m, func(): return SB.playCard(g, 0, 0, null)); _late("number"); await _act(m, func(): return SB.playCard(g, 0, 0, null)); await _act(m, func(): return SB.playCard(g, 0, 0, SB.MR(b.filter(func(x): return x.id == "neu_ice_colossus")[0]))); await _act(m, func(): return SB.attack(g, 0, SB.MR(g.players[0].board[0]), SB.MR(b.filter(func(x): return x.id == "neu_ice_colossus")[0]))); m._tell([{"type": "turn", "side": 1}])
	m._log(); await m.wait(0.6); await _pic("log"); m._tell([{"type": "turn", "side": 0}]); await _act(m, func(): return SB.playCard(g, 0, g.players[0].hand.size() - 1, null)); await m.wait(0.6); await _pic("log2")
	# an attack with a blow back, the enemy's own turn
	g.players[1].board = [SB.makeMinion(g, "chf_pantry_raven", 1), SB.makeMinion(g, "neu_ice_colossus", 1)]; for x in g.players[0].board + g.players[1].board: x.sick = false; x.attacksLeft = 1; x.canAttack = true
	m.sync(); await m.wait(0.5); await _act(m, func(): return SB.attack(g, 0, SB.MR(g.players[0].board[0]), SB.MR(g.players[1].board[0])))
	m._tell([{"type": "turn", "side": 1}]); g.active = 1; m.sync(); await _act(m, func(): return SB.attack(g, 1, SB.MR(g.players[1].board[-1]), SB.R(0))); await m.wait(0.6); await _pic("log3")
func _hour() -> void: # --promo=hour : behind, then the match turns over in one turn, and the last blow is there
	A.tune = true; A.sfx = true
	main.me = "magician"; main.foe = "swordsman"; main.table = "mg_fire_ball"; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; var g := m.g; var hand := ["mg_howling_blizzard", "neu_ice_colossus", "neu_orc_veteran"]; var foes := ["nv_big_mossling", "neu_orc_veteran", "sw_orc_warrior", "chf_pantry_raven"]; var need := []
	for k in hand + foes + ["neu_kobold_archer", "sw_crimson_knight"]: need.append_array(CardFace.pics(g.cards[k]))
	await A.want(need); var me: Dictionary = g.players[0]; var he: Dictionary = g.players[1]
	me.board = ["neu_kobold_archer", "sw_crimson_knight"].map(func(k): return SB.makeMinion(g, k, 0)); he.board = foes.map(func(k): return SB.makeMinion(g, k, 1)); me.hand = hand.map(func(k): return SB.mk(g, k)); me.hp = 9; he.hp = 7; g["turn"] = 8; g.active = 0; g.events = []; m.practice = false
	for x in me.board + he.board: x.sick = false; x.taunt = false; x.hp = mini(x.hp, 3) if x.side == 1 else x.hp; x.reborn = false
	m.busy = false; m.sync(); m._sync_hand(); m.turn_lead = m.lead(); m.lowest = minf(m.turn_lead, -10.0); m.turn_lead = minf(m.turn_lead, -10.0); await m.wait(1.0); print("FILM ", Engine.get_frames_drawn())
	for i in 3:
		me.mana = 10; m.do(func(): return SB.playCard(g, 0, 0, null)); await get_tree().process_frame
		while m.busy: await get_tree().process_frame
		await m.wait(0.5 if i else 2.4)
	await m.wait(1.6)
	for x in me.board.filter(func(q): return SB.T(SB.minionCanAttack(g, q))):
		if g.over: break
		var to: Dictionary = SB.R(1) if SB.minionTargets(g, x).any(func(r): return r.kind == "hero") else SB.minionTargets(g, x)[0]; m.do(func(): return SB.attack(g, 0, SB.MR(x), to)); await get_tree().process_frame
		while m.busy and not m.over: await get_tree().process_frame
	await get_tree().create_timer(2.5).timeout
func _late(n: String) -> void:
	for i in 30: await get_tree().create_timer(0.1).timeout; await _pic("%s_%02d" % [n, i])
func _pic(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/story_%s.jpg" % [main.arg.out, n], 0.92)
func _faces(m: Match, l: Array) -> void:
	for k in l: await A.want(CardFace.pics(m.g.cards[k]))
	for t in [true, false]:
		A.th = t; var o := Control.new(); m.top.add_child(o); var b := ColorRect.new(); b.color = Color("241a14"); b.size = Vector2(2400, 1200); b.position = Vector2(-300, -100); o.add_child(b)
		for i in l.size(): var c := CardFace.make(l[i], m.g.cards); c.pivot_offset = Vector2.ZERO; c.scale = Vector2.ONE * 0.82; c.position = Vector2(60 + (i % 4) * 400, 30 + (i / 4) * 430) if false else Vector2(20 + i * 274, 200); c.scale = Vector2.ONE * 0.58; o.add_child(c)
		await m.wait(0.3); await _pic("faces_" + ("th" if t else "en")); o.queue_free()
	A.th = main.arg.has("th")
