class_name Rest
extends Node
# The menu at rest (the owner, 1 Jan 2027: he likes the name both in the corner and in the middle, and nothing else in the middle). Nobody touches anything for a while: what can be pressed goes away, the painting comes a little nearer and the name stands large in the middle, as it does when the dark is cut open. The first touch only brings the menu back, it presses nothing.
const AFTER := 20.0; const TIME := 0.9
var main: Node; var box: Control; var bg: Control; var idle := 0.0; var on := false; var was := {}; var tw: Tween; var z0 := Vector2.ONE; var p0 := Vector2.ZERO
static func watch(m: Node) -> void:
	var r := Rest.new(); r.name = "rest"; r.main = m; r.box = m.pages.box; r.bg = m.pages.bg; r.z0 = m.logo.scale; r.p0 = m.logo.position; m.pages.box.add_child(r)
func _process(dt: float) -> void:
	if on: return
	idle = 0.0 if box.has_node("drawer") or A.held else idle + minf(dt, 0.1)
	if idle > AFTER: sleep()
func _input(e: InputEvent) -> void:
	idle = 0.0
	if not on: return
	var press: bool = (e is InputEventMouseButton or e is InputEventScreenTouch or e is InputEventKey) and e.is_pressed()
	if press: get_viewport().set_input_as_handled()
	if press or (e is InputEventMouseMotion and e.relative.length() > 3.0): wake()
func _tween() -> Tween:
	if tw: tw.kill()
	tw = create_tween().set_parallel(); return tw
func sleep() -> void:
	on = true; was = {}; var w := _tween()
	for c in box.get_children():
		if c is Control and c != main.logo: was[c] = c.mouse_filter; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; w.tween_property(c, "modulate:a", 0.0, TIME)
	w.tween_property(main.logo, "position", Title.FROM, TIME * 1.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT); w.tween_property(main.logo, "scale", Vector2.ONE, TIME * 1.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	w.tween_method(main.dusk, 0.0, 1.0, TIME * 1.5); bg.pivot_offset = bg.size * 0.5; w.tween_property(bg, "scale", Vector2.ONE * 1.06, 24.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
func wake() -> void:
	on = false; idle = 0.0; var w := _tween(); var i := 0
	for c in was:
		if is_instance_valid(c): c.mouse_filter = was[c]; w.tween_property(c, "modulate:a", 1.0, 0.22).set_delay(i * 0.03); i += 1
	w.tween_method(main.dusk, 1.0, 0.0, 0.42); w.tween_property(main.logo, "position", p0, 0.42).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT); w.tween_property(main.logo, "scale", z0, 0.42).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT); w.tween_property(bg, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_SINE)
