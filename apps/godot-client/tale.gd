class_name Tale
extends RefCounted
# The first chapter, "The night the lantern went out": a new player learns the game while the story begins. Five small tables (tools/godot-engine/tale.json) played by the lesson engine, with Old Wick beside them; then three lanterns, which is the choice of the first Hero.
# Save.s.tale: how many scenes are done. Who leaves in the middle comes back to the next scene.
const N := 5
static func at() -> int: return clampi(int(Save.s.get("tale", 0)), 0, N)
static func passed(k: String) -> void: Save.s["tale"] = maxi(at(), _i(k) + 1); Save.write()
static func _i(k: String) -> int: return A.data.tale.scenes.map(func(x): return x.k).find(k)
static func onward(_k: String) -> String: return A.L("Climb on", "เดินต่อ")
static func wick(z: float) -> Control: # his face, in a small frame
	var f := Panel.new(); f.custom_minimum_size = Vector2(z, z); f.mouse_filter = Control.MOUSE_FILTER_IGNORE; f.add_theme_stylebox_override("panel", A.box(Color("172030"), Color("c98a52"), 3, 14)); var a := AtlasTexture.new(); a.atlas = A.pic("tale/wick"); var w := a.atlas.get_size().x; a.region = Rect2(w * 0.24, w * 0.09, w * 0.56, w * 0.56)
	var t := TextureRect.new(); t.texture = a; t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.position = Vector2(4, 4); t.size = Vector2(z - 8, z - 8); t.mouse_filter = Control.MOUSE_FILTER_IGNORE; t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; f.add_child(t); return f
static func open(P: Pages) -> void:
	if at() == 0: intro(P)
	elif at() < N: P.main.lesson(A.data.tale.scenes[at()].k)
	else: Road.welcome(P)
static func leave(P: Pages, k: String, where: String) -> void:
	A.hush("tale")
	var i := _i(k)
	if where == "again": P.main.lesson(k)
	elif where == "hall": _out(P)
	elif i + 1 < N: P.main.lesson(A.data.tale.scenes[i + 1].k)
	else: last(P)
static func _new() -> bool: return Save.beginner() and not Save.s.road.asked
static func _out(P: Pages) -> void:
	A.hush("tale")
	if _new(): Road.welcome(P)
	else: P.hall()
# three sentences in the dark, one after the other; a tap brings the rest at once
static func intro(P: Pages) -> void:
	A.bring_tale(["tale_intro1", "tale_intro2", "tale_intro3", "tale_1_say", "tale_1_step1", "tale_1_step2"]); var hurry := [false]; var said := 0.0
	await P.want(["ui/scene_stair", "tale/you", "tale/wick"]); var b := P.room("ui/scene_stair", 0.30); var pic := P.picture("tale/you", Rect2(150, 190, 520, 520)); _soft(pic); var ls: Array = []; var w := b.create_tween()
	pic.modulate = Color(1, 1, 1, 0); w.tween_property(pic, "modulate:a", 1.0, 0.9)
	for i in 3: # two quiet sentences, a breath, and the one that counts
		var t := P.lines(Rect2(740, [226, 318, 470][i], 800, 90), [32, 32, 46][i], A.L(A.data.tale.intro[i][0], A.data.tale.intro[i][1]), Color("ffd98a") if i == 2 else Color("e9dcc4")); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; t.modulate.a = 0.0; ls.append(t); w.tween_interval(maxf([0.15, 1.1, 1.7][i], said - 0.7 + [0.15, 0.35, 0.8][i])); said = A.told_s("tale_intro%d" % (i + 1)); w.tween_callback(func(): if not hurry[0]: A.tell(["tale_intro%d" % (i + 1)])); w.tween_property(t, "modulate:a", 1.0, 0.7)
		if i < 2: t.add_theme_font_override("font", A.body); t.text = A.wrap(A.L(A.data.tale.intro[i][0], A.data.tale.intro[i][1]), 794, 32, A.body)
	var go := P.lead(P.btn(Rect2(740, 620, 440, 96), A.L("Open your eyes", "ลืมตา"), func(): P.main.lesson(A.data.tale.scenes[0].k), 34)); var skip := P.touch(Rect2(1230, 620, 260, 96), func(): _out(P)); A.label(skip, Vector2(130, 48), 25, A.L("Skip the story", "ข้ามเรื่อง"), Color("b9ab92"), 260)
	for q in [go, skip]: q.modulate.a = 0.0; q.disabled = true
	w.tween_interval(maxf(0.0, said - 0.9)); w.tween_callback(func(): go.disabled = false; skip.disabled = false); w.tween_property(go, "modulate:a", 1.0, 0.35); w.parallel().tween_property(skip, "modulate:a", 1.0, 0.35)
	var quick := P.touch(Rect2(-400, -200, 2400, 830), func(): if w.is_valid() and w.is_running(): hurry[0] = true; A.hush("tale"); w.custom_step(60.0)); b.move_child(quick, 0)
