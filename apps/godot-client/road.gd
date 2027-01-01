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
	"gunslinger": [3, "Collect Coins, they are your bullets. Then fire them all at once.", "เก็บ Coins ไว้เป็นกระสุน แล้วยิงทีเดียวหมด", "coins"],
	"clockwright": [4, "Let your minions die for points, then spend them: your cards do more.", "ปล่อยมินเนี่ยนเราตายเพื่อเก็บแต้ม แล้วใช้แต้มให้การ์ดแรงขึ้น", "memory"],
	"glasswright": [4, "Your Hero Power makes spells cheaper. Finish with a huge one.", "กดสกิลฮีโร่ให้เวทถูกลง แล้วปิดเกมด้วยเวทใหญ่", "lenses"],
	"infernal_chef": [4, "Hurt it with a small card first, then hit hard: the wounded take more.", "ใช้การ์ดเล็กตีให้เจ็บก่อน แล้วซ้ำด้วยการ์ดแรง จะโดนหนักขึ้น", "bleed"],
	"grave_conductor": [4, "Kill an enemy minion first, then call your skeletons: bigger ones come.", "ฆ่ามินเนี่ยนศัตรูก่อน แล้วค่อยเรียกโครงกระดูก จะได้ตัวใหญ่กว่า", "souls"]}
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
	if not Save.usable(k): t.modulate = Color(0.42, 0.40, 0.50)
	return t
static func shine() -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shaders/hero_gold.gdshader"); return m
# ---------- the first time ----------
static func welcome(P: Pages) -> void:
	await P.want(["ui/room_bindery"] + Save.FIRST.map(func(k): return A.face(k))); P.room("ui/room_bindery", 0.5); P.text(Vector2(800, 74), 46, A.L("Choose your first Hero", "เลือกฮีโร่ตัวแรกของคุณ"), A.GOLD, 1200)
	P.text(Vector2(800, 128), 25, A.L("Beat the others, try their decks, win with them: they are yours.", "ชนะตัวอื่นเพื่อยืมเด็คมาลอง ใช้เด็คนั้นชนะ ก็ได้เป็นเจ้าของ"), Color("f3e6cd"), 1200)
	for i in 3:
		var k: String = Save.FIRST[i]; var x := 170.0 + i * 430.0; P.plate(Rect2(x, 170, 400, 560)); portrait(P, k, Rect2(x + 50, 196, 300, 300)); P.text(Vector2(x + 200, 532), 34, P.name_of(k), A.GOLD, 380); stars(P, Vector2(x + 200, 572), k)
		P.lines(Rect2(x + 26, 598, 348, 120), 24, how(k), Color("fff0d8")).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; P.touch(Rect2(x, 170, 400, 560), func(): A.sound("seal_stamp", 0.8); Save.begin(k); _first(P, k))
	P.btn(Rect2(540, 778, 520, 76), A.L("I know card games: open everything", "เคยเล่นเกมการ์ดแล้ว เปิดทั้งหมดเลย"), func(): Save.open_all(); P.main._menu(); P.say(A.L("Everything is open. Have fun!", "เปิดครบทุกอย่างแล้ว ลุยได้เลย!"), Color("8dff7a")), 24)
static func _first(P: Pages, k: String) -> void: # who has come through the first chapter knows how to play
	if Tale.at() < Tale.N: ready_(P, k); return
	P.main.foe = rival(); meet(P, k)
static func ready_(P: Pages, k: String) -> void: # short lessons first, or straight to the table
	await P.want(["ui/room_training", A.face(k)]); P.room("ui/room_training", 0.5); portrait(P, k, Rect2(220, 220, 360, 360)); P.text(Vector2(400, 632), 38, P.name_of(k), A.GOLD, 500); P.lines(Rect2(700, 210, 720, 130), 34, how(k), Color("fff0d8")); P.lines(Rect2(700, 340, 720, 120), 26, A.L("Never played a card game? Three small lessons take about two minutes.", "ไม่เคยเล่นเกมการ์ด? มีบทเรียนสั้นๆ 3 บท ใช้เวลาราว 2 นาที"), Color("e6d6b8"))
	P.lead(P.btn(Rect2(700, 480, 560, 110), A.L("SHOW ME HOW", "สอนเล่นก่อน"), func(): P.main.lesson("battlecry"), 36)); P.btn(Rect2(700, 612, 560, 88), A.L("Straight to the table", "เข้าเกมเลย"), func(): P.main.foe = rival(); meet(P, k), 28)
