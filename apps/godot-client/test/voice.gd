extends Node
# -- --voice [--out=/dir] : every minion has a sound of its weight and kind when it lands and when it falls; files exist, volumes stay in bounds. --out writes voices.json (tools/audio/voices.py mixes a sample to listen to)
var main: Node
func _ready() -> void:
	var bad := 0; var lands := {}; var falls := {}; var all := {}
	for id in A.data.cards:
		var d: Dictionary = A.data.cards[id]
		if d.type != "minion": continue
		var a: Array = A.landing(d, id); var b: Array = A.falling(d, id); all[id] = {"name": d.name, "land": a, "fall": b}; lands[str(a.map(func(q): return q[0]))] = true; falls[str(b.map(func(q): return q[0]))] = true
		for q in a + b:
			if not ResourceLoader.exists("res://sfx/%s.mp3" % q[0]) or q[1] <= 0.0 or q[1] > 0.85 or q[2] < 0.6 or q[2] > 1.5: bad += 1; print("VOICE wrong: ", id, " ", q)
		if a.size() > 5 or b.size() > 2: bad += 1; print("VOICE too many: ", id)
	for id in A.PEOPLE: # the people: a real minion, and every take is there
		if not A.data.cards.has(id) or A.data.cards[id].type != "minion": bad += 1; print("VOICE nobody: ", id)
		for k in ["go", "ow", "end"]:
			for i in 3:
				if not ResourceLoader.exists("res://sfx/vo_%s_%s%d.mp3" % [A.PEOPLE[id][0], k, i + 1]): bad += 1; print("VOICE no take: ", A.PEOPLE[id][0], k, i + 1)
	A.LINES = {} # the short voices are for who has no line
	A.sfx = true; var was := ""; var far := true
	for i in 30: A._takes.clear() if i == 0 else null; A.speak("sw_orc_warrior", "end", 0.01); var now_ := str(A._takes.get("vo_sean_end")); far = far and now_ != was; was = now_
	if not far: bad += 1; print("VOICE the same take twice in a row")
	print("VOICE people ", A.PEOPLE.size()); A._heard.clear(); Engine.time_scale = 0.04; A.voices([["thud", 0.1, 1.0, 0.0], ["glint", 0.1, 1.0, 0.1]]); await get_tree().create_timer(0.4, true, false, true).timeout; Engine.time_scale = 1.0 # slow motion must not pull the layers of one sound apart
	if not A._heard.has("glint"): bad += 1; print("VOICE late in slow motion")
	if main.arg.has("out"): FileAccess.open(main.arg.out + "/voices.json", FileAccess.WRITE).store_string(JSON.stringify(all))
	print("VOICE minions %d landings %d falls %d bad %d" % [all.size(), lands.size(), falls.size(), bad + (1 if lands.size() < 20 else 0)]); get_tree().quit()
