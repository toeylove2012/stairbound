extends Node
# -- --economy: the pack rolls of save.gd against those of economy.js (tools/godot-engine/economy.mjs writes /tmp/economy.json), and the save on its own file.
var main: Node; var bad := 0
func ok(what: String, yes: bool) -> void: if not yes: bad += 1; print("WRONG: ", what)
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
	ok("a new player", s.gold == 300 and s.packs == 2 and s.deckList.size() == 2 and Save.playable(Save.deck()))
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
