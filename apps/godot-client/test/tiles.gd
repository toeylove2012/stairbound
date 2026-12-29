extends Node
# -- --tiles [--out=/dir] : every lesson tile has a picture of its own; with --out a photo of each group
var main: Node
func _ready() -> void:
	var by := {}; var bad := 0
	for l in A.data.lessons: var id: String = main.pages.sample(l); var p := A.art_of(main.pages._def(id)); by.get_or_add(p, []).append("%s(%s)" % [l.k, id]); print("TILE ", l.g, " ", l.k, " ", id, " ", p)
	for p in by: if by[p].size() > 1: bad += 1; print("SHARED ", p, " <- ", ", ".join(by[p]))
	if main.arg.get("out", ""): for q in Pages.GROUPS: main.pages.hall(q[0]); await get_tree().create_timer(0.8).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/hall_%s.jpg" % [main.arg.out, q[0]], 0.9)
	print("TILES ", A.data.lessons.size(), " shared ", bad); get_tree().quit()
