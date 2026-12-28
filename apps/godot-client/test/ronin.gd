extends Node3D
# -- --ronin --out=/dir : the figure alone, turned round and in every pose. --bake_ronin first writes his meshes
var main: Node
func _ready() -> void:
	if main.arg.has("bake_ronin"): Wanderer.bake(); get_tree().quit(); return
	get_viewport().disable_3d = false; get_viewport().msaa_3d = Viewport.MSAA_4X; var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.20, 0.06, 0.07); add_child(env)
	var cam := Camera3D.new(); add_child(cam); cam.fov = 26; cam.position = Vector3(0, 2.2, 8.2); cam.look_at(Vector3(0, 0.95, 0)); cam.current = true; var J: GDScript = load("res://moves/judgement.gd"); var P: Dictionary = J.POSES; var names := ["rest"] + P.keys(); var n := 0
	for turn in ([PI, 0.0] if not main.arg.has("yaw") else [float(main.arg.yaw)]):
		var row := []; var i := 0
		for k in names.slice(int(main.arg.get("from", "0")), int(main.arg.get("from", "0")) + 4):
			var m := ShaderMaterial.new(); m.shader = load("res://shaders/wanderer.gdshader"); m.set_shader_parameter("noise", load("res://art/noise.png")); Wanderer.paint(m); var o := Wanderer.pose(P[k] if P.has(k) else {}); m.set_shader_parameter("bone", Wanderer.rows(Wanderer.bones(o))); m.set_shader_parameter("t", 1.0)
			var b := MeshInstance3D.new(); b.mesh = load("res://art/ronin/body.res"); b.material_override = m; add_child(b); b.position.x = (i - 1.5) * 1.55; b.rotation.y = turn; i += 1; row.append(b)
			var s := MeshInstance3D.new(); s.mesh = load("res://art/ronin/sword.res"); var w: ShaderMaterial = m.duplicate(); s.material_override = w; w.set_shader_parameter("bare", 9.0 if o.out > 0.0 else o.s); b.add_child(s); s.transform = Wanderer.sword(Wanderer.bones(o), o); row.append(s)
		await get_tree().create_timer(0.5).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/r%d.jpg" % [main.arg.get("out", "."), n], 0.92); n += 1
		for x in row: x.queue_free()
	get_tree().quit()