static func last(P: Pages) -> void:
	await P.want(["ui/scene_stair", "tale/three", "tale/wick"]); P.room("ui/scene_stair", 0.34); _soft(P.picture("tale/three", Rect2(130, 140, 620, 620))); var f := wick(150.0); f.position = Vector2(830, 190); P.box.add_child(f); f.size = Vector2(150, 150); P.text(Vector2(1140, 264), 30, A.L("Old Wick", "ตาวิก"), Color("cfc3ad"), 280).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	P.lines(Rect2(830, 380, 640, 220), 38, "“%s”" % A.L(A.data.tale.last[0], A.data.tale.last[1]), Color("ffe2a0")).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var new_ := _new()
	P.lead(P.btn(Rect2(830, 620, 480, 100), A.L("Pick a lantern", "เลือกโคม") if new_ else A.L("Back to the hall", "กลับห้องฝึก"), func(): _out(P), 34)); A.sound("fanfare_win", 0.5); A.tell(["tale_last"], 0.9)
# ---------- the bosses of the Stair: everybody of them climbed once. One sentence when you meet (gate.gd), one when his lantern burns again
static func says(k: String, after := false) -> String: var q: Array = A.data.tale.bosses.get(k, []); return "" if q.is_empty() else A.L(q[int(after)][0], q[int(after)][1])
static func quoted(t: String) -> String: return t if t.begins_with("(") else "“%s”" % t # the wolf does not speak
static func lit(k: String) -> bool: return SB.T(Save.s.get("lit", {}).get(k))
static func light(P: Pages, k: String) -> void: # the first time he is beaten; a tap anywhere goes on
	if says(k, true) == "" or lit(k): return
	Save.s["lit"] = Save.s.get("lit", {}); Save.s.lit[k] = 1; Save.write(); A.bring_tale([k + "_lit"]); await P.want(["ui/scene_stair", "tale/last_spark", A.face(k)]); var b := P.room("ui/scene_stair", 0.22); var t := P.picture(A.face(k), Rect2(150, 170, 560, 560)); _soft(t); t.modulate = Color(0.24, 0.28, 0.46); var w := b.create_tween(); var glow := P.bg.create_tween(); glow.tween_interval(0.45); glow.tween_property(P.bg, "modulate", Color(0.52, 0.48, 0.44), 1.1)
	w.tween_interval(0.35); w.tween_callback(func(): A.sound("el_fire", 0.4); A.sound("el_holy", 0.4)); w.tween_property(t, "modulate", Color(1.06, 1.0, 0.92), 0.9)
	var nm := P.text(Vector2(1120, 268), 30, str(A.data.heroes[k].name).trim_prefix("Overlord "), Color("c9a25b"), 700); nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; var n: int = A.data.bosses.filter(func(x): return lit(x)).size()
	var l := P.lines(Rect2(770, 312, 700, 190), 42, quoted(says(k, true)), Color("ffe2a0")); var lamp := Panel.new(); lamp.add_theme_stylebox_override("panel", A.box(Color("172030"), Color("c98a52"), 2, 30)); lamp.position = Vector2(770, 528); lamp.size = Vector2(56, 56); lamp.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW; lamp.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(lamp); var la := AtlasTexture.new(); la.atlas = A.pic("tale/last_spark"); var lz := la.atlas.get_size().x; la.region = Rect2(lz * 0.26, lz * 0.44, lz * 0.30, lz * 0.50); var li := TextureRect.new(); li.texture = la; li.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; li.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; li.size = Vector2(56, 56); lamp.add_child(li)
	var c := P.text(Vector2(1194, 556), 25, A.L("Lanterns lit again: %d of %d", "จุดโคมให้แล้ว %d จาก %d ดวง") % [n, A.data.bosses.size()], Color("cfc3ad"), 700)
	for q in [l, c, lamp]:
		q.modulate.a = 0.0
		if q is Label: q.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	w.tween_callback(func(): A.tell([k + "_lit"])); w.tween_property(l, "modulate:a", 1.0, 0.6); w.tween_property(c, "modulate:a", 1.0, 0.4); w.parallel().tween_property(lamp, "modulate:a", 1.0, 0.4); var on := [false]; var go := func(): on[0] = true
	P.lead(P.btn(Rect2(770, 628, 360, 92), A.L("Go on", "ไปต่อ"), go, 32)); b.move_child(P.touch(Rect2(-400, -200, 2400, 1300), func(): (go.call() if w.get_total_elapsed_time() > 1.3 else null)), 0)
	while not on[0] and is_instance_valid(b) and b.is_inside_tree(): await P.get_tree().process_frame
	A.hush(k)
static func _soft(t: TextureRect) -> void: # the painting fades into the night at its edges
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/fade.gdshader"); m.set_shader_parameter("noise", load("res://art/noise.png")); var z := t.texture.get_size(); var k := maxf(t.size.x / z.x, t.size.y / z.y); var seen := Vector2(t.size.x / (z.x * k), t.size.y / (z.y * k)); m.set_shader_parameter("lo", (Vector2.ONE - seen) * 0.5); m.set_shader_parameter("part", seen); t.material = m # only a part of a tall or wide picture is seen
