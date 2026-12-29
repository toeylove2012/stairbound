extends Node
# -- --parry : who shoots is answered so that it can be seen, and Parry can not be mistaken for it. After every blow the picture must stand as before.
var main: Node; var bad := 0
func _ready() -> void:
	main.table = "mg_fire_ball"; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; var g := m.g; var f0 := Engine.get_frames_drawn()
	for q in [["shot, answered by a sword", "ar_haunted_archer", "sw_crimson_knight", false, 0], ["shot, answered by a shot", "ar_haunted_archer", "gs_dust_road_outlaw", false, 0], ["shot, parried", "ar_haunted_archer", "sw_sir_aldous_lord_knight", true, 0], ["sword, parried", "sw_crimson_knight", "clk_veteran_of_yesterday", true, 0], ["he shoots, I parry", "gs_dust_road_outlaw", "sw_sir_aldous_lord_knight", true, 1], ["parried and dead", "ar_haunted_archer", "clk_veteran_of_yesterday", true, 0], ["sword, dodged", "sw_crimson_knight", "th_pitchfork_imp", false, 0], ["shot, dodged", "ar_haunted_archer", "tk_nine_tailed_prowler", false, 0], ["spell, deflected", "sw_orc_warrior", "gls_stained_glass_giant", false, 0]]:
		if main.arg.has("only") and not str(main.arg.only) in q[0].replace(" ", "_").replace(",", ""): continue
		await A.want(CardFace.pics(g.cards[q[1]]) + CardFace.pics(g.cards[q[2]]))
		for s in 2: g.players[s].board.clear()
		for j in 2:
			var s: int = q[4] if j == 0 else 1 - q[4]; var x = SB.makeMinion(g, q[1 + j], s); x["sick"] = false; x["atk"] = 4; x["hp"] = 4 if "dead" in q[0] else 12; x["maxHp"] = x.hp; x["parry"] = j == 1 and q[3]; x["dodge"] = j == 1 and "dodged" in q[0]; x["deflect"] = j == 1 and "deflected" in q[0]; x["shield"] = false; x["block"] = 0; x["taunt"] = false; g.players[s].board.append(x)
		g["over"] = false; g["active"] = q[4]; g["events"] = []; m.sync(); await get_tree().create_timer(0.7).timeout; print("SHOW ", q[0].replace(" ", "_"), " ", Engine.get_frames_drawn() - f0 + f0)
		var a = g.players[q[4]].board[0]; var b = g.players[1 - q[4]].board[0]; var t0 := Time.get_ticks_msec(); m.busy = true
		var okay = false
		if "deflected" in q[0]:
			g.players[0].hand = [SB.mk(g, "mg_lightning_bolt")]; g.players[0].mana = 10; g.players[0].maxMana = 10; m._sync_hand(); okay = SB.playCard(g, 0, 0, SB.MR(b))
		else: okay = SB.attack(g, q[4], SB.MR(a), SB.MR(b))
		if not SB.T(okay): bad += 1; print("PARRY not possible: ", q[0])
		print("EV ", g.events.map(func(v): return "%s%s" % [v.type, v.get("amt", "")])); await m.play(); print("took ", Time.get_ticks_msec() - t0, " ms"); if (q[3] or "dodged" in q[0] or "deflected" in q[0]) and b.hp != b.maxHp or "dodged" in q[0] and a.hp != a.maxHp: bad += 1; print("PARRY hurt: ", q[0])
		await get_tree().create_timer(0.7).timeout
		if m.zoom != 1.0 or Engine.time_scale != A.speed or not m.swing.is_empty(): bad += 1; print("PARRY left over: ", q[0], " ", m.zoom, " ", Engine.time_scale, " ", m.swing)
		for u in m.units.values(): if u.position.distance_to(u.home) > 1.0 or absf(u.rotation) > 0.01 or u.z_index != 0: bad += 1; print("PARRY not at home: ", q[0], " ", u.id, " ", u.position - u.home, " ", u.rotation, " ", u.z_index)
	print("PARRY bad ", bad); get_tree().quit()
