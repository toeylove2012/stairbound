extends SceneTree
# Plays the matches of trace.mjs with the GDScript rules and compares every state.
#   godot --headless --path <project with sb.gd> -s play.gd -- <trace.json> [only this game]
const SKIP := ["cards", "heroes", "quests", "lodestar", "otherSpells", "src"]
func canon(v, top := false) -> String:
	match typeof(v):
		TYPE_NIL: return "~"
		TYPE_INT: return str(v)
		TYPE_FLOAT: return str(int(v)) if v == floor(v) else "%.6f" % v
		TYPE_BOOL: return "T" if v else "F"
		TYPE_STRING: return "\"" + v + "\""
		TYPE_CALLABLE: return "R" + str(v.call(true))
		TYPE_ARRAY: return "[" + ",".join(PackedStringArray(v.map(func(x): return canon(x)))) + "]"
	var ks: Array = v.keys().filter(func(k): return v[k] != null and not (top and SKIP.has(k)))
	ks.sort()
	return "{" + ",".join(PackedStringArray(ks.map(func(k): return str(k) + ":" + canon(v[k])))) + "}"
func act(g, a):
	var s = g.active
	match a[0]:
		"mull": return SB.mulligan(g, a[1], a[2])
		"play": return SB.playCard(g, s, a[1], a[2])
		"power": return SB.usePower(g, s, a[1])
		"loc": return SB.activateLocation(g, s, a[1], a[2])
		"attack": return SB.attack(g, s, a[1], a[2])
		"titan": return SB.useTitan(g, s, a[1], a[2])
		"forge": return SB.forgeCard(g, s, a[1])
		"refine": return SB.doRefine(g, s, a[1], false)
		"choose": return SB.resolvePending(g, a[1])
		"end": return SB.endTurn(g)
		"ai": return SB.aiStep(g, s)
		"smart": return SB.smartTurn(g, s)
func _init():
	var arg := OS.get_cmdline_user_args()
	var d = SB.ints(JSON.parse_string(FileAccess.get_file_as_string(arg[0])))
	SB.boot()
	var good := 0; var steps := 0; var t0 := Time.get_ticks_msec(); var slow := 0
	for i in d.games.size():
		if arg.size() > 1 and int(arg[1]) != i: continue
		var o = d.games[i].o; var opt = {"cards": d.cards, "heroes": d.heroes, "quests": d.quests, "lodestar": d.lodestar}; opt.merge(o)
		var g = SB.createGame(opt)
		if o.get("ai0"): g["ai0"] = true
		var ok := true
		for k in d.games[i].steps.size():
			var st = d.games[i].steps[k]
			g["events"] = []
			if arg.size() > 2: print(k, " ", st[0], " ", Time.get_ticks_msec() - t0)
			var t := Time.get_ticks_usec(); act(g, st[0]); t = Time.get_ticks_usec() - t
			if t > slow: slow = t
			steps += 1
			var c := canon(g, true)
			if c.md5_text().substr(0, 12) != st[1]:
				print("DIFF game ", i, " step ", k, " ", st[0]); FileAccess.open("/tmp/eg/gd.txt", FileAccess.WRITE).store_string(c); ok = false; break
		if ok: good += 1
	print("same: ", good, " games, ", steps, " steps, ", Time.get_ticks_msec() - t0, " ms, slowest action ", slow / 1000, " ms")
	quit()
