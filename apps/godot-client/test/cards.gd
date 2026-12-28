extends Node
# Every class on one page: its Hero, its power, its own cards. For looking whether they belong together.   -- --cards=thief,archer [--th] --out=/dir
var main: Node
func _ready() -> void:
	A.th = main.arg.has("th"); var ids: Array = main._heroes() if main.arg.cards == "1" else Array((main.arg.cards as String).split(","))
	for c in ids:
		var root := Control.new(); main.layer.add_child(root); var bg := ColorRect.new(); bg.color = Color("221a26"); bg.size = Vector2(2200, 1000); root.add_child(bg); var h: Dictionary = A.data.heroes[c]; var deck: Array = A.data.cards.keys().filter(func(k): return A.data.cards[k].get("cardClass") == c and not A.data.cards[k].get("token") and not A.data.cards[k].get("overlordDrop")); deck.sort_custom(func(a, b): return int(A.data.cards[a].get("cost", 0)) < int(A.data.cards[b].get("cost", 0)))
		var need := [A.face(c), A.art_of(h.power)]
		for k in deck: need.append_array(CardFace.pics(A.data.cards[k]))
		await A.want(need); var f: TextureRect = _pic(A.pic(A.face(c)), Rect2(14, 14, 230, 230)); root.add_child(f); root.add_child(_pic(A.pic(A.art_of(h.power)), Rect2(254, 60, 130, 130))); A.label(root, Vector2(130, 268), 26, str(h.name), A.GOLD, 260); A.label(root, Vector2(320, 210), 20, str(h.power.name), Color.WHITE, 200)
		for i in deck.size(): var x := i + 2; var n := CardFace.make(deck[i], A.data.cards); root.add_child(n); n.pivot_offset = Vector2.ZERO; n.scale = Vector2.ONE * 0.405; n.position = Vector2(14 + (x % 10) * 198, 6 + (x / 10) * 298)
		await get_tree().create_timer(0.4).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/c_%s.jpg" % [main.arg.get("out", "."), c], 0.9); root.queue_free()
	get_tree().quit()
func _pic(t: Texture2D, r: Rect2) -> TextureRect: var n := TextureRect.new(); n.texture = t; n.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; n.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; n.clip_contents = true; n.position = r.position; n.size = r.size; return n
