extends Node
# -- --rooms --out=/dir [--th]: walks through every room of the tower with a save of its own and takes a picture of each.
var main: Node; var n := 0
func shot(k: String) -> void:
	await get_tree().create_timer(0.7).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/%02d_%s.jpg" % [main.arg.get("out", "."), n, k], 0.9); n += 1; print("room ", k)
func _ready() -> void:
	var P: Pages = main.pages; A.th = main.arg.has("th"); A.tune = false; var F := "user://save_rooms.json"; DirAccess.remove_absolute(F); Save.open(F); Save.s.gold = 640; Save.s.packs = 3; Save.s.dust = 2100; seed(4)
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
		P.chronicle(); await shot("chronicle"); get_tree().quit(); return
	main._menu(); await shot("menu"); P.library(); await shot("library"); P.tab = "magician"; P.mana_ = -1; P.library(Save.deck("%s" % Save.s.deckList[0].id).duplicate(true)); await shot("deck"); P.library(); P.press("lord_ifrit" if A.data.cards.has("lord_ifrit") else "mg_fire_ball"); await shot("press")
	P.new_deck(); await shot("new_deck"); P._style("ninja"); await shot("style"); P.stall(); await shot("stall"); P.parcel(); await shot("parcel"); var pk: TextureRect = P.box.find_children("*", "TextureRect", false, false)[-1]; await P._cut(pk); await shot("cards_down")
	for i in 5: var b: Button = P.box.find_child("turn%d" % i, false, false); b.pressed.emit(); await get_tree().create_timer(0.5).timeout
	await shot("cards_up"); P.play(); await shot("play"); P.stair(); await shot("stair"); P.play("climb"); await shot("climb")
	for i in 7: P.note("ninja" if i % 2 else "archer", "thief", i % 3 % 2, 9 + i)
	P.chronicle(); await shot("chronicle"); main.foe = Save.floors()[0]; P.goal = "climb"; Save.start_climb(Save.deck()); P.landing(0, Save.reward(true, main.foe)); await shot("victory"); P.landing(1, {}); await shot("defeat"); P.codes(); await shot("codes"); print("ROOMS ", n); get_tree().quit()
