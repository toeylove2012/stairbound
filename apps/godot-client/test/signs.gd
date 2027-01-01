extends Node
# -- --signs [--th] --out=/dir : every minion of the game stands on the table once, fourteen at a time; each lasting word it has must be seen on it
var main: Node
const SEEN := ["taunt", "reborn", "stealth", "elusive"] # a ring; everything else is a charm
func _ready() -> void:
	main.table = "mg_fire_ball"; main._go()
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; var g := m.g; var ids: Array = g.cards.keys().filter(func(k): return g.cards[k].type == "minion"); var bad := 0; var n := 0; var page := 0
	while n < ids.size():
		var some: Array = ids.slice(n, n + 14); n += 14; await A.want(some.map(func(k): return A.art_of(g.cards[k])))
		for u in m.units.keys(): m.units[u].queue_free(); m.units.erase(u)
		for s in 2: g.players[s].board = some.slice(s * 7, s * 7 + 7).map(func(k): return SB.makeMinion(g, k, s))
		m.sync(); await get_tree().process_frame
		for s in 2:
			for x in g.players[s].board:
				var u: Unit = m.units[x.uid]; var has := u.signs(x)
				for w in A.data.thai.kws.get(x.id, []):
					if not w in ["taunt", "reborn", "stealth", "elusive", "shield", "deathrattle", "lifesteal", "cleave", "poison", "windfury", "charge", "rush", "dodge", "parry", "deflect", "block", "thorns", "spellDmg", "spellGrow", "overheal", "titan", "pierce"]: continue
					var d: Dictionary = g.cards[x.id]; if not SB.T(d.get(w if w != "pierce" else "pierceAttack")): continue # the word is in its text, but it gives it to others
					if w in ["poison", "lifesteal", "cleave", "dodge", "parry", "deflect", "thorns", "spellDmg", "shield"]:
						if not u.looks.has(w): bad += 1; print("NOT SEEN ", x.name, " ", w)
						continue
					if w == "titan": continue
					if w == "windfury":
						if u.winds.is_empty() or not u.winds[0].visible: bad += 1; print("NOT SEEN ", x.name, " wind")
						continue
					if w in SEEN and not u.rings[w].visible or not w in SEEN and not {"titan": "colossus", "pierce": "piercing"}.get(w, w) in has: bad += 1; print("NOT SEEN ", x.name, " ", w)
		await get_tree().create_timer(0.3).timeout
		if main.arg.has("out") and (page % 5 == 0 or page == 2): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/signs%02d.jpg" % [main.arg.out, page], 0.88)
		page += 1
	print("SIGNS minions ", ids.size(), " not seen ", bad); get_tree().quit()
