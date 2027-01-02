extends Node
# -- --clip_shot=sea|lamps|door|wolf|knock|taunt|three|stone|lead|orc|ronin|wasp|mirror|you : single shots for the funny promo (tools/promo/clip.py puts them together). All of it is the game itself
var main: Node; var m: Match; var g: Dictionary
func _on(hand: Array, mine: Array, his: Array, board := "night_garden") -> void:
	A.sfx = true; A.tune = false; A.say_th = true; A.th = true; main.me = "swordsman"; main.foe = who; main.table = "mg_fire_ball"; main.arg["board"] = board; main._go()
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
func _id(n: String) -> String: return A.data.cards.keys().filter(func(k): return A.data.cards[k].name == n)[0]
func _look(at: Vector2, z: float, t := 0.0) -> void:
	if t <= 0.0: m.zoom_at = at; m.zoom = z; return
	var w := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT); w.tween_property(m, "zoom", z, t); w.tween_property(m, "zoom_at", at, t)
var from_ := 0; var who := "magician"; var num: Label; var shown := 0.0
func _process(dt: float) -> void:
	if num and is_instance_valid(num) and is_instance_valid(m): shown = lerpf(shown, m.lead(), minf(1.0, dt * 5.0)); num.text = "lead() = %+.1f" % shown; num.add_theme_color_override("font_color", Color("ff8a78") if shown < 0.0 else Color("a6ee84"))
