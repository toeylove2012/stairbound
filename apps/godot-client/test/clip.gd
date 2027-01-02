extends Node
# -- --clip_shot=sea|lamps|door|wolf : single shots for the funny promo (tools/promo/clip.py puts them together). All of it is the game itself
var main: Node; var m: Match; var g: Dictionary
func _on(hand: Array, mine: Array, his: Array, board := "night_garden") -> void:
	A.sfx = true; A.tune = false; A.say_th = true; A.th = true; main.me = "swordsman"; main.foe = "magician"; main.table = "mg_fire_ball"; main.arg["board"] = board; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	m = main.m; await m.ready_now; g = m.g; var need := []
	for k in hand + mine + his: need.append_array(CardFace.pics(g.cards[k])); need.append_array(Entry.pics(k) if Entry.has(k) else [])
	await A.want(need)
	for u in m.units.keys(): m.units[u].queue_free(); m.units.erase(u)
	g.players[0].board = mine.map(func(k): return SB.makeMinion(g, k, 0)); g.players[1].board = his.map(func(k): return SB.makeMinion(g, k, 1)); g.players[0].hand = hand.map(func(k): return SB.mk(g, k))
	for s in 2:
		g.players[s].hp = 30; g.players[s].mana = 10; g.players[s].maxMana = 10
		for x in g.players[s].board: x.sick = false; x.taunt = false
	g.active = 0; g.events = []; m.busy = false; m.sync(); m._sync_hand(); await m.wait(1.0)
func _look(at: Vector2, z: float, t := 0.0) -> void:
	if t <= 0.0: m.zoom_at = at; m.zoom = z; return
	var w := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT); w.tween_property(m, "zoom", z, t); w.tween_property(m, "zoom_at", at, t)
func _mark(n: String) -> void: print("CLIP ", n, " ", Engine.get_frames_drawn())
func _do(f: Callable) -> void:
	m.do(f); await get_tree().process_frame
	while m.busy:
		await get_tree().process_frame
		if m.stage.on and m.stage.move and m.stage.move.waiting and m.stage.move.held > 0.3: m.stage.tap()
func _ready() -> void:
	match str(main.arg.clip_shot):
		"sea":
			await _on(["lord_captain_drownbeard"], ["sw_orc_warrior"], ["neu_ice_colossus", "sw_haunted_armor"], "the_long_stair"); _mark("on"); var f: CardFace = m.hand.values()[0]; f.z_index = 60
			var w := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_parallel(); w.tween_property(f, "position", Vector2(800, 520) - CardFace.SIZE * 0.5, 1.7); w.tween_property(f, "scale", Vector2.ONE * 0.5, 1.7); await m.wait(1.8); _mark("go"); await _do(func(): return SB.playCard(g, 0, 0, null)); await m.wait(2.0); _mark("end")
		"lamps":
			await _on(["sw_orc_warrior", "mg_fire_ball", "neu_ice_colossus", "ar_wolf_rider", "lord_ifrit"], ["sw_orc_warrior"], ["neu_ghoul"]); m.desk = false; m.open_ = true; m._fan(); _look(Vector2(800, 640), 1.55); await m.wait(0.8); _mark("on"); await m.wait(2.4)
			for n in [7, 5, 4, 2, 0]: g.players[0].mana = n; m.sync(); m.desk = false; m.open_ = true; m._fan(); _mark("mana%d" % n); A.sound("latch", 0.8, 0.9 + n * 0.03); await m.wait(0.34)
			await m.wait(3.0); _mark("end")
		"door":
			await _on([], ["sw_orc_warrior"], ["sw_haunted_armor"], "market_roof"); _look(Vector2(800, 440), 2.1); await m.wait(0.5); _mark("on"); await m.wait(1.0); g.active = 1; m.sync(); _mark("go"); await _do(func(): return SB.attack(g, 1, SB.MR(g.players[1].board[0]), SB.MR(g.players[0].board[0]))); await m.wait(1.4); _mark("end")
		"wolf":
			await _on(["lord_red_moon_wolf"], ["sw_orc_warrior"], ["neu_ice_colossus", "sw_haunted_armor"]); _mark("on"); await m.wait(1.0); _mark("go"); await _do(func(): return SB.playCard(g, 0, 0, null)); await m.wait(3.0); _mark("end")
	get_tree().quit()
