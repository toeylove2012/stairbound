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
	g.players[1 - side].board.resize(mini(n, g.players[1 - side].board.size()))
	for u in m.units.keys(): m.units[u].queue_free(); m.units.erase(u)
	m.sync(); await get_tree().create_timer(0.8).timeout; await _shot("a0"); var uid: int = g.players[side].board[0].uid; m.busy = true; SB.useTitan(g, side, uid, 2); m.play(); await m.stage.visibility_changed
	var mv := m.stage.move; var i := 1
	for s in [0.7, 1.7, 2.75, 3.3, 4.3, 4.9, 5.3, 5.7, 6.2]:
		while mv.t >= 0.0 and mv.t < s:
			await get_tree().process_frame
			if mv.waiting and mv.held > 1.1: m.stage.tap()
		await _shot("a%d" % i); i += 1
	while m.stage.on: await get_tree().process_frame
	await get_tree().create_timer(1.6).timeout; m.busy = true; await _shot("a%d" % i); var c: Node = load("res://test/player.gd").new(); c.main = main; c._check(m); print("CAST differences ", c.bad, " parent ", m.root.get_parent() == m, " fx ", m.fx.get_parent() == m.root); get_tree().quit()
func _shot(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [main.arg.get("out", "."), n], 0.9)
