extends Node
# -- --fall[=kind] [--out=/dir] [--side=0] : the last blow. Every look a blow can have leads to one of the thirteen falls; each of them plays to its end on a real table, and everything stands as before (lens, bars, darkness)
var main: Node
func _ready() -> void:
	var bad := 0; var fx: Node = load("res://test/fx.gd").new()
	for k in fx.MARKS: if not Fall.BY_MARK.has(k): bad += 1; print("FALL no way for ", k)
	fx.free()
	for k in Fall.BY_MARK: if not Fall.NAME.has(Fall.BY_MARK[k]): bad += 1; print("FALL no name ", k)
	for id in A.data.cards:
		for p in ["hit", "cast"]: var x: Dictionary = Vfx.of(id).get(p, {}); if x and not Fall.NAME.has(Fall.of(x)): bad += 1; print("FALL ", id)
	var kinds: Array = Fall.NAME.keys() if str(main.arg.fall) in ["", "1", "true"] else Array(str(main.arg.fall).split(","))
	var back := {}
	for k in Fall.BY_MARK: if not back.has(Fall.BY_MARK[k]): back[Fall.BY_MARK[k]] = k
	back["burn"] = "flame"; back["melt"] = "gas"; var n := 0
	for k in kinds:
		main.me = ["archer", "magician", "swordsman", "thief"][n % 4]; main.foe = ["archer", "merchant", "ninja", "boss_osiris", "acolyte", "gunslinger"][n % 6]; main.table = "mg_fire_ball"; main._go(); main.m = main.m
		while main.m == null or main.m.stage == null: await get_tree().process_frame
		var m: Match = main.m; await m.ready_now; await get_tree().create_timer(0.3).timeout; var side: int = int(main.arg.get("side", str(1 - int(n % 3 == 2)))); var got := [false]
		var run := func(): await Fall.scene(m, side, {"mark": back[k], "paint": "poison" if k == "melt" else "fire" if k == "burn" else "steel", "dir": Vector2(0.6, -0.8)}); got[0] = true
		run.call(); var t := 0.0; var shots := [0.5, 0.85, 1.15, 1.5, 2.1]; var i := 0
		while not got[0] and t < 9.0:
			await get_tree().process_frame; t += get_process_delta_time()
			if main.arg.has("out") and i < shots.size() and t >= shots[i]: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/fall_%s_%d.jpg" % [main.arg.out, k, i], 0.85); i += 1
		await get_tree().create_timer(2.9).timeout
		if not got[0]: bad += 1; print("FALL never ends ", k)
		if m.hero[side].pic.visible: bad += 1; print("FALL he still stands ", k)
		if absf(m.zoom - 1.0) > 0.01: bad += 1; print("FALL the lens stays ", m.zoom)
		if m.get_children().any(func(c): return c is ColorRect and c.color == Color.BLACK and c.z_index == 60) or m.find_children("*", "Node2D", true, false).any(func(c): return c is Fall): bad += 1; print("FALL something is left ", k)
		print("FALL ", k, " ", snappedf(t, 0.1), " s"); m.queue_free(); main.m = null; n += 1; await get_tree().process_frame
	# a real end: the last blow of a real match leads here by itself
	main.me = "archer"; main.foe = "merchant"; main.table = "mg_fire_ball"; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; m.g.players[1].hp = 1; m.g.players[1].armor = 0; m.g.players[1].board = []; m.g.players[0].mana = 10; m.g.players[0].hand = [SB.mk(m.g, "mg_lightning_bolt")]; m.g.active = 0; m.busy = false; m.sync(); m._sync_hand(); var over := [-1, {}, true]; m.finished.connect(func(w): over[1] = m.last_blow[1]; over[2] = m.hero[1].pic.visible; over[0] = w)
	var did := m.do(func(): return SB.playCard(m.g, 0, 0, SB.R(1))); print("FALL did ", did); var t0 := Time.get_ticks_msec()
	while over[0] < 0 and Time.get_ticks_msec() - t0 < 25000: await get_tree().process_frame
	if over[0] != 0 or over[1].is_empty() or over[2]: bad += 1; print("FALL not in a real match ", over)
	else: print("FALL real: ", Fall.of(over[1]))
	print("FALL DONE bad ", bad); get_tree().quit()
