extends Node
# -- --mood --out=/dir : the hero's song: does it start where it should, turn round at its end, and go over to the climax on the beat; and how the table looks then
var main: Node; var fell := 0
func _ready() -> void:
	A.tune = true; main.table = "mg_fire_ball"; main._go(); A.drop.connect(func(): fell += 1)
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; await get_tree().create_timer(0.5).timeout; m.practice = false; m.g["turn"] = 7
	m.g.players[1].board.clear(); m.sync(); m.lowest = 0.0; m.g.players[0].hp = 30; m.g.players[1].hp = 12; m._feel(); var a := m.mood
	await get_tree().create_timer(2.5).timeout; await _shot("glow"); print("SONG 1 ", a, " at ", snappedf(A._band.get_playback_position(), 0.1), " of ", A._band.stream.resource_path.get_file())
	var p0 := A._band.get_playback_position(); var t0 := Time.get_ticks_msec(); await get_tree().create_timer(2.0, true, false, true).timeout; print("SONG clock runs ", snappedf((A._band.get_playback_position() - p0) / ((Time.get_ticks_msec() - t0) / 1000.0), 0.01), " times real time")
	A._band.play(9.5); await get_tree().create_timer(1.8).timeout; await _shot("drop"); print("SONG 2 drops ", fell)
	A._band.play(76.1); await get_tree().create_timer(0.9).timeout; print("SONG 3 round at ", snappedf(A._band.get_playback_position(), 0.1), " (13.1)")
	var was := A._band.get_playback_position(); m.g.players[1].hp = 2; m._feel(); await get_tree().process_frame; var now := A._band.get_playback_position(); print("SONG 4 ", m.mood, " beat off by ", snappedf(absf(fposmod(now - was + 1.0, 2.0) - 1.0), 0.01))
	m.g.players[0].board.clear(); m.g.players[0].hand.clear(); m.g.players[0].hp = 9; m.g.players[1].hp = 30; m._feel(); print("SONG 5 ", m.mood if m.mood != "" else "battle", " ", A._now); await get_tree().create_timer(1.0).timeout
	for i in 5: m.g.players[0].board.append(SB.makeMinion(m.g, "sw_crimson_knight", 0))
	m.turn_lead = -12.0; m.g["active"] = 0; var had := fell; m._feel(); var hush := A._band == null; await get_tree().create_timer(0.12, true, false, true).timeout; await _shot("flash"); await get_tree().create_timer(1.1, true, false, true).timeout; await _shot("snap")
	print("SONG 6 after the turn ", m.mood, ", silence ", hush, ", song back at ", snappedf(A._band.get_playback_position(), 0.1), " (54), drops ", fell - had, ", far ahead ", m.might)
	# the lock: true only when the blows on the table really end it
	var g: Dictionary = m.g; var bad := 0; g.players[0].weapon = null; g.players[1].armor = 0; g["pending"] = null
	for q in [[12, [], true], [13, [], false], [12, ["sw_iron_wall"], false], [3, [], true]]:
		g.players[0].board = [SB.makeMinion(g, "sw_crimson_knight", 0), SB.makeMinion(g, "sw_crimson_knight", 0)]
		for x in g.players[0].board: x.atk = 6; x.hp = 6; x.sick = false; x.attacks = 1
		g.players[1].board = []; g.players[1].hp = q[0]
		if q[1]: var t: Dictionary = SB.makeMinion(g, "sw_orc_warrior", 1); t.taunt = true; t.hp = 9; g.players[1].board = [t]
		m.sync(); var t1 := Time.get_ticks_usec(); var is_: bool = m.can_end(); var ms := (Time.get_ticks_usec() - t1) / 1000.0; m._aim_lock()
		if is_ != q[2] or m.locked != q[2]: bad += 1; print("LOCK wrong at ", q)
		print("LOCK ", q[0], " ", is_, " ", snappedf(ms, 0.1), " ms")
		if q[2]: await get_tree().create_timer(0.7).timeout; await _shot("lock")
	print("LOCK bad ", bad); get_tree().quit()
func _shot(k: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/mood_%s.jpg" % [main.arg.get("out", "."), k], 0.9)
