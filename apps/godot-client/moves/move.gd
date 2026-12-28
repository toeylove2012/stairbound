class_name BigMove extends Node3D
# What every big move shares. A move is a plan in time: apply() puts everything where it is at `t`, so it can be stopped on any picture.
signal hit
signal hit_one(slot: int) # the blow lands on one enemy only
signal destroy(slot: int) # that enemy is gone, whatever its Health
signal hit_hero(n: int)
signal done
signal cue(name: String, volume: float, pitch: float)
signal shake(power: float)
signal land # everything hits the table: whoever stands on it jumps
var length := 8.0
var t := -1.0
var speed := 1.0
var floor_mat: ShaderMaterial
var noise: Texture2D
var mats := {}
var fired := {}
var muted := false
var lite := false # without smoke: to see on a phone what the smoke costs
var cam: Camera3D
var light := 0.0 # how much the move lights the table, and in which colour (read by the board)
var tint_ := Vector3.ONE
var dark := 0.0 # how far the table has gone into the dark
var damage := 5
var hits_hero := false
var away := false # the one who casts it has left his card
var victims := [] # the enemies as real cards: { px, dies }, their pictures are side by side in `cards`
var cards: Texture2D
var carry := false # true while the move holds them; the board hides its own then
var halves := []
var back: ShaderMaterial # the whole table as one picture (can be cut, or turned into two tones)
var nudge := [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO] # how far the enemies make room
func holds(_slot: int) -> bool: return carry # slot 3 is the enemy Hero
# the player's own gesture: the move stops at `hold_at` until he taps, or by itself after `wait` seconds
var hold_at := -1.0
var wait := 2.6
var held := 0.0
var waiting := false
var clicked := false
var pics := [] # moments worth a look (for the test)
var warm_at := [] # moments that use every shader once

func setup(c: Camera3D, n: Texture2D, floor_shader: String) -> void:
	cam = c; noise = n; floor_mat = ShaderMaterial.new(); floor_mat.shader = load("res://shaders/%s.gdshader" % floor_shader)
	for kv in [["noise", noise], ["cam_pos", cam.position], ["cam_rot", cam.basis]]: floor_mat.set_shader_parameter(kv[0], kv[1])
	build(); visible = false
# two halves for each of three cards and for the Hero; a picture is 180 x 230 stage pixels in the picture
func _halves() -> void:
	for i in 8:
		var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.80, 2.30); m.mesh = q; m.material_override = _mat("half", "half%d" % i); m.visible = false; m.extra_cull_margin = 20.0; (m.material_override as ShaderMaterial).render_priority = 2; add_child(m); halves.append(m)
		_put("half%d" % i, "side", 1.0 if i % 2 else -1.0); _put("half%d" % i, "size", q.size); _put("half%d" % i, "rect", Vector4((i / 2) / 4.0, 0, 0.25, 1))
func take(list: Array, pic: Texture2D) -> void:
	victims = list; cards = pic; _place(list)
	for i in halves.size(): _put("half%d" % i, "pic", pic)
# where a card lies on the table: exactly over its flat self, and how large it is there
func _flat(px: Vector2) -> Transform3D:
	var p := ground(px); var k := (cam.position - p).dot(cam.basis.z) / 16.79; return Transform3D(cam.basis.scaled(Vector3.ONE * k), p)
func build() -> void: pass
func apply() -> void: pass
# stage pixel (1600 x 900) -> the point under it on the floor; the same sum as shaders/ground.gdshaderinc
func ground(px: Vector2) -> Vector3:
	var d := cam.basis * Vector3((px.x - 800.0) / 1679.0, -(px.y - 450.0) / 1679.0, -1.0); return cam.position + d * (-cam.position.y / d.y)

func _mat(file: String, key := "") -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % file); m.set_shader_parameter("noise", noise); mats[file if key == "" else key] = m; return m

func _many(key: String, n: int, mesh: Mesh, m: ShaderMaterial, f: Callable, seed_ := 7) -> MultiMeshInstance3D:
	var r := RandomNumberGenerator.new(); r.seed = seed_ + n
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.use_colors = true; mm.mesh = mesh; mm.instance_count = n
	var all := []
	for i in n: all.append(f.call(i, r))
	all.sort_custom(func(a: Array, b: Array) -> bool: return a[0].z < b[0].z) # the camera never moves: far ones first, once
	for i in n:
		var o: Array = all[i]; mm.set_instance_transform(i, Transform3D(o[2] if o.size() > 2 else Basis.IDENTITY, o[0])); mm.set_instance_custom_data(i, o[1]); mm.set_instance_color(i, Color.WHITE)
	var k := MultiMeshInstance3D.new(); k.multimesh = mm; k.material_override = m; k.custom_aabb = AABB(Vector3(-12, -4, -12), Vector3(24, 20, 24)); mats[key + "_node"] = k; return k

