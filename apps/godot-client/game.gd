extends Node
# Autoload "A": data, pictures, sounds, language and the small drawing helpers every screen uses.
var data := {}; var th := false; var say_th := false # the language of the voices, chosen apart from the words; English until the player says otherwise (the owner, 2 Jan 2027)
var speed := 1.0; var title: Font; var body: Font; var bold: Font
var _pics := {}; var _sounds := {}; var _players: Array[AudioStreamPlayer2D] = []; var _sets := {}
const INK := Color("2b1a0a"); const GOLD := Color("ffe2a0"); const DARK := Color(0.04, 0.05, 0.1)
const ELEM := {"fire": Color("ff7a2a"), "wood": Color("6fce3c"), "wind": Color("4fe0cc"), "earth": Color("c08a4e"), "lightning": Color("ffe21a"), "water": Color("4a9dff"), "holy": Color("fff0c4"), "shadow": Color("b06bff")} # in the order of the ring: each beats the next; light and shadow beat each other
const ELEM_NAME := {"fire": ["Fire", "ไฟ"], "wood": ["Wood", "ไม้"], "wind": ["Wind", "ลม"], "earth": ["Earth", "ดิน"], "lightning": ["Lightning", "สายฟ้า"], "water": ["Water", "น้ำ"], "holy": ["Holy", "แสง"], "shadow": ["Shadow", "เงา"]}

func _enter_tree() -> void:
	data = SB.ints(JSON.parse_string(FileAccess.get_file_as_string("res://data/game.json"))); SB.boot()
	title = load("res://art/bitter-card.woff"); body = load("res://art/Loma.otf"); bold = load("res://art/Loma-Bold.otf"); title.fallbacks = [bold]
	var c := ConfigFile.new()
	if c.load("user://settings.cfg") == OK: th = c.get_value("a", "th", false); say_th = c.get_value("a", "say_th", false); var was: Array = [1.0 if c.get_value("a", "tune", true) else 0.0, 1.0 if c.get_value("a", "sfx", true) else 0.0]; vol = {"Music": clampf(c.get_value("a", "vol_music", was[0]), 0.0, 1.0), "Effects": clampf(c.get_value("a", "vol_effects", was[1]), 0.0, 1.0), "Voices": clampf(c.get_value("a", "vol_voices", was[1]), 0.0, 1.0)}; last_songs = c.get_value("a", "songs", ["", ""]); learnt = c.get_value("a", "learnt", {})
	else: th = OS.get_locale_language() == "th"
	var lim := AudioEffectHardLimiter.new(); lim.ceiling_db = -1.0; AudioServer.add_bus_effect(0, lim) # many blows at once never crackle
	AudioServer.bus_count = 1 + vol.size() # never add_bus(): in the browser the engine puts a bus added at the end in front of Master, Master then sends into it, and the whole game is silent (2 Jan 2027)
	for i in vol.size(): var k: String = vol.keys()[i]; AudioServer.set_bus_name(i + 1, k); AudioServer.set_bus_send(i + 1, "Master"); loud(k, vol[k])
	for f in ResourceLoader.list_directory("res://sfx/"):
		if f.ends_with(".mp3"): _sounds[f.trim_suffix(".mp3")] = load("res://sfx/" + f) # nothing is loaded in the middle of a blow
	for k in _sounds: if k[-1].is_valid_int() and "_" in k: var b: String = k.get_slice("_", 0) if k.get_slice_count("_") == 2 else k.substr(0, k.rfind("_")); _sets[b] = _sets.get(b, []) + [k]
	for i in 26: var p := AudioStreamPlayer2D.new(); p.max_distance = 100000.0; p.panning_strength = 3.2; add_child(p); _players.append(p)
func save() -> void: var c := ConfigFile.new(); c.set_value("a", "th", th); c.set_value("a", "say_th", say_th); c.set_value("a", "vol_music", vol.Music); c.set_value("a", "vol_effects", vol.Effects); c.set_value("a", "vol_voices", vol.Voices); c.set_value("a", "songs", last_songs); c.set_value("a", "learnt", learnt); c.save("user://settings.cfg")
var learnt := {} # lessons of the training hall that were played to the end
func learn(k: String) -> void: learnt[k] = true; save()
func L(en: String, thai: String) -> String: return thai if th else en

# ---------- pictures ----------
# Every picture is a small WebP file called .pic (tools/godot-engine/build_client.py). In the app they lie inside the package, on the web next to the page.
var base := ""
func pic(k: String) -> Texture2D: return _pics.get(k, _blank())
var _blank_: Texture2D
func _blank() -> Texture2D:
	if _blank_ == null: var i := Image.create(4, 4, false, Image.FORMAT_RGBA8); i.fill(Color(0.1, 0.08, 0.12)); _blank_ = ImageTexture.create_from_image(i)
	return _blank_
func want(keys: Array, step := Callable()) -> void: # load what is missing; a few per frame, so that the screen keeps moving
	var n := 0; var todo := {}
	for k in keys:
		if k != "" and not _pics.has(k): todo[k] = true
	if OS.has_feature("web"):
		if base == "": base = str(JavaScriptBridge.eval("new URL('pics/', location.href).href"))
		var left := [todo.size()]; var queue := todo.keys()
		for w in mini(6, queue.size()): _lane(queue, left)
		while left[0] > 0:
			if step.is_valid(): step.call(1.0 - left[0] / float(todo.size()))
			await get_tree().process_frame
		return
	for k in todo:
		if k.begins_with("fx/") and OS.has_feature("threads"): _pics[k] = _blank(); _aside(k); continue # large: unpacked beside the picture, nobody waits for it
		_put(k, FileAccess.get_file_as_bytes("res://pics/%s.pic" % k)); n += 1
		if n % 3 == 0:
			if step.is_valid(): step.call(n / float(todo.size()))
			await get_tree().process_frame
func _lane(queue: Array, left: Array) -> void:
	var r := HTTPRequest.new(); add_child(r)
	while queue.size():
		var k: String = queue.pop_back()
		if r.request(base + k + ".pic") == OK:
			var a: Array = await r.request_completed
			_put(k, a[3] if a[1] == 200 else PackedByteArray())
		left[0] -= 1
	r.queue_free()