static func rival() -> String: # who is worth beating next
	for k in ["thief", "acolyte", "striker", "merchant", "novice", "ninja", "gunslinger"] + Save.LATE:
		if not Save.usable(k): return k if Save.may_meet(k) else ""
	return ""
# ---------- all Heroes ----------
static func heroes(P: Pages) -> void:
	var ks: Array = Save.classes(); await P.want(["ui/room_bindery"] + ks.map(func(k): return A.face(k))); P.room("ui/room_bindery", 0.5); P.head(A.L("Heroes  %d / %d", "ฮีโร่  %d / %d") % [ks.filter(func(k): return Save.opened(k)).size(), ks.size()], func(): P.play())
	for i in ks.size():
		var k: String = ks[i]; var r := Rect2(66 + (i % 7) * 212, 112 + (i / 7) * 368, 196, 344); P.plate(r); portrait(P, k, Rect2(r.position + Vector2(14, 14), Vector2(168, 168))); P.text(r.position + Vector2(98, 210), 23, P.name_of(k), A.GOLD if Save.opened(k) else Color("b9ab94"), 190); stars(P, r.position + Vector2(98, 240), k, 20.0)
		var q := Save.next_step(k); var t := A.L("On loan: win once with it", "ยืมลองอยู่ ใช้ชนะ 1 ครั้ง") if Save.lent(k) else A.L("Beat to borrow the deck", "ชนะตัวนี้ เพื่อยืมเด็ค") if not Save.opened(k) else A.L("Golden!", "ฮีโร่ทองแล้ว!") if q == "" else "%s\n%d / %d" % [stop_name(q), Save.wins(k), Save.STEPS[q]]
		if not Save.may_meet(k): t = A.L("Have %d Heroes first", "ต้องมีฮีโร่ครบ %d ตัวก่อน") % Save.LATE_AT
		P.lines(Rect2(r.position + Vector2(10, 262), Vector2(176, 74)), 21, t, Color("f3e6cd")).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if not Save.usable(k): lock(P.box, r.position + Vector2(98, 98), 58.0)
		P.touch(r, func(): A.sound("card_brush", 0.7); track(P, k))
