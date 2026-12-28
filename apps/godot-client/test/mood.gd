extends Node
# -- --mood --out=/dir : the hero's song: does it start where it should, turn round at its end, and go over to the climax on the beat; and how the table looks then
var main: Node; var fell := 0
func _ready() -> void:
	A.tune = true; main.table = "mg_fire_ball"; main._go(); A.drop.connect(func(): fell += 1)
	while main.m == null or main.m.stage == null: await get_tree().process_frame
	var m: Match = main.m; await m.ready_now; await get_tree().create_timer(0.5).timeout; m.practice = false; m.g["turn"] = 7
	m.g.players[1].board.clear(); m.sync(); m.lowest = 0.0; m.g.players[0].hp = 30; m.g.players[1].hp = 12; m._feel(); var a := m.mood
	await get_tree().create_timer(2.5).timeout; await _shot("glow"); print("SONG 1 ", a, " at ", snappedf(A._band.get_playback_position(), 0.1), " of ", A._band.stream.resource_path.get_file())
	A._band.seek(9.7); await get_tree().create_timer(0.55).timeout; await _shot("drop"); print("SONG 2 drops ", fell)
	A._band.seek(76.3); await get_tree().create_timer(0.6).timeout; print("SONG 3 round at ", snappedf(A._band.get_playback_position(), 0.1), " (12.9)")
	var was := A._band.get_playback_position(); m.g.players[1].hp = 2; m._feel(); await get_tree().process_frame; var now := A._band.get_playback_position(); print("SONG 4 ", m.mood, " beat off by ", snappedf(absf(fposmod(now - was + 1.0, 2.0) - 1.0), 0.01))
	m.g.players[0].board.clear(); m.g.players[0].hand.clear(); m.g.players[0].hp = 9; m.g.players[1].hp = 30; m._feel(); print("SONG 5 ", m.mood if m.mood != "" else "battle", " ", A._now); await get_tree().create_timer(1.0).timeout
	for i in 5: m.g.players[0].board.append(SB.makeMinion(m.g, "sw_crimson_knight", 0))
	m._feel(); print("SONG 6 after the turn ", m.mood); get_tree().quit()
func _shot(k: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/mood_%s.jpg" % [main.arg.get("out", "."), k], 0.9)
