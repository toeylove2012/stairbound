extends Node
# -- --slash=<card> [--out=] : the blow of one card, twice from my side and once from his; film it with --write-movie
var main: Node
func _ready() -> void:
	main.table = "mg_fire_ball"; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; var g: Dictionary = m.g; var id: String = main.arg.slash if g.cards.has(main.arg.slash) else "lord_captain_drownbeard"; var bad := 0
	for u in m.units.keys(): m.units[u].queue_free(); m.units.erase(u)
	g.players[0].board = ["sw_haunted_armor", id, "ar_wolf_rider"].map(func(k): return SB.makeMinion(g, k, 0)); g.players[1].board = ["neu_ghoul", "sw_crimson_knight", "sw_orc_warrior"].map(func(k): return SB.makeMinion(g, k, 1))
	for s in 2:
		for x in g.players[s].board: x.sick = false; x.hp = 30; x.maxHp = 30; x.taunt = false
	g.players[0].hand = []; var need := []
	for x in g.players[0].board + g.players[1].board: need.append(A.art_of(g.cards[x.id]))
	await A.want(need); m.busy = false; m.sync(); await m.wait(0.9)
	for t in [SB.MR(g.players[1].board[1]), SB.MR(g.players[1].board[1]), SB.R(1)]:
		print("BLOW ", Engine.get_frames_drawn()); g.players[0].board[1].attacks = 1; var hp: int = g.players[1].hp + g.players[1].board[1].hp; m.do(func(): return SB.attack(g, 0, SB.MR(g.players[0].board[1]), t), ["hit"]); await get_tree().process_frame
		while m.busy: await get_tree().process_frame
		if g.players[1].hp + g.players[1].board[1].hp >= hp: bad += 1; print("SLASH did not land")
		await m.wait(1.6)
	for u in m.units.values():
		if u.position.distance_to(u.home) > 1.0 or absf(u.rotation) > 0.01 or u.z_index != 0: bad += 1; print("SLASH left ", u.id, " out of its place")
	if m.fx.get_children().any(func(c): return c is ColorRect and c.material) or m.mid.get_children().any(func(c): return c is ColorRect and c.material) or m.low.get_children().any(func(c): return c is ColorRect and c.size.x > 800): bad += 1; print("SLASH left water on the table")
	print("SLASH bad ", bad); get_tree().quit()