static func track(P: Pages, k: String) -> void: # the way of one Hero
	await P.want(["ui/room_bindery", A.face(k)]); P.room("ui/room_bindery", 0.5); P.head(P.name_of(k), func(): heroes(P)); portrait(P, k, Rect2(120, 130, 330, 330)); stars(P, Vector2(286, 500), k, 34.0); P.text(Vector2(286, 540), 23, A.L("How much there is to learn", "ความยากในการเล่น"), Color("cbbba0"), 400); P.lines(Rect2(520, 130, 960, 100), 34, how(k), Color("fff0d8")); var h: Dictionary = A.data.heroes[k]
	P.plate(Rect2(520, 250, 960, 120)); P.lines(Rect2(544, 262, 912, 100), 24, "%s  —  %s" % [A.L("Hero Power: %s", "สกิลฮีโร่: %s") % h.power.name, RegEx.create_from_string("<[^>]+>").sub(A.text_of(h.power, true).replace("[b]", "").replace("[/b]", "").replace("\n", " "), "", true)], Color("f3e6cd")).vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var w: String = HOW[k][3]; P.btn(Rect2(520, 392, 470, 72), A.L("Learn the word: %s", "เรียนคำของตัวนี้: %s") % Lesson.title(w), func(): P.main.lesson(w), 24); var n := Save.wins(k)
	if Save.usable(k): P.lead(P.btn(Rect2(1010, 392, 470, 72), A.L("Play this Hero", "เล่นด้วยตัวนี้") if Save.opened(k) else A.L("Try the deck", "ลองเด็คนี้"), func(): _take(P, k), 26))
	else: P.lead(P.btn(Rect2(1010, 392, 470, 72), A.L("Challenge", "ท้าสู้เพื่อยืมเด็ค"), func(): P.main.foe = k; P.play(), 26)).disabled = not Save.may_meet(k)
	P.plate(Rect2(90, 590, 1420, 250)); P.text(Vector2(800, 624), 27, A.L("%d wins with this Hero", "ชนะด้วยฮีโร่ตัวนี้ %d ครั้ง") % n if Save.opened(k) else A.L("Win one match with this deck: Hero and cards are yours", "ใช้เด็คนี้ชนะ 1 ครั้ง ฮีโร่กับการ์ดทั้งเด็คเป็นของคุณ") if Save.lent(k) else A.L("Beat this Hero, borrow the deck, win once with it", "ชนะตัวนี้ ยืมเด็คมาลอง แล้วใช้ชนะ 1 ครั้ง") if Save.may_meet(k) else A.L("Shut until you have %d Heroes (%d now)", "ตัวนี้รออยู่จนกว่าคุณมีฮีโร่ครบ %d ตัว (ตอนนี้ %d)") % [Save.LATE_AT, Save.s.road.open.size()], A.GOLD, 1200)
	var c := Control.new(); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; P.box.add_child(c); var full := 0.0
	for i in 5: if Save.opened(k) and (Save.reached(k, STOPS[i][0])): full = float(i)
	if Save.opened(k) and full < 4.0: var a: int = Save.STEPS.get(STOPS[int(full)][0], 0); full += clampf(float(n - a) / float(Save.STEPS[STOPS[int(full) + 1][0]] - a), 0.0, 1.0) * 0.9 if n > a else 0.0
	c.draw.connect(func(): c.draw_line(Vector2(230, 708), Vector2(1370, 708), Color("2c1f18"), 14.0); c.draw_line(Vector2(230, 708), Vector2(230 + 285.0 * full, 708), Color("ffcf5a"), 10.0))
	for i in 5:
		var q: Array = STOPS[i]; var at := Vector2(230 + i * 285, 708); var ok := Save.opened(k) and Save.reached(k, q[0]); var need: int = Save.STEPS.get(q[0], 0); disc(P.box, at, ok, q[0] == "golden")
		if ok: P.picture("res://art/kit/icon_check.webp", Rect2(at - Vector2(22, 22), Vector2(44, 44)), P.box, false)
		else: P.text(at, 28, str(need) if need else "", Color("e8d8b8"), 80)
		P.text(at + Vector2(0, 62), 25, A.L(q[1], q[2]), A.GOLD if ok else Color("cbbba0"), 280); P.text(at + Vector2(0, 94), 20, A.L("%d wins", "ชนะ %d ครั้ง") % need if need else A.L("from the start", "ได้ตั้งแต่แรก") if k in Save.FIRST else A.L("win with the loan", "ชนะด้วยเด็คที่ยืม"), Color("a89a80"), 280)
static func _take(P: Pages, k: String) -> void:
	for d in Save.s.deckList:
		if d.classId == k and Save.playable(d):
			Save.pick(d.id)
			if Save.wins(k) == 0: meet(P, k)
			else: P.play()
			return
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
		var q: String = l[i][0]; var k: String = l[i][1]; var y := 326.0 + i * 128.0; portrait(P, k, Rect2(64, y, 100, 100)); var t := A.L("Yours!", "เป็นของคุณ!") if q == "hero" else A.L("Deck on loan", "ยืมเด็คได้แล้ว") if q == "lend" else stop_name(q); P.lines(Rect2(186, y + 8, 250, 96), 26, "%s\n%s" % [t, P.name_of(k)], A.GOLD); P.touch(Rect2(50, y - 6, 390, 116), func(): track(P, k))
	pn.modulate.a = 1.0
static func trial(P: Pages, k: String) -> void: # the deck that was lent, against the Hero he has just played: the two change sides
	var me: String = P.main.me; P.goal = ""
	for d in Save.s.deckList:
		if d.classId == k and Save.playable(d): Save.pick(d.id); break
	P.main.foe = me; meet(P, k)
