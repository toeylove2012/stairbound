extends Node
# Autoload "Save": the player's gold, dust, packs, cards, decks and the climb of the Long Stair. The same save as the web game (schema 3), so a save code of one opens in the other.
# The numbers (prices, chances, dust) come from packages/shared-data/src/economy.js through data/game.json; `-- --economy` compares the pack rolls with the JavaScript ones.
const FILE := "user://save.json"; const MAX_DECKS := 18; const DECK_SIZE := 30; const RARE := ["common", "rare", "epic", "legend"]
const QUESTS := [{"id": "dq_win2", "name": "Win 2 matches", "kind": "win", "goal": 2, "reward": 50}, {"id": "dq_et1", "name": "Defeat 1 boss of the Long Stair", "kind": "et_win", "goal": 1, "reward": 100}, {"id": "dq_win5", "name": "Win 5 matches", "kind": "win", "goal": 5, "reward": 80}]
var s := {}; var kept := {}; var note := "" # kept: copies the recommended decks use, never ground to dust; note: what to tell the player about a broken save
var E: Dictionary:
	get: return A.data.econ

func _ready() -> void:
	for k in classes():
		for r in recipes(k).values():
			for id in r: kept[id] = maxi(kept.get(id, 0), int(r[id]))
	open()
static func parse(t: String) -> Dictionary:
	var j := JSON.new() # not JSON.parse_string: a broken text is an answer here, not an error
	if j.parse(t) != OK or not j.data is Dictionary or int(j.data.get("schemaVersion", 0)) != 3: return {}
	return SB.ints(j.data)
func fresh() -> Dictionary: return {"schemaVersion": 3, "gold": 300, "dust": 0, "packs": 2, "winsTowardBonus": 0, "dailyWinGold": 0, "pityEpic": 0, "pityLeg": 0, "firstLegDone": false, "packsOpened": 0, "collection": {}, "overlordKills": {}, "etCleared": {}, "decks": {}, "stats": {}, "road": {"open": FIRST.duplicate(), "asked": false, "done": {}}}
func open(path := FILE) -> void:
	var t := FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""; s = parse(t)
	if s.is_empty():
		if t != "": # never written over before it is safe under another name
			DirAccess.copy_absolute(path, path + ".broken"); s = parse(FileAccess.get_file_as_string(path + ".prev")) if FileAccess.file_exists(path + ".prev") else {}; note = "restored" if s else "new"
		if s.is_empty(): s = fresh()
	heal(); write(path)
func write(path := FILE) -> bool:
	s["rev"] = int(s.get("rev", 0)) + 1; s["savedAt"] = int(Time.get_unix_time_from_system() * 1000)
	var f := FileAccess.open(path + ".new", FileAccess.WRITE)
	if f == null: return false
	f.store_string(JSON.stringify(s)); f.close()
	if FileAccess.file_exists(path): DirAccess.rename_absolute(path, path + ".prev") # a phone that dies in the middle still has one whole save
	return DirAccess.rename_absolute(path + ".new", path) == OK
