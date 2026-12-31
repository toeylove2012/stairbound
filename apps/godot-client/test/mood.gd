extends Node
# -- --mood --out=/dir : the hero's song: does it start where it should, turn round at its end, and go over to the climax on the beat; and how the table looks then
var main: Node; var fell := 0
func _ready() -> void:
	var bad := 0; var n := 0
	for k in (A.TRACKS if not OS.has_feature("web") else {}):
		var q: Dictionary = A.TRACKS[k]; var p := "res://music/%s.mp3" % q.file
		if not ResourceLoader.exists(p): bad += 1; print("TABLE no file ", p); continue
		var long_: float = load(p).get_length()
		for c in q:
			if not q[c] is Dictionary: continue
			var u: Dictionary = q[c]; var bars: float = (u.to - u.from) / q.bar; n += 1
			if not (0.0 <= u.enter and u.enter <= u.drop and u.from < u.to and u.drop < u.to and u.to <= long_ and absf(bars - roundf(bars)) < 0.03): bad += 1; print("TABLE wrong ", k, " ", c, " bars ", snappedf(bars, 0.01))
	var last := ""; var heard := {}
	for i in (60 if not OS.has_feature("web") else 0):
		A.pick_match_tracks("clockwright" if i > 40 else "archer"); heard[A.tracks.hero] = heard.get(A.tracks.hero, 0) + 1
		if i <= 40 and A.tracks.hero == last: bad += 1; print("TABLE twice in a row ", last)
		last = A.tracks.hero
	print("TABLE cuts ", n, " bad ", bad, " heard ", heard)
	A.tune = true; main.table = "mg_fire_ball"; main._go(); A.drop.connect(func(): fell += 1)
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	A.tracks = {"hero": main.arg.get("hero_song", "hero_default"), "turn": main.arg.get("turn_song", "turn_default"), "boss": "boss_giants", "menu": "menu_stride_sun"}; A.used = {}
	var m: Match = main.m; await m.ready_now;
	for k in A.tracks.values(): await A._bring(A.TRACKS[k].file)
	await get_tree().create_timer(0.5).timeout; m.practice = false; m.g["turn"] = 7
	m.g.players[1].board.clear(); m.sync(); m.lowest = 0.0; m.g.players[0].hp = 30; m.g.players[1].hp = 12; m._feel(); var a := m.mood
	await get_tree().create_timer(2.5).timeout; await _shot("glow"); print("SONG 1 ", a, " at ", snappedf(A._band.get_playback_position(), 0.1), " of ", A._band.stream.resource_path.get_file())
	var p0 := A._band.get_playback_position(); var t0 := Time.get_ticks_msec(); await get_tree().create_timer(2.0, true, false, true).timeout; print("SONG clock runs ", snappedf((A._band.get_playback_position() - p0) / ((Time.get_ticks_msec() - t0) / 1000.0), 0.01), " times real time")
	A._band.play(A.part.drop - 0.5); await get_tree().create_timer(1.8).timeout; await _shot("drop"); print("SONG 2 drops ", fell)
	A._band.play(A.part.to - 0.45); await get_tree().create_timer(0.9).timeout; print("SONG 3 round at ", snappedf(A._band.get_playback_position(), 0.1), " (", snappedf(A.part.from + 0.45, 0.1), "), bar ", A.bar())
	var was := A._band.get_playback_position(); m.g.players[1].hp = 2; m._feel(); await get_tree().process_frame; var now := A._band.get_playback_position(); print("SONG 4 ", m.mood, " beat off by ", snappedf(absf(fposmod(now - was + A.bar() * 0.125, A.bar() * 0.25) - A.bar() * 0.125), 0.01), " of a beat of ", snappedf(A.bar() * 0.25, 0.01))
	m.g.players[0].board.clear(); m.g.players[0].hand.clear(); m.g.players[0].hp = 9; m.g.players[1].hp = 30; m._feel(); print("SONG 5 ", m.mood if m.mood != "" else "battle", " ", A._now); await get_tree().create_timer(1.0).timeout
	for i in 5: m.g.players[0].board.append(SB.makeMinion(m.g, "sw_crimson_knight", 0))
	m.turn_lead = -12.0; m.g["active"] = 0; var had := fell; m._feel(); var hush := A._band == null; await get_tree().create_timer(0.12, true, false, true).timeout; await _shot("flash"); await get_tree().create_timer(1.1, true, false, true).timeout; await _shot("snap")
	print("SONG 6 after the turn ", m.mood, ", silence ", hush, ", song back at ", snappedf(A._band.get_playback_position(), 0.1), " (", snappedf(A.part.drop + 0.8, 0.1), "), drops ", fell - had, ", far ahead ", m.might)
	# the lock: true only when the blows on the table really end it
	var g: Dictionary = m.g; bad = 0; g.players[0].weapon = null; g.players[1].armor = 0; g["pending"] = null
	for q in [[12, [], true], [13, [], false], [12, ["sw_iron_wall"], false], [3, [], true]]:
		g.players[0].board = [SB.makeMinion(g, "sw_crimson_knight", 0), SB.makeMinion(g, "sw_crimson_knight", 0)]
		for x in g.players[0].board: x.atk = 6; x.hp = 6; x.sick = false; x.attacks = 1
		g.players[1].board = []; g.players[1].hp = q[0]
		if q[1]: var t: Dictionary = SB.makeMinion(g, "sw_orc_warrior", 1); t.taunt = true; t.hp = 9; g.players[1].board = [t]
		m.sync(); var t1 := Time.get_ticks_usec(); var is_: bool = m.can_end(); var ms := (Time.get_ticks_usec() - t1) / 1000.0; m._aim_lock()
		if is_ != q[2] or m.locked != q[2]: bad += 1; print("LOCK wrong at ", q)
		print("LOCK ", q[0], " ", is_, " ", snappedf(ms, 0.1), " ms")
		if q[2]: await get_tree().create_timer(0.7).timeout; await _shot("lock")
	for q in ["boss2", "menu2", "boss", "menu"]: A.music(q); await get_tree().create_timer(0.3).timeout; print("SONG ", q, " plays ", A._now, " ", A.part.get("file", "whole"), " from ", snappedf(A._band.get_playback_position(), 0.1))
	print("LOCK bad ", bad); get_tree().quit()
func _shot(k: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/mood_%s.jpg" % [main.arg.get("out", "."), k], 0.9)
