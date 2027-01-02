extends "res://test/gate.gd"
# -- --keep [--th] --out=/dir : a match that is cut off goes on where it was (in my turn, in the enemy's turn, before a choice), ends, and leaves nothing behind; the back button; the three faders
func _rest(t := 40.0) -> bool: # until it is my move
	var n := 0.0
	while (main.m == null or not main.m.is_inside_tree() or main.ui != null or main.m.busy) and n < t and not main.over: await _w(0.1); n += 0.1
	return n < t
func _cut() -> Dictionary: # the app is killed: nothing says goodbye
	var d: Dictionary = Save.kept_match(); main.m.queue_free(); main.m = null; A.air(""); await get_tree().process_frame; await get_tree().process_frame; return d
func _text(g: Dictionary) -> String:
	var d: Dictionary = SB.saveGame(g).duplicate(true); d.erase("log"); d.erase("logSeq")
	return JSON.stringify(SB.ints(JSON.parse_string(JSON.stringify(d))), "", true)
func _begin(a: String, b: String) -> void:
	main.me = a; main.foe = b; main.purpose = ""; main.mine = []; main._go(); var n := 0
	while (main.m == null or main.m.modal == null) and n < 400: n += 1; await _w(0.05)
	main.m._close(); main.m.hand_l.visible = true; SB.mulligan(main.m.g, 0, []); SB.mulligan(main.m.g, 1, []); main.m.g["events"] = [{"type": "turn", "side": main.m.g.active}]; main.m.after(); _ok(await _rest(), "the match does not begin")
func _ready() -> void:
	A.th = main.arg.has("th"); A.loud("Music", 0.0); Engine.time_scale = 3.0; A.speed = 3.0; Save.drop_match(); var keep := Save.s.duplicate(true)
	# my turn
	await _begin("magician", "boss_osiris"); var m: Match = main.m; var i := 0
	while i < 3: m._end_turn(); await _w(0.3); _ok(await _rest(), "the turn does not come back"); i += 1
	var was := _text(m.g); var t0 := Time.get_ticks_usec(); m.keep(); print("KEEP writes in ", (Time.get_ticks_usec() - t0) / 1000.0, " ms, ", FileAccess.get_file_as_string(Save.MATCH).length() / 1024, " KB"); var d := await _cut(); _ok(not d.is_empty(), "nothing was kept")
	await main.waiting(d); await _w(1.0); await _shot("keep_wait"); await _tap(Vector2(990, 726)); _ok(await _rest(), "it does not go on"); m = main.m; _ok(_text(m.g) == was, "the match is another one now"); await _w(1.0); await _shot("keep_on")
	# the enemy's turn, twice from the same file: the same game comes out
	SB.endTurn(m.g); m.keep(); d = await _cut(); var out := []
	for k in 2: main._resume(d.duplicate(true)); await _w(1.0); _ok(await _rest(), "the enemy does not go on"); out.append(_text(main.m.g)); await _cut()
	_ok(out[0] == out[1], "two different matches out of one file")
	# a choice that is open
	await _begin("swordsman", "archer"); m = main.m; m.g["pending"] = {"type": "discover", "side": 0, "choices": ["sw_orc_warrior", "neu_ghoul", "mg_fire_ball"]}; m.keep(); d = await _cut(); main._resume(d); var n := 0
	while (main.m == null or main.m.modal == null) and n < 400: n += 1; await _w(0.05)
	_ok(main.m.modal != null, "the open choice is gone")
	# back: whatever is on top goes first, and the match stays
	main.m._close(); main.m.g["pending"] = null; main.m.busy = false; main.m.sync(); m = main.m; main.back(); _ok(m.hud.drawer != null, "back does not open the menu"); await _w(1.0); await _shot("keep_menu"); main.back(); _ok(m.hud.drawer == null and main.m == m, "back does not shut the menu"); m.open_ = true; main.back(); _ok(not m.open_, "back does not fold the hand")
	# to the end, and nothing is left
	m.g.players[1].hp = 1; m.g.players[1].armor = 0; m.g.players[1].hp = 0; m.g["over"] = true; m.g["winner"] = 0; m.keep(); _ok(Save.kept_match().is_empty(), "a match that is over is still kept")
	await _begin("archer", "thief"); _ok(not Save.kept_match().is_empty(), "the next match is not kept"); main._leave(); await _w(1.0); _ok(Save.kept_match().is_empty(), "who walks out comes back to it")
	# a broken or an old file never stands in the way
	Save.keep_match({"v": 1, "me": "archer", "foe": "thief", "board": "aldermere", "g": {"players": []}}); await main._resume(Save.kept_match()); await _w(0.5); _ok(Save.kept_match().is_empty() and main.pages.home, "a broken match locks the door")
	# pages
	await main.pages.library(); await _w(0.5); main.back(); await _w(1.0); _ok(main.pages.home, "back does not lead home"); main._wheel(); await _w(0.6); await _shot("keep_wheel"); main.back(); await _w(0.2); _ok(main.pages.home and main.pages.box.get_node_or_null("drawer") == null, "back does not shut the drawer")
	# faders: each its own bus, and nought is silence
	for k in ["Music", "Effects", "Voices"]:
		A.loud(k, 0.5); var b := AudioServer.get_bus_index(k); _ok(b > 0 and AudioServer.get_bus_volume_db(b) < -8.0 and not AudioServer.is_bus_mute(b), "fader " + k); A.loud(k, 0.0); _ok(AudioServer.is_bus_mute(b), "nought is not silent " + k); A.loud(k, 1.0); _ok(absf(AudioServer.get_bus_volume_db(b)) < 0.01, "full is not full " + k)
	A.sound("coin_ring", 0.5); _ok(A._players.any(func(p): return p.playing and p.bus == "Effects"), "effects do not go to their bus"); A.line_of_proof(); await _w(0.05); _ok(A._players.any(func(p): return p.playing and p.bus == "Voices"), "voices do not go to their bus")
	Save.s = keep; Save.write(); Save.drop_match(); print("KEEP bad ", bad); get_tree().quit()
