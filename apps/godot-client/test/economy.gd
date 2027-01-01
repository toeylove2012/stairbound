extends Node
# -- --economy: the pack rolls of save.gd against those of economy.js (tools/godot-engine/economy.mjs writes /tmp/economy.json), and the save on its own file.
var main: Node; var bad := 0
func ok(what: String, yes: bool) -> void: if not yes: bad += 1; print("WRONG: ", what)
func _road() -> void: # a new player's way: what is shut, what opens it, and that nothing is ever taken away
	ok("three Heroes", Save.beginner() and Save.classes().filter(func(k): return Save.opened(k)) == ["swordsman", "magician", "archer"]); Save.begin("magician"); ok("his choice", Save.deck().classId == "magician" and Save.playable(Save.deck()))
	ok("only the balanced deck", Save.reached("magician", "balanced") and not Save.reached("magician", "aggro") and not Save.reached("magician", "build") and not Save.reached("thief", "balanced") and not Save.may_meet("infernal_chef")); var r := Save.reward(false, "thief", true, "magician"); ok("a lost match opens nothing but the first step", r.open.is_empty() and r.tasks.size() == 1 and not Save.opened("thief") and Save.wins("magician") == 0)
	r = Save.reward(true, "thief", true, "magician"); ok("who is beaten lends his deck", r.open == [["lend", "thief"]] and Save.lent("thief") and not Save.opened("thief") and Save.s.road.open.size() == 3 and Save.s.deckList.any(func(d): return d.classId == "thief" and Save.playable(d))); var own_: Array = A.data.heroes.thief.deck.keys().filter(func(id): return Save.owned(id) < int(A.data.heroes.thief.deck[id])); ok("the cards are not his yet", not own_.is_empty()); var c0 := Save.code(); Save.take_code(c0); ok("the loan is in the save", Save.lent("thief")); Save.reward(false, "magician", true, "thief"); ok("a lost match leaves the loan", Save.lent("thief")); r = Save.reward(true, "magician", true, "thief"); ok("one win with it: his for good", r.open == [["hero", "thief"]] and r.tasks.size() == 1 and Save.opened("thief") and not Save.lent("thief") and own_.all(func(id): return Save.owned(id) >= int(A.data.heroes.thief.deck[id])) and Save.s.deckList.filter(func(d): return d.classId == "thief").size() == 1); r = Save.reward(true, "thief", true, "magician"); ok("two wins: the fast deck", r.open == [["aggro", "magician"]] and Save.reached("magician", "aggro") and not Save.reached("thief", "aggro")); var d := Save.new_deck("magician", "aggro"); ok("its cards are there", Save.playable(d)); Save.drop_deck(d.id)
	for i in 4: r = Save.reward(true, "swordsman", true, "magician")
	ok("six wins: decks of his own", r.open == [["build", "magician"]] and Save.reached("magician", "control")); for k in ["acolyte", "striker"]: Save.reward(true, k, true, "archer"); Save.reward(true, "swordsman", true, k)
	ok("six Heroes: the four others come", Save.s.road.open.size() == 6 and Save.may_meet("infernal_chef")); ok("a boss for practice counts for nothing", Save.reward(true, Save.floors()[0], true, "archer").open.is_empty() and Save.wins("archer") == 2)
	Save.s.classWins["magician"] = 24; r = Save.reward(true, "swordsman", true, "magician"); ok("the Golden Hero", r.open == [["golden", "magician"]] and Save.reached("magician", "golden")); var c := Save.code(); Save.open_all(); ok("everything open", not Save.beginner() and Save.reached("ninja", "build") and Save.wins("magician") == 25); Save.take_code(c); ok("the way is in the save", Save.beginner() and Save.s.road.open.size() == 6)
	Save.open_all(); Save.s.dust = 4000; var id := "sw_orc_warrior"; Save.s.collection[id] = {"normal": 2, "golden": 0}; ok("golden press", Save.gild(id) and Save.s.collection[id] == {"normal": 1, "golden": 1} and Save.s.dust == 4000 - Save.gold_price(id) + int(A.data.econ.dust.disenchant[Save.rarity(id)].normal)); ok("golden twice, then no more", Save.gild(id) and not Save.gild(id) and Save.owned(id) == 2)
	Save.s = Save.fresh(); Save.s.erase("road"); Save.heal(); ok("a save from before, never won: as new", Save.beginner() and not Save.s.road.asked and Save.s.road.open.size() == 3)
	Save.open_all(); Save.s.erase("free"); Save.s.gold = 4321; Save.s.classWins = {"ninja": 7.0, "magician": 2}; Save.s.collection["gls_grand_kaleidoscope"] = {"normal": 1, "golden": 0}; var n_ := Save.new_deck("ninja", "balanced"); var l_ := Save.new_deck("glasswright", "balanced"); var had: int = Save.s.deckList.size(); var old: Dictionary = Save.s.collection.duplicate(true); Save.note = ""; Save.heal()
	ok("a save from before: who he has won with stays", Save.s.road.open.size() == 4 and Save.opened("ninja") and Save.reached("ninja", "build") and not Save.opened("glasswright") and Save.s.road.asked and Save.note == "road")
	ok("nothing of it is lost", Save.s.gold == 4321 and Save.s.deckList.size() >= had and Save.s.deckList.any(func(d): return d.id == l_.id) and old.keys().all(func(k): return Save.owned(k) >= int(old[k].normal + old[k].golden))); ok("a shut Hero's deck waits", not Save.playable(l_) and Save.playable(n_) and Save.opened(Save.deck().classId) and Save.playable(Save.deck()))
	ok("every first Hero has a deck", Save.FIRST.all(func(k): return Save.s.deckList.any(func(d): return d.classId == k))); Save.reward(true, "glasswright", true, "ninja"); ok("lent, the old deck is ready", Save.lent("glasswright") and Save.playable(l_)); Save.reward(true, "ninja", true, "glasswright"); ok("won back", Save.opened("glasswright") and Save.playable(l_)); Save.note = ""; var c2 := Save.code(); Save.take_code(c2); ok("moved once only", Save.note == "" and Save.opened("glasswright"))
	Save.open_all(); Save.take_code(Save.code()); ok("open stays open", not Save.beginner() and Save.classes().all(func(k): return Save.opened(k) and Save.reached(k, "build")))
	Save.s = Save.fresh(); Save.open_all() # the rest is counted from a clean day
