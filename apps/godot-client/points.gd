class_name Points
extends Control
# The points that six Heroes collect, as a meter beside the Hero (the owner, 1 Jan 2027: "explain that extra bar"; before it was a word and a number, English only, and gone at 0). Places show how many there can be; a tap says where they come from and what they do.
# key: [name EN, TH, most, colour, where from EN, TH, what for EN, TH, said the first time EN, TH]
const T := {
	"lenses": ["Lenses", "เลนส์", 3, "7fd8ff", "Your Hero Power gives 1.", "กดสกิลฮีโร่ ได้ 1", "Your next class Spell uses 1: it costs 1 less, or does what the card adds.", "ร่ายเวทของคลาสนี้จะใช้ 1 ให้เอง: เวทถูกลง 1 มานา หรือได้ผลเพิ่มตามที่การ์ดเขียน", "You have a Lens: your next class Spell is cheaper.", "ได้เลนส์แล้ว เวทใบต่อไปของคลาสนี้จะถูกลง"],
	"spice": ["Spice", "เครื่องเทศ", 5, "ff9a4a", "Cards that say \"Gain Spice\".", "การ์ดที่เขียนว่า \"รับเครื่องเทศ\"", "Only for one card, Grand Banquet: +1 damage for every 2. Do not worry about it early.", "ไว้ใช้กับการ์ดใบเดียวคือ Grand Banquet: ทุก 2 แต้ม ดาเมจ +1 ช่วงแรกยังไม่ต้องสนใจ", "Spice makes your Grand Banquet stronger later.", "เก็บเครื่องเทศไว้ ทำให้ Grand Banquet แรงขึ้นตอนท้าย"],
	"memory": ["Memory", "ความทรงจำ", 5, "c79bff", "1 when your minion dies, once a turn.", "มินเนี่ยนเราตาย ได้ 1 (เทิร์นละครั้ง)", "A card with \"Memory (2)\" uses 2 if you have them and does more.", "การ์ดที่เขียน \"ความทรงจำ (2)\" ถ้าเรามีครบ 2 จะใช้ไป 2 แล้วได้ผลเพิ่ม", "Your minion fell, you gained Memory: it makes your cards do more.", "มินเนี่ยนตายแต่ได้ความทรงจำ ใช้ทำให้การ์ดแรงขึ้น"],
	"echoes": ["Echoes", "เสียงสะท้อน", 10, "7dffb0", "1 whenever an enemy minion dies.", "มินเนี่ยนศัตรูตาย ได้ 1", "Your Hero Power uses 1 to call a bigger skeleton. Some cards want 3.", "สกิลฮีโร่ใช้ 1 แต้ม เรียกโครงกระดูกตัวใหญ่กว่า การ์ดบางใบต้องมีครบ 3", "You have an Echo: your Hero Power calls a bigger one now.", "ได้เสียงสะท้อนแล้ว กดสกิลฮีโร่จะได้ตัวใหญ่กว่า"],
	"crowns": ["Coins", "Coins", 20, "ffd35a", "Your Hero Power and cards that say \"Gain Coins\".", "สกิลฮีโร่ และการ์ดที่เขียนว่า \"รับ Coins\"", "This is money. Cards that say \"Spend Coins\" use it and do more.", "นี่คือเงิน การ์ดที่เขียนว่า \"ใช้ Coins\" จะจ่ายแล้วแรงขึ้น", "You have Coins: save them for cards that spend them.", "ได้เงินแล้ว เก็บไว้ใช้กับการ์ดที่เขียนว่า ใช้ Coins"],
	"coins": ["Coins", "Coins", 10, "ffc04a", "Your Hero Power and cards that say \"Gain Coins\".", "สกิลฮีโร่ และการ์ดที่เขียนว่า \"รับ Coins\"", "These are bullets. Cards that say \"Spend Coins\" shoot more.", "นี่คือกระสุน การ์ดที่เขียนว่า \"ใช้ Coins\" จะยิงได้มากขึ้น", "You have bullets: save them for cards that spend Coins.", "ได้กระสุนแล้ว เก็บไว้ใช้กับการ์ดที่เขียนว่า ใช้ Coins"]}
