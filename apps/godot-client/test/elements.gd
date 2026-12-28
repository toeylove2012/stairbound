extends Node
# -- --elements [--th] --out=/dir : one minion of every element on both sides; aims with the first at the one it beats. The sign must say what the rules then do
var main: Node
func _ready() -> void:
	main.table = "mg_fire_ball"; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; var g := m.g; var of := {}
	for id in g.cards:
		var e = SB.elementOf(g.cards[id])
		if g.cards[id].type == "minion" and e != null and A.ELEM.has(e) and not of.has(e) and g.cards[id].get("atk", 0) > 1 and g.cards[id].get("hp", 0) > 3 and not SB.T(g.cards[id].get("titan")): of[e] = id
	await A.want(of.values().map(func(id): return A.art_of(g.cards[id])))
	for u in m.units.keys(): m.units[u].queue_free(); m.units.erase(u)
	for s in 2:
		g.players[s].board = []
		for e in (["wind", "fire", "water", "holy", "shadow"] if s == 0 else ["water", "wind", "fire", "shadow", "holy"]):
			if of.has(e): var x = SB.makeMinion(g, of[e], s); x["sick"] = false; g.players[s].board.append(x)
	m.sync(); await get_tree().create_timer(1.0).timeout; var a: Dictionary = g.players[0].board[0]; var b: Dictionary = g.players[1].board[0]; var u: Unit = m.units[a.uid]; var before := JSON.stringify(g)
	m._aim_with({"kind": "attack", "ref": SB.MR(a), "at": u.home}, [SB.MR(b)]); m.aim.visible = true; var t0 := Time.get_ticks_usec(); m._hot(SB.MR(b)); var ms := (Time.get_ticks_usec() - t0) / 1000.0; m.aim.queue_redraw(); await get_tree().process_frame; await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/elements.jpg" % main.arg.get("out", "."), 0.9); var said: Dictionary = m.adv[0] if m.adv.size() else {}; var same := before == JSON.stringify(g); SB.attack(g, 0, SB.MR(a), SB.MR(b)); var did = g.events.filter(func(e): return e.type == "dmg" and SB.T(e.get("weak")))
	print("ELEMENTS found ", of.size(), " said ", said.get("amt"), " did ", did[0].amt if did.size() else null, " untouched ", same, " ms ", ms); get_tree().quit()
