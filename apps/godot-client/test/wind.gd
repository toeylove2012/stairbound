extends Node
# -- --wind --out=/dir : what a minion can do, seen on its body: every look side by side; Flurry with two blows left, with one, with none
var main: Node
func _ready() -> void:
	main.table = "mg_fire_ball"; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; var g := m.g; var ids := ["tk_paper_charm_girl", "th_desert_viper", "ac_cathedral_fiend", "mg_ysolde_high_wizard", "gls_stained_glass_giant", "th_pitchfork_imp", "lord_nameless_ronin"]; var two := ["tk_paper_charm_girl", "lord_queen_of_wasps", "sw_frostbound_guard", "sw_rider_of_the_deep", "clk_veteran_of_yesterday", "sw_crimson_knight", "lord_baphomet"]; await A.want((ids + two).map(func(k): return A.art_of(g.cards[k])))
	for u in m.units.keys(): m.units[u].queue_free(); m.units.erase(u)
	for s in 2:
		g.players[s].board = (ids if s == 1 else two).map(func(k): return SB.makeMinion(g, k, s))
		for i in 7: g.players[s].board[i].sick = false
	g.players[0].board[0].attacks = 1; g.players[1].board[6].titanUsed = 1; g.players[0].board[5].freezeAttacker = true; m.sync(); await get_tree().create_timer(1.0).timeout
	for i in 4: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().get_region(Rect2i(190, 235, 1220, 450)).save_jpg("%s/wind%d.jpg" % [main.arg.get("out", "."), i], 0.92); await get_tree().create_timer(0.35).timeout
	get_tree().quit()