func _mark(n: String) -> void: print("CLIP ", n, " ", Engine.get_frames_drawn())
func _do(f: Callable) -> void:
	m.do(f); await get_tree().process_frame
	while is_instance_valid(m) and m.busy:
		await get_tree().process_frame
		if not is_instance_valid(m): return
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
		"orc": # he comes, says why, and knocks
			await _on(["sw_orc_warrior"], [], ["sw_haunted_armor"], "market_roof"); _mark("on"); await m.wait(1.0); _mark("go"); m.do(func(): return SB.playCard(g, 0, 0, null, 0)); await m.wait(0.55); g.players[0].board[0].sick = false; g.players[0].board[0].attacks = 1; m.sync(); _look(Vector2(800, 560), 2.7, 0.6); await m.wait(3.2); _look(Vector2(800, 450), 2.0, 0.4); await m.wait(0.5)
			_mark("knock"); await _do(func(): return SB.attack(g, 0, SB.MR(g.players[0].board[0]), SB.MR(g.players[1].board[0]))); await m.wait(1.4); _mark("end")
		"knock": # my Orc strikes: "ก๊อกๆ!"
			await _on([], ["sw_orc_warrior"], ["sw_haunted_armor"], "market_roof"); _look(Vector2(800, 440), 2.1); await m.wait(0.6); _mark("on"); await m.wait(0.5); _mark("go"); await _do(func(): return SB.attack(g, 0, SB.MR(g.players[0].board[0]), SB.MR(g.players[1].board[0]))); await m.wait(1.2); _mark("end")
		"taunt": # everybody else may not be struck: Taunt is seen on the Orc
			await _on([], ["chf_elder_sourdough", "sw_orc_warrior", "neu_kobold_archer"], ["neu_ghoul", "sw_haunted_armor"], "market_roof"); var o: Dictionary = g.players[0].board[1]; o.taunt = true; m.sync(); _look(Vector2(800, 470), 1.7); await m.wait(0.6); _mark("on"); await m.wait(0.9); g.active = 1; m.busy = true; _mark("go"); SB.attack(g, 1, SB.MR(g.players[1].board[0]), SB.MR(o)); m.play(); await m.wait(2.2); _mark("end")
		"three": # his side is full, mine is one small candle
			await _on([], [_id("Candle Wisp")], ["lord_warchief_ugarth", "neu_orc_veteran", "sw_orc_warrior", "neu_orc_veteran", "tk_club_goblin", "neu_orc_veteran", "sw_orc_warrior"], "ember_forge"); _mark("on"); await m.wait(2.2); _look(Vector2(800, 575), 3.2, 1.0); _mark("close"); await m.wait(2.6); _mark("end")
		"stone":
			await _on(["lord_general_stoneback"], ["sw_orc_warrior"], ["neu_ice_colossus", "sw_haunted_armor", "neu_ghoul"], "the_long_stair"); _mark("on"); await m.wait(0.8); _mark("go"); await _do(func(): return SB.playCard(g, 0, 0, null)); await m.wait(2.0); _mark("end")
		"lead": # behind, and the game knows it: lead() stands over the table. Then one turn, the song snaps over, and the smallest one strikes the last blow
			var wisp := _id("Candle Wisp"); await _on(["mg_howling_blizzard", "lord_ifrit"], [wisp], ["neu_orc_veteran", "sw_orc_warrior", "neu_orc_veteran", "lord_warchief_ugarth", "neu_orc_veteran", "tk_club_goblin", "sw_orc_warrior"], "ember_forge"); A.tune = true; m.practice = false; g["turn"] = 8
			A.tracks = {"hero": "hero_default", "turn": "turn_default", "boss": "boss_giants", "menu": "menu_stride_sun"}; A.used = {}
			for k in A.tracks.values(): await A._bring(A.TRACKS[k].file)
			g.players[0].hp = 6; g.players[1].hp = 1; g.players[0].hand[1].uid = 99001
			for x in g.players[1].board: x.hp = mini(x.hp, 2); x.reborn = false; x.taunt = false
			A.music("battle"); m.sync(); m.turn_lead = m.lead(); m.lowest = m.turn_lead; shown = m.lead(); num = A.label(m.top, Vector2(800, 448), 58, "", Color.WHITE, 900); num.z_index = 90; num.visible = false; g.players[0].board[0].taunt = false; g.players[0].hp = 14; g.players[1].hand = []; m.sync(); await m.wait(1.2); _mark("on"); from_ = Engine.get_frames_drawn()
			await m.wait(4.7); num.visible = true; num.pivot_offset = num.size * 0.5; num.scale = Vector2.ONE * 1.8; create_tween().tween_property(num, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); A.sound("click", 0.7); _mark("number"); await m.wait(0.9)
			for i in [0, 4]: # meanwhile he strikes: the number sinks
				g.active = 1; m.busy = true; _mark("hit%d" % i); SB.attack(g, 1, SB.MR(g.players[1].board[i]), SB.R(0)); await m.play(); await m.wait(0.5)
			g.active = 0; m.busy = false; m.turn_lead = m.lead(); m.lowest = m.turn_lead; m.sync()
			while Engine.get_frames_drawn() < from_ + 366: await get_tree().process_frame
			_mark("storm"); await _do(func(): return SB.playCard(g, 0, 0, null)); await m.wait(0.5)
			g.players[0].mana = 10; _mark("ifrit"); await _do(func(): return SB.playCard(g, 0, 0, null)); await m.wait(2.6); _mark("last"); num.visible = false
			for x in g.players[0].board: x.sick = false
			await _do(func(): return SB.attack(g, 0, SB.MR(g.players[0].board[0]), SB.R(1))); await get_tree().create_timer(2.5).timeout; _mark("end")
		"ronin":
			A.sfx = true; A.tune = false; A.say_th = true; A.th = true; main.me = "swordsman"; main.foe = "magician"; main.table = "lord_nameless_ronin"; main.arg["board"] = "night_garden"; main._go()
			while main.m == null or main.m.stage == null: await get_tree().process_frame
			m = main.m; await m.ready_now; g = m.g; await m.wait(1.0); _mark("on"); await m.wait(0.8); _mark("go"); await _do(func(): return SB.useTitan(g, 0, g.players[0].board[0].uid, 2)); _mark("end"); await m.wait(1.0)
		"wasp":
			await _on(["lord_queen_of_wasps"], ["sw_orc_warrior"], ["neu_ice_colossus", "sw_haunted_armor"]); _mark("on"); await m.wait(0.8); _mark("go"); await _do(func(): return SB.playCard(g, 0, 0, SB.MR(g.players[1].board[0]))); await m.wait(2.0); _mark("end")
		"mirror": # the other side lays what I lay, and strikes as I strike
			var same := ["ar_wolf_rider", "sw_orc_warrior", "lord_red_moon_wolf"]; who = "boss_doppelganger"; await _on(["mg_fire_ball", "lord_ifrit"], same, same, "frost_lake"); _mark("on"); await m.wait(1.5); _look(Vector2(1180, 250), 1.7, 1.6); await m.wait(1.7); _look(Vector2(800, 442), 2.3, 0.5); await m.wait(0.55)
			_mark("go"); g.active = 1; m.busy = true; SB.attack(g, 1, SB.MR(g.players[1].board[1]), SB.MR(g.players[0].board[1])); await m.play(); await m.wait(1.0); _mark("end")
		"you": # somebody who says that he knows you
			A.sfx = true; A.tune = false; A.say_th = true; A.th = true; main.me = "magician"; main.foe = "boss_doppelganger"; main._go(); _mark("go"); await get_tree().create_timer(9.0).timeout; _mark("end")
		"wolf":
			await _on(["lord_red_moon_wolf"], ["sw_orc_warrior"], ["neu_ice_colossus", "sw_haunted_armor"]); _mark("on"); await m.wait(1.0); _mark("go"); await _do(func(): return SB.playCard(g, 0, 0, null)); await m.wait(3.0); _mark("end")
	get_tree().quit()
