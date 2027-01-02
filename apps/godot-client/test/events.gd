extends Node
# -- --events [--out=/dir] : nothing the rules tell the table goes by unseen. Every kind of event that the rules can send is either played by match.gd or stands in SILENT with its reason; and each of the quiet ones is played once on a real table.
const SILENT := {"over": "the end is _finish", "souls": "the meter beside the Hero flashes", "memory": "the meter flashes", "coin": "the meter flashes", "predict": "the choice opens", "mark": "the number on the card", "bleedstop": "the drop goes", "duelstart": "", "phase": ""}
var main: Node
func _ready() -> void:
	var bad := 0; var code := FileAccess.get_file_as_string("res://match.gd"); var rules := FileAccess.get_file_as_string("res://rules/sb.gd"); var kinds := {}; var rx := RegEx.create_from_string("emit\\(g, \"([a-zA-Z0-9]+)\""); for x in rx.search_all(rules): kinds[x.get_string(1)] = 1
	var body := code.substr(code.find("func play() -> void:")); if kinds.size() < 40: bad += 1; print("EVENTS the rules could not be read ", kinds.size())
	for k in kinds: if not body.contains("\"%s\"" % k) and not SILENT.has(k) and not Match.QUIET.has(k): bad += 1; print("EVENTS nobody shows ", k)
	main.table = "mg_fire_ball"; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; var g: Dictionary = m.g; var u0: int = g.players[1].board[1].uid; var hc: Array = g.players[0].hand.map(func(c): return c.uid); await A.want(CardFace.pics(g.cards.mg_fire_ball) + CardFace.pics(g.cards.sw_orc_warrior) + CardFace.pics(g.cards.chf_grand_banquet))
	var any: String = g.cards.keys().filter(func(k): return g.cards[k].type == "weapon")[0]; var quest: String = g.quests.keys()[0]
	var say := {"deathrattle": {"uid": u0, "side": 1, "id": "neu_ghoul"}, "bleed": {"uid": u0, "side": 1, "x": 2}, "weaken": {"ref": {"kind": "minion", "uid": u0, "side": 1}, "n": 2}, "thorns": {"uid": u0, "side": 1, "by": 2}, "overheal": {"uid": u0, "side": 1}, "adapt": {"uid": u0, "side": 1, "n": 2}, "feast": {"uid": u0, "side": 1, "n": 1}, "judged": {"uid": u0, "side": 1}, "handbuff": {"side": 0, "n": 2, "atk": 1, "hp": 1, "uids": hc}, "shuffle": {"side": 0, "count": 3}, "tempered": {"side": 0, "on": true}, "guard": {"side": 0}, "burnt": {"side": 0}, "barrier": {"side": 0, "value": 7, "delta": -2}, "clash": {"side": 0, "a": 7, "b": 5}, "banquet": {"side": 0, "left": 2}, "weaponfx": {"side": 0, "id": any}, "queststart": {"side": 0, "id": quest}, "reveal": {"side": 0, "ids": ["sw_orc_warrior"]}}
	for k in Match.QUIET:
		if not say.has(k): bad += 1; print("EVENTS not tried ", k); continue
		for side in [0, 1]:
			var e: Dictionary = say[k].duplicate(); e["type"] = k; if e.has("side") and not e.has("uid"): e.side = side
			elif side == 1: continue
			var ok := [false]; (func(): await m._quiet(e); ok[0] = true).call(); var t := 0.0; var shot := false
			while (not ok[0] or t < 0.2) and t < 6.0:
				await get_tree().process_frame; t += get_process_delta_time()
				if main.arg.has("out") and not shot and t > 0.14: shot = true; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/ev_%s_%d.jpg" % [main.arg.out, k, side], 0.8)
			if not ok[0]: bad += 1; print("EVENTS never ends ", k)
			await m.wait(0.5)
	m.g.events = [{"type": "weaponbreak", "side": 0}]; await m.play()
	print("EVENTS ", kinds.size(), " kinds, bad ", bad); get_tree().quit()