const MATCH := "user://match.json"
func keep_match(d: Dictionary, path := MATCH) -> void: var f := FileAccess.open(path + ".new", FileAccess.WRITE); (f.store_string(JSON.stringify(d)) if f else null); (f.close() if f else null); DirAccess.rename_absolute(path + ".new", path)
func drop_match(path := MATCH) -> void: if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
func kept_match(path := MATCH) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(path)); return SB.ints(d) if d is Dictionary and d.get("v") == 1.0 else {}
func today() -> String: return Time.get_date_string_from_system()
# whatever is not usable is dropped: no screen can be locked by a pasted code
const WAS := ["Swordsman", "Magician", "Thief", "Archer", "Acolyte", "Merchant", "Novice", "Ninja", "Gunslinger"]
func heal() -> void:
	s.erase("chronicle")
	for k in ["gold", "dust", "packs", "winsTowardBonus", "dailyWinGold", "pityEpic", "pityLeg", "packsOpened", "tale"]: s[k] = maxi(0, int(s[k])) if s.get(k) is int or s.get(k) is float else 0
	for k in ["collection", "overlordKills", "decks", "etCleared", "stats", "classWins", "newCards", "lit"]:
		if not s.get(k) is Dictionary: s[k] = {}
	for id in s.collection.keys():
		var e = s.collection[id]
		if not A.data.cards.has(id) or not e is Dictionary: s.collection.erase(id); continue
		s.collection[id] = {"normal": maxi(0, int(e.get("normal", 0))), "golden": maxi(0, int(e.get("golden", 0)))}
	for id in s.newCards.keys():
		if not A.data.cards.has(id): s.newCards.erase(id)
	var moved := false
	if SB.T(s.get("free")): s.erase("road")
	elif not s.get("road") is Dictionary: # a save from before the road goes on it too (the owner, 1 Jan 2027: "for everybody"): with whom he has won, and who is on the Stair now, stays his; cards, decks, gold all stay
		moved = true; var with_: Array = classes().filter(func(k): return float(s.classWins.get(k, 0)) > 0.0); var run_ = s.get("etRun"); note = "road" if with_ and note == "" else note
		if run_ is Dictionary and run_.get("active"): with_.append(run_.get("classId", ""))
		s["road"] = {"open": with_, "asked": not with_.is_empty(), "done": {}}
	if s.has("road"): s["road"] = {"open": classes().filter(func(k): return k in FIRST or (s.road.get("open") is Array and k in s.road.open)), "lent": classes().filter(func(k): return s.road.get("lent") is Array and k in s.road.lent and not k in FIRST and not (s.road.get("open") is Array and k in s.road.open)), "asked": SB.T(s.road.get("asked")), "done": s.road.get("done") if s.road.get("done") is Dictionary else {}}
	var mine := given()
	for id in mine: # every card of the ready-made decks that are open to him belongs to the player
		var e: Dictionary = s.collection.get(id, {"normal": 0, "golden": 0})
		if e.normal + e.golden < mine[id]:
			if e.normal + e.golden == 0 and beginner() and s.road.asked: s.newCards[id] = 1
			e.normal = mine[id] - e.golden; s.collection[id] = e
	var l := []
	for d in s.get("deckList", []) if s.get("deckList") is Array else []:
		if d is Dictionary and d.get("id") and d.get("cards") is Dictionary and d.get("classId", "") in classes():
			for id in d.cards.keys():
				if not A.data.cards.has(id) or int(d.cards[id]) < 1: d.cards.erase(id)
			for w in WAS: # the classes got names of our own on 2 Jan 2027: what the game called a deck is called anew, a name the player wrote himself stays
				for st in ["", "Starter ", "Balanced ", "Aggro ", "Control ", "Custom "]: if str(d.get("name", "")) == st + w: d["name"] = st + str(A.data.heroes[d.classId].name)
			l.append(d)
	s["deckList"] = l
	if l.is_empty():
		for k in (FIRST if beginner() else ["swordsman", "clockwright"]): _starter(k)
	if moved:
		for k in FIRST:
			if not s.deckList.any(func(d): return d.classId == k) and (s.deckList.size() < MAX_DECKS or k == FIRST[0]): _starter(k)
	if beginner():
		for k in s.road.lent:
			if not s.deckList.any(func(d): return d.classId == k and playable(d)): _starter(k)
	if deck().is_empty(): s["selectedDeckId"] = s.deckList[0].id
	if not usable(deck().classId):
		var ready_: Array = s.deckList.filter(func(d): return usable(d.classId)); ready_.sort_custom(func(a, b): return playable(a) and not playable(b))
		if ready_: s["selectedDeckId"] = ready_[0].id
	var run = s.get("etRun")
	if run and not (run is Dictionary and run.get("classId", "") in classes() and run.get("boss", "") in A.data.bosses): s.erase("etRun")
	if s.get("lastDay", "") != today() or not s.get("quests") is Array or s.quests.is_empty():
		s["lastDay"] = today(); s["dailyWinGold"] = 0; s["quests"] = QUESTS.map(func(q): var x: Dictionary = q.duplicate(); x["prog"] = 0; x["done"] = false; return x)
