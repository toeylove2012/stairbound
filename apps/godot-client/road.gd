class_name Road
extends RefCounted
# The pages of a player's way: the first choice of a Hero, all Heroes with what is won and what is not, the way of one Hero (2, 4, 6, 25 wins), and what a match has opened. The rules are in save.gd ("the road of a new player").
const HOW := { # stars: how much there is to learn; how he plays, in one breath; the word to learn first
	"swordsman": [1, "Tough minions and thick armor. Trade blows and stay standing.", "มินเนี่ยนอึด เกราะหนา แลกหมัดแล้วยังยืนอยู่", "taunt"],
	"magician": [1, "Clear the table with spells, then finish with a big one.", "ใช้เวทล้างสนาม แล้วปิดเกมด้วยเวทใหญ่", "spellDmg"],
	"archer": [1, "Quick minions and a rain of arrows from the first turn.", "ตัวเร็ว ยิงธนูรัว กดดันตั้งแต่เทิร์นแรก", "charge"],
	"acolyte": [2, "Heal, protect your minions and outlast everybody.", "ฮีลและใส่บาเรีย ยืนระยะจนอีกฝั่งหมดแรง", "shield"],
	"thief": [2, "Play two cards in a turn: the second one hits harder.", "เล่นหลายใบในเทิร์นเดียว ใบหลังจะแรงขึ้น", "combo"],
	"merchant": [2, "Save Crowns, then spend them all in one big turn.", "เก็บเงิน Crowns แล้วทุ่มทีเดียวในเทิร์นใหญ่", "crowns"],
	"novice": [2, "Random spells of every class. No two games are alike.", "สุ่มเวทของทุกอาชีพ ไม่มีเกมไหนซ้ำกัน", "discover"],
	"striker": [2, "Make one minion strong, then let it strike twice.", "ปั้นมินเนี่ยนตัวเดียวให้แรง แล้วให้มันตีสองครั้ง", "windfury"],
	"ninja": [3, "Hide, throw knives, then strike from the shadow.", "ซ่อนตัว ปาดาว แล้วโผล่มาฟันจากเงา", "stealth"],
	"gunslinger": [3, "Collect Coins and fire them all as bullets.", "เก็บ Coins ไว้เป็นกระสุน แล้วยิงหมดแม็ก", "coins"],
	"clockwright": [4, "When your minions die you gain points that make your cards do more.", "มินเนี่ยนเราตายแล้วได้แต้ม แต้มทำให้การ์ดแรงขึ้น", "memory"],
	"glasswright": [4, "Lenses make spells cheaper. Cobalt, Ruby, then the Prism ends it.", "เก็บเลนส์ให้เวทถูกลง ร่าย Cobalt กับ Ruby แล้วปิดด้วย Prism", "lenses"],
	"infernal_chef": [4, "Hurt it a little first, then cut: the wounded take far more.", "ทำให้เจ็บนิดหนึ่งก่อน แล้วค่อยหั่น ตัวที่เจ็บอยู่โดนหนักกว่า", "finger"],
	"grave_conductor": [4, "Every enemy that falls brings another skeleton to your band.", "ศัตรูตายทุกตัว ช่วยเรียกโครงกระดูกเข้าวง", "souls"]}
const STOPS := [["balanced", "Balanced deck", "เด็คสมดุล"], ["aggro", "Fast deck", "เด็คบุกเร็ว"], ["control", "Slow deck", "เด็คคุมเกม"], ["build", "Build your own", "จัดเด็คเอง"], ["golden", "Golden Hero", "ฮีโร่ทอง"]]
static func how(k: String) -> String: return A.L(HOW[k][1], HOW[k][2])
static func stop_name(q: String) -> String: var x: Array = STOPS.filter(func(v): return v[0] == q)[0]; return A.L(x[1], x[2])
static func stars(P: Pages, at: Vector2, k: String, z := 26.0) -> void: # at: the middle
	var n: int = HOW[k][0]
	for i in 4: P.picture("res://art/kit/icon_star.webp", Rect2(at + Vector2((i - 2) * (z + 2), -z * 0.5), Vector2(z, z)), P.box, false).modulate = Color.WHITE if i < n else Color(0.35, 0.32, 0.40, 0.9)
