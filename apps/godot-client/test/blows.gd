extends Node
# One blow after another, to hear and see them: -- --blows --out=/dir
var main: Node
func _ready() -> void:
	main.table = "lord_nameless_ronin"; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; var g := m.g
	var set_ := func(a: Array, b: Array):
		for s in 2:
			g.players[s].board.clear(); g.players[s].hp = 30
			for q in (a if s == 0 else b): var x = SB.makeMinion(g, q[0], s); x["sick"] = false; x["atk"] = q[1]; x["hp"] = q[2]; x["maxHp"] = q[2]; x["dodge"] = false; x["parry"] = q.size() > 3; x["block"] = 0; x["taunt"] = false; x["reborn"] = false; g.players[s].board.append(x)
		g["over"] = false; g["active"] = 0; g["events"] = []; m.sync(); await get_tree().create_timer(0.5).timeout
	var hit := func(i: int, j: int):
		var t = {"side": 1, "kind": "hero"} if j < 0 else SB.MR(g.players[1].board[j]); m.busy = true; SB.attack(g, 0, SB.MR(g.players[0].board[i]), t); await m.play(); await get_tree().create_timer(0.45).timeout
	await A.want(["ow/" + "x"].filter(func(_x): return false) + CardFace.pics(g.cards["nj_shadowmaster"]) + CardFace.pics(g.cards["sw_young_ridgebird"]) + CardFace.pics(g.cards["clk_minute_hand_duelist"]) + CardFace.pics(g.cards["sw_sir_aldous_lord_knight"]))
	await set_.call([["sw_young_ridgebird", 2, 9], ["nj_shadowmaster", 3, 9], ["sw_crimson_knight", 4, 12], ["sw_sir_aldous_lord_knight", 6, 14]], [["neu_ice_colossus", 3, 20], ["sw_crimson_knight", 4, 20], ["sw_sir_aldous_lord_knight", 5, 20, 1]])
	await hit.call(0, 0); await hit.call(1, 0); await hit.call(1 if g.players[0].board[1].attacks > 0 else 2, 1); await hit.call(3, 1)
	g.players[0].board[2]["attacks"] = 1; await hit.call(2, 2)
	await set_.call([["clk_minute_hand_duelist", 4, 10], ["lord_nameless_ronin", 9, 9]], [["sw_crimson_knight", 3, 9], ["neu_ice_colossus", 3, 20]])
	m.busy = true; var d: Dictionary = g.players[0].board[0]; SB.runEffect(g, {"kind": "deathDuel", "steal": 1}, 0, SB.MR(g.players[1].board[0]), SB.MR(d), false, false); SB.resolveDeaths(g); await m.play(); await get_tree().create_timer(0.5).timeout
	g.players[0].board[-1]["titan"] = false; g.players[1].hp = 8; m.sync(); await hit.call(g.players[0].board.size() - 1, -1); await get_tree().create_timer(1.0).timeout; get_tree().quit()