func code() -> String: return Marshalls.utf8_to_base64(JSON.stringify(s))
func take_code(t: String) -> bool:
	var n := parse(Marshalls.base64_to_utf8(t.strip_edges())) if RegEx.create_from_string("^[A-Za-z0-9+/=\\s]{40,}$").search(t) else {}
	if n.is_empty(): return false
	s = n; heal(); return write()

# ---------- cards ----------
func classes() -> Array: return A.data.heroes.keys().filter(func(k): return A.data.heroes[k].get("selectable", false))
func rarity(id: String) -> String: return CardFace.rarity(A.data.cards[id], id)
func cap(id: String) -> int: return 1 if rarity(id) == "legend" else 2
func owned(id: String) -> int: var e = s.collection.get(id); return int(e.normal + e.golden) if e else 0
func in_packs(id: String) -> bool: var c: Dictionary = A.data.cards[id]; return not (c.type == "quest" or c.get("token") or c.get("overlordDrop") or id.begins_with("tok_") or id.begins_with("sig_"))
func collectible(id: String) -> bool: return in_packs(id) or A.data.cards[id].get("overlordDrop", false)
func add(id: String, golden := false) -> Dictionary: # never past the cap: what is too much becomes dust
	var e: Dictionary = s.collection.get(id, {"normal": 0, "golden": 0}); var had: int = e.normal + e.golden
	if had >= cap(id): var d: int = E.dust.disenchant[rarity(id)]["golden" if golden else "normal"]; s.dust += d; return {"new": false, "dust": d}
	e["golden" if golden else "normal"] += 1; s.collection[id] = e
	if had == 0: s.newCards[id] = 1
	return {"new": had == 0, "dust": 0}
func price(id: String) -> int: return E.dust.craft[rarity(id)].normal
func worth(id: String) -> int: var e = s.collection.get(id); return E.dust.disenchant[rarity(id)]["normal" if e and e.normal > 0 else "golden"]
func can_make(id: String) -> bool: return not A.data.cards[id].get("overlordDrop") and in_packs(id) and owned(id) < cap(id) and s.dust >= price(id)
func can_grind(id: String) -> bool: return owned(id) > kept.get(id, 0)
func make(id: String) -> bool:
	if not can_make(id): return false
	s.dust -= price(id); add(id); return write()
# a golden copy: where all copies are owned already a plain one is melted down for it
func gold_price(id: String) -> int: return E.dust.craft[rarity(id)].golden
func gilded(id: String) -> int: var e = s.collection.get(id); return int(e.golden) if e else 0
func can_gild(id: String) -> bool: return not A.data.cards[id].get("overlordDrop") and in_packs(id) and gilded(id) < cap(id) and s.dust >= gold_price(id)
func gild(id: String) -> bool:
	if not can_gild(id): return false
	s.dust -= gold_price(id); var e: Dictionary = s.collection.get(id, {"normal": 0, "golden": 0})
	if e.normal + e.golden >= cap(id): e.normal -= 1; s.dust += int(E.dust.disenchant[rarity(id)].normal)
	e.golden += 1; s.collection[id] = e; return write()
func grind(id: String) -> int:
	if not can_grind(id): return 0
	var g := worth(id); var e: Dictionary = s.collection[id]; e["normal" if e.normal > 0 else "golden"] -= 1; s.dust += g
	for d in s.deckList: # a deck never holds more than the player owns
		if d.cards.has(id) and not (d.get("starter") and lent(d.classId)):
			d.cards[id] = mini(d.cards[id], owned(id))
			if d.cards[id] < 1: d.cards.erase(id)
	write(); return g