func _aside(k: String) -> void:
	var out := [null]; var t := WorkerThreadPool.add_task(func(): var i := Image.new(); out[0] = i if i.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://pics/%s.pic" % k)) == OK else null)
	while not WorkerThreadPool.is_task_completed(t): await get_tree().process_frame
	WorkerThreadPool.wait_for_task_completion(t); if out[0]: _pics[k] = ImageTexture.create_from_image(out[0])
func _put(k: String, b: PackedByteArray) -> void:
	if b.is_empty(): push_warning("no picture " + k); _pics[k] = _blank(); return
	var i := Image.new()
	_pics[k] = _blank() # also when the web did not deliver it: a missing picture is asked for once, not for ever
	if i.load_webp_from_buffer(b) == OK: i.generate_mipmaps(); _pics[k] = ImageTexture.create_from_image(i)
func day(d: Dictionary) -> float: return float(data.get("day", {}).get(art_of(d), 0.0)) # how much daylight its picture has (shaders/night.gdshaderinc)
func art_of(d: Dictionary) -> String:
	for k in [d.get("heroKey"), d.get("artKey")]:
		if k and data.arts.has(k): return data.arts[k]
		if k and data.faces.has(k): return data.faces[k]
	return data.arts["knight"]
# ---------- golden: the picture lives (shaders/golden.gdshader); its map and its weather are found by the name of the picture
const KINDS := {"dust": [0, Color(1, 0.82, 0.42)], "star": [0, Color(0.62, 0.8, 1)], "fire": [1, Color(1, 0.5, 0.16)], "ice": [2, Color(0.6, 0.86, 1)], "bolt": [3, Color(0.72, 0.7, 1)], "thunder": [3, Color(1, 0.84, 0.4)], "holy": [4, Color(1, 0.86, 0.5)], "mist": [5, Color(0.62, 0.36, 0.95)], "blood": [5, Color(1, 0.16, 0.13)], "venom": [6, Color(0.5, 0.95, 0.35)], "wind": [7, Color(0.62, 0.78, 0.3)], "petal": [7, Color(1, 0.62, 0.74)]}
func motion(k: String) -> String: return "motion/" + k.get_file()
func living(art_: String, box: Vector2, oval := false) -> ShaderMaterial: # box: the frame it is seen in
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/golden.gdshader"); var t := pic(art_); var s := t.get_size(); var q: Array = KINDS[data.kinds.get(art_.get_file(), "dust")]; var ia := s.x / s.y; var ca := box.x / box.y
	var crop := Vector2(minf(1.0, ca / ia), minf(1.0, ia / ca)) * (0.94 if oval else 1.0)
	for v in [["noise", load("res://art/noise.png")], ["art", t], ["map", pic(motion(art_))], ["crop", crop], ["whole", not oval], ["oval", oval], ["kind", q[0]], ["tint", Vector3(q[1].r, q[1].g, q[1].b)], ["seed", fmod(absf(float(art_.hash())), 1000.0) / 100.0], ["aspect", box.y / box.x], ["day", float(data.get("day", {}).get(art_, 0.0))]]: m.set_shader_parameter(v[0], v[1])
	return m
func gilt(k: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shaders/gilt.gdshader"); m.set_shader_parameter("noise", load("res://art/noise.png")); m.set_shader_parameter("seed", fmod(absf(float(k.hash())), 1000.0) / 1000.0); return m
func face(hero: String) -> String: return data.faces.get(hero, data.faces["swordsman"])
func text_of(d: Dictionary, plain := false) -> String: var t := clean(d.get("textTH", d.get("text", "")) if th else d.get("text", "")); return t if plain else signs(t)
# "Deal 2 Fire dmg" is printed as "Deal (sign of fire)2 dmg": a sign before the number means that the element counts, no sign means exactly this number. In the text the sign is one letter (U+E100 and on) until its size is known.
var _said: Array = []
func signs(t: String) -> String:
	if _said.is_empty():
		var en := "|".join(PackedStringArray(ELEM_NAME.values().map(func(v): return v[0]))); var thai_ := "|".join(PackedStringArray(ELEM_NAME.values().map(func(v): return v[1]))); _said = [RegEx.create_from_string("(?:\\[b\\])?([\\d–]+)(?:\\[/b\\])? (AoE )?(?:\\[b\\])?(%s)(?:\\[/b\\])? (AoE )?(dmg|damage)(?:\\[/b\\])?" % en), RegEx.create_from_string("ดาเมจ\\x{200b}*(หมู่)?\\x{200b}*(%s)[ \\x{200b}\\x{a0}]*(?:\\[b\\])?([\\d–]+)(?:\\[/b\\])?" % thai_)]
	var m: RegExMatch = _said[0].search(t); var ks := ELEM_NAME.keys()
	if m: return signs(t.substr(0, m.get_start()) + char(0xE100 + ks.find(ks.filter(func(k): return ELEM_NAME[k][0] == m.get_string(3))[0])) + "[b]" + m.get_string(1) + "[/b] " + m.get_string(2) + m.get_string(4) + m.get_string(5) + t.substr(m.get_end()))
	m = _said[1].search(t)
	if m: return signs(t.substr(0, m.get_start()) + "ดาเมจ" + m.get_string(1) + " " + char(0xE100 + ks.find(ks.filter(func(k): return ELEM_NAME[k][1] == m.get_string(2))[0])) + "[b]" + m.get_string(3) + "[/b]" + t.substr(m.get_end()))
	return t
func drawn(t: String, fs: int) -> String: # the letters become pictures
	for i in ELEM.size(): t = t.replace(char(0xE100 + i), "[img=%dx%d,center]res://art/el9_%s.webp[/img]" % [int(fs * 1.12), int(fs * 1.12), ELEM.keys()[i]])
	return t
func clean(t: String) -> String: return t.replace("&amp;", "&").replace("<b>", "[b]").replace("</b>", "[/b]").replace("<br>", "\n").replace("<i>", "").replace("</i>", "")

# Lines are broken by hand: the engine does not know our loan words and cuts them in half ("มิ|นเนี่ยน"). A line may end at a space or at a U+200B (tools/godot-engine/thai.mjs).
var _tags: RegEx; var _bits: RegEx; var _terms: RegEx
func pieces(t: String, f: Font) -> Array: # [[text, width at size 100, width without the space behind it] ...], null = a new line
	if _tags == null: _tags = RegEx.create_from_string("\\[[^\\]]*\\]"); _bits = RegEx.create_from_string("[^ \u200b]*[ \u200b]?"); _terms = RegEx.create_from_string("(" + "|".join(PackedStringArray(data.thai.terms)) + ")")
	if not "\u200b" in t: t = _terms.sub(t, "\u200b$1\u200b", true)
	var out := []
	for l in t.split("\n"):
		if out.size(): out.append(null)
		for m in _bits.search_all(l):
			var s := m.get_string().replace("\u200b", "").replace("\u00a0", " ")
			if s == "": continue
			var p := _tags.sub(s, "", true)
			for i in ELEM.size(): p = p.replace(char(0xE100 + i), "00")
			out.append([s, f.get_string_size(p, 0, -1, 100).x, f.get_string_size(p.strip_edges(false), 0, -1, 100).x])
	return out
func fold(l: Array, w: float, fs: int) -> PackedStringArray:
	var out := PackedStringArray([""]); var x := 0.0; var k := fs / 100.0
	for q in l:
		if q == null: out.append(""); x = 0.0; continue
		if x > 0.0 and x + q[2] * k > w: out[-1] = out[-1].strip_edges(false); out.append(""); x = 0.0
		out[-1] += q[0]; x += q[1] * k
	return out
func wrap(t: String, w: float, fs: int, f: Font = title) -> String: return "\n".join(fold(pieces(t, f), w, fs))

# ---------- sound ----------
# One place decides what is heard: the same kind of sound at most every 45 ms, a quick second one softer, no more than four at once (then the oldest gives way), and never twice at the same pitch.
const STILL := ["fanfare_win", "fanfare_rare", "harp_up", "bell_toll", "coin_ring"] # these are notes: they stay in tune
var _heard := {}
static func kin_of(n: String) -> String: return n.rstrip("0123456789").trim_suffix("_") # clash_1, clash_2 ... are one kind
# Depth (GEMINI.md 2ci). Every blow has a place: `A.at(where).sound(...)` puts it left or right, and what happens on the far side of the table is softer and has more of the room in it. The room answers by itself (TAIL): a picture of its echo lies ready for every board.
# Many takes of one thing ("pick" = pick_1 ... pick_7): never the same one twice.
var room := ""; var _here := Vector2.INF; var _last_take := {}
func at(p: Vector2) -> Node: _here = p; return self
const TAIL := {"slam": ["low", 1.00], "shock_debris": ["low", 0.80], "hit_big": ["low", 0.80], "blade_ground": ["low", 0.64], "quake": ["low", 0.48], "gate": ["low", 0.64], "thud": ["mid", 0.51], "hit_body": ["mid", 0.48], "body": ["mid", 0.48], "knock": ["mid", 0.56], "crunch": ["mid", 0.40], "clash": ["high", 0.61], "clash_heavy": ["high", 0.72], "clash_finish": ["high", 0.88], "clash_parry": ["high", 0.80],
	"metal_break": ["high", 0.56], "ward_break": ["high", 0.61], "slash_cleave": ["high", 0.48], "slash_impact": ["high", 0.48], "burst_light": ["high", 0.56], "el_big": ["low", 0.80], "fire_burst": ["low", 0.56], "crack": ["high", 0.48], "cast_out": ["mid", 0.29], "bell_toll": ["high", 0.56]}
func sound(n: String, v := 1.0, pitch := 1.0) -> void:
	var where := _here; _here = Vector2.INF
	if v <= 0.0 or not (talk if n.begins_with("vo_") else sfx): return
	if _sets.has(n) and not _sounds.has(n):
		var l: Array = _sets[n]; var q: String = l[randi() % l.size()]
		if q == _last_take.get(n, "") and l.size() > 1: q = l[(l.find(q) + 1 + randi() % (l.size() - 1)) % l.size()]
		_last_take[n] = q; n = q
	if not _sounds.has(n): _sounds[n] = load("res://sfx/%s.mp3" % n)
	var now := int(_ear); var k := kin_of(n); var gap: int = now - _heard.get(k, -9999)
	if gap < 45: return
	if gap < 170: v *= 0.68
	if k in ["ui_click", "ui_tick", "pick", "put"] and is_instance_valid(_sting) and _sting.playing: v *= 0.2 # nothing small steps on the entrance of a legend
	v *= 0.6 if n == "sub_drop" else 1.0; _heard[k] = now; var far := 0.0 if where == Vector2.INF else clampf((560.0 - where.y) / 440.0, 0.0, 1.0); _play(n, k, v * lerpf(1.0, 0.74, far), pitch * (1.0 if n in STILL or n.begins_with("own_") else randf_range(0.97, 1.03) if n.begins_with("ronin") or n.begins_with("film") else randf_range(0.94, 1.06)), where)
	var t: Array = TAIL.get(k, TAIL.get(k.trim_suffix("2").trim_suffix("3"), []))
	if t and room != "" and now - _heard.get("tail_" + t[0], -999) > 110: _heard["tail_" + t[0]] = now; _play("tail_%s_%s" % [room, t[0]], "tail", v * t[1] * lerpf(0.85, 1.25, far), randf_range(0.97, 1.03), where)
func _play(n: String, k: String, v: float, pitch: float, where: Vector2) -> void:
	if not _sounds.has(n): return
	var p: AudioStreamPlayer2D = null; var mine: Array[AudioStreamPlayer2D] = []
	for q in _players:
		if q.playing and q.get_meta("kin", "") == k: mine.append(q)
		elif not q.playing and p == null: p = q
	var old := func(a: AudioStreamPlayer2D, b: AudioStreamPlayer2D) -> bool: return a.get_playback_position() > b.get_playback_position()
	if mine.size() >= (3 if k == "tail" else 4): mine.sort_custom(old); p = mine[0]
	elif p == null: var all := _players.duplicate(); all.sort_custom(old); p = all[0]
	p.position = Vector2(800.0 if where == Vector2.INF else 800.0 + clampf((where.x - 800.0) * 1.7, -390.0, 390.0), 450.0); p.stream = _sounds[n]; p.bus = "Voices" if n.begins_with("vo_") else "Effects"; p.set_meta("kin", k); p.volume_db = linear_to_db(v) - 5.0 + 6.0; p.pitch_scale = pitch; p.play() # + 6: what lies in the middle of two loudspeakers is shared by both
# The great silence: when the picture is at its wildest everything bright goes away, only something deep is left and grows, and then comes the blow. (What people praise in the best action games: "I thought it had gone silent ... and then BOOM".)
var _hush := 0
func hollow(t: float) -> void: # t seconds before the blow
	if not sfx: return
	_dip(-34.0, 0.05, t); _heard.erase("deep"); _play("deep_%d" % (1 if t < 0.45 else 2 if t < 0.8 else 3), "deep", 1.0, 1.0, Vector2.INF)
	for p in _players: if p.playing and p.get_meta("kin", "") != "deep": create_tween().set_ignore_time_scale().tween_property(p, "volume_db", p.volume_db - 30.0, 0.07)
func _dip(db: float, down: float, hold: float, up := 0.35) -> void: # song, air and voice make room for a blow
	_hush += 1; var me := _hush; var w := create_tween().set_ignore_time_scale().set_parallel(); var full := -17.0 if part.is_empty() else -14.5
	if is_instance_valid(_band): w.tween_property(_band, "volume_db", full + db, down)
	if is_instance_valid(_air): w.tween_property(_air, "volume_db", AIR + db, down)
	await get_tree().create_timer(down + hold, true, false, true).timeout
	if me == _hush: _quieter(); (create_tween().set_ignore_time_scale().tween_property(_air, "volume_db", AIR, up) if is_instance_valid(_air) else null)
# The parts of a blow: air drawn in before it (suck), 45 ms of nothing, the crack, the body, a short deep punch, the ring that hangs on, and what trickles down afterwards.
func suck(t: float, v: float, p: Vector2) -> void: # the blow lands in t seconds
	if not sfx: return
	get_tree().create_timer(maxf(0.0, t - 0.255), true, false, true).timeout.connect(func(): at(p).sound("suck", v)); get_tree().create_timer(maxf(0.0, t - 0.06), true, false, true).timeout.connect(func(): _dip(-12.0, 0.03, 0.06))
func blow(most: int, p: Vector2, steel_ := false) -> void:
	if most >= 3: at(p).sound("crack", clampf(0.28 + most * 0.07, 0.0, 0.95)); at(p).sound("body", clampf(0.22 + most * 0.05, 0.0, 0.7))
	if most >= 4: sound("punch_1", clampf(0.35 + most * 0.07, 0.0, 1.0))
	if steel_ and most >= 3: at(p).sound("ring", clampf(0.18 + most * 0.05, 0.0, 0.6), randf_range(0.86, 1.12))
	if most >= 5: _dip(-9.0, 0.02, 0.14 + 0.012 * most) # the song steps back for the blow and comes in again behind it
	if most >= 5: for k in 2: get_tree().create_timer(0.20 + 0.16 * k, true, false, true).timeout.connect(func(): at(p + Vector2(randf_range(-320, 320), 0)).sound("surf_gravel", 0.12 + 0.013 * most, randf_range(1.2, 1.6)))
# The air of a place, and now and then something small in it, far away, somewhere else each time. [sound, loudness, pitch, how often]
const AIR := -11.0
const FAR := {"night_garden": [["far_night", 0.30, 1.0, 3], ["sea_plop", 0.10, 1.5, 2], ["far_gust", 0.22, 1.0, 1]], "ember_forge": [["far_pop", 0.34, 1.0, 5], ["clash_far", 0.13, 0.8, 2], ["ui_metal", 0.10, 0.6, 1]], "frost_lake": [["far_drip", 0.28, 1.5, 3], ["quake_far", 0.07, 1.7, 1], ["far_gust", 0.26, 1.2, 2]],
	"the_long_stair": [["far_gust", 0.34, 0.85, 3], ["bell_toll", 0.05, 0.8, 1], ["cloth", 0.14, 0.8, 1]], "candlewick_court": [["far_pop", 0.16, 1.4, 3], ["far_door", 0.14, 0.8, 1], ["bell_toll", 0.05, 1.3, 1]], "aldermere": [["far_bird", 0.24, 1.0, 4], ["sea_plop", 0.10, 1.2, 1]], "market_roof": [["far_crowd", 0.20, 1.0, 3], ["far_bird", 0.18, 1.1, 2], ["cloth", 0.20, 0.9, 2], ["far_door", 0.10, 1.1, 1]]}
var _air: AudioStreamPlayer; var _airs := 0
func air(board: String) -> void: # "" = leave the place
	_airs += 1; var me := _airs; room = board if _sounds.has("tail_%s_low" % board) else ""
	if is_instance_valid(_air): var old := _air; _air = null; var w := create_tween().set_ignore_time_scale(); w.tween_property(old, "volume_db", -60.0, 0.8); w.tween_callback(old.queue_free)
	if room == "" or not sfx: return
	await _bring("air_" + room); var st := _song("air_" + room)
	if me != _airs: return
	if st: st.loop = true; _air = AudioStreamPlayer.new(); _air.stream = st; _air.bus = "Effects"; _air.volume_db = -50.0; add_child(_air); _air.play(); create_tween().set_ignore_time_scale().tween_property(_air, "volume_db", AIR, 2.0)
	var l := []; for q in FAR[room]: for i in q[3]: l.append(q)
	while me == _airs:
		await get_tree().create_timer(randf_range(5.0, 13.0), true, false, true).timeout
		if me == _airs and sfx and not is_instance_valid(_sting): var q: Array = l.pick_random(); at(Vector2([randf_range(0, 380), randf_range(1220, 1600)].pick_random(), 120.0)).sound(q[0], minf(1.0, q[1] * 1.9), q[2])
# What a minion sounds like when it comes down and when it falls: first its weight, then what it is made of, then how rare it is. Each line: sound, volume, pitch, seconds later.
# Only what a card already says (Cost, element, tribe, blade, rarity): a new card has its sound at once. Checked by `-- --voice`.
const GROUND := {"aldermere": "tile", "the_long_stair": "rock", "candlewick_court": "wood", "ember_forge": "metal", "frost_lake": "ice", "market_roof": "tile", "night_garden": "grass"}
const STUFF := {"fire": ["el_fire", 0.36, 1.0], "water": ["el_water", 0.42, 1.0], "wind": ["el_wind", 0.3, 1.1], "holy": ["el_holy", 0.42, 1.0], "shadow": ["el_shadow", 0.38, 0.95], "earth": ["quake", 0.36, 1.1], "wood": ["crunch", 0.42, 0.85], "lightning": ["burst_light", 0.4, 1.2]}
const ENDS := {"fire": ["fire_burst", 0.5, 0.75], "water": ["ward_break", 0.5, 0.85], "wind": ["swing_air", 0.6, 0.8], "holy": ["glitter", 0.42, 0.85], "shadow": ["hush", 0.65, 0.75], "earth": ["quake", 0.5, 0.9], "wood": ["crunch", 0.7, 0.75], "lightning": ["cast_out", 0.6, 1.25]}
func landing(d: Dictionary, id: String, filmed := false) -> Array:
	var c: int = d.get("cost", 0); var l: Array = [["shock_debris", 0.7, 0.95, 0.0], ["sub_drop", 0.65, 1.0, 0.02]] if d.get("titan") else [["slam", 0.8, 1.0, 0.0], ["sub_drop", 0.42, 1.0, 0.02]] if c >= 7 else [["thud", 0.8, 1.0, 0.0], ["hit_body2", 0.3, 0.9, 0.0]] if c >= 4 else [["hit_body", 0.62, 1.0, 0.0]] if c >= 2 else [["knock", 0.62, 0.9, 0.0]]
	if room != "": l.append(["surf_" + GROUND[room], clampf(0.34 + c * 0.05, 0.0, 0.75), lerpf(1.25, 0.8, clampf(c / 9.0, 0.0, 1.0)), 0.0])
	if steel(id): l.append(["ui_metal", 0.16, 0.9, 0.26]); l.append(["cloth", 0.26, 1.0, 0.16])
	elif PEOPLE.has(id): l.append(["cloth", 0.30, 1.0, 0.15])
	if c >= 6: l.append(["surf_gravel", 0.22, 1.5, 0.30]); l.append(["surf_gravel", 0.15, 1.8, 0.47])
	if d.get("cardClass") == "glasswright": l.append(["ward_break", 0.20, 1.9, 0.08]) # glass on glass
	var s: Array = ["sheath", 0.42, 1.0] if steel(id) else STUFF.get(d.get("elem"), []); if s: l.append(s + [0.05])
	if d.get("elem") and steel(id): l.append([STUFF[d.elem][0], STUFF[d.elem][1] * 0.6, STUFF[d.elem][2], 0.09])
	var r := CardFace.rarity(d, id); if r == "legend" and not filmed and not d.get("titan"): l.append(["fanfare_rare", 0.42, 1.0, 0.12])
	elif r == "epic": l.append(["glint", 0.3, 0.9, 0.14])
	return l
func falling(d: Dictionary, id: String) -> Array:
	var c: int = d.get("cost", 0); var deep := lerpf(1.2, 0.8, clampf(c / 8.0, 0.0, 1.0)); if d.get("titan"): return [["quake_far", 0.45, 1.0, 0.0], ["shock_debris", 0.65, 0.85, 0.0]]
	var s: Array = ENDS.get(d.get("elem"), ["metal_break", 0.55, 1.0] if steel(id) else []); return [["fall_debris", 0.3 if s else 0.55, deep, 0.0]] + ([[s[0], s[1], s[2] * lerpf(1.08, 0.94, clampf(c / 8.0, 0.0, 1.0)), 0.02]] if s else [])
# Minions who are people have a voice: effort when they strike, pain when a blow hurts and they live, and their end. Who: looked up on the pictures, one by one (voice, pitch: big ones lower, goblins higher).
# No voice on purpose: children (Bellows Boy, Pocketwatch Thief, The Prodigy), ghosts, dolls, statues, skeletons, beasts, and the Nameless Ronin, who never makes a sound. Files: tools/audio/people.py.
const PEOPLE := {"sw_orc_warrior": ["sean", 0.8], "sw_frostbound_guard": ["ian", 1.0], "sw_crimson_knight": ["alex", 0.92], "sw_sir_aldous_lord_knight": ["ian", 0.9], "mg_clocktower_witch": ["karen", 0.92], "mg_ysolde_high_wizard": ["meghan", 1.0], "mg_tempest_rider": ["sean", 1.0],
	"th_corvin_master_assassin": ["alex", 1.0], "ar_haunted_archer": ["alex", 0.95], "ar_linnea_eagle_eye": ["karen", 1.0], "ac_chapel_caretaker": ["ian", 1.05], "ac_sister_clemence": ["meghan", 1.05], "ac_clemence_high_priestess": ["karen", 0.97], "tok_dawn_maiden": ["meghan", 0.97],
	"mc_bram_master_smith": ["sean", 0.9], "tk_club_goblin": ["alex", 1.35], "tk_sunfist_champion": ["sean", 1.05], "nj_shinobi": ["alex", 1.08], "nj_shadowmaster": ["alex", 0.9], "nj_cursed_ronin": ["ian", 0.92], "nj_tengu": ["ian", 0.95], "gs_dust_road_outlaw": ["sean", 0.95],
	"gs_ruin_sentinel": ["ian", 0.88], "gs_puppet_heir": ["alex", 1.03], "gs_ace_of_the_outlaws": ["sean", 1.0], "lord_captain_drownbeard": ["sean", 0.82], "lord_warchief_ugarth": ["sean", 0.76], "lord_valkyrie_of_dawn": ["karen", 1.02], "lord_blade_of_nightfall": ["alex", 0.8],
	"lord_fallen_bishop": ["ian", 0.82], "lord_doppelganger": ["alex", 0.84], "clk_sundial_vendor": ["alex", 1.08], "clk_caravan_timekeeper": ["ian", 1.05], "clk_spyglass_sentry": ["meghan", 0.98], "clk_vault_doorman": ["sean", 0.88], "clk_pendulum_wrecker": ["sean", 0.95],
	"clk_minute_hand_duelist": ["ian", 1.0], "clk_veteran_of_yesterday": ["ian", 0.95], "clk_belltower_bruiser": ["sean", 0.84], "clk_archivist_of_what_ifs": ["karen", 0.95], "clk_captain_of_the_hours": ["ian", 0.93], "clk_queen_of_the_stopped_lake": ["karen", 0.96],
	"clk_noon_blade_of_day": ["alex", 1.04], "gls_keeper_of_glass_hounds": ["alex", 0.98], "gls_needle_etcher": ["karen", 1.0], "gls_diamond_cutter": ["sean", 1.02], "gls_hushing_chime": ["ian", 0.96], "gls_master_of_measures": ["meghan", 0.94], "gls_mirror_juggler": ["sean", 1.05],
	"gls_copyist_and_reflection": ["meghan", 1.04], "gls_molten_thread": ["karen", 0.92], "gls_pane_bearer": ["alex", 1.0], "gls_workshop_medic": ["meghan", 1.0], "chf_spice_smuggler": ["alex", 1.3], "chf_pastry_moulder": ["sean", 1.0], "neu_orc_veteran": ["sean", 0.82],
	"neu_vengeful_prisoner": ["ian", 0.98], "neu_porcelain_violinist": ["meghan", 1.06], "neu_medusa": ["karen", 0.9], "neu_duchess_of_thorns": ["karen", 0.95]}
var _takes := {} # the last take of each, so that none comes twice in a row
var _spoke := -9999
# Spoken lines (data/lines.json, made by tools/audio/lines.py): a card that has them says them instead of a mere sound: when it is played, when it strikes, at its end. Thai ones in Thai if they are there, else English.
var LINES: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/lines.json")) if FileAccess.file_exists("res://data/lines.json") else {}
var _lines := {}; var _mouth: AudioStreamPlayer2D; var _told := {}; var _mouth_of := ""
func _line_of(id: String, kind: String) -> String: var l: Dictionary = LINES.get(id, {}); return l.get(kind + "_th", l.get(kind, "")) if say_th else l.get(kind, "")
func bring_lines(id: String) -> void: # on the web: fetch them while the card is still in the hand
	if not OS.has_feature("web") or not LINES.has(id): return
	for k in ["play", "attack", "death", "enter", "leave"]:
		var f := _line_of(id, k)
		if f == "" or _lines.has(f) or _coming.has(f): continue
		if base == "": base = str(JavaScriptBridge.eval("new URL('pics/', location.href).href"))
		_coming[f] = true; _fetch_line(f)
func _fetch_line(f: String) -> void:
	var r := HTTPRequest.new(); add_child(r)
	if r.request(base.replace("/pics/", "/lines/") + f + ".mp3") == OK:
		var a: Array = await r.request_completed
		if a[1] == 200 and a[3].size() > 1000: var st := AudioStreamMP3.new(); st.data = a[3]; _lines[f] = st; print("LINE here ", f)
	_coming.erase(f); r.queue_free()
# How much is said (the owner, 1 Jan 2027: "with AUTO all the sounds run into each other"; measured: 94 s of speech in 110 s). One story at a time: a legend always speaks and may cut in; anybody else only into a pause. Who is played by a bot (or by AUTO) says it three times out of five, blows and deaths are mostly silent, and at double speed only legends speak.
var bot := false; var _hushed := -99999.0
func _may(id: String, kind: String) -> bool:
	var great: bool = CardFace.rarity(data.cards.get(id, {}), id) == "legend"; var pause := _ear - _hushed
	if is_instance_valid(_mouth) and _mouth.playing: return great and kind == "play" and not _mouth.get_meta("great", false)
	if great: return kind != "attack" or pause > 2500.0
	if speed > 1.5: return false
	return pause > 600.0 and (not bot or randf() < 0.6) if kind == "play" else pause > 4500.0 if kind == "attack" else pause > 3000.0 and randf() < 0.6
func line(id: String, kind: String) -> bool: # kind: play, attack, death. True: it is being said. The music steps back a little while somebody speaks
	var where := _here; _here = Vector2.INF; var f := _line_of(id, kind)
	if f == "" or not talk or _ear - _told.get(f, -99999.0) < 45000.0 or not _may(id, kind): return false # nobody says the same thing twice in a row
	if is_instance_valid(_mouth) and _mouth.playing:
		var old := _mouth; var w0 := create_tween().set_ignore_time_scale(); w0.tween_property(old, "volume_db", -50.0, 0.12); w0.tween_callback(old.queue_free); _mouth = null
	if not _lines.has(f):
		var p := "res://lines/%s.mp3" % f
		if not ResourceLoader.exists(p): bring_lines(id); return false
		_lines[f] = load(p)
	_told[f] = _ear; var m := AudioStreamPlayer2D.new(); m.max_distance = 100000.0; m.panning_strength = 2.2; m.position = Vector2(800.0 if where == Vector2.INF else where.x, 450.0); m.stream = _lines[f]; m.bus = "Voices"; m.volume_db = -0.5 if where == Vector2.INF or where.y > 440.0 else -4.5; m.set_meta("great", CardFace.rarity(data.cards.get(id, {}), id) == "legend"); add_child(m); m.play(); _mouth = m; _mouth_of = f.get_slice(id + "_", 1).get_slice("_", 0); _spoke = Time.get_ticks_msec(); print("LINE ", f)
	_quieter(true); m.finished.connect(func(): m.queue_free(); _hushed = _ear; (_quieter(false) if _mouth == m else null)); return true
# The story, spoken (data/tale_lines.json: key -> {en, th: [file, seconds]}; order tools/audio/vo_tale.tsv, intake lines.py): the teller, Old Wick, the bosses. One after the other; whoever goes on does not listen any longer. A card that is just speaking is heard out first, and no card cuts in.
var TALE: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/tale_lines.json")) if FileAccess.file_exists("res://data/tale_lines.json") else {}
var _telling := 0
func _told_as(k: String) -> Array: var l: Dictionary = TALE.get(k, {}); return l.get("th" if say_th else "en", l.get("en", []))
func told_s(k: String) -> float: var l := _told_as(k); return float(l[1]) if talk and not l.is_empty() else 0.0 # how long it takes; 0 = nothing is said
func bring_tale(ks: Array) -> void: # on the web: fetch them before they are needed
	if not OS.has_feature("web"): return
	if base == "": base = str(JavaScriptBridge.eval("new URL('pics/', location.href).href"))
	for k in ks:
		var l := _told_as(k)
		if not l.is_empty() and not _lines.has(l[0]) and not _coming.has(l[0]): _coming[l[0]] = true; _fetch_line(l[0])
func hush(part_ := "") -> void: # the teller stops (only when he says something that begins like this)
	if part_ != "" and not (is_instance_valid(_mouth) and str(_mouth.get_meta("tale", "")).begins_with(part_)): return
	_telling += 1
	if is_instance_valid(_mouth) and _mouth.has_meta("tale"):
		var old := _mouth; _mouth = null; _hushed = _ear; var w := create_tween().set_ignore_time_scale(); w.tween_property(old, "volume_db", -50.0, 0.15); w.tween_callback(old.queue_free); _quieter(false)
func tell(ks: Array, after := 0.0) -> void:
	hush(); var me := _telling
	if not talk: return
	bring_tale(ks)
	if after > 0.0: await get_tree().create_timer(after, true, false, true).timeout
	for k in ks:
		var l := _told_as(k); var w := Time.get_ticks_msec()
		if l.is_empty(): continue
		while me == _telling and Time.get_ticks_msec() - w < 2500 and ((is_instance_valid(_mouth) and _mouth.playing) or (OS.has_feature("web") and not _lines.has(l[0]))): await get_tree().process_frame
		if me != _telling or not talk: return
		if not _lines.has(l[0]):
			if not ResourceLoader.exists("res://lines/%s.mp3" % l[0]): continue
			_lines[l[0]] = load("res://lines/%s.mp3" % l[0])
		if is_instance_valid(_mouth): _mouth.queue_free()
		var m := AudioStreamPlayer2D.new(); m.max_distance = 100000.0; m.position = Vector2(800, 450); m.stream = _lines[l[0]]; m.bus = "Voices"; m.volume_db = 0.0; m.set_meta("great", true); m.set_meta("tale", k); add_child(m); m.play(); _mouth = m; _mouth_of = "tale"; _spoke = Time.get_ticks_msec(); print("TELL ", l[0]); _quieter(true)
		while me == _telling and is_instance_valid(m) and m.playing: await get_tree().process_frame
		if me != _telling: return
		if is_instance_valid(m): m.queue_free()
		_hushed = _ear; _quieter(false); await get_tree().create_timer(0.3, true, false, true).timeout
		if me != _telling: return
var _rest := 0
func _quieter(_on := true) -> void: # the song makes room: a little for a voice, more for the music of a legend
	var said := is_instance_valid(_mouth) and _mouth.playing; var own := is_instance_valid(_sting) and _sting.playing
	if own: create_tween().set_ignore_time_scale().tween_property(_sting, "volume_db", -9.0 if said else -4.0, 0.2)
	if not is_instance_valid(_band) or not _band.playing: return
	_rest += 1; var full := -17.0 if part.is_empty() else -14.5
	if said or own: create_tween().set_ignore_time_scale().tween_property(_band, "volume_db", full - (16.0 if own else 5.0), 0.15)
	else: _settle(_rest, full)
func _settle(me: int, full: float) -> void: # the song does not jump up in every pause: it waits whether somebody speaks or strikes again, then it comes back slowly
	await get_tree().create_timer(0.9, true, false, true).timeout
	if me == _rest and is_instance_valid(_band) and _band.playing and not (is_instance_valid(_mouth) and _mouth.playing): create_tween().set_ignore_time_scale().tween_property(_band, "volume_db", full, 2.0)
var _sting: AudioStreamPlayer
func sting(id: String, kind: String, from := 0.0) -> void: # the few notes that belong to one legend (entry.gd): "enter", "leave"
	var f: String = LINES.get(id, {}).get(kind, "")
	if f == "" or not tune: return
	if not _lines.has(f):
		var p := "res://lines/%s.mp3" % f
		if not ResourceLoader.exists(p): bring_lines(id); return
		_lines[f] = load(p)
	if is_instance_valid(_sting): var old := _sting; var w := create_tween().set_ignore_time_scale(); w.tween_property(old, "volume_db", -50.0, 0.15); w.tween_callback(old.queue_free)
	var s := AudioStreamPlayer.new(); s.stream = _lines[f]; s.bus = "Music"; s.volume_db = -4.0; add_child(s); s.play(from); _sting = s; print("STING ", f); _quieter(); s.finished.connect(func(): s.queue_free(); (_quieter() if _sting == s else null))
func speak(id: String, kind: String, v := 0.5, first := false) -> void: # kind: go, ow, end. One mouth at a time; only the end may cut in
	var where := _here; _here = Vector2.INF
	if not talk: return
	if kind == "end" and at(where).line(id, "death"): return
	if kind == "go" and (first or randf() < 0.35) and at(where).line(id, "attack"): return
	if not PEOPLE.has(id) or (is_instance_valid(_mouth) and _mouth.playing): return
	var now := Time.get_ticks_msec()
	if kind != "end" and (now - _spoke < 2200 or _ear - _hushed < 900.0 or randf() > (0.6 if kind == "go" else 0.5)): return # not at every blow: that tires the ear
	_spoke = now; var q: Array = PEOPLE[id]; var k: String = "vo_%s_%s" % [q[0], kind]; var n := randi_range(1, 2); if n >= int(_takes.get(k, 3)): n += 1
	_takes[k] = n; at(where).sound(k + str(n), v, q[1])
func voices(l: Array, p := Vector2.INF) -> void:
	for q in l:
		if q[3] <= 0.0: at(p).sound(q[0], q[1], q[2])
		else: get_tree().create_timer(q[3], true, false, true).timeout.connect(func(): at(p).sound(q[0], q[1], q[2]))
# a blow stands still for a moment (real time, whatever the speed of the match): 40-60 ms
var _stop := 0
func hitch(ms: int) -> void:
	_stop += 1; var me := _stop; Engine.time_scale = 0.04; await get_tree().create_timer(ms / 1000.0, true, false, true).timeout
	if me == _stop: Engine.time_scale = speed

# Three faders, each its own bus: songs, what things sound like (with the air of a place), and everything that has a mouth. At nought nothing is even started.
var vol := {"Music": 1.0, "Effects": 1.0, "Voices": 1.0}; var tune := true; var sfx := true; var talk := true
func loud(k: String, v: float) -> void: # v: 0..1 as the hand feels it (half the way sounds half as loud)
	vol[k] = v; var b := AudioServer.get_bus_index(k); AudioServer.set_bus_mute(b, v <= 0.0); AudioServer.set_bus_volume_db(b, linear_to_db(maxf(v, 0.01)) * 1.66); var had := tune; tune = vol.Music > 0.0; sfx = vol.Effects > 0.0; talk = vol.Voices > 0.0
	if had != tune and is_inside_tree(): music(asked)
var asked := ""; var _now := ""; var _band: AudioStreamPlayer
# The songs of a match. A cut: a quiet run-up from `enter`, the great moment at `drop` (the table answers it), then round and round between `from` and `to`. `bar` = four beats, in seconds.
# Every number was measured on the song itself (tools/audio/songs.py): `drop`, `from` and `to` lie on the beat, from..to are whole bars, and the music sounds alike at both ends. The numbers that came with
# music pack 2 and 3 (30 Dec 2026) had the wrong tempo for eight of eleven songs. A new song: measure first, then a line here; packages/game-engine/test/songs.test.mjs checks the table.
signal drop
const TRACKS := {
	"hero_default": {"file": "hero", "bar": 2.0, "hero": {"enter": 2.0, "drop": 10.0, "from": 12.56, "to": 76.56}, "climax": {"enter": 72.0, "drop": 74.0, "from": 71.86, "to": 103.86}},
	"hero_iron_banner": {"file": "hero_iron_banner", "bar": 1.9682, "hero": {"enter": 9.79, "drop": 15.69, "from": 14.213, "to": 104.749}, "climax": {"enter": 103.76, "drop": 105.73, "from": 102.781, "to": 165.763}},
	"hero_horizon": {"file": "hero_horizon", "bar": 1.6, "hero": {"enter": 3.59, "drop": 9.99, "from": 61.188, "to": 137.988}, "climax": {"enter": 79.59, "drop": 81.19, "from": 61.188, "to": 137.988}},
	"hero_gambit": {"file": "hero_gambit", "bar": 1.71429, "hero": {"enter": 13.25, "drop": 20.11, "from": 56.972, "to": 91.258}, "climax": {"enter": 51.4, "drop": 53.11, "from": 56.972, "to": 91.258}},
	"hero_fallen_sun": {"file": "hero_fallen_sun", "bar": 1.71429, "hero": {"enter": 124.3, "drop": 131.16, "from": 63.022, "to": 145.308}, "climax": {"enter": 89.6, "drop": 91.31, "from": 58.308, "to": 113.165}},
	"hero_gravity": {"file": "hero_gravity", "bar": 3.2, "hero": {"enter": 5.52, "drop": 11.92, "from": 18.323, "to": 82.323}, "climax": {"enter": 47.92, "drop": 51.12, "from": 66.323, "to": 130.323}},
	"hero_sakura_steel": {"file": "hero_sakura_steel", "bar": 1.50041, "hero": {"enter": 3.73, "drop": 9.73, "from": 27.355, "to": 75.368}, "climax": {"enter": 77.99, "drop": 79.49, "from": 48.736, "to": 96.749}},
	"turn_default": {"file": "turn", "bar": 1.66667, "turn": {"enter": 47.25, "drop": 53.4, "from": 18.4, "to": 135.067}},
	"turn_steel_sky": {"file": "turn_steel_sky", "bar": 3.2, "turn": {"enter": 82.76, "drop": 89.16, "from": 39.562, "to": 109.962}},
	"turn_vow_gale": {"file": "turn_vow_gale", "bar": 1.81818, "turn": {"enter": 10.94, "drop": 18.21, "from": 43.663, "to": 105.481}},
	"turn_crimson_skies": {"file": "turn_crimson_skies", "bar": 2.0, "turn": {"enter": 64.0, "drop": 72.0, "from": 98.003, "to": 162.003}},
	"boss_giants": {"file": "boss_giants", "bar": 2.49761, "boss": {"enter": 17.51, "drop": 20.01, "from": 3.779, "to": 143.645}},
	"menu_stride_sun": {"file": "menu_stride_sun", "bar": 1.81818, "menu": {"enter": 0.0, "drop": 6.84, "from": 84.564, "to": 144.564}}}
const HERO_POOL := ["hero_default", "hero_iron_banner", "hero_horizon", "hero_fallen_sun", "hero_gravity", "hero_sakura_steel"]
const TURN_POOL := ["turn_default", "turn_steel_sky", "turn_vow_gale", "turn_crimson_skies"]
const BOSS_POOL := ["boss", "boss_giants"] # the first plays from the start, the second comes when the boss grows stronger
const CLASS_HERO_TRACK := {"clockwright": "hero_gambit", "glasswright": "hero_gambit"} # six times out of ten his own song
const CUTS := {"hero": "hero", "climax": "hero", "turn": "turn", "boss2": "boss", "menu2": "menu"} # what is asked for -> whose track
var tracks := {"hero": "hero_default", "turn": "turn_default", "boss": "boss_giants", "menu": "menu_stride_sun"}; var used := {}; var lobby := "menu" # chosen for this match; already heard in it; the song of the menu
func pick_match_tracks(me: String, boss := false) -> void: # never the song of the match before
	var own: String = CLASS_HERO_TRACK.get(me, ""); used = {}
	var of := func(l: Array, last: String) -> String: return l.filter(func(k): return k != last).pick_random()
	tracks.hero = own if own != "" and randf() < 0.6 else of.call(HERO_POOL, last_songs[0]); tracks.turn = of.call(TURN_POOL, last_songs[1]); last_songs = [tracks.hero, tracks.turn]; save()
	lobby = "menu2" if lobby == "menu" else "menu"; var need := [tracks.hero, tracks.turn, tracks.menu] + ([tracks.boss] if boss else []); print("TRACKS ", tracks.hero, " ", tracks.turn, " bar ", TRACKS[tracks.hero].bar)
	for f in _songs.keys(): if "_" in f and not f in need: _songs.erase(f)
	for f in (["boss"] if boss else ["battle"]) + need.map(func(k): return TRACKS[k].file) + ["hero", "turn", "victory", "defeat"]: await _bring(f) # in the order in which they are heard
# No song lies in the package of the web game (32 MB would keep everybody waiting): the menu fetches its own, a match its two or three while it is played. Until one of the newer songs is here the old one plays.
var fetched := OS.has_feature("web"); var _songs := {}; var _coming := {}; var last_songs := ["", ""]
func _bring(f: String) -> void:
	if _songs.has(f) or _coming.has(f) or not fetched: return
	if base == "": base = str(JavaScriptBridge.eval("new URL('pics/', location.href).href"))
	_coming[f] = true; var r := HTTPRequest.new(); add_child(r)
	if r.request(base.replace("/pics/", "/music/") + f + ".mp3") == OK:
		var a: Array = await r.request_completed
		if a[1] == 200 and a[3].size() > 100000: var st := AudioStreamMP3.new(); st.data = a[3]; _songs[f] = st; print("TRACK here ", f)
	_coming.erase(f); r.queue_free()
func _song(f: String) -> AudioStreamMP3:
	if _songs.has(f): return _songs[f]
	var p := "res://music/%s.mp3" % f; return load(p) if not fetched and ResourceLoader.exists(p) else null
func _cut(n: String) -> Dictionary: # the cut for what is asked; the same song all through a match; {} when it is not here
	var w: String = CUTS[n]; var k: String = used.get(w, tracks[w])
	if _song(TRACKS[k].file) == null: k = w + "_default"
	if not TRACKS.has(k) or _song(TRACKS[k].file) == null: return {} # on the web nothing may be here yet
	used[w] = k; var q: Dictionary = TRACKS[k][{"boss2": "boss", "menu2": "menu"}.get(n, n)].duplicate(); q["file"] = TRACKS[k].file; q["bar"] = TRACKS[k].bar; return q
func bar() -> float: return part.get("bar", 0.0) # four beats of the song that plays now; 0 when it has no cut
var part := {}; var _fell := false
var _ear := 0.0 # milliseconds as the ear hears them: real time, also while the picture stands still and while a film is written
func _process(d_: float) -> void:
	_ear += d_ / maxf(Engine.time_scale, 0.001) * 1000.0
	if part.is_empty() or not is_instance_valid(_band) or not _band.playing: return
	var t := _band.get_playback_position()
	if not _fell and t >= part.drop and t < part.drop + 1.0: _fell = true; drop.emit()
	if t >= part.to: _start(part.file, part.from + t - part.to, 0.06)
func beat() -> float: # 1 on the beat of a song of the great hour, then down to 0 until the next one; 0 when no such song plays
	if part.is_empty() or not _fell or not is_instance_valid(_band) or not _band.playing: return 0.0
	return pow(1.0 - fposmod(_band.get_playback_position() - part.drop - 0.05, part.bar * 0.25) / (part.bar * 0.25), 3.0)
func snap(n: String) -> void: # the match turns over at one blow: the old song is cut off, a breath of silence, and the new one comes in with its great moment
	asked = n; var has := tune and not held; _now = n; part = {}
	if _band and has: var old := _band; _band = null; var w := create_tween().set_ignore_time_scale(); w.tween_property(old, "volume_db", -60.0, 0.04); w.tween_callback(old.queue_free)
	sound("bell_toll", 0.5, 1.2); await get_tree().create_timer(0.38, true, false, true).timeout
	if asked != n: return
	if has and _cut(n).is_empty(): music(n); return
	if has: part = _cut(n); _fell = true; _start(part.file, part.drop - 0.03, 0.04)
	drop.emit()
func _start(file: String, at: float, fade: float, loop := false) -> void:
	var old := _band; _band = AudioStreamPlayer.new(); var st := _song(file); st.loop = loop; _band.stream = st; _band.bus = "Music"; _band.volume_db = -40.0; add_child(_band); _band.play(at); create_tween().tween_property(_band, "volume_db", -17.0 if part.is_empty() else -14.5, fade).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	if is_instance_valid(old): var w := create_tween(); w.tween_property(old, "volume_db", -50.0, maxf(fade, 0.06)); w.tween_callback(old.queue_free)
# one tune at a time, softly over from one to the next. The files lie in music/ (made with Gemini for this game).
var held := false # the opening wants silence: the song comes when the dark is cut
func music(n: String) -> void:
	asked = n; var want_ := n # also while the music is off: it can be turned on in the middle
	if held: return
	if not tune: n = ""
	if n == _now: return
	var cut := _cut(n) if CUTS.has(n) else {}
	if n == "menu2" and cut.is_empty(): n = "menu"
	if n == "boss2" and cut.is_empty(): n = "boss"
	if n == _now: return
	if not cut.is_empty():
		var same: bool = part.get("file") == cut.file and is_instance_valid(_band); var now: float = _band.get_playback_position() if same else 0.0; part = cut; _now = n; _fell = false; _start(part.file, part.enter + (fposmod(now - part.enter, part.bar) if same else 0.0), 0.35 if same else 1.4); return
	_now = n; part = {}
	if _band: var old := _band; var w := create_tween().set_ignore_time_scale(); w.tween_property(old, "volume_linear", 0.0, 0.75).set_trans(Tween.TRANS_SINE); w.tween_callback(old.queue_free); _band = null # the old one goes while the new one comes
	if n == "": return
	var st := _song(n)
	if st == null: # it is still on its way: when it comes and is still wanted, it begins
		var f: String = {"climax": "hero"}.get(n, n); _now = ""; await _bring(f)
		while _coming.has(f): await get_tree().create_timer(0.2, true, false, true).timeout
		if asked == want_ and _now == "" and _song(f): music(want_)
		return
	_band = AudioStreamPlayer.new(); st.loop = not n in ["victory", "defeat"]; _band.stream = st; _band.volume_db = -60.0; add_child(_band); _band.play(); create_tween().set_ignore_time_scale().tween_property(_band, "volume_linear", db_to_linear(-17.0), 0.75).set_trans(Tween.TRANS_SINE)
func any(l: Array, v := 1.0, pitch := 1.0) -> void: sound(l[randi() % l.size()], v, pitch)
const LIGHT := ["slash_quick", "slash_crisp", "slash_short", "slash_sharp"]; const CLASH := ["clash_1", "clash_2", "clash_3", "clash_4", "clash_5", "clash_6", "clash_heavy"]; const DUEL := ["duel_1", "duel_2", "duel_3", "duel_4"]
# does this card strike with steel? (the web game's table of what each picture holds)
func steel(id: String) -> bool: return data.melee.get(id.trim_suffix("_forged"), "") in ["cut", "thrust"]

# ---------- drawing ----------
func sprite(t: Texture2D, at: Vector2, size: Vector2, p: Node) -> Sprite2D:
	var s := Sprite2D.new(); s.texture = t; s.position = at; s.scale = size / t.get_size(); s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; p.add_child(s); return s
func label(p: Node, at: Vector2, size: int, text := "", color := Color.WHITE, width := 400.0) -> Label:
	var l := Label.new(); l.text = text; l.add_theme_font_override("font", title); l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", color); l.add_theme_color_override("font_outline_color", Color(0.045, 0.05, 0.095)); l.add_theme_constant_override("outline_size", int(size * 0.24)); l.add_theme_color_override("font_shadow_color", Color(0.02, 0.02, 0.06, 0.75)); l.add_theme_constant_override("shadow_offset_x", 0); l.add_theme_constant_override("shadow_offset_y", maxi(1, int(size * 0.07))); l.add_theme_constant_override("shadow_outline_size", int(size * 0.26)) # ink and a shadow, not a thick black line
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.size = Vector2(width, size * 1.6); l.position = at - l.size * 0.5; l.pivot_offset = l.size * 0.5; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(l); return l
func box(bg: Color, edge: Color, w := 3, r := 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = bg; s.border_color = edge; s.set_border_width_all(w); s.set_corner_radius_all(r); s.shadow_color = Color(0, 0, 0, 0.5); s.shadow_size = 7; s.set_content_margin_all(10); return s
# the plates of the night stair: dark steel and worn bronze; lit = the lamp behind it burns. Cut in nine, in three sizes, so that the corners stay corners (tools/look/gemini/bake6.py)
func wood(h: float, lit := false, tint := Color.WHITE) -> StyleBoxTexture:
	var k := "_s" if h < 72 else "_m" if h < 108 else ""; var m: float = {"_s": 21.0, "_m": 31.0, "": 50.0}[k]; var s := StyleBoxTexture.new(); s.texture = load("res://art/kit/plate%s%s.webp" % ["_on" if lit else "", k]); s.set_texture_margin_all(m); s.set_content_margin_all(8); s.modulate_color = tint; return s
func painted(k: String, m := 0.0, tint := Color.WHITE) -> StyleBoxTexture: var s := StyleBoxTexture.new(); s.texture = load("res://art/kit/%s.webp" % k); s.set_texture_margin_all(m); s.modulate_color = tint; return s
func pill() -> StyleBoxTexture: var s := StyleBoxTexture.new(); s.texture = load("res://art/kit/slot.webp"); s.texture_margin_left = 26; s.texture_margin_right = 26; s.texture_margin_top = 18; s.texture_margin_bottom = 18; return s # a small slot of dark steel
func leather() -> StyleBoxTexture: var s := StyleBoxTexture.new(); s.texture = load("res://art/kit/panel.webp"); s.set_texture_margin_all(54); return s
func fader(p: Node, name_: String, bus_: String, w: float) -> Control: # a finger anywhere on it moves it; ten steps, each with a small click
	var c := Control.new(); c.custom_minimum_size = Vector2(w, 84); c.size = c.custom_minimum_size; c.name = "fader_" + bus_; p.add_child(c); var held := [false]
	c.draw.connect(func():
		var v: float = vol[bus_]; var x0 := 20.0; var x1 := w - 20.0; var y := 60.0; var x := lerpf(x0, x1, v); c.draw_string(title, Vector2(4, 28), name_, HORIZONTAL_ALIGNMENT_LEFT, w * 0.7, 25, GOLD); c.draw_string(title, Vector2(w - 104, 28), L("off", "ปิด") if v <= 0.0 else "%d" % roundi(v * 10.0), HORIZONTAL_ALIGNMENT_RIGHT, 100, 25, Color("cfc3ad"))
		c.draw_line(Vector2(x0, y), Vector2(x1, y), Color(0.03, 0.035, 0.07), 16.0); c.draw_line(Vector2(x0, y), Vector2(x1, y), Color("33405a"), 9.0)
		if v > 0.0: c.draw_line(Vector2(x0, y), Vector2(x, y), Color("ffc45e"), 9.0)
		c.draw_circle(Vector2(x, y + 2), 20.0, Color(0, 0, 0, 0.5)); c.draw_circle(Vector2(x, y), 18.0, Color("5a4030")); c.draw_circle(Vector2(x, y), 14.5, Color("c98a52")); c.draw_circle(Vector2(x, y), 9.0, Color("fff0b8") if v > 0.0 else Color("2c3548")))
	c.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			held[0] = e.pressed
			if not e.pressed: save(); (line_of_proof() if bus_ == "Voices" else sound("coin_ring", 0.6) if bus_ == "Effects" else null)
		if held[0] and (e is InputEventMouseMotion or e is InputEventMouseButton):
			var v := roundf(clampf((e.position.x - 20.0) / (w - 40.0), 0.0, 1.0) * 10.0) / 10.0
			if v != vol[bus_]: loud(bus_, v); sound("ui_tick", 0.3, 0.8 + v * 0.5); c.queue_redraw()
		c.accept_event())
	return c
func line_of_proof() -> void: # one short human sound, so that the ear can judge
	if talk: sound("vo_%s_go1" % PEOPLE.values()[0][0], 0.7)
func button(p: Node, text: String, size: Vector2, f: Callable, font_size := 27) -> Button:
	var b := Button.new(); b.text = text; b.custom_minimum_size = size; b.size = size; b.focus_mode = Control.FOCUS_NONE; b.add_theme_font_override("font", title); b.add_theme_font_size_override("font_size", font_size)
	for c in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(c, GOLD)
	b.add_theme_color_override("font_disabled_color", Color(0.62, 0.58, 0.52)); b.add_theme_constant_override("outline_size", int(font_size * 0.22)); b.add_theme_color_override("font_outline_color", Color(0.045, 0.05, 0.095))
	for q in [["normal", false, Color.WHITE], ["hover", true, Color(0.92, 0.92, 0.92)], ["pressed", true, Color(1.15, 1.1, 1.0)], ["disabled", false, Color(0.5, 0.5, 0.55)]]: b.add_theme_stylebox_override(q[0], wood(size.y, q[1], q[2]))
	b.button_down.connect(func(): at(b.get_global_rect().get_center()).sound("ui_click", 0.38)); b.mouse_entered.connect(func(): if not b.disabled: at(b.get_global_rect().get_center()).sound("ui_tick", 0.10, 1.1)); b.pressed.connect(f); p.add_child(b); return b # a plate goes down under the finger, and comes up again
