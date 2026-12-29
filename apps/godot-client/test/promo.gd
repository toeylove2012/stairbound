extends Node
# -- --promo=play|logo : pieces of the film that shows the game to others. Everything in it is the game itself, played by its own rules
var main: Node
func _ready() -> void:
	if main.arg.promo == "logo": await _logo()
	else: await _play()
	print("FILMEND ", Engine.get_frames_drawn()); get_tree().quit()
func _logo() -> void: # the name is cut open and stays
	await A.want(["ui/scene_hub"]); var x := Title.open(main); print("FILM ", Engine.get_frames_drawn())
	while x.t < Title.HOME - 0.03: await get_tree().process_frame
	for q in main.pages.box.get_children(): if q is Control and q != main.pages.box.get_child(0): q.visible = false
	A.music(""); x.set_process(false); x.root.position = Vector2(0, -40); var l := A.label(x.root, Vector2(800, 690), 40, "เล่นฟรีบนเว็บ ไม่ต้องติดตั้ง", Color("fff0d8"), 1200); var u := A.label(x.root, Vector2(800, 750), 34, "toeylove2012.github.io/stairbound", A.GOLD, 1200)
	for y in [l, u]: y.modulate.a = 0.0; var w: Tween = y.create_tween(); w.tween_interval(0.9 if y == l else 1.3); w.tween_property(y, "modulate:a", 1.0, 0.4)
	await get_tree().create_timer(6.0).timeout
func _play() -> void:
	main.me = "magician"; main.foe = "swordsman"; main.table = "mg_fire_ball"; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; var g := m.g; var hand := ["mg_ysolde_high_wizard", "mg_lightning_bolt", "lord_ifrit", "neu_ice_colossus"]; var mine := ["neu_orc_veteran", "neu_ice_colossus"]; var foes := ["sw_orc_warrior", "sw_crimson_knight", "neu_ghoul"]; var need := []
	for k in hand + mine + foes: if g.cards.has(k): need.append_array(CardFace.pics(g.cards[k]))
	await A.want(need)
	for u in m.units.keys(): m.units[u].queue_free(); m.units.erase(u)
	g.players[0].board = mine.filter(func(k): return g.cards.has(k)).map(func(k): return SB.makeMinion(g, k, 0)); g.players[1].board = foes.map(func(k): return SB.makeMinion(g, k, 1)); g.players[0].hand = hand.map(func(k): return SB.mk(g, k))
	for s in 2:
		g.players[s].hp = 24 - s * 6; g.players[s].mana = 10; g.players[s].maxMana = 10
		for x in g.players[s].board: x.sick = false; x.taunt = false
	g.active = 0; g.over = false; g.events = []; m.busy = false; m.sync(); m._sync_hand(); m.zoom_at = Vector2(800, 400); m.zoom = 1.22; await m.wait(1.2); print("FILM ", Engine.get_frames_drawn())
	var p0: Dictionary = g.players[0]; var p1: Dictionary = g.players[1]
	await _act(m, func(): return SB.playCard(g, 0, 0, null)); await _act(m, func(): return SB.attack(g, 0, SB.MR(p0.board[0]), SB.MR(p1.board[0])))
	await _act(m, func(): return SB.playCard(g, 0, 0, SB.MR(p1.board.filter(func(x): return x.id == "sw_crimson_knight")[0]))); await _act(m, func(): return SB.playCard(g, 0, 0, null))
	var f: Array = p0.board.filter(func(x): return x.id == "lord_ifrit")
	if f and p1.board: await _act(m, func(): return SB.attack(g, 0, SB.MR(f[0]), SB.MR(p1.board[0])))
	elif p0.board.size() > 1: await _act(m, func(): return SB.attack(g, 0, SB.MR(p0.board[1]), SB.R(1)))
	await m.wait(0.5)
func _act(m: Match, f: Callable) -> void:
	m.g.players[0].mana = 10; print("ACT ", Engine.get_frames_drawn(), " ", m.do(f)); await get_tree().process_frame
	while m.busy:
		await get_tree().process_frame
		if m.stage.on and m.stage.move and m.stage.move.waiting and m.stage.move.held > 0.3: m.stage.tap()
	await m.wait(0.12)
