extends "res://test/gate.gd"
# -- --tale --film [--th] [--short] (1600x900 only, as --lessons) : the chapter played in its own time, for a clip
func _film() -> void:
	A.th = main.arg.has("th"); Save.s = Save.fresh(); Save.heal(); var h: Node = load("res://test/lessons.gd").new(); h.main = main; add_child(h); Tale.open(main.pages); await _w(2.0); await _heard("tale_intro3"); await _w(1.6); await _tap(Vector2(940, 668))
	for k in ["tale1", "tale2", "tale3", "tale4", "tale5"]:
		await _at(k); var m: Match = main.m; await _w(1.6)
		while not m.lesson.done:
			var s: Dictionary = m.lesson.step(); await _heard("tale_%s_step%d" % [k.right(1), m.lesson.at + 1]); await _w(0.4); await h._do(m, s.do); var n := 0
			while (m.busy or m.lesson.step() == s) and not m.lesson.done and n < 200: n += 1; await _w(0.05)
		await _heard("tale_%s_end" % k.right(1)); await _w(0.6); m.lesson.leave.emit("next"); if main.arg.has("short"): break; await _w(0.2)
	if main.arg.has("short"): await _w(0.2)
	else: await _w(8.5)
	for b in ["boss_nameless_ronin", "boss_queen_of_wasps", "boss_captain_drownbeard"]: main.foe = b; main.me = "magician"; main._go(); await _heard(b + "_meet"); await _w(0.5); main.m.queue_free(); main.m = null; Tale.light(main.pages, b); await _heard(b + "_lit"); await _w(0.8)
	get_tree().quit()
func _heard(k: String) -> void: # until this sentence has been said to its end
	var t := 0.0
	while _says() != k and t < 14.0: t += 0.05; await _w(0.05)
	while _says() == k and t < 30.0: t += 0.05; await _w(0.05)
# -- --tale [--th] --out=/dir : somebody who has never been here comes through the first chapter to his first match, leaves in the middle and comes back, or skips it
func _at(k: String) -> void:
	var n := 0
	while (main.m == null or not is_instance_valid(main.m) or main.m.get("lesson") == null or main.m.lesson_.k != k) and n < 300: n += 1; await _w(0.05)
	_ok(n < 300, "the scene %s does not come" % k)