# ---------- the road of a new player (the owner, 29 Dec 2026) ----------
# He begins with three easy Heroes and their balanced decks. Who is beaten lends his deck of thirty; one win WITH it and the Hero and all its cards are his for good (the owner, 1 Jan 2027: one should play the deck oneself first). There are no class levels: the wins are the level. Wins with a Hero open his fast deck, his slow deck, building decks of one's own, and at 25 the Golden Hero (this one for everybody).
# Everybody goes this way, a save from before as well (see heal). Only who presses "I know card games: open everything" is free of it (`open_all`, "free" in the save).
const FIRST := ["swordsman", "magician", "archer"]; const LATE := ["clockwright", "glasswright", "infernal_chef", "grave_conductor"]; const LATE_AT := 6 # these four have points of their own to learn: they come when six Heroes are won
const STEPS := {"aggro": 2, "control": 4, "build": 6, "golden": 25}
const TASKS := [["first", 0, 100], ["words", 1, 0], ["hero", 1, 0], ["aggro", 0, 100], ["floor", 2, 0], ["build", 3, 0]] # what, packs, gold
func beginner() -> bool: return s.get("road") is Dictionary
func opened(k: String) -> bool: return not beginner() or k in s.road.open
func lent(k: String) -> bool: return beginner() and k in s.road.get("lent", []) and not k in s.road.open # beaten, but not yet played with
func usable(k: String) -> bool: return opened(k) or lent(k)
func may_meet(k: String) -> bool: return usable(k) or not k in LATE or s.road.open.size() >= LATE_AT
func wins(k: String) -> int: return int(s.classWins.get(k, 0))
func reached(k: String, what: String) -> bool: # what: balanced, aggro, control, build, golden
	if what == "golden": return wins(k) >= STEPS.golden
	return opened(k) and (not beginner() or wins(k) >= STEPS.get(what, 0))
func next_step(k: String) -> String: # "" = nothing more
	for q in (["aggro", "control", "build", "golden"] if beginner() else ["golden"]):
		if wins(k) < STEPS[q]: return q
	return ""
func given() -> Dictionary:
	if not beginner(): return kept
	var o := {}
	for k in s.road.open:
		for q in recipes(k):
			if reached(k, q):
				for id in recipes(k)[q]: o[id] = maxi(o.get(id, 0), int(recipes(k)[q][id]))
	return o
func open_all() -> void: s["free"] = true; s.erase("road"); heal(); write()
func begin(k: String) -> void: # the first Hero is chosen
	s.road["asked"] = true
	for d in s.deckList:
		if d.classId == k: s["selectedDeckId"] = d.id
	write()
func lend(k: String) -> void:
	if usable(k): return
	s.road.lent = s.road.get("lent", []) + [k]
	if not s.deckList.any(func(d): return d.classId == k and d.get("starter")): _starter(k)
	heal()
func win_hero(k: String) -> void:
	if opened(k): return
	s.road.open.append(k); s.road.lent = s.road.get("lent", []).filter(func(x): return x != k); heal()
func task(k: String) -> Dictionary: # one of the first steps is done: its reward, once
	if not beginner() or s.road.done.has(k): return {}
	var q: Array = TASKS.filter(func(x): return x[0] == k)[0]; s.road.done[k] = 1; s.packs += q[1]; s.gold += q[2]; write(); return {"name": task_name(k), "packs": q[1], "gold": q[2]}
func task_name(k: String) -> String: return {"first": A.L("Play your first match", "เล่นแมตช์แรก"), "words": A.L("Learn 5 words in the training hall", "เรียน 5 คำในห้องฝึก"), "hero": A.L("Win a new Hero", "ปลดล็อคฮีโร่ตัวใหม่"), "aggro": A.L("Open a fast deck", "เปิดเด็คบุกเร็ว"), "floor": A.L("Beat a boss of the Long Stair", "ชนะบอสบันได 1 ตัว"), "build": A.L("Open deck building", "เปิดการจัดเด็คเอง")}[k]

# ---------- card backs: earned on the way up, only for the eye ----------
const BACKS := ["stair", "lantern", "rose", "ember", "frost", "clock", "summit"]
func back_open(k: String) -> bool:
	var sec: int = {"rose": 1, "ember": 2, "frost": 3, "summit": 4}.get(k, 0)
	if sec: return A.data.bosses.all(func(b): return int(A.data.heroes[b].get("etSec", 1)) != sec or s.etCleared.has(b))
	return k != "clock" or int(s.stats.get("wins", 0)) >= 20