func _ready() -> void:
	var j: Dictionary = SB.ints(JSON.parse_string(FileAccess.get_file_as_string(main.arg.get("file", "/tmp/economy.json")))); var st := {"collection": {}}; var n := 0; var dice: Array = j.dice; var at := [0]
	for p in j.packs:
		var l := Save.roll(st, func(): at[0] += 1; return dice[at[0] - 1])
		for i in 5: ok("pack %d card %d: %s / %s" % [n, i, l[i], p[i]], l[i].id == p[i].id and l[i].rarity == p[i].rarity and l[i].golden == p[i].golden); st.collection[l[i].id] = 1
		n += 1
	print("packs %d, dice %d of %d" % [n, at[0], dice.size()])
	var F := "user://save_test.json"
	for x in ["", ".prev", ".broken", ".new"]: DirAccess.remove_absolute(F + x)
	Save.open(F); var s: Dictionary = Save.s
	ok("a new player", s.gold == 300 and s.packs == 2 and s.deckList.size() == 3 and Save.playable(Save.deck()))
	_road(); s = Save.s; s.gold = 300; s.packs = 2; s.dust = 0
	for k in Save.classes():
		for q in Save.recipes(k):
			var d := Save.new_deck(k, q); ok("%s %s is playable" % [k, q], Save.playable(d)); Save.drop_deck(d.id)
	var c := Save.new_deck("ninja"); Save.fill(c); ok("filled deck", Save.playable(c) and Save.why_not(c, c.cards.keys()[0]) != ""); ok("a card of another class", Save.why_not(c, "mg_fire_ball") != "")
	s.gold = 250; ok("buy", Save.buy_pack() and s.gold == 150 and s.packs == 3); var l := Save.open_pack(); ok("open", l.size() == 5 and s.packs == 2)
	var own: Array = A.data.cards.keys().filter(func(id): return Save.in_packs(id) and Save.owned(id) == 0); s.dust = 1600
	if own: ok("craft", Save.make(own[0]) and Save.owned(own[0]) == 1); var was: int = s.dust; ok("grind", Save.grind(own[0]) == s.dust - was and Save.owned(own[0]) == 0)
	ok("a starter card stays", Save.grind(Save.kept.keys()[0]) == 0)
	for i in 3: Save.reward(true, "archer")
	ok("three wins, one quest: %d" % s.gold, s.gold == 150 + 10 + 50); var b: String = Save.floors()[0]; Save.start_climb(Save.deck()); ok("climb", Save.climb().boss == b); var g: int = s.gold; Save.reward(true, b); Save.climbed(true); ok("floor 1: %d" % (s.gold - g), s.gold - g == 125 and Save.climb().boss == Save.floors()[1])
	Save.climbed(false); ok("rest", Save.climb().state == "rest"); var code := Save.code(); Save.write(F); s.gold = 0; ok("code", Save.take_code(code) and Save.s.gold > 0); ok("no code", not Save.take_code("hello") and not Save.take_code("A".repeat(60)))
	Save.s.gold = 777; Save.write(F); Save.write(F); FileAccess.open(F, FileAccess.WRITE).store_string("{\"gold\": 3"); Save.open(F); ok("broken save: %s %d" % [Save.note, Save.s.gold], Save.note == "restored" and Save.s.gold == 777 and FileAccess.file_exists(F + ".broken"))
	print("ECONOMY differences ", bad); get_tree().quit(1 if bad else 0)