static func key_cards(k: String, n: int) -> Array: # the cards of his first deck that say most about the class: its own ones first, then the rare ones
	var own := func(id) -> int: return 1000 if A.data.cards[id].get("cardClass", "") == k else 0
	var worth := func(id) -> int: return own.call(id) + {"legend": 300, "epic": 200, "rare": 100}.get(CardFace.rarity(A.data.cards[id], id), 0) + int(A.data.cards[id].cost)
	var l: Array = A.data.heroes[k].deck.keys(); l.sort_custom(func(u, v): return worth.call(u) > worth.call(v) if worth.call(u) != worth.call(v) else u < v); return l.slice(0, n)
# Before the first match with a Hero (the owner, 1 Jan 2027: "will somebody who plays for the first time know what this class does?"): one page, how he wins, his Hero Power, three cards to look for, his word to learn.
static func meet(P: Pages, k: String) -> void:
	var l := key_cards(k, 3); await P.want(["ui/room_training", A.face(k)], l); P.room("ui/room_training", 0.45); P.head(A.L("How this Hero plays", "ตัวนี้เล่นยังไง"), func(): P.play()); portrait(P, k, Rect2(110, 130, 300, 300)); P.text(Vector2(260, 474), 40, P.name_of(k), A.GOLD, 420); stars(P, Vector2(260, 520), k, 32.0)
	P.lines(Rect2(480, 120, 1040, 100), 36, how(k), Color("fff0d8")); P.plate(Rect2(480, 234, 1040, 104)); var h: Dictionary = A.data.heroes[k]; P.lines(Rect2(504, 242, 992, 88), 25, A.L("Hero Power, once a turn: ", "สกิลฮีโร่ กดได้เทิร์นละครั้ง: ") + RegEx.create_from_string("<[^>]+>").sub(A.text_of(h.power, true).replace("[b]", "").replace("[/b]", "").replace("\n", " "), "", true), Color("f3e6cd")).vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var top := 372.0; var big := 268.0
	if Points.OF.has(k): # the meter beside this Hero in a match: where it comes from, what it does
		var q: String = Points.OF[k]; P.plate(Rect2(480, 350, 1040, 132), Color("1d1a2b")); var me := Points.new(); P.box.add_child(me); me.put(q, mini(2, Points.T[q][2])); me.position = Vector2(500, 384)
		P.lines(Rect2(500 + me.size.x + 24, 362, 980 - me.size.x, 40), 23, A.L("You get it: ", "ได้จาก: ") + Points.say(q, 4), Color("fff0d8")).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; var use := P.lines(Rect2(504, 410, 992, 66), 23, A.L("It does: ", "ใช้ทำอะไร: ") + Points.say(q, 6), Color("fff0d8")); use.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; top = 510.0; big = 214.0
	P.text(Vector2(1000, top), 27, A.L("Stars of this deck", "การ์ดเด่นของเด็คนี้"), A.GOLD, 900)
	for i in l.size(): P.face(l[i], Vector2(660 + i * 340, 602 if big > 250.0 else 702), big)
	P.btn(Rect2(60, 580, 400, 84), A.L("Learn: %s", "เรียนคำสำคัญ: %s") % Lesson.title(HOW[k][3]), func(): P.main.lesson(HOW[k][3]), 24); P.lead(P.btn(Rect2(60, 690, 400, 124), A.L("LET'S PLAY", "เริ่มลองเด็ค") if Save.lent(k) else A.L("LET'S PLAY", "เริ่มเล่น"), func(): P.goal = ""; P.play(), 36))
