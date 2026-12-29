extends Node
# -- --gate --out=/dir : the ways between the rooms: crest, the meeting, the clash, deck shelf, the landing
var main: Node; var bad := 0
func _shot(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/gate_%s.jpg" % [main.arg.out, n], 0.9)
func _ok(v: bool, t: String) -> void:
	if not v: bad += 1; print("GATE wrong: ", t)
func _w(t: float) -> void: await get_tree().create_timer(t).timeout
func _ready() -> void:
	Gate.crest(main); await get_tree().process_frame; await _shot("crest"); while main.ui == null: await get_tree().process_frame
	await _w(0.35); await _shot("crest2"); await _w(0.8); _ok(main.get_children().filter(func(c): return c is CanvasLayer and c.layer == 60).is_empty(), "the crest stays on the menu")
	var P: Pages = main.pages; P.play(); await _w(0.8); await _shot("decks")
	main.me = "magician"; main.foe = "ninja"; main._go(); await _w(0.35); await _shot("meet1"); await _w(0.45); await _shot("meet2"); while main.ui != null: await get_tree().process_frame
	await _w(0.14); await _shot("clash"); await _w(0.12); await _shot("clash2"); await _w(0.8); await _shot("after"); _ok(main.ui == null and main.layer.get_child_count() == 0, "the meeting stays on the table"); main.m.queue_free()
	main.foe = Save.floors()[0]; main._go(); await _w(1.0); await _shot("boss"); while main.ui != null: await get_tree().process_frame
	await _w(0.8); main.m.queue_free(); await get_tree().process_frame
	P.goal = ""; P.landing(1, {}); await _w(0.5); await _shot("lost"); main.foe = "magician"; P.landing(0, {"items": [[A.L("Win", "ชนะ"), 20], [A.L("Errand", "ภารกิจ"), 50]]}); await _w(0.5); await _shot("won"); print("GATE bad ", bad); get_tree().quit()
