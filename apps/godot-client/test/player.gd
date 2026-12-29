extends Node
# Plays whole matches through the screen and looks for differences between what is shown and what the rules say.
#   --soak=N   both sides by the bot (every class once, then random)       --hands=N   my side with a real pointer: press, drag, release
var main: Node; var bad := 0; var done := 0; var moves := 0; var missed := 0
func _ready() -> void:
	var hands: bool = main.arg.has("hands"); var n := int(main.arg.get("hands" if hands else "soak")); var k: Array = main._heroes(); Engine.max_fps = 0; seed(int(main.arg.get("seed", "7")))
	for i in n:
		main.me = k[i % k.size()]; main.foe = k[(i * 5 + 3) % k.size()]; await main._go(); var m: Match = main.m; m.auto = not hands; Engine.time_scale = 6.0 if hands else 12.0
		if m.modal: # the mulligan
			await _tap_modal(m)
		var t := 0.0; var last := -1; var mark := Time.get_ticks_msec()
		while not main.over and is_instance_valid(m) and main.m == m:
			await get_tree().process_frame
			if not is_instance_valid(m) or main.over: break
			if m.g.logSeq != last: last = m.g.logSeq; mark = Time.get_ticks_msec()
			if Time.get_ticks_msec() - mark > 25000: print("STUCK ", main.me, " v ", main.foe, " turn ", m.g.turn, " busy ", m.busy, " active ", m.g.active, " pending ", m.g.get("pending") != null, " modal ", m.modal != null); bad += 1; break
			if m.busy:
				if m.modal and hands: await _tap_modal(m)
				continue
			_check(m)
			if hands: await _hand(m)
		done += 1; print("match ", done, " ", main.me, " v ", main.foe, " turn ", m.g.turn if is_instance_valid(m) else -1)
		if is_instance_valid(m) and not main.over: main._leave()
		await get_tree().create_timer(0.3).timeout
	print("RESULT matches ", done, " moves by hand ", moves, " not taken ", missed, " differences ", bad); get_tree().quit()
func _check(m: Match) -> void:
	var g := m.g; var say := func(t: String): bad += 1; print("DIFFERENT ", t, " (", main.me, " v ", main.foe, ", turn ", g.turn, ")")
	for s in 2:
		if m.hero[s].hp.text != str(maxi(0, g.players[s].hp)): say.call("hero health")
		var row := m.order(s)
		if row.size() != g.players[s].board.size(): say.call("row %d: %d shown, %d there" % [s, row.size(), g.players[s].board.size()]); continue
		for i in row.size():
			var x: Dictionary = g.players[s].board[i]
			if row[i].uid != x.uid or (row[i].atk_l and row[i].atk_l.text != str(int(x.atk))) or row[i].hp_l.text != str(int(x.durability if x.isLocation else x.hp)): say.call("minion " + x.id)
	if m.hand.size() != g.players[0].hand.size(): say.call("hand")
func _ev(m: Match, p: Vector2, kind: String) -> void:
	var at := (p + m.root.position) * (Vector2(get_window().size) / get_viewport().get_visible_rect().size); var e: InputEvent
	if kind == "move": e = InputEventMouseMotion.new(); e.button_mask = MOUSE_BUTTON_MASK_LEFT
	else: e = InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = kind == "down"
	e.position = at; e.global_position = at; Input.parse_input_event(e); await get_tree().process_frame
var at_ := Vector2.ZERO; var to_ := Vector2.ZERO
func _drag(m: Match, a: Vector2, b: Vector2) -> void:
	at_ = a; to_ = b
	await _ev(m, a, "down")
	if m.open_ and b.y > 600.0 and a != b: # nobody aims at his own Hero through his cards: first the card is pulled up
		for i in 4: await _ev(m, a.lerp(Vector2(a.x, 460), (i + 1) / 4.0), "move")
	for i in 5: await _ev(m, a.lerp(b, (i + 1) / 5.0), "move")
	if m.src.has("card"): # what I aim at must be seen: no card of mine lies over it
		await get_tree().create_timer(0.3).timeout
		for u in m.hand: if (m.src.has("targets") or u != m.src.card) and m._over(m.hand[u], b): bad += 1; print("DIFFERENT a card covers the place I drag to: ", m.hand[u].id)
	await _ev(m, b, "up")
func _tap_modal(m: Match) -> void:
	await get_tree().process_frame; var l := m.modal.find_children("*", "Button", true, false).filter(func(b): return not b.disabled) if m.modal else []
	if l.size(): l[-1 if m.g.get("pending") == null else 0].pressed.emit()
	await get_tree().process_frame
func _hand(m: Match) -> void:
	await get_tree().create_timer(0.35).timeout
	if not is_instance_valid(m) or m.busy: return
	var g := m.g; var before: int = g.logSeq; var p: Dictionary = g.players[0]; var what := ""
	for i in p.hand.size():
		if SB.T(SB.canPlay(g, 0, i)):
			if m.g.turn % 2 == 0 and not m.open_ and not m.desk: var q: CardFace = m.hand[p.hand[0].uid]; await _drag(m, q.position + CardFace.SIZE * 0.5, q.position + CardFace.SIZE * 0.5); await get_tree().create_timer(0.3).timeout # every other turn from the open hand
			var f: CardFace = m.hand[p.hand[i].uid]; var from := f.position + CardFace.SIZE * 0.5; from.y = minf(from.y, 880); from.x -= f.scale.x * 453 * 0.5 - 14; var spec = SB.needsTarget(g, 0, i); what = "card " + p.hand[i].id
			await _drag(m, from, m.pos(SB.validTargets(g, 0, spec, f.d.type == "spell")[0]) if spec else Vector2(800, 540)); break
	if what == "":
		for u in m.order(0):
			var x = m._m(u.uid)
			if SB.T(SB.titanReady(g, x)): what = "titan"; await _drag(m, u.position, u.position); await _tap_modal(m); break
			if SB.T(SB.minionCanAttack(g, x)): what = "attack " + u.id; await _drag(m, u.position, m.pos(SB.minionTargets(g, x)[0])); break
	if what == "" and SB.T(SB.canHeroAttack(g, 0)): what = "hero attack"; await _drag(m, m.hero[0].home, m.pos(SB.attackTargets(g, 0)[0]))
	if what == "" and SB.T(SB.powerUsable(g, 0)):
		var spec = SB.heroPower(g, 0).get("target"); var t: Array = SB.validTargets(g, 0, spec, true) if spec else []
		if not spec or t.size(): what = "power"; await _drag(m, Match.POWER[0], m.pos(t[0]) if spec else Match.POWER[0])
	if what == "": m.end_btn.pressed.emit(); return
	moves += 1
	if is_instance_valid(m) and m.g.logSeq == before and not m.busy: missed += 1; print("NOT TAKEN ", what, " open ", m.open_, " src ", m.src, " cards ", p.hand.size(), " from ", at_, " to ", to_); m._cancel(); m.end_btn.pressed.emit()
