extends Node
# -- --entry [--who=card id] [--clip] [--side=1] --out=/dir : how a legend comes and goes (entry.gd). Without --clip pictures of the beats and checks: nothing left over, everybody back in his place, numbers as the rules say
var main: Node; var m: Match; var bad := 0
func _shot(n: String) -> void:
	if not main.arg.has("clip") and main.arg.has("out"): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/entry_%s.jpg" % [main.arg.out, n], 0.9)
func _ok(v: bool, t: String) -> void:
	if not v: bad += 1; print("ENTRY wrong: ", t)
func _ready() -> void:
	A.sfx = true; A.tune = true; main.table = "mg_fire_ball"; main.arg["board"] = main.arg.get("board", "night_garden"); main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	m = main.m; await m.ready_now; var g := m.g; var id: String = main.arg.get("who", "lord_captain_drownbeard"); var s := int(main.arg.get("side", "0")); var me: Dictionary = g.players[s]; var he: Dictionary = g.players[1 - s]
	var need := CardFace.pics(g.cards[id]) + Entry.pics(id)
	for k in ["sw_orc_warrior", "neu_kobold_archer", "ar_wolf_rider", "neu_ice_colossus", "sw_haunted_armor"]: need.append_array(CardFace.pics(g.cards[k]))
	await A.want(need)
	while Entry.pics(id).any(func(k): return A.pic(k).get_width() < 10): await get_tree().process_frame
	for u in m.units.keys(): m.units[u].queue_free(); m.units.erase(u)
	me.board = ["sw_orc_warrior", "neu_kobold_archer", "ar_wolf_rider"].map(func(k): return SB.makeMinion(g, k, s)); he.board = ["neu_ice_colossus", "sw_haunted_armor"].map(func(k): return SB.makeMinion(g, k, 1 - s)); g["events"] = []; me.maxMana = 10; me.mana = 10; me.hand = [SB.mk(g, id)]; g.active = s
	A.music("battle"); m.sync(); await m.wait(1.2); print("ENTRY cards ", Engine.get_frames_drawn()); var before := [m.low.get_child_count(), m.mid.get_child_count(), m.fx.get_child_count()]
	var t0 := Time.get_ticks_msec(); var done := [false]
	(func(): SB.playCard(g, s, 0, {"kind": "minion", "side": 1 - s, "uid": he.board[1].uid} if (g.cards[id].get("battlecry") is Dictionary and g.cards[id].battlecry.get("target")) else null, 2); await m.play(); done[0] = true; print("ENTRY free after ", Time.get_ticks_msec() - t0)).call()
	if not main.arg.has("clip"):
		while m.units.values().filter(func(u): return u.id == id).is_empty(): await get_tree().process_frame
		var t1 := Time.get_ticks_msec(); var w := float(main.arg.get("slow", "1")); Engine.time_scale = 1.0
		for q in [0.3, 0.75, 1.07, 1.16, 1.30, 1.5, 1.62, 1.8, 2.1, 2.6, 3.2]:
			while Time.get_ticks_msec() - t1 < q * 1000.0 * w: await get_tree().process_frame
			await _shot("in_%03d" % int(q * 100))
	while not done[0]: await get_tree().process_frame
	await get_tree().create_timer(4.6 if main.arg.has("clip") else 2.5, true, false, true).timeout
	for u in m.units.values():
		_ok(u.position.distance_to(u.home) < 1.0 and absf(u.rotation) < 0.01 and u.scale.distance_to(Vector2.ONE) < 0.02 and u.modulate.a > 0.9, "not back in his place: %s %s %s" % [u.id, u.position - u.home, u.scale]); var x = m._m(u.uid); _ok(x != null and u.atk_l.text == str(int(x.atk)), "another Attack than the rules say: " + u.id)
	_ok(m.units.values().filter(func(u): return u.side == s).size() == 4, "four should stand there"); var him: Unit = m.units.values().filter(func(u): return u.id == id)[0]
	m._die([{"type": "die", "uid": him.uid, "side": s}], 0)
	if not main.arg.has("clip"):
		var t2 := Time.get_ticks_msec()
		for q in [0.2, 0.6, 1.0, 1.25, 1.6]:
			while Time.get_ticks_msec() - t2 < q * 1000.0: await get_tree().process_frame
			await _shot("out_%03d" % int(q * 100))
	await get_tree().create_timer(4.0, true, false, true).timeout; var after := [m.low.get_child_count(), m.mid.get_child_count(), m.fx.get_child_count()]; _ok(after[0] <= before[0] and after[1] <= before[1] + 1 and after[2] <= before[2] + 1, "something stays on the table: %s %s" % [before, after])
	print("ENTRY end ", Engine.get_frames_drawn(), " bad ", bad); get_tree().quit()