static func lock(p: Node, at: Vector2, z := 40.0) -> Control: # a small padlock
	var c := Control.new(); c.position = at; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(c)
	c.draw.connect(func():
		c.draw_circle(Vector2.ZERO, z * 0.78, Color(0.03, 0.02, 0.05, 0.78)); c.draw_arc(Vector2(0, -z * 0.10), z * 0.26, PI, TAU, 16, Color("ffe9b0"), z * 0.11, true); c.draw_rect(Rect2(-z * 0.36, -z * 0.10, z * 0.72, z * 0.52), Color("d9a648")); c.draw_rect(Rect2(-z * 0.36, -z * 0.10, z * 0.72, z * 0.12), Color("ffe08a")); c.draw_circle(Vector2(0, z * 0.13), z * 0.08, Color("3a2208")); c.draw_rect(Rect2(-z * 0.03, z * 0.13, z * 0.06, z * 0.16), Color("3a2208")))
	return c
static func disc(p: Node, at: Vector2, on: bool, gold := false) -> void: # one stop on the way
	var c := Control.new(); c.position = at; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(c)
	c.draw.connect(func(): c.draw_circle(Vector2(0, 3), 40, Color(0, 0, 0, 0.45)); c.draw_circle(Vector2.ZERO, 38, Color("d9a648") if on or gold else Color("6d5638")); c.draw_circle(Vector2.ZERO, 32, Color("2f5a2c") if on else Color("21160f")); c.draw_arc(Vector2.ZERO, 35, -2.6, -0.6, 20, Color(1, 0.95, 0.75, 0.55), 3.0, true))
static func portrait(P: Pages, k: String, r: Rect2) -> TextureRect: # golden once he has 25 wins
	var gold := Save.reached(k, "golden"); var pn := P.plate(r.grow(7), Color("6b4a12") if gold else Color("1c120c")); (pn.get_theme_stylebox("panel") as StyleBox).set("border_color", Color("ffd35a") if gold else Pages.EDGE); var t := P.picture(A.face(k), r)
	if gold: t.material = shine()
	if not Save.opened(k): t.modulate = Color(0.42, 0.40, 0.50)
	return t
static func shine() -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shaders/hero_gold.gdshader"); return m
# ---------- the first time ----------
static func welcome(P: Pages) -> void:
	await P.want(["ui/room_bindery"] + Save.FIRST.map(func(k): return A.face(k))); P.room("ui/room_bindery", 0.5); P.text(Vector2(800, 74), 46, A.L("Choose your first Hero", "เลือกฮีโร่ตัวแรกของคุณ"), A.GOLD, 1200)
	P.text(Vector2(800, 128), 25, A.L("Beat the others to unlock them.", "ตัวอื่นๆ ปลดล็อคได้ด้วยการเอาชนะมัน"), Color("f3e6cd"), 1200)
	for i in 3:
		var k: String = Save.FIRST[i]; var x := 170.0 + i * 430.0; P.plate(Rect2(x, 170, 400, 560)); portrait(P, k, Rect2(x + 50, 196, 300, 300)); P.text(Vector2(x + 200, 532), 34, P.name_of(k), A.GOLD, 380); stars(P, Vector2(x + 200, 572), k)
		P.lines(Rect2(x + 26, 598, 348, 120), 24, how(k), Color("fff0d8")).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; P.touch(Rect2(x, 170, 400, 560), func(): A.sound("seal_stamp", 0.8); Save.begin(k); ready_(P, k))
	P.btn(Rect2(540, 778, 520, 76), A.L("I know card games: open everything", "เคยเล่นเกมการ์ดแล้ว เปิดทั้งหมดเลย"), func(): Save.open_all(); P.main._menu(); P.say(A.L("Everything is open. Have fun!", "เปิดครบทุกอย่างแล้ว ลุยได้เลย!"), Color("8dff7a")), 24)
static func ready_(P: Pages, k: String) -> void: # short lessons first, or straight to the table
	await P.want(["ui/room_training", A.face(k)]); P.room("ui/room_training", 0.5); portrait(P, k, Rect2(220, 220, 360, 360)); P.text(Vector2(400, 632), 38, P.name_of(k), A.GOLD, 500); P.lines(Rect2(700, 210, 720, 130), 34, how(k), Color("fff0d8")); P.lines(Rect2(700, 340, 720, 120), 26, A.L("Never played a card game? Three small lessons take about two minutes.", "ไม่เคยเล่นเกมการ์ด? มีบทเรียนสั้นๆ 3 บท ใช้เวลาราว 2 นาที"), Color("e6d6b8"))
	P.lead(P.btn(Rect2(700, 480, 560, 110), A.L("SHOW ME HOW", "สอนเล่นก่อน"), func(): P.main.lesson("battlecry"), 36)); P.btn(Rect2(700, 612, 560, 88), A.L("Straight to the table", "เข้าเกมเลย"), func(): P.main.foe = rival(); P.play(), 28)