func _says() -> String: return str(A._mouth.get_meta("tale", "")) if is_instance_valid(A._mouth) and A._mouth.playing else ""
func _has(t: String) -> bool: return main.pages.box != null and is_instance_valid(main.pages.box) and main.pages.box.find_children("*", "Label", true, false).any(func(x): return x.text.replace("\u200b", "").replace("\n", " ").contains(t))
func _ready() -> void:
	if main.arg.has("film"): await _film(); return
	A.th = main.arg.has("th"); var P: Pages = main.pages; var old := Save.s; var keep: Variant = A.learnt.duplicate(true); Save.s = Save.fresh(); Save.heal(); A.learnt.clear()
	Tale.open(P); await _w(1.3); await _shot("tale_dark"); _ok(_says() == "tale_intro1", "the first sentence is not spoken"); await _tap(Vector2(800, 120)); _ok(_says() == "", "a tap does not stop the teller"); await _shot("tale_intro"); await _tap(Vector2(940, 686)); await _at("tale1"); await _w(1.0); _ok(_says() == "tale_1_say", "Old Wick is silent"); A._here = Vector2.INF; _ok(not A.line(A.LINES.keys()[0], "play"), "a card cuts in on Old Wick"); await _w(A.told_s("tale_1_say") + 0.6); _ok(_says() == "tale_1_step1", "he does not say what to do"); A.talk = false; A.hush(); A.tell(["tale_last"]); await _w(0.2); _ok(_says() == "" and A.told_s("tale_last") == 0.0, "voices off and still he speaks"); A.talk = true
	main.m.lesson.leave.emit("again"); await _w(0.1); _ok(_says() == "", "he speaks on when the scene is left"); await _w(0.3); await _at("tale1"); Tale.passed("tale1"); main.m.lesson.leave.emit("next"); await _at("tale2"); _ok(Tale.at() == 1, "the first scene is not kept")
	main.m.quit.emit(); await _w(1.0); _ok(_has(A.L("Choose your first Hero", "เลือกฮีโร่ตัวแรกของคุณ")), "who leaves the story does not come to the choice"); _ok(not Save.s.road.asked, "the choice was made for him")
	Save.write(); Save.heal(); Tale.open(P); await _at("tale2"); _ok(Tale.at() == 1, "he does not come back to where he was")
	for i in range(1, 5): Tale.passed("tale%d" % (i + 1)); main.m.lesson.leave.emit("next"); if i < 4: await _at("tale%d" % (i + 2))
	await _w(1.2); await _shot("tale_last"); await _tap(Vector2(1070, 670)); await _shot("tale_choice"); await _tap(Vector2(800, 400)); await _w(0.6); await _shot("tale_meet"); _ok(Save.s.road.asked and Save.deck().classId == "magician" and main.foe == "thief", "after the story: his Hero, and the first match")
	Tale.open(P); await _w(0.8); _ok(Tale.at() == 5, "the end is not kept")
	Save.s = Save.fresh(); Save.heal(); Tale.open(P); await _w(0.6); await _tap(Vector2(800, 120)); await _tap(Vector2(1320, 686)); _ok(_has(A.L("Choose your first Hero", "เลือกฮีโร่ตัวแรกของคุณ")), "the story cannot be skipped")
	Save.s = Save.fresh(); Save.heal(); Save.begin("archer"); P.hall(); await _w(1.0); await _shot("tale_hall"); await _tap(Vector2(850, 43)); await _w(1.0); await _tap(Vector2(800, 120)); await _tap(Vector2(1320, 686)); _ok(not _has(A.L("Choose your first Hero", "เลือกฮีโร่ตัวแรกของคุณ")), "who has a Hero is asked again")
	for k in A.data.bosses: # what every boss says fits on one line before the fight and in its place after
		_ok(A.title.get_string_size(Tale.quoted(Tale.says(k)).replace("\u200b", ""), 0, -1, 38).x < 1290, "too long before: " + k); _ok(A.wrap(Tale.quoted(Tale.says(k, true)), 694, 42).split("\n").size() <= 3, "too long after: " + k)
	main.me = "magician"; main.foe = "boss_nameless_ronin"; main._go(); await _w(1.4); _ok(_says() == "boss_nameless_ronin_meet" or not A.TALE.has("boss_nameless_ronin_meet"), "the boss is silent"); await _shot("tale_boss"); var since := Time.get_ticks_msec(); await _tap(Vector2(800, 300))
	while main.ui != null and Time.get_ticks_msec() - since < 9000: await get_tree().process_frame
	_ok(main.ui == null, "the meeting does not end"); await _w(0.5); main.m.queue_free(); await get_tree().process_frame
	for k in ["boss_nameless_ronin", "boss_lady_of_foxfires"]:
		main.foe = k; P.goal = ""; P.landing(0, {"items": [[A.L("Win", "ชนะ"), 20]]}); await _w(0.7); await _shot("tale_lit0"); await _w(2.6); await _shot("tale_lit_" + k.right(3)); _ok(Tale.lit(k) and _has(A.L("Lanterns lit again", "จุดโคมให้แล้ว")), "his lantern stays dark"); await _tap(Vector2(400, 820)); _ok(_has(A.L("VICTORY", "ชนะ!")), "after the lantern the landing does not come")
	P.landing(0, {}); await _w(0.8); _ok(_has(A.L("VICTORY", "ชนะ!")), "the lantern is lit twice")
	Save.s = old; A.learnt = keep; Save.write(); print("TALE bad ", bad); get_tree().quit()