func back_how(k: String) -> String: return {"clock": A.L("Win 20 matches", "ชนะครบ 20 แมตช์"), "rose": A.L("Clear the Lower Stair", "ผ่านบันไดช่วงล่างครบ"), "ember": A.L("Clear the Middle Stair", "ผ่านบันไดช่วงกลางครบ"), "frost": A.L("Clear the Upper Stair", "ผ่านบันไดช่วงบนครบ"), "summit": A.L("Clear the Summit", "ผ่านยอดบันไดครบ")}.get(k, "")
func back() -> String: var k = s.get("back", "stair"); return k if k in BACKS and back_open(k) else "stair"
static func back_pic(k: String) -> String: return "res://art/back_nightstair.webp" if k == "stair" else "res://art/kit/back_%s.webp" % k

# ---------- packs ----------
func buy_pack() -> bool:
	if s.gold < E.pack: return false
	s.gold -= E.pack; s.packs += 1; return write()
func open_pack() -> Array: # five cards: [{id, rarity, golden, new, dust}]
	if s.packs < 1: return []
	s.packs -= 1; var l := roll(s, randf)
	for x in l: x.merge(add(x.id, x.golden))
	write(); return l
func roll(st: Dictionary, rand: Callable) -> Array: # the same steps in the same order as rollCardPack, so that the same dice give the same pack
	var pools := {"common": [], "rare": [], "epic": [], "legend": []}
	for id in A.data.cards:
		if in_packs(id): pools[rarity(id)].append(id)
	st["pityEpic"] = int(st.get("pityEpic", 0)) + 1; st["pityLeg"] = int(st.get("pityLeg", 0)) + 1; var rs := []
	for i in 5: var r: float = rand.call(); rs.append("legend" if r < 0.0102 else "epic" if r < 0.0562 else "rare" if r < 0.2842 else "common")
	if not "legend" in rs and st.pityLeg >= (E.pity.LEGEND_REGULAR_PACKS if st.get("firstLegDone") else E.pity.LEGEND_FIRST_PACKS): rs[0] = "legend"
	var ci := rs.find("common")
	if not "epic" in rs and st.pityEpic >= E.pity.EPIC_MAX_PACKS: rs[ci if ci >= 0 else 1] = "epic"
	if rs.count("common") == 5: rs[0] = "rare"
	if "legend" in rs: st["pityLeg"] = 0; st["firstLegDone"] = true
	if "epic" in rs: st["pityEpic"] = 0
	for i in range(4, 0, -1): var j := int(rand.call() * (i + 1)); var t = rs[i]; rs[i] = rs[j]; rs[j] = t
	var out := []
	for r in rs:
		var pool: Array = pools[r] if pools[r].size() else pools.common
		if r == "legend":
			var un := pool.filter(func(id): return not st.get("collection", {}).has(id) and not out.any(func(p): return p.id == id))
			if un.size(): pool = un
		var id: String = pool[int(rand.call() * pool.size())]; out.append({"id": id, "rarity": r, "golden": rand.call() < E.foil[r]})
	st["packsOpened"] = int(st.get("packsOpened", 0)) + 1; return out

# ---------- decks ----------
func recipes(k: String) -> Dictionary: var r := {"balanced": A.data.heroes[k].deck}; r.merge(A.data.decks.get(k, {})); return r
func deck(id = null) -> Dictionary:
	for d in s.get("deckList", []):
		if d.id == (id if id != null else s.get("selectedDeckId", "")): return d
	return {}
func count(d: Dictionary) -> int: return d.get("cards", {}).values().reduce(func(a, b): return a + int(b), 0)
func table(d: Dictionary) -> Array: # as it goes into a match: golden copies first
	var l := []
	for id in d.cards:
		var e: Dictionary = s.collection.get(id, {})
		for i in int(d.cards[id]): l.append({"id": id, "golden": true} if i < int(e.get("golden", 0)) else id)
	return l