func _quad(from_floor: bool) -> ArrayMesh: # x -0.5..0.5, y 0..1 (a tongue) or -0.5..0.5 (a spark)
	var y0 := 0.0 if from_floor else -0.5; var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-0.5, y0, 0), Vector3(0.5, y0, 0), Vector3(0.5, y0 + 1, 0), Vector3(-0.5, y0 + 1, 0)])
	a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]); a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m

func _smoke(key: String, n: int, loop: bool, rad: float) -> void:
	var m := _mat("smoke", key); m.set_shader_parameter("loop", loop); m.render_priority = 3
	add_child(_many(key, n, _quad(false), m, func(_i: int, r: RandomNumberGenerator) -> Array:
		var a := r.randf() * TAU
		return [Vector3(cos(a) * rad * r.randf(), 1.1 if loop else 0.5, sin(a) * rad * r.randf()), Color(r.randf(), a / TAU, r.randf(), r.randf())]))

func _flames(key: String, n: int, mode: int, f: Callable, on_pan := false) -> void:
	var m := _mat("flame_body" if mode > 0 else "flame", key); m.set_shader_parameter("mode", mode); m.render_priority = mode
	((mats["pan"] as Node) if on_pan else self as Node).add_child(_many(key, n, _quad(true), m, f))

func _wicks(key: String, n: int, f: Callable) -> void: var m := _mat("wick", key); m.render_priority = 5; add_child(_many(key, n, _quad(true), m, f))
func _embers(key: String, n: int, loop: bool) -> void:
	var m := _mat("ember", key); m.set_shader_parameter("loop", loop); m.render_priority = 4
	add_child(_many(key, n, _quad(false), m, func(_i: int, r: RandomNumberGenerator) -> Array:
		var a := r.randf() * TAU; var rad := (1.0 + r.randf() * 1.6) if loop else r.randf() * 1.9
		return [Vector3(cos(a) * rad, 0.25, sin(a) * rad), Color(r.randf(), a / TAU, r.randf(), r.randf())]))

func _mesh(V: PackedVector3Array, N: PackedVector3Array, C: PackedColorArray, X: PackedFloat32Array) -> ArrayMesh:
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = V; arr[Mesh.ARRAY_NORMAL] = N; arr[Mesh.ARRAY_COLOR] = C; arr[Mesh.ARRAY_CUSTOM0] = X
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); m.custom_aabb = AABB(Vector3(-14, -6, -14), Vector3(28, 24, 28)); return m

func play(v := 1.0) -> void: t = 0.0; held = 0.0; clicked = hold_at < 0.0; waiting = false; speed = v; fired.clear(); visible = true; apply()
func tap() -> void:
	if waiting and held > 0.15: clicked = true
func _process(dt: float) -> void:
	if t < 0.0: return
	waiting = not clicked and t >= hold_at - 0.001 and speed > 0.0
	if waiting:
		held += dt; t = hold_at; clicked = held >= wait
	else:
		t += dt * speed
		if not clicked and speed > 0.0: t = minf(t, hold_at)
	apply()
	if t >= length:
		rest(); done.emit()

func _tap_ring() -> void:
	var ring := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE; ring.mesh = q; ring.material_override = _mat("tap"); ring.scale = Vector3.ONE * 1.5; ring.extra_cull_margin = 9.0; mats["tap"].render_priority = 9; add_child(ring); mats["tap_node"] = ring
func _show_ring(at: Vector3) -> void: var ring: Node3D = mats["tap_node"]; ring.position = at; ring.visible = waiting; _put("tap", "t", held); _put("tap", "on", _e(0.15, 0.5, held)); _put("tap", "full", held / wait)

func _once(at: float, id: String, f: Callable) -> void:
	if t < at or fired.has(id) or muted: return
	fired[id] = true
	if t < at + 0.5: f.call()
func _put(k: String, n: String, v: Variant) -> void: (mats[k] as ShaderMaterial).set_shader_parameter(n, v)
static func _e(a: float, b: float, x: float) -> float: return smoothstep(a, b, x)

# ---------- shared tools of the moves written from here on ----------
var row_y := 364.0 # the stage line on which the enemies stand; rz: the same on the floor
var hero_px := Vector2(800, 174)
var from_px := Vector2(800, 640) # where it comes from: the minion that arrives, or the Hero who casts
var side_ := 0 # who casts: 0 is below, 1 is above
var rz := 0.0
var cell := 1 # which part of the picture is the one target (3: the Hero)
var shots := [] # where every single bolt goes, in stage pixels
var alone := 0.0 # how far the others in that row have stepped out of the picture
var amt := 3 # the damage of the first blow
var bites := true # false: this time nobody is hurt, they are only frozen
func toward() -> float: return 1.0 if side_ == 0 else -1.0 # from the enemies back to the caster, along z
func holds_hero() -> bool: return cell == 3 and carry
func _solid(key: String, k: Kit, parent: Node = null, kv := {}) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = k.done(); m.material_override = mats[key] if mats.has(key) else _mat("solid", key); (parent if parent else self as Node).add_child(m)
	for q in kv: _put(key, q, kv[q])
	return m