const OF := {"glasswright": "lenses", "infernal_chef": "spice", "clockwright": "memory", "grave_conductor": "echoes", "merchant": "crowns", "gunslinger": "coins"}
static func have(p: Dictionary, k: String) -> int: return int(p.get("coins" if k == "crowns" else k, 0)) # one purse; only its size and its words differ from Hero to Hero
static func say(k: String, i: int) -> String: return T[k][i + (1 if A.th else 0)]
static func needs(k: String, p: Dictionary) -> bool: # somebody else's points are shown only while a card in the hand speaks of them
	var w: String = T[k][0].trim_suffix("s"); return p.hand.any(func(c): return w in str(A.data.cards.get(c.id, {}).get("text", "")))
var key := ""; var n := 0; var right := false; var flash := 0.0
func _init(r := false) -> void: right = r; mouse_filter = MOUSE_FILTER_IGNORE; visible = false
func wide() -> float: var w := A.title.get_string_size(say(key, 0), 0, -1, 22).x; return w + 40.0 + (T[key][2] * 27.0 if T[key][2] <= 5 else A.title.get_string_size("%d / %d" % [n, T[key][2]], 0, -1, 24).x + 14.0)
func put(k: String, v: int) -> void: # k "" = nothing to show
	visible = k != ""; if not visible: key = ""; return
	if k == key and v > n: flash = 1.0
	key = k; n = v; size = Vector2(wide(), 46); queue_redraw()
func _process(dt: float) -> void:
	if flash > 0.0: flash = maxf(0.0, flash - dt * 1.6); queue_redraw()
func _draw() -> void:
	if key == "": return
	var w := size.x; var o := Vector2(-w if right else 0.0, -23.0); var c := Color(T[key][3]); draw_style_box(A.pill(), Rect2(o, size)); var nm := say(key, 0); var x := o.x + 18.0; draw_string_outline(A.title, Vector2(x, 8), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 4, Color(0.1, 0.05, 0.03, 0.8)); draw_string(A.title, Vector2(x, 8), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, A.GOLD); x += A.title.get_string_size(nm, 0, -1, 22).x + 12.0
	if T[key][2] <= 5:
		for i in T[key][2]:
			var at := Vector2(x + 12.0 + i * 27.0, 0); var on: bool = i < n; draw_circle(at, 11.0, Color("b98a4a")); draw_circle(at, 9.0, Color("1a1210"))
			if on: draw_circle(at, 7.5 + 3.0 * flash, c); draw_circle(at - Vector2(2.2, 2.6), 2.6, Color(1, 1, 1, 0.75))
	else: draw_string(A.title, Vector2(x + 4.0, 9), "%d / %d" % [n, T[key][2]], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, c.lerp(Color.WHITE, flash) if n else Color("9a8c78"))
func has(p: Vector2) -> bool: return visible and Rect2(global_position_in() + Vector2(-size.x if right else 0.0, -23.0), size).grow(12.0).has_point(p)
func global_position_in() -> Vector2: return position
static func note(k: String, full: bool) -> Panel: # what it is: three short lines, or one sentence the first time
	var p := Panel.new(); p.mouse_filter = MOUSE_FILTER_IGNORE; p.add_theme_stylebox_override("panel", A.box(Color(0.07, 0.045, 0.04, 0.96), Color("c59a55"), 3, 10)); var y := 18.0; var w := 560.0
	var rows := [[say(k, 0) + A.L("  (up to %d)", "  (สูงสุด %d)") % T[k][2], A.GOLD, 28]]
	if full: rows += [[A.L("You get it: ", "ได้จาก: ") + say(k, 4), Color("f3e6cd"), 23], [A.L("It does: ", "ใช้ทำอะไร: ") + say(k, 6), Color("f3e6cd"), 23]]
	else: rows = [[say(k, 8), Color("fff0d0"), 25]]
	for r in rows:
		var t := A.wrap(r[0], w - 50.0, r[2]); var h: float = (t.count("\n") + 1) * r[2] * 1.5; var l := A.label(p, Vector2.ZERO, r[2], "", r[1], w - 44.0); l.text = t; l.position = Vector2(22, y); l.size = Vector2(w - 44.0, h); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; l.vertical_alignment = VERTICAL_ALIGNMENT_TOP; y += h + 8.0
	p.size = Vector2(w, y + 10.0); return p
