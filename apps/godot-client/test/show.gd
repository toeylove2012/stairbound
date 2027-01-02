extends Node
# -- --show[=ids] : a row of cards, one after the other, on a real table: minions strike, spells are cast; for a film. The names stand below. --damage=1,4,7: the same blow with other Attack
var main: Node
func _ready() -> void:
	if main.arg.has("me"): main.me = main.arg.me
	main.table = "mg_fire_ball"; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; var g: Dictionary = m.g; var bad := 0
	for u in m.units.keys(): m.units[u].queue_free(); m.units.erase(u)
	var ids: Array = Array(str(main.arg.show).split(",")) if g.cards.has(str(main.arg.show).split(",")[0]) else ["sw_haunted_armor", "th_pitchfork_imp", "gs_scrap_gunner", "tk_ember_fox", "lord_osiris", "sw_blazing_sweep", "mg_lightning_bolt", "th_rising_spikes", "ac_blessing", "nj_all_or_nothing"]
	var need := []
	for k in ids + ["neu_ghoul", "sw_crimson_knight", "sw_orc_warrior", "ar_wolf_rider", "mg_lantern_flame", "sw_haunted_armor"]: need.append_array(CardFace.pics(g.cards[k]))
	await A.want(need)
	for k in ([] if main.arg.has("me") else ids):
		var minion: bool = g.cards[k].type == "minion"; g.players[1].board = ["neu_ghoul", "sw_crimson_knight", "sw_orc_warrior"].map(func(x): return SB.makeMinion(g, x, 1)); g.players[0].board = ["ar_wolf_rider", k if minion else "sw_haunted_armor", "mg_lantern_flame"].map(func(x): return SB.makeMinion(g, x, 0))
		for s in 2:
			for x in g.players[s].board: x.sick = false; x.hp = 40; x.maxHp = 40; x.taunt = false; x.block = 0
			g.players[s].hp = 30; g.players[s].mana = 10; g.players[s].hand = []
		g.active = 0; g.over = false; m.busy = false; m.sync()
		if not minion: g.players[0].hand = [SB.mk(g, k)]
		for uid in m.units: m.units[uid].position = m.units[uid].home
		m.sync(); var l := A.label(m.top, Vector2(520, 215), 26, str(A.name_of(g.cards[k]) if A.has_method("name_of") else g.cards[k].name), A.GOLD, 360); await m.wait(0.55)
		for d in (Array(main.arg.damage.split(",")) if main.arg.has("damage") and minion else [""]):
			if d != "": g.players[0].board[1].atk = int(d); m.sync()
			if minion: g.players[0].board[1].attacks = 1; m.do(func(): return SB.attack(g, 0, SB.MR(g.players[0].board[1]), SB.MR(g.players[1].board[1])), ["hit"])
			else:
				var spec = g.cards[k].get("target"); var r = null
				if spec: var vt: Array = SB.validTargets(g, 0, spec); r = SB.MR(g.players[1].board[1]) if vt.any(func(x): return x.kind == "minion" and x.side == 1) else SB.MR(g.players[0].board[1])
				m.do(func(): return SB.playCard(g, 0, 0, r), ["play"])
			print("SHOW ", k, " ", d, " ", Engine.get_frames_drawn()); await get_tree().process_frame
			while m.busy:
				await get_tree().process_frame
				if SB.T(g.get("pending")): SB.resolvePending(g, g.pending.choices[0] if g.pending.get("choices") else null); m.busy = false
			await m.wait(0.55)
		l.queue_free()
	if main.arg.has("me"): # the Hero Power, three times
		for i in 3:
			g.players[0].mana = 10
			for q in ["powerUsed", "powerUses", "heroPowerUsed", "usedPower"]: if g.players[0].has(q): g.players[0][q] = false if g.players[0][q] is bool else 0
			g.active = 0; m.sync(); var sp = SB.heroPower(g, 0).get("target"); m.do(func(): return SB.usePower(g, 0, SB.MR(g.players[1].board[i % 3]) if sp else null), ["power"]); print("SHOW power ", Engine.get_frames_drawn())
			while m.busy: await get_tree().process_frame
			await m.wait(0.6)
	await m.wait(1.0); var left: int = m.fx.get_children().filter(func(c): return c is Vfx).size()
	if left > 0: bad += 1; print("SHOW left on the table: ", left)
	print("SHOW bad ", bad); get_tree().quit()
