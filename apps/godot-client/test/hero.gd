extends Node
# -- --hero [--board=x] --out=/dir : the light round both arches, the coin of the Hero Power turning over, and the dome of Ward coming and breaking
var main: Node
func _shot(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/hero_%s.jpg" % [main.arg.out, n], 0.92)
func _ready() -> void:
	main.table = "mg_fire_ball"; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; var g: Dictionary = m.g; var ids := ["neu_ice_colossus", "lord_ifrit", "ar_wolf_rider"]; var bad := 0; await A.want(ids.map(func(k): return A.art_of(g.cards[k])))
	for u in m.units.keys(): m.units[u].queue_free(); m.units.erase(u)
	for s in 2:
		g.players[s].board = ids.map(func(k): var x: Dictionary = SB.makeMinion(g, k, s); x.shield = k != "lord_ifrit"; x.golden = k == "ar_wolf_rider"; return x)
		g.players[s].powerUsed = false
	var arm: String = g.cards.keys().filter(func(k): return g.cards[k].type == "weapon")[0]; var w: Dictionary = g.cards[arm]; g.players[0].weapon = {"id": arm, "name": w.name, "atk": w.atk, "durability": w.durability, "maxDur": w.durability}; g.players[0].heroAttacked = false; g.players[0].heroAttacks = 1; g.players[0].mana = 10; g.active = 0
	m.busy = false; m.hot = {"kind": "hero", "side": 1}; m.sync(); await m.wait(0.9); await _shot("before")
	if not m.hero[0].psprite.visible or m.hero[0].pback.visible: bad += 1; print("COIN shows its back before use")
	for s in 2: g.players[s].powerUsed = true
	g.players[1].board[0].shield = false; g.players[0].board[1].shield = true; m.sync(); await m.wait(0.16); await _shot("mid"); await m.wait(0.9); await _shot("after")
	for s in 2:
		if m.hero[s].psprite.visible or not m.hero[s].pback.visible or m.hero[s].pcost.visible: bad += 1; print("COIN not turned ", s)
	if m.units[g.players[1].board[0].uid].looks.has("shield") or not m.units[g.players[0].board[1].uid].looks.has("shield"): bad += 1; print("DOME wrong")
	for s in 2: g.players[s].powerUsed = false
	m.sync(); await m.wait(0.6)
	for s in 2:
		if not m.hero[s].psprite.visible or m.hero[s].pback.visible or absf(m.hero[s].coin.scale.x - 1.0) > 0.01: bad += 1; print("COIN not turned back ", s)
	# a crowded table: seven against seven, half of them under a dome; and my hand under a mouse
	var many: Array = ["neu_ice_colossus", "ac_little_shield_angel", "sw_haunted_armor", "lord_ifrit", "ar_wolf_rider", "nj_kimono_doll", "sw_rider_of_the_deep"]; await A.want(many.map(func(k): return A.art_of(g.cards[k])))
	for s in 2: g.players[s].board = many.map(func(k): var x: Dictionary = SB.makeMinion(g, k, s); x.shield = many.find(k) % 2 == s or x.shield; return x)
	m.hot = {}; m.sync(); await m.wait(0.9); await _shot("full")
	if Match.desk:
		var e := InputEventMouseMotion.new(); var c: CardFace = m.hand[g.players[0].hand[1].uid]; e.position = Vector2(c.position.x + CardFace.SIZE.x * 0.5, 875) + m.root.position; e.global_position = e.position; e.relative = Vector2(5, 5); Input.parse_input_event(e); await m.wait(0.5); await _shot("read")
		if m.hov != g.players[0].hand[1].uid or c.scale.x < 0.6: bad += 1; print("HAND the card under the mouse did not come up")
		while g.players[0].hand.size() < 10: g.players[0].hand.append({"id": "mg_fire_ball", "uid": 90000 + g.players[0].hand.size()})
		m.sync(); await m.wait(0.6); await _shot("ten"); e.position.y = 500; Input.parse_input_event(e); await m.wait(0.4)
		if m.hov != -1: bad += 1; print("HAND the card stays up")
		var t := InputEventScreenTouch.new(); t.pressed = true; t.position = Vector2(300, 400); Input.parse_input_event(t); await m.wait(0.4)
		if Match.desk != Match.fixed: bad += 1; print("HAND a finger does not change it")
		await _shot("finger")
	print("HERO bad ", bad); get_tree().quit()
