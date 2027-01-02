extends Node
# -- --rooms --out=/dir [--th]: walks through every room of the tower with a save of its own and takes a picture of each.
var main: Node; var n := 0
func shot(k: String) -> void:
	await get_tree().create_timer(0.7).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/%02d_%s.jpg" % [main.arg.get("out", "."), n, k], 0.9); n += 1; print("room ", k)
func _road(P: Pages) -> void: # --rooms --road: the way of a new player, page by page
	main._menu(); await shot("menu"); Road.welcome(P); await shot("welcome"); Save.begin("magician"); Road.ready_(P, "magician"); await shot("ready"); main.foe = Road.rival(); P.play(); await shot("play"); Road.heroes(P); await shot("heroes"); Road.track(P, "magician"); await shot("track"); Road.track(P, "infernal_chef"); await shot("track_shut"); P.new_deck(); await shot("new_deck"); P._style("magician"); await shot("style"); P.library(); await shot("library"); Road.steps(P); await shot("steps")
	main.me = "magician"; main.foe = "thief"; Save.s.classWins["magician"] = 1; P.goal = ""; P.landing(0, Save.reward(true, "thief", true, "magician")); await shot("won"); for k in Save.STEPS.golden: Save.s.classWins["magician"] = k; 
	P.landing(0, Save.reward(true, "swordsman", true, "magician")); await shot("golden"); Road.track(P, "magician"); await shot("track_golden"); P.press("mg_fire_ball", true); await shot("press_gold"); main._menu(); await shot("menu2")
	main.foe = "swordsman"; main.arg["auto"] = "1"; main.duel(Save.deck(), "swordsman", ""); await get_tree().create_timer(0.5).timeout
	while main.ui != null: await get_tree().process_frame
	await get_tree().create_timer(9.0).timeout; await shot("table_golden"); print("ROOMS ", n); get_tree().quit()
func _ready() -> void:
	var P: Pages = main.pages; A.th = main.arg.has("th"); A.tune = false; var F := "user://save_rooms.json"; DirAccess.remove_absolute(F); Save.open(F); Save.s.gold = 640; Save.s.packs = 3; Save.s.dust = 2100; seed(4)
	if main.arg.has("road"): await _road(P); return
	if main.arg.has("loan"): # a Hero is beaten, his deck is tried, it is won
		Save.begin("magician"); main.me = "magician"; main.foe = "thief"; var r := Save.reward(true, "thief", true, "magician"); P.landing(0, r); await shot("lent"); Road.trial(P, "thief"); await shot("meet"); P.play(); await shot("play"); Road.heroes(P); await shot("heroes"); Road.track(P, "thief"); await shot("track")
		for k in (Save.classes() if main.arg.has("all") else []): await Road.meet(P, k); await shot("meet_" + k)
		main.me = "thief"; main.foe = "magician"; r = Save.reward(true, "magician", true, "thief"); P.landing(0, r)
		for i in 6: await shot("yours")
		P.box.find_children("*", "Button", false, false)[-1].pressed.emit(); await shot("won"); get_tree().quit(); return
	if main.arg.has("old"): # a save from before the road: what its owner sees
		Save.open_all(); Save.s.erase("free"); Save.s.classWins = {"ninja": 7, "magician": 2}; Save.new_deck("ninja", "balanced"); Save.new_deck("glasswright", "balanced"); Save.heal(); main._menu(); await shot("menu"); P.play(); await shot("play"); Road.heroes(P); await shot("heroes"); P.library(); await shot("library"); get_tree().quit(); return
	Save.open_all()
	if main.arg.has("climb"): # the whole way: deck, boss, landing, next floor, by the bot
		P.stair(); await shot("stair"); P.play("climb"); await shot("deck")
		for i in 2:
			P._sit(); await get_tree().create_timer(1.0).timeout
			while not main.m or not is_instance_valid(main.m) or main.m.stage == null: await get_tree().process_frame
			main.m.auto = true; Engine.time_scale = 12.0; Engine.max_fps = 0
			while not main.over:
				if is_instance_valid(main.m) and main.m.modal:
					var l: Array = main.m.modal.find_children("*", "Button", true, false).filter(func(b): return not b.disabled)
					if l.size(): l[-1].pressed.emit()
				await get_tree().process_frame
			Engine.time_scale = 1.0; await shot("landing"); print("climb ", Save.climb(), " gold ", Save.s.gold)
			if Save.climb().state != "active": break
			P._onward(true); await shot("next")
		get_tree().quit(); return
	A.learnt = {"battlecry": true, "rush": true}; main._menu(); await shot("menu"); main._wheel(); await shot("wheel"); P.credits(); await shot("credits"); (get_tree().quit() if main.arg.has("credits") else null); P.hall("attack"); await shot("hall"); P.hall("guard"); await shot("hall2"); P.library(); await shot("library"); P.tab = "magician"; P.mana_ = -1; P.library(Save.deck("%s" % Save.s.deckList[0].id).duplicate(true)); await shot("deck"); P.library(); P.press("lord_ifrit" if A.data.cards.has("lord_ifrit") else "mg_fire_ball"); await shot("press")
	P.new_deck(); await shot("new_deck"); P._style("ninja"); await shot("style"); P.stall(); await shot("stall"); P.parcel(); await shot("parcel"); await P._cut(P.box.get_node("parcel")); await get_tree().create_timer(0.7).timeout; await shot("cards_down")
	for i in 5: var b: Button = P.box.find_child("turn%d" % i, false, false); b.pressed.emit(); await get_tree().create_timer(0.5).timeout
	await shot("cards_up"); P.play(); await shot("play"); P.backs(); await shot("backs"); P.stair(); await shot("stair"); P.play("climb"); await shot("climb")
	main.foe = Save.floors()[0]; P.goal = "climb"; Save.start_climb(Save.deck()); P.landing(0, Save.reward(true, main.foe)); await shot("lit"); P.landing(0, Save.reward(true, main.foe)); await shot("victory"); P.landing(1, {}); await shot("defeat"); P.goal = ""; main.foe = "thief"; P.landing(0, {}); await shot("won"); P.codes(); await shot("codes"); print("ROOMS ", n); get_tree().quit()
