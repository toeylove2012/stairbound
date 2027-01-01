extends Node
# -- --depth : has every blow its place, its room, its takes, and its silence? (GEMINI.md 2ci). Hears the master bus itself.
var main: Node; var bad := 0; var cap := AudioEffectCapture.new()
func _ok(v: bool, t: String) -> void: print("DEPTH ", "ok    " if v else "WRONG ", t); if not v: bad += 1
func _hear(t: float) -> Vector2: # how loud left and right, dB
	cap.clear_buffer(); await get_tree().create_timer(t, true, false, true).timeout; var b := cap.get_buffer(cap.get_frames_available()); var s := Vector2(1e-9, 1e-9)
	for v in b: s += v * v
	return Vector2(linear_to_db(sqrt(s.x / maxf(1, b.size()))), linear_to_db(sqrt(s.y / maxf(1, b.size()))))
func _ready() -> void:
	cap.buffer_length = 3.0; AudioServer.add_bus_effect(0, cap); A.sfx = true; A.tune = false; A.room = ""; await get_tree().create_timer(0.5).timeout
	A.at(Vector2(350, 460)).sound("clash_heavy"); var l := await _hear(0.4); await get_tree().create_timer(1.0).timeout; A.at(Vector2(1250, 460)).sound("clash_heavy"); var r := await _hear(0.4); await get_tree().create_timer(1.0).timeout; A.sound("clash_heavy"); var m := await _hear(0.4)
	_ok(l.x - l.y > 5.0, "left is left: %.1f / %.1f" % [l.x, l.y]); _ok(r.y - r.x > 5.0, "right is right: %.1f / %.1f" % [r.x, r.y]); _ok(absf(m.x - m.y) < 0.5, "the middle is the middle: %.1f / %.1f" % [m.x, m.y])
	await get_tree().create_timer(1.5).timeout; A.at(Vector2(800, 60)).sound("slam"); var f := await _hear(0.4); await get_tree().create_timer(1.5).timeout; A.at(Vector2(800, 700)).sound("slam"); var n := await _hear(0.4); _ok(n.x - f.x > 1.0, "far is softer than near: %.1f / %.1f" % [f.x, n.x])
	await get_tree().create_timer(1.5).timeout; A.sound("slam"); await get_tree().create_timer(1.25).timeout; var dry := await _hear(0.5); await get_tree().create_timer(1.0).timeout
	for b in Match.SLOTS:
		A.room = b; _ok(["low", "mid", "high"].all(func(k): return A._sounds.has("tail_%s_%s" % [b, k])) and A._sounds.has("surf_%s_1" % A.GROUND[b]) and A.FAR.has(b) and A._song("air_" + b) != null, "%s has an echo, a ground, an air and small things in it" % b)
		for q in A.FAR[b]: _ok(A._sounds.has(q[0]) or A._sets.has(q[0]), "%s: %s" % [b, q[0]])
	A.room = "the_long_stair"; A.sound("slam"); await get_tree().create_timer(1.25).timeout; var wet := await _hear(0.5); _ok(wet.x - dry.x > 6.0, "the stair answers a blow: %.1f without, %.1f with" % [dry.x, wet.x])
	var seen := []; var twice := 0
	for i in 20: A.sound("pick", 0.2); seen.append(A._last_take.pick); await get_tree().create_timer(0.06, true, false, true).timeout
	for i in range(1, 20): if seen[i] == seen[i - 1]: twice += 1
	_ok(twice == 0 and seen.reduce(func(a, x): a[x] = 1; return a, {}).size() >= 4, "never the same take twice in a row")
	A.tune = true; A.music("battle"); await get_tree().create_timer(3.0).timeout; var song := await _hear(0.4); A.hollow(0.6); await get_tree().create_timer(0.1).timeout; var hush := A._band.volume_db; await get_tree().create_timer(4.5).timeout; _ok(hush < -35.0 and A._band.volume_db > -18.5, "the song goes away before the great blow (%.0f dB) and comes back (%.0f dB)" % [hush, A._band.volume_db]); _ok(song.x > -60.0, "the song is heard")
	print("DEPTH end, bad ", bad); get_tree().quit()