func list(d: Dictionary) -> Array:
	var l := []
	for id in d.cards:
		for i in int(d.cards[id]): l.append(id)
	return l
func fits(k: String, id: String) -> bool: return collectible(id) and A.data.cards[id].get("cardClass", "neutral") in [k, "neutral"]
func playable(d: Dictionary) -> bool: return usable(d.classId) and count(d) == DECK_SIZE and ((lent(d.classId) and SB.T(d.get("starter"))) or d.cards.keys().all(func(id): return fits(d.classId, id) and d.cards[id] <= mini(cap(id), owned(id))))
func _id() -> String: return "d%x%x" % [int(Time.get_unix_time_from_system() * 1000), randi() % 65536]
func _starter(k: String) -> Dictionary: var h: Dictionary = A.data.heroes[k]; var d := {"id": _id(), "name": "Starter %s" % h.get("className", h.name), "classId": k, "cards": h.deck.duplicate(), "starter": true}; s.deckList.append(d); return d
func new_deck(k: String, style := "") -> Dictionary: # style: "" = empty, balanced, aggro, control
	if s.deckList.size() >= MAX_DECKS: return {}
	var h: Dictionary = A.data.heroes[k]; var d := {"id": _id(), "name": "%s %s" % [style.capitalize() if style else "Custom", h.get("className", h.name)], "classId": k, "cards": recipes(k)[style].duplicate() if style else {}}
	s.deckList.append(d); s["selectedDeckId"] = d.id; write(); return d
func drop_deck(id: String) -> void: s.deckList = s.deckList.filter(func(d): return d.id != id); heal(); write()
func pick(id: String) -> void: s["selectedDeckId"] = id; write()
func why_not(d: Dictionary, id: String) -> String: # "" = one more copy may go in
	if not fits(d.classId, id): return A.L("This class cannot use it", "คลาสนี้ใช้ใบนี้ไม่ได้")
	if owned(id) <= d.cards.get(id, 0): return A.L("You own no more copies", "มีใบนี้ไม่พอ") if d.cards.get(id, 0) < cap(id) else A.L("No more copies allowed", "ใส่ครบจำนวนแล้ว")
	if d.cards.get(id, 0) >= cap(id): return A.L("No more copies allowed", "ใส่ครบจำนวนแล้ว")
	return A.L("The deck is full", "เด็คเต็มแล้ว") if count(d) >= DECK_SIZE else ""
func fill(d: Dictionary) -> void: # the rest from the class's own starter list, then by cost
	var pool: Array = A.data.cards.keys().filter(func(id): return fits(d.classId, id) and not A.data.cards[id].get("overlordDrop")); pool.sort_custom(func(a, b): return [A.data.cards[a].cost, a] < [A.data.cards[b].cost, b])
	for id in A.data.heroes[d.classId].deck.keys() + pool:
		while why_not(d, id) == "": d.cards[id] = d.cards.get(id, 0) + 1