static func rival() -> String: # who is worth beating next
	for k in ["thief", "acolyte", "striker", "merchant", "novice", "ninja", "gunslinger"] + Save.LATE:
		if not Save.opened(k): return k if Save.may_meet(k) else ""
	return ""
# ---------- all Heroes ----------
static func heroes(P: Pages) -> void:
	var ks: Array = Save.classes(); await P.want(["ui/room_bindery"] + ks.map(func(k): return A.face(k))); P.room("ui/room_bindery", 0.5); P.head(A.L("Heroes  %d / %d", "ฮีโร่  %d / %d") % [ks.filter(func(k): return Save.opened(k)).size(), ks.size()], func(): P.play())
	for i in ks.size():
		var k: String = ks[i]; var r := Rect2(66 + (i % 7) * 212, 112 + (i / 7) * 368, 196, 344); P.plate(r); portrait(P, k, Rect2(r.position + Vector2(14, 14), Vector2(168, 168))); P.text(r.position + Vector2(98, 210), 23, P.name_of(k), A.GOLD if Save.opened(k) else Color("b9ab94"), 190); stars(P, r.position + Vector2(98, 240), k, 20.0)
		var q := Save.next_step(k); var t := A.L("Beat to unlock", "ชนะตัวนี้เพื่อปลดล็อค") if not Save.opened(k) else A.L("Golden!", "ฮีโร่ทองแล้ว!") if q == "" else "%s\n%d / %d" % [stop_name(q), Save.wins(k), Save.STEPS[q]]
		if not Save.may_meet(k): t = A.L("Have %d Heroes first", "ต้องมีฮีโร่ครบ %d ตัวก่อน") % Save.LATE_AT
		P.lines(Rect2(r.position + Vector2(10, 262), Vector2(176, 74)), 21, t, Color("f3e6cd")).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if not Save.opened(k): lock(P.box, r.position + Vector2(98, 98), 58.0)
		P.touch(r, func(): A.sound("card_brush", 0.7); track(P, k))
static func track(P: Pages, k: String) -> void: # the way of one Hero
	await P.want(["ui/room_bindery", A.face(k)]); P.room("ui/room_bindery", 0.5); P.head(P.name_of(k), func(): heroes(P)); portrait(P, k, Rect2(120, 130, 330, 330)); stars(P, Vector2(286, 500), k, 34.0); P.text(Vector2(286, 540), 23, A.L("How much there is to learn", "ความยากในการเล่น"), Color("cbbba0"), 400); P.lines(Rect2(520, 130, 960, 100), 34, how(k), Color("fff0d8")); var h: Dictionary = A.data.heroes[k]
	P.plate(Rect2(520, 250, 960, 120)); P.lines(Rect2(544, 262, 912, 100), 24, "%s  —  %s" % [A.L("Hero Power: %s", "สกิลฮีโร่: %s") % h.power.name, RegEx.create_from_string("<[^>]+>").sub(A.text_of(h.power, true).replace("[b]", "").replace("[/b]", "").replace("\n", " "), "", true)], Color("f3e6cd")).vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var w: String = HOW[k][3]; P.btn(Rect2(520, 392, 470, 72), A.L("Learn the word: %s", "เรียนคำของตัวนี้: %s") % Lesson.title(w), func(): P.main.lesson(w), 24); var n := Save.wins(k)
	if Save.opened(k): P.lead(P.btn(Rect2(1010, 392, 470, 72), A.L("Play this Hero", "เล่นด้วยตัวนี้"), func(): _take(P, k), 26))
	else: P.lead(P.btn(Rect2(1010, 392, 470, 72), A.L("Challenge", "ท้าสู้เพื่อปลดล็อค"), func(): P.main.foe = k; P.play(), 26)).disabled = not Save.may_meet(k)
	P.plate(Rect2(90, 590, 1420, 250)); P.text(Vector2(800, 624), 27, A.L("%d wins with this Hero", "ชนะด้วยฮีโร่ตัวนี้ %d ครั้ง") % n if Save.opened(k) else A.L("Win one match against this Hero to unlock", "ชนะตัวนี้ 1 ครั้ง ก็ได้มาใช้เลย") if Save.may_meet(k) else A.L("Shut until you have %d Heroes (%d now)", "ตัวนี้รออยู่จนกว่าคุณมีฮีโร่ครบ %d ตัว (ตอนนี้ %d)") % [Save.LATE_AT, Save.s.road.open.size()], A.GOLD, 1200)
	var c := Control.new(); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; P.box.add_child(c); var full := 0.0
	for i in 5: if Save.opened(k) and (Save.reached(k, STOPS[i][0])): full = float(i)
	if Save.opened(k) and full < 4.0: var a: int = Save.STEPS.get(STOPS[int(full)][0], 0); full += clampf(float(n - a) / float(Save.STEPS[STOPS[int(full) + 1][0]] - a), 0.0, 1.0) * 0.9 if n > a else 0.0
	c.draw.connect(func(): c.draw_line(Vector2(230, 708), Vector2(1370, 708), Color("2c1f18"), 14.0); c.draw_line(Vector2(230, 708), Vector2(230 + 285.0 * full, 708), Color("ffcf5a"), 10.0))
	for i in 5:
		var q: Array = STOPS[i]; var at := Vector2(230 + i * 285, 708); var ok := Save.opened(k) and Save.reached(k, q[0]); var need: int = Save.STEPS.get(q[0], 0); disc(P.box, at, ok, q[0] == "golden")
		if ok: P.picture("res://art/kit/icon_check.webp", Rect2(at - Vector2(22, 22), Vector2(44, 44)), P.box, false)
		else: P.text(at, 28, str(need) if need else "", Color("e8d8b8"), 80)
		P.text(at + Vector2(0, 62), 25, A.L(q[1], q[2]), A.GOLD if ok else Color("cbbba0"), 280); P.text(at + Vector2(0, 94), 20, A.L("%d wins", "ชนะ %d ครั้ง") % need if need else A.L("from the start", "ได้ตั้งแต่แรก"), Color("a89a80"), 280)
