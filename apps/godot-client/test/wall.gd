extends Node
# A wall of cards as they are in the hand, for pictures.   -- --wall=id,id,... [--golden] --out=/dir
var main: Node
func _ready() -> void:
	var ids: Array = Array(str(main.arg.wall).split(",")); var need := []; var gold: bool = main.arg.has("golden")
	for k in ids: need.append_array(CardFace.pics(A.data.cards[k], gold))
	await A.want(need); var bg := ColorRect.new(); bg.color = Color(0.13, 0.13, 0.24); bg.size = Vector2(1600, 900); add_child(bg); var n := ids.size(); var per := 5 if n > 4 else n
	for i in n: var c := CardFace.make(ids[i], A.data.cards, {"golden": gold}); add_child(c); var z := 0.60 if n > 4 else 1.05; c.scale = Vector2.ONE * z; c.position = Vector2(1600.0 / per * (i % per + 0.5) + 6.0, 232.0 + 444.0 * (i / per) if n > 4 else 455.0) - CardFace.SIZE * 0.5
	await get_tree().create_timer(0.8).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/cards.jpg" % main.arg.get("out", "."), 0.92); get_tree().quit()
