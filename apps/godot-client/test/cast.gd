extends Node
# A big move in a real match: -- --cast=lord_nameless_ronin [--side=1] [--enemies=5] --out=/dir     pictures along the move, then compares screen and rules
var main: Node
func _ready() -> void:
	main.table = main.arg.cast; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; var g := m.g; var side := int(main.arg.get("side", "0")); var n := int(main.arg.get("enemies", "5")); var id: String = main.arg.cast
	if side == 1:
		g["active"] = 1; var mine: Array = g.players[0].board; g.players[0].board = g.players[1].board; g.players[1].board = mine
		for s in 2:
			for x in g.players[s].board: x["side"] = s
	g.players[1 - side].board = g.players[1 - side].board.slice(0, n)
	for u in m.units.keys(): m.units[u].queue_free(); m.units.erase(u)
	m.sync(); await get_tree().create_timer(0.8).timeout; await _shot("a0"); m.busy = true
	if id == "lord_nameless_ronin": SB.useTitan(g, side, g.players[side].board[0].uid, 2)
	else:
		if side == 1: g.players[1].hand.push_front(SB.mk(g, id))
		var c: Dictionary = g.cards[id]; var need: bool = SB.T(c.get("target")) or SB.T((c.get("battlecry") if c.get("battlecry") else {}).get("target")); var tg := int(main.arg.get("target", "1"))
		if c.type == "minion": g.players[side].board = g.players[side].board.slice(0, 3)
		if main.arg.has("mem"): g.players[side]["memory"] = int(main.arg.mem)
		print("PLAY ", SB.playCard(g, side, 0, (SB.R(1 - side) if tg < 0 else SB.MR(g.players[1 - side].board[tg])) if need else null))
	print("FILM ", Engine.get_frames_drawn())
	m.play(); await m.stage.visibility_changed
	var mv := m.stage.move; var i := 1
	var list: Array = mv.pics if mv.pics.size() else [0.7, 1.7, 2.75, 3.3, 4.3, 4.9, 5.3, 5.7, 6.2] if id == "lord_nameless_ronin" else [1.2, 1.75, 2.45, 3.4, 4.2, 5.35, 6.1, 6.6, 6.97, 7.2] if id == "chf_flambe_for_everyone" else [0.9, 1.25, 2.2, 2.9, 3.4, 4.45, 4.9, 5.5, 5.8, 6.4]
	if main.arg.has("times"): list = Array((main.arg.times as String).split(",")).map(func(x): return float(x))
	for s in list:
		while mv.t >= 0.0 and mv.t < s:
			await get_tree().process_frame
			if mv.waiting and mv.held > float(main.arg.get("hold", "1.1")): m.stage.tap()
		await _shot("a%d" % i); i += 1
	while m.stage.on: await get_tree().process_frame
	await get_tree().create_timer(1.6).timeout; m.busy = true; await _shot("a%d" % i); var c: Node = load("res://test/player.gd").new(); c.main = main; c._check(m); print("FILMEND ", Engine.get_frames_drawn()); print("CAST differences ", c.bad, " parent ", m.root.get_parent() == m, " fx ", m.fx.get_parent() == m.root); get_tree().quit()
func _shot(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [main.arg.get("out", "."), n], 0.9)