# The Hero is his for good: the padlock holds twice, breaks, the Hero lights up and four cards of his deck come out from behind him. A tap goes on.
static func yours(P: Pages, k: String) -> void:
	var l := key_cards(k, 4); await P.want(["ui/room_victory", A.face(k)], l); var b := P.room("ui/room_victory", 0.34); var bg := P.bg
	var cards := []
	for i in l.size(): var f := P.face(l[i], Vector2(800, 400), 218.0); f.modulate.a = 0.0; f.scale *= 0.5; cards.append(f)
	var he := Control.new(); he.position = Vector2(800, 366); he.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(he); var glow := A.sprite(Unit.soft(), Vector2.ZERO, Vector2(820, 820), he); glow.modulate = Color(1.0, 0.72, 0.25, 0.0); var pc := P.picture(A.face(k), Rect2(-170, -170, 340, 340), he); P.picture("res://art/kit/frame_portrait_sq.webp", Rect2(-188, -188, 376, 376), he, false); pc.modulate = Color(0.30, 0.29, 0.38); var lk := lock(he, Vector2.ZERO, 120.0)
	var w := he.create_tween(); w.tween_interval(0.35)
	for i in 2: # it holds
		w.tween_callback(func(): A.sound("snap", 0.8, 0.8 + i * 0.12)); w.tween_property(lk, "rotation", 0.22 - 0.44 * i, 0.05); w.tween_property(lk, "rotation", 0.0, 0.22).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT); w.tween_interval(0.12)
	w.tween_callback(func(): # it breaks
		A.sound("crack", 1.0); A.sound("fanfare_rare", 0.9); _sparks(he); pc.modulate = Color(2.4, 2.1, 1.6); var t := he.create_tween().set_parallel(); t.tween_property(pc, "modulate", Color.WHITE, 0.45); t.tween_property(glow, "modulate:a", 0.75, 0.25); t.tween_property(lk, "position", Vector2(60, 420), 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN); t.tween_property(lk, "rotation", 2.6, 0.7); t.tween_property(lk, "modulate:a", 0.0, 0.25).set_delay(0.45); t.tween_property(bg, "modulate", Color(0.8, 0.78, 0.8), 0.5); he.scale = Vector2.ONE * 1.12; t.tween_property(he, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	w.tween_interval(0.35); w.tween_callback(func():
		for i in cards.size():
			var f: CardFace = cards[i]; var at := Vector2([455, 1145, 205, 1395][i], [430, 430, 462, 462][i]); var t := f.create_tween().set_parallel(); t.tween_property(f, "position", at - CardFace.SIZE * 0.5, 0.42).set_delay(i * 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_property(f, "scale", Vector2.ONE * (218.0 / 453.0), 0.42).set_delay(i * 0.13); t.tween_property(f, "modulate:a", 1.0, 0.12).set_delay(i * 0.13); t.tween_property(f, "rotation", [-0.05, 0.05, -0.10, 0.10][i], 0.42).set_delay(i * 0.13); t.tween_callback(func(): A.sound("card_slide", 0.8, 0.9 + i * 0.06)).set_delay(i * 0.13))
	w.tween_interval(0.5); w.tween_callback(func():
		var a := P.text(Vector2(800, 636), 58, A.L("%s is yours!", "%s เป็นของคุณแล้ว!") % P.name_of(k), A.GOLD, 1400); var c := P.text(Vector2(800, 700), 27, A.L("The whole deck of 30 cards stays with you", "ได้การ์ดทั้งเด็ค 30 ใบไปเลย"), Color("f3e6cd"), 1100)
		for x in [a, c]: x.modulate.a = 0.0; x.create_tween().tween_property(x, "modulate:a", 1.0, 0.2))
	w.tween_interval(0.3); var gone := [false]; w.tween_callback(func(): P.lead(P.btn(Rect2(620, 756, 360, 104), A.L("WONDERFUL", "เยี่ยม!"), func(): gone[0] = true, 34)))
	while not gone[0] and is_instance_valid(he): await P.get_tree().process_frame
static func _sparks(p: Node) -> void:
	var c := CPUParticles2D.new(); c.amount = 70; c.one_shot = true; c.explosiveness = 0.95; c.lifetime = 1.1; c.direction = Vector2(0, -1); c.spread = 180.0; c.initial_velocity_min = 220.0; c.initial_velocity_max = 760.0; c.gravity = Vector2(0, 900); c.scale_amount_min = 2.0; c.scale_amount_max = 7.0; c.color = Color(1.0, 0.82, 0.38); p.add_child(c); c.emitting = true