func _thing(file: String, key: String, mesh: Mesh, pri := 0) -> MeshInstance3D: var m := MeshInstance3D.new(); m.mesh = mesh; m.material_override = _mat(file, key); mats[key].render_priority = pri; m.extra_cull_margin = 50.0; add_child(m); mats[key + "_node"] = m; return m
func _glow(key: String, pri := 5) -> MeshInstance3D: return _thing("ring", key, QuadMesh.new(), pri)
func _shine(key: String, at: Vector3, size: float, tint: Vector3, amount: float) -> void: var n: Node3D = mats[key + "_node"]; n.visible = amount > 0.004; n.position = at; n.scale = Vector3.ONE * maxf(size, 0.001); _put(key, "tint", tint); _put(key, "amount", amount)
func _line(key: String, segs := 1, pri := 6) -> MeshInstance3D: var q := PlaneMesh.new(); q.subdivide_width = segs - 1; return _thing("line", key, q, pri)
func _draw_line(key: String, a: Vector3, b: Vector3, w: float, tint: Vector3, kv := {}) -> void:
	(mats[key + "_node"] as Node3D).visible = w > 0.0005 and tint.length_squared() > 0.00001; _put(key, "a", a); _put(key, "b", b); _put(key, "w", w); _put(key, "tint", tint); _put(key, "t", t + held)
	for q in kv: _put(key, q, kv[q])
func _floor(kv: Dictionary) -> void:
	for q in kv: floor_mat.set_shader_parameter(q, kv[q])
func _all(keys: Array, kv: Dictionary) -> void:
	for k in keys:
		for q in kv: _put(k, q, kv[q])
func _spark(key: String, born: float, at: Vector3, heat_: float, force: float, amount := 1.0) -> void:
	var n: Node3D = mats[key + "_node"]; n.visible = t >= born and t < born + 2.4; n.position = at; _put(key, "t", t); _put(key, "born", born); _put(key, "heat", heat_); _put(key, "force", force); _put(key, "amount", amount)
# the enemies' own cards while the move holds them. `f` gives for card i (its place F) where it is now; whatever has died there burns away
func _cards(from: float, to: float, f: Callable, one := false) -> void:
	carry = t >= from and t < to and victims.size() > 0
	for i in 3:
		var q: MeshInstance3D = halves[i * 2]; (halves[i * 2 + 1] as Node3D).visible = false; var there: bool = i < victims.size() and victims[i].there and (not one or i == 1)
		q.visible = there and (carry or (victims[i].dies and t >= to and t < to + 0.75))
		if q.visible: var F := _flat(victims[i].px); q.transform = f.call(i, F) if carry else F; _put("half%d" % (i * 2), "side", 0.0); _put("half%d" % (i * 2), "t", t + held); _put("half%d" % (i * 2), "burn", _e(to + 0.10, to + 0.72, t) * float(victims[i].dies))
func _paint(i: int, kv: Dictionary) -> void:
	for q in kv: _put("half%d" % (i * 2), q, kv[q])
func _place(list: Array) -> void: # before the first picture: where they stand this time
	rz = ground(Vector2(800, row_y)).z
	if list.size() > 1 and list[1].there: rz = ground(list[1].px).z
	_put("half2", "rect", Vector4(cell / 4.0, 0, 0.25, 1))
static func _mix(a: Transform3D, b: Transform3D, u: float, h := 0.0) -> Transform3D: return Transform3D(Basis(a.basis.get_rotation_quaternion().slerp(b.basis.get_rotation_quaternion(), u)) * Basis.from_scale(a.basis.get_scale().lerp(b.basis.get_scale(), u)), a.origin.lerp(b.origin, u) + Vector3(0, h * 4.0 * u * (1.0 - u), 0))
static func _back(u: float, k := 1.7) -> float: u = clampf(u, 0.0, 1.0) - 1.0; return u * u * ((k + 1.0) * u + k) + 1.0 # runs a little too far and comes back
func _pull(a: float, b: float) -> float: return _e(a, a + 0.5, t) * (1.0 - _e(b, b + 0.4, t))

func rest() -> void: t = -1.0; alone = 0.0; visible = false; light = 0.0; dark = 0.0; carry = false; nudge = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]; back.set_shader_parameter("cut", false); back.set_shader_parameter("kal", 0.0); back.set_shader_parameter("grey", 0.0); floor_mat.set_shader_parameter("dim", 0.0); floor_mat.set_shader_parameter("plate", 0.0); cam.fov = cam.get_meta("fov")