static func _take(P: Pages, k: String) -> void:
	for d in Save.s.deckList:
		if d.classId == k: Save.pick(d.id); P.play(); return
	Save.new_deck(k, "balanced"); P.play()
# ---------- the first steps: small tasks, each paid once ----------
static func steps(P: Pages) -> void:
	await P.want(["ui/room_training"]); P.room("ui/room_training", 0.5); P.head(A.L("First steps", "เส้นทางผู้เริ่มต้น"), P.main._menu); var go := {"first": func(): P.play(), "words": func(): P.hall(), "hero": func(): heroes(P), "aggro": func(): track(P, Save.deck().classId), "floor": func(): P.floor_ = ""; P.stair(), "build": func(): track(P, Save.deck().classId)}
	for i in Save.TASKS.size():
		var q: Array = Save.TASKS[i]; var ok: bool = Save.s.road.done.has(q[0]); var r := Rect2(260, 110 + i * 118, 1080, 104); P.plate(r); P.picture("res://art/kit/icon_%s.webp" % ("check" if ok else "star"), Rect2(r.position + Vector2(20, 20), Vector2(64, 64)), P.box, false).modulate = Color.WHITE if ok else Color(0.7, 0.7, 0.75)
		var l := P.text(r.position + Vector2(440, 52), 30, Save.task_name(q[0]), Color("8dff7a") if ok else Color("fff0d8"), 660); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; P.text(r.position + Vector2(950, 52), 27, A.L("%d packs", "%d ซอง") % q[1] if q[1] > 1 else A.L("1 pack", "1 ซอง") if q[1] else "%d %s" % [q[2], A.L("gold", "ทอง")], Color("8dff7a") if ok else A.GOLD, 220)
		if not ok: P.touch(r, go[q[0]])
	P.btn(Rect2(540, 826, 520, 60), A.L("Open everything at once", "เปิดทั้งหมดเลย ไม่ต้องปลดล็อค"), func(): P._ask(A.L("Open all Heroes and decks? The first steps end.", "เปิดฮีโร่และเด็คทั้งหมด? เส้นทางผู้เริ่มต้นจะจบ"), func(): Save.open_all(); P.main._menu()), 22)
# ---------- after a match: what it has opened ----------
static func opened(P: Pages, r: Dictionary) -> void:
	var l: Array = r.get("open", [])
	if l.is_empty(): return
	var h := 120.0 + l.size() * 128.0; var pn := P.plate(Rect2(40, 250, 410, h)); P.text(Vector2(245, 290), 30, A.L("OPENED!", "ปลดล็อคแล้ว!"), Color("8dff7a"), 380); A.sound("fanfare_rare", 0.8)
	for i in l.size():
		var q: String = l[i][0]; var k: String = l[i][1]; var y := 326.0 + i * 128.0; portrait(P, k, Rect2(64, y, 100, 100)); var t := A.L("New Hero", "ฮีโร่ใหม่") if q == "hero" else stop_name(q); P.lines(Rect2(186, y + 8, 250, 96), 26, "%s\n%s" % [t, P.name_of(k)], A.GOLD); P.touch(Rect2(50, y - 6, 390, 116), func(): track(P, k))
	pn.modulate.a = 1.0
