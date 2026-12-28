extends Node
# -- --small=21 [--rooms --th | --me= --foe= --auto --shot=...] : lists every text on the screen whose letters stand lower than so many points at 1600x900 (a phone shows them at less than half of that)
var main: Node; var seen := {}
func _ready() -> void:
	var lim := float(main.arg.small)
	while true:
		await get_tree().create_timer(0.4, true, false, true).timeout; _walk(get_tree().root, lim)
func _walk(n: Node, lim: float) -> void:
	if n is CanvasItem and not n.is_visible_in_tree(): return
	var t := ""; var fs := 0.0
	if n is Label: t = n.text; fs = n.get_theme_font_size("font_size")
	elif n is Button: t = n.text; fs = n.get_theme_font_size("font_size")
	elif n is RichTextLabel: t = n.get_parsed_text(); fs = n.get_theme_font_size("normal_font_size")
	if t.strip_edges() != "":
		fs *= (n as CanvasItem).get_global_transform().get_scale().y
		var key := "%d %s" % [roundi(fs), t.left(40).replace("\n", " ")]
		if fs < lim and not seen.has(key): seen[key] = true; print("SMALL ", key, "   <", n.get_parent().get_class(), ">")
	for c in n.get_children(): _walk(c, lim)
