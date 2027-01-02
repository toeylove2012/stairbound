extends Node
# -- --gold [--clip] --out=/dir : golden cards. Without --clip pictures of one card for every weather; with it the scene for a film: plain and golden, in the hand and landing on the table
var main: Node
func _ready() -> void:
	if not main.arg.has("clip"): await _sheet(); get_tree().quit(); return
	A.th = true; A.tune = false; main.table = "mg_fire_ball"; main.arg["board"] = main.arg.get("board", "night_garden"); main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; var g := m.g; var ids := ["lord_ifrit", "neu_ice_colossus", "sw_ashmaw_dragon"] if not main.arg.has("ids") else Array(main.arg.ids.split(",")); m.busy = true
	for id in ids: await A.want(CardFace.pics(g.cards[id], true))
	for p in g.players: p.board = []; p.maxMana = 10; p.mana = 10
	g.players[0].hand = []; m.sync(); await m.wait(0.4)
	for id in ids:
		for x in g.players[0].board.duplicate(): g.players[0].board.erase(x)
		g.players[0].mana = 10; g.players[0].hand = []; m.sync(); var pair := []
		for k in 2:
			var c := CardFace.make(id, g.cards, {"golden": k == 1}); m.fx.add_child(c); m._place(c, Vector2(560 + k * 480, 430)); c.scale = Vector2.ONE * 0.2; pair.append(c); m._to(c, "scale", Vector2.ONE * 0.86, 0.35, Tween.TRANS_BACK)
			pair.append(A.label(m.fx, Vector2(560 + k * 480, 806), 38, A.L("Golden", "ใบทอง") if k else A.L("Plain", "ใบธรรมดา"), A.GOLD if k else Color.WHITE, 400))
		print("CARDS ", id, " ", Engine.get_frames_drawn()); await m.wait(4.2)
		for k in 2: m._to(pair[k * 2], "scale", Vector2.ONE * 0.05, 0.22).tween_callback(pair[k * 2].queue_free); pair[k * 2 + 1].queue_free()
		await m.wait(0.45); print("ZOOM ", Engine.get_frames_drawn())
		for k in 2:
			var inst: Dictionary = SB.mk(g, id); inst["golden"] = k == 1; g["goldCtx"] = k == 1; var x: Dictionary = SB.makeMinion(g, id, 0); x["sick"] = false; g["goldCtx"] = false; g.players[0].board.append(x); m._spawn(x, true); m._row(0); print("LAND ", k, " ", Engine.get_frames_drawn()); await m.wait(1.7)
		await m.wait(2.6)
	print("CLIPEND ", Engine.get_frames_drawn()); get_tree().quit()
func _sheet() -> void:
	var seen := {}; var ids := []
	for id in A.data.cards:
		var k: String = A.data.kinds.get(A.art_of(A.data.cards[id]).get_file(), "dust")
		if not seen.has(k) and Save.collectible(id): seen[k] = true; ids.append(id)
	ids = ids.slice(0, 12)
	for id in ids: await A.want(CardFace.pics(A.data.cards[id], true))
	var r: Control = main.pages.room("ui/night_archive", 0.35)
	for i in ids.size(): main.pages.face(ids[i], Vector2(150 + (i % 6) * 260, 232 + (i / 6) * 430), 246, r, true)
	for n in 3: await get_tree().create_timer(0.8).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/gold%d.jpg" % [main.arg.get("out", "."), n], 0.92)