# ---------- after a match, and the Long Stair ----------
const MARKS := [25, 50, 75, 100, 101]
func reward(won: bool, foe: String, drill := false, me := "") -> Dictionary: # drill: a boss fought for practice; me: with which Hero. open: what this match has opened [[what, Hero]]
	var r := {"gold": 0, "items": [], "card": "", "open": [], "tasks": []}; var boss: bool = foe in A.data.bosses; r.tasks.append(task("first"))
	if not won: r.tasks = r.tasks.filter(func(q): return q.size() > 0); return r
	if me in classes() and not (boss and drill):
		s.classWins[me] = wins(me) + 1
		if lent(me): win_hero(me); r.open.append(["hero", me]); r.tasks.append(task("hero"))
		for q in STEPS:
			if wins(me) == STEPS[q] and (beginner() or q == "golden"):
				r.open.append([q, me])
				if q in ["aggro", "build"]: r.tasks.append(task(q))
	if beginner() and foe in classes() and not usable(foe): lend(foe); r.open.append(["lend", foe])
	if boss and not drill: r.tasks.append(task("floor"))
	r.tasks = r.tasks.filter(func(q): return q.size() > 0); heal(); s.stats["wins"] = int(s.stats.get("wins", 0)) + 1
	if not (boss and drill):
		s.winsTowardBonus += 1
		if s.winsTowardBonus >= 3:
			s.winsTowardBonus = 0; var g := mini(E.three, E.daily - s.dailyWinGold)
			if g > 0: s.dailyWinGold += g; r.gold += g; r.items.append([A.L("3 wins", "ชนะครบ 3 ครั้ง"), g])
		if boss:
			var g := 5 if s.overlordKills.get(foe, 0) else 50 if int(A.data.heroes[foe].get("etFloor", 0)) in MARKS else 25
			s.overlordKills[foe] = int(s.overlordKills.get(foe, 0)) + 1; s.etCleared[foe] = int(s.etCleared.get(foe, 0)) + 1; r.gold += g; r.items.append([A.L("Stair", "ผ่านชั้น"), g])
			if randf() < E.drop: r.card = _drop(foe)
	for q in s.quests:
		if not q.done and (q.kind == "et_win" and boss or q.kind == "win" and not (boss and drill)):
			q.prog += 1
			if q.prog >= q.goal: q.done = true; r.gold += q.reward; r.items.append([quest_name(q), int(q.reward)])
	s.gold += r.gold; write(); return r
func _drop(foe: String) -> String:
	for id in A.data.cards:
		if A.data.cards[id].get("overlordBossKey", "") == foe:
			var golden: bool = randf() < E.golden; var e: Dictionary = s.collection.get(id, {"normal": 0, "golden": 0})
			if golden and e.golden == 0 and e.normal > 0: e.normal -= 1; e.golden += 1; s.collection[id] = e; s.dust += E.dust.disenchant.legend.normal
			else: add(id, golden)
			return id
	return ""
func quest_name(q: Dictionary) -> String: return {"dq_win2": A.L("Win 2 matches", "ชนะ 2 แมตช์"), "dq_et1": A.L("Defeat 1 boss of the Long Stair", "ปราบบอสบันได 1 ตัว"), "dq_win5": A.L("Win 5 matches", "ชนะ 5 แมตช์")}.get(q.id, q.name)
func floors() -> Array: var l: Array = A.data.bosses.duplicate(); var H: Dictionary = A.data.heroes; l.sort_custom(func(a, b): return [int(H[a].get("etFloor", 0)), str(H[a].get("etFloorLabel", ""))] < [int(H[b].get("etFloor", 0)), str(H[b].get("etFloorLabel", ""))]); return l
func climb() -> Dictionary: # state: active | ready | rest
	var r = s.get("etRun"); if not r: return {"state": "ready"}
	if r.get("active"): return {"state": "active", "boss": r.boss, "run": r}
	var next := int(r.get("startedAt", 0)) + int(E.rest_days) * 86400000; return {"state": "rest", "left": next - int(Time.get_unix_time_from_system() * 1000)} if next > Time.get_unix_time_from_system() * 1000 else {"state": "ready"}
func next_floor() -> String: # where the climb goes on, or would begin
	if s.get("etRun") and s.etRun.get("active"): return s.etRun.boss
	for k in floors():
		if not s.etCleared.has(k): return k
	return floors()[0]
func start_climb(d: Dictionary) -> void:
	s["etRun"] = {"active": true, "startedAt": int(Time.get_unix_time_from_system() * 1000), "classId": d.classId, "deckId": d.id, "boss": next_floor(), "wins": 0, "inMatch": false}; write()
func climbed(won: bool) -> void:
	var r: Dictionary = s.etRun
	if won: var o := floors(); r["wins"] = int(r.get("wins", 0)) + 1; r["boss"] = o[(o.find(r.boss) + 1) % o.size()]
	else: r["active"] = false; r["endedAt"] = int(Time.get_unix_time_from_system() * 1000)
	r["inMatch"] = false; write()
