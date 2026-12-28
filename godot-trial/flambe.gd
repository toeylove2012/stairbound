extends Node3D
# FLAMBE FOR EVERYONE. One object with a story: the chef's great copper pan. Three acts, 8.5 seconds:
#   1 a stair of light is drawn on a stove plate (where it will hit)   2 the pan lands and tosses three times, hotter each time
#   3 the pan catches fire, the fire rolls over everyone, and the pan itself bursts.
# Everything is a function of `t`: the move can be stopped on any picture (tools: --shot).
signal hit
signal done
signal cue(name: String, volume: float, pitch: float)
signal shake(power: float)
const LEN := 8.5
const LAND := 1.95
const TOSS := [2.45, 3.10, 3.75]
const CATCH := 4.45
const ROLL := 4.75
const BURST := 5.85
var t := -1.0
var speed := 1.0
var floor_mat: ShaderMaterial
var noise: Texture2D
var pan: Node3D
var mats := {}
var fired := {}
var muted := false
var lite := false # without smoke: to see on a phone what the smoke costs
var cam: Camera3D
var light := 0.0 # how much the fire lights the table (read by the board)
var heat := 0.0

func setup(c: Camera3D, fm: ShaderMaterial, n: Texture2D) -> void:
	cam = c; floor_mat = fm; noise = n
	pan = Node3D.new(); add_child(pan)
	var body := MeshInstance3D.new(); body.mesh = _pan_mesh(); body.material_override = _mat("copper"); pan.add_child(body); mats["whole"] = body
	var sh := MeshInstance3D.new(); sh.mesh = _shard_mesh(); sh.material_override = mats["copper"]; pan.add_child(sh); mats["shards"] = sh
	var iron := _mat("copper", "iron"); iron.set_shader_parameter("outer_c", Vector3(0.34, 0.33, 0.36)); iron.set_shader_parameter("inner_c", Vector3(0.2, 0.2, 0.22))
	add_child(_many("post", 8, _post_mesh(), iron, func(i: int, _r: RandomNumberGenerator) -> Array: return [_lamp(i), Color(0, 0, 0, 0)]))
	_flames("lamp", 24, 0, func(i: int, r: RandomNumberGenerator) -> Array:
		var a := TAU * (i % 3) / 3.0 + 0.5
		return [_lamp(i / 3) + Vector3(cos(a) * 0.05, 0.74, sin(a) * 0.05), Color(float(i / 3) / 9.0, 1.0, 0.62 + 0.2 * r.randf(), r.randf())])
	_put("lamp", "lean_k", 0.0)
	_smoke("fume", 14, true, 1.1); _smoke("cloud", 26, false, 1.6)
	var sauce := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(3.9, 3.9); sauce.mesh = q; sauce.position.y = 0.30; sauce.material_override = _mat("sauce"); pan.add_child(sauce); mats["sauce_node"] = sauce
	_flames("burner", 64, 0, func(i: int, r: RandomNumberGenerator) -> Array:
		var a := TAU * i / 64.0; var rad := 1.80 + 0.10 * (i % 2)
		return [Vector3(cos(a) * rad, 0.02, sin(a) * rad), Color(fposmod(a / TAU + 0.5, 1.0), rad / 4.0, 1.05 + 0.40 * r.randf(), r.randf())])
	_flames("wave", 260, 1, func(_i: int, r: RandomNumberGenerator) -> Array:
		var a := r.randf() * TAU; var k := sqrt(r.randf()); var p := Vector3(cos(a) * k * 4.9, 0.0, sin(a) * k * 2.7 - 0.25)
		return [p, Color(r.randf(), k, 1.5 + 1.3 * r.randf(), r.randf())])
	_flames("great", 9, 2, func(i: int, r: RandomNumberGenerator) -> Array:
		var a := TAU * i / 8.0; var rad := 0.0 if i == 8 else 0.85
		return [Vector3(cos(a) * rad, 0.30, sin(a) * rad * 0.8), Color(i * 0.137, 0.0, 4.4 if i == 8 else 2.5 + 0.8 * r.randf(), r.randf())], true)
	_embers("rise", 130, true); _embers("land", 150, false); _embers("toss", 150, false); _embers("boom", 420, false)
	for k in ["glow", "core"]:
		var g := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(1, 1); g.mesh = qm; g.material_override = _mat("ring", k); g.position = Vector3(0, 0.9, 0); g.scale = Vector3.ONE * (13.0 if k == "glow" else 5.0); g.extra_cull_margin = 50.0; add_child(g)
	visible = false

func _mat(file: String, key := "") -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % file); m.set_shader_parameter("noise", noise); mats[file if key == "" else key] = m; return m

func _many(key: String, n: int, mesh: Mesh, m: ShaderMaterial, f: Callable, seed_ := 7) -> MultiMeshInstance3D:
	var r := RandomNumberGenerator.new(); r.seed = seed_ + n
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = mesh; mm.instance_count = n
	var all := []
	for i in n: all.append(f.call(i, r))
	all.sort_custom(func(a: Array, b: Array) -> bool: return a[0].z < b[0].z) # the camera never moves: far ones first, once
	for i in n:
		var o: Array = all[i]; mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, o[0])); mm.set_instance_custom_data(i, o[1])
	var k := MultiMeshInstance3D.new(); k.multimesh = mm; k.material_override = m; k.custom_aabb = AABB(Vector3(-12, -4, -12), Vector3(24, 20, 24)); mats[key + "_node"] = k; return k

func _quad(from_floor: bool) -> ArrayMesh: # x -0.5..0.5, y 0..1 (a tongue) or -0.5..0.5 (a spark)
	var y0 := 0.0 if from_floor else -0.5; var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-0.5, y0, 0), Vector3(0.5, y0, 0), Vector3(0.5, y0 + 1, 0), Vector3(-0.5, y0 + 1, 0)])
	a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]); a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m

func _lamp(i: int) -> Vector3: var a := TAU * (i + 0.5) / 8.0; return Vector3(cos(a) * 4.13, 0.05, sin(a) * 4.13)
func _smoke(key: String, n: int, loop: bool, rad: float) -> void:
	var m := _mat("smoke", key); m.set_shader_parameter("loop", loop); m.render_priority = 3
	add_child(_many(key, n, _quad(false), m, func(_i: int, r: RandomNumberGenerator) -> Array:
		var a := r.randf() * TAU
		return [Vector3(cos(a) * rad * r.randf(), 1.1 if loop else 0.5, sin(a) * rad * r.randf()), Color(r.randf(), a / TAU, r.randf(), r.randf())]))

func _flames(key: String, n: int, mode: int, f: Callable, on_pan := false) -> void:
	var m := _mat("flame_body" if mode > 0 else "flame", key); m.set_shader_parameter("mode", mode); m.render_priority = mode
	(pan if on_pan else self as Node).add_child(_many(key, n, _quad(true), m, f))

func _embers(key: String, n: int, loop: bool) -> void:
	var m := _mat("ember", key); m.set_shader_parameter("loop", loop); m.render_priority = 4
	add_child(_many(key, n, _quad(false), m, func(_i: int, r: RandomNumberGenerator) -> Array:
		var a := r.randf() * TAU; var rad := (1.0 + r.randf() * 1.6) if loop else r.randf() * 1.9
		return [Vector3(cos(a) * rad, 0.25, sin(a) * rad), Color(r.randf(), a / TAU, r.randf(), r.randf())]))

# The pan is turned on a lathe, then cut into shards that all sit exactly in their place until it bursts: one mesh, one draw call.
func _pan_mesh() -> ArrayMesh:
	var P := [[0.0, 0.0, 0], [0.9, 0.0, 0], [1.75, 0.0, 0], [2.02, 0.07, 0], [2.20, 0.32, 0], [2.38, 0.74, 0], [2.50, 0.86, 0], [2.52, 0.92, 0], [2.42, 0.93, 1], [2.28, 0.76, 1], [2.10, 0.38, 1], [1.94, 0.15, 1], [1.70, 0.09, 1], [0.9, 0.08, 1], [0.0, 0.08, 1]]
	var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var X := PackedFloat32Array(); var S := 72; var rng := RandomNumberGenerator.new(); rng.seed = 5
	var chunk := func(j: int) -> int: return [0, 0, 1, 1, 2, 2, 2, 2, 2, 2, 1, 1, 0, 0][j]
	var pt := func(j: int, i: int) -> Vector3:
		var a := TAU * i / S
		return Vector3(cos(a) * P[j][0], P[j][1], sin(a) * P[j][0])
	var nr := func(j: int, i: int) -> Vector3:
		var j0 := maxi(0, j - 1); var j1 := mini(P.size() - 1, j + 1)
		if P[j][2] != P[j0][2]: j0 = j
		if P[j][2] != P[j1][2]: j1 = j
		var d := Vector2(P[j1][0] - P[j0][0], P[j1][1] - P[j0][1]).normalized(); var a := TAU * i / S; return Vector3(cos(a) * d.y, -d.x, sin(a) * d.y).normalized()
	for j in P.size() - 1:
		for i in S:
			var ck: int = chunk.call(j); var per: int = [12, 8, 4][ck]; var sec := i / per; var am := TAU * (sec + 0.5) * per / S; var rm: float = [0.75, 1.75, 2.35][ck]; var mid := Vector3(cos(am) * rm, [0.04, 0.08, 0.5][ck], sin(am) * rm); var sd := fposmod(sin((sec + 1) * 12.9898 + ck * 78.233) * 43758.5453, 1.0)
			for k in [[j, i], [j + 1, i], [j + 1, i + 1], [j, i], [j + 1, i + 1], [j, i + 1]]:
				V.append(pt.call(k[0], k[1])); N.append(nr.call(k[0], k[1])); C.append(Color(P[j][2], 0, 0)); X.append_array([mid.x, mid.y, mid.z, sd])
	_handle(V, N, C, X)
	return _mesh(V, N, C, X)

func _handle(V: PackedVector3Array, N: PackedVector3Array, C: PackedColorArray, X: PackedFloat32Array) -> void:
	# the handle: a flat bar that rises, with a hanging eye at its end; it points at the chef who holds it
	var dir := Vector3(0.50, 0.0, 0.866); var side := Vector3(-dir.z, 0, dir.x); var K := 14
	var sect := func(s: float) -> Array:
		var r := 2.30 + s * 3.0; var w := 0.24 - 0.07 * sin(minf(s, 1.0) * PI) + 0.10 * smoothstep(0.75, 1.0, s); return [dir * r + Vector3(0, 0.62 + 0.75 * s - 0.25 * s * s, 0), w, 0.085]
	for i in K:
		var a: Array = sect.call(float(i) / K); var b: Array = sect.call(float(i + 1) / K); var mid: Vector3 = sect.call((floorf(i / 3.0) * 3.0 + 1.5) / K)[0]; var sd := fposmod((i / 3) * 0.377 + 0.13, 1.0)
		for e in 10:
			var q := []
			for u in [[a, e], [b, e], [b, e + 1], [a, e + 1]]:
				var g: float = TAU * u[1] / 10.0; var o: Vector3 = side * cos(g) * u[0][1] + Vector3.UP * sin(g) * u[0][2]; q.append([u[0][0] + o, (side * cos(g) * 0.4 + Vector3.UP * sin(g)).normalized()])
			for k in [0, 1, 2, 0, 2, 3]: V.append(q[k][0]); N.append(q[k][1]); C.append(Color(0.35, 0, 0)); X.append_array([mid.x, mid.y, mid.z, sd])
	var eye: Vector3 = dir * 5.52 + Vector3(0, 1.10, 0); var up2 := Vector3.UP
	for i in 20:
		for e in 8:
			var q := []
			for u in [[i, e], [i + 1, e], [i + 1, e + 1], [i, e + 1]]:
				var g: float = TAU * u[0] / 20.0; var h: float = TAU * u[1] / 8.0; var o := dir * cos(g) + side * sin(g); q.append([eye + o * (0.27 + 0.08 * cos(h)) + up2 * 0.08 * sin(h), o * cos(h) + up2 * sin(h)])
			for k in [0, 1, 2, 0, 2, 3]: V.append(q[k][0]); N.append(q[k][1]); C.append(Color(0.35, 0, 0)); X.append_array([eye.x, eye.y, eye.z, 0.77])

# The broken pan: every piece has an outside, an inside, thickness and torn edges. It takes the place of the whole pan on the frame it bursts.
func _shard_mesh() -> ArrayMesh:
	var OUT := [Vector2(0, 0), Vector2(1.0, 0), Vector2(1.75, 0), Vector2(2.02, 0.07), Vector2(2.20, 0.32), Vector2(2.38, 0.74), Vector2(2.52, 0.93)]
	var INN := [Vector2(0, 0.10), Vector2(1.0, 0.10), Vector2(1.70, 0.11), Vector2(1.94, 0.17), Vector2(2.10, 0.38), Vector2(2.28, 0.76), Vector2(2.43, 0.95)]
	var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var X := PackedFloat32Array(); var rows := [[0.0, 1.5, 5], [1.5, 3.2, 9], [3.2, 6.0, 13]]; var NU := 5; var NA := 7
	var at := func(P: Array, u: float, th: float) -> Vector3:
		var i0 := clampi(int(u), 0, 5); var q: Vector2 = (P[i0] as Vector2).lerp(P[i0 + 1], u - i0); return Vector3(cos(th) * q.x, q.y, sin(th) * q.x)
	for ri in rows.size():
		var u0: float = rows[ri][0]; var u1: float = rows[ri][1]; var n: int = rows[ri][2]
		for s in n:
			var side_at := func(k: int, u: float) -> float:
				var z := fposmod(k, n)
				return TAU * (k + 0.55 * (fposmod(sin(z * 12.9 + ri * 7.7) * 437.5, 1.0) - 0.5)) / n + (0.10 * sin(u * 5.3 + z * 2.1) + 0.05 * sin(u * 13.0 + z * 4.7)) * (2.4 / n * 3.0)
			var grid := []; var sd := fposmod(sin((s + 1) * 45.16 + ri * 19.19) * 9631.7, 1.0)
			for j in NU + 1:
				var line := []
				for i in NA + 1:
					var w := float(i) / NA; var um := lerpf(u0, u1, float(j) / NU); var th := lerpf(side_at.call(s, um), side_at.call(s + 1, um), w); var jag := 0.13 * sin(th * 9.0 + ri) + 0.07 * sin(th * 23.0)
					var u := clampf(lerpf(u0 + (jag if ri > 0 else 0.0), u1 + (jag if ri < 2 else 0.0), float(j) / NU), 0.0, 5.999); line.append([at.call(OUT, u, th), at.call(INN, u, th)])
				grid.append(line)
			var mid := Vector3.ZERO
			for l in grid:
				for q in l: mid += (q[0] + q[1]) * 0.5
			mid /= (NU + 1) * (NA + 1)
			var tri := func(a: Vector3, b: Vector3, c: Vector3, want: Vector3, col: Color) -> void:
				var nn := (b - a).cross(c - a).normalized()
				if nn.dot(want) < 0.0: nn = -nn
				for p: Vector3 in [a, b, c]:
					var w := smoothstep(1.75, 2.15, Vector2(p.x, p.z).length()); var o := Vector3(p.x, 0, p.z).normalized(); var m := (Vector3.DOWN * (1.0 - w) + (o * 0.92 - Vector3.UP * 0.38) * w).normalized()
					V.append(p); N.append(nn if col.g > 0.5 else (m if col.r < 0.5 else -m)); C.append(col); X.append_array([mid.x, mid.y, mid.z, sd])
			for j in NU:
				for i in NA:
					for f in 2:
						var a: Vector3 = grid[j][i][f]; var b: Vector3 = grid[j][i + 1][f]; var c: Vector3 = grid[j + 1][i + 1][f]; var d: Vector3 = grid[j + 1][i][f]; var want := (Vector3(0, 1, 0) - Vector3(a.x, 0, a.z).normalized() * 0.8 * float(ri > 1)) * (1.0 if f == 1 else -1.0); var col := Color(float(f), 0, 0); tri.call(a, b, c, want, col); tri.call(a, c, d, want, col)
			var ed := []
			for i in NA: ed.append([grid[0][i], grid[0][i + 1]]); ed.append([grid[NU][i], grid[NU][i + 1]])
			for j in NU: ed.append([grid[j][0], grid[j + 1][0]]); ed.append([grid[j][NA], grid[j + 1][NA]])
			for q in ed:
				var a: Vector3 = q[0][0]; var b: Vector3 = q[1][0]; var c: Vector3 = q[1][1]; var d: Vector3 = q[0][1]; var want: Vector3 = (a + c) * 0.5 - mid; tri.call(a, b, c, want, Color(0, 1, 0)); tri.call(a, c, d, want, Color(0, 1, 0))
	_handle(V, N, C, X)
	return _mesh(V, N, C, X)

func _mesh(V: PackedVector3Array, N: PackedVector3Array, C: PackedColorArray, X: PackedFloat32Array) -> ArrayMesh:
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = V; arr[Mesh.ARRAY_NORMAL] = N; arr[Mesh.ARRAY_COLOR] = C; arr[Mesh.ARRAY_CUSTOM0] = X
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); m.custom_aabb = AABB(Vector3(-14, -6, -14), Vector3(28, 24, 28)); return m

# a small iron lamp post, turned on the same lathe
func _post_mesh() -> ArrayMesh:
	var P := [Vector2(0.0, 0.0), Vector2(0.20, 0.0), Vector2(0.20, 0.07), Vector2(0.12, 0.12), Vector2(0.065, 0.20), Vector2(0.055, 0.50), Vector2(0.10, 0.56), Vector2(0.055, 0.61), Vector2(0.15, 0.74), Vector2(0.17, 0.80), Vector2(0.12, 0.80), Vector2(0.0, 0.70)]
	var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var X := PackedFloat32Array()
	for j in P.size() - 1:
		var d := (P[j + 1] - P[j] as Vector2).normalized()
		for i in 12:
			var a := TAU * i / 12.0; var b := TAU * (i + 1) / 12.0
			for k in [[j, a], [j + 1, a], [j + 1, b], [j, a], [j + 1, b], [j, b]]:
				var q: Vector2 = P[k[0]]; var th: float = k[1]; V.append(Vector3(cos(th) * q.x, q.y, sin(th) * q.x)); N.append(Vector3(cos(th) * d.y, -d.x, sin(th) * d.y)); C.append(Color(0, 0, 0)); X.append_array([0, 0, 0, 0])
	return _mesh(V, N, C, X)

func play(v := 1.0) -> void: t = 0.0; speed = v; fired.clear(); visible = true; apply()
func _process(dt: float) -> void:
	if t < 0.0: return
	t += dt * speed; apply()
	if t >= LEN:
		t = -1.0; visible = false; light = 0.0; floor_mat.set_shader_parameter("dim", 0.0); floor_mat.set_shader_parameter("plate", 0.0); done.emit()

func _once(at: float, id: String, f: Callable) -> void:
	if t < at or fired.has(id) or muted: return
	fired[id] = true
	if t < at + 0.5: f.call()
func _put(k: String, n: String, v: Variant) -> void: (mats[k] as ShaderMaterial).set_shader_parameter(n, v)
static func _e(a: float, b: float, x: float) -> float: return smoothstep(a, b, x)

func apply() -> void:
	# --- where the pan is
	var y := 0.42; var tilt := Vector3.ZERO; var fall := clampf((t - 1.35) / (LAND - 1.35), 0.0, 1.0); y += 9.0 * (1.0 - fall * fall)
	if t > LAND:
		var b := t - LAND; y += absf(sin(b * 11.0)) * 0.22 * exp(-b * 7.0); tilt.z += sin(b * 21.0) * 0.05 * exp(-b * 6.0)
	var jump := 0.0
	for i in 3:
		var u: float = (t - TOSS[i]) / 0.46
		if u > -0.35 and u < 0.0: y += 0.0; tilt.x += 0.10 * sin((u + 0.35) / 0.35 * PI * 0.5)
		if u >= 0.0 and u < 1.0:
			jump = 4.0 * u * (1.0 - u); y += jump * (0.75 + 0.28 * i); tilt.x += 0.10 * (1.0 - u) - 0.42 * sin(u * PI) * (0.8 + 0.2 * i); tilt.z += sin(u * TAU) * 0.06
	var c := clampf((t - CATCH) / 0.5, 0.0, 1.0)
	if t > CATCH and t < BURST + 2.0:
		y += 0.30 * _e(0.0, 1.0, c) + sin(t * 40.0) * 0.015 * c; tilt.x += 0.05 * c
	pan.position = Vector3(0, y, 0); pan.rotation = tilt; pan.visible = t > 1.3
	heat = 0.10 * _e(LAND, LAND + 0.3, t) + 0.16 * _e(TOSS[0], TOSS[0] + 0.5, t) + 0.20 * _e(TOSS[1], TOSS[1] + 0.5, t) + 0.24 * _e(TOSS[2], TOSS[2] + 0.5, t) + 0.30 * _e(CATCH, CATCH + 0.5, t)
	var out_ := 1.0 - _e(7.6, LEN, t); var br := maxf(0.0, t - BURST)
	# --- floor
	var shock := 9.0
	for s in [LAND, TOSS[0] + 0.46, TOSS[1] + 0.46, TOSS[2] + 0.46, CATCH, BURST]:
		if t >= s: shock = 1.6 + (t - s) * 7.5
	for kv in [["t", t], ["dim", _e(0.0, 0.55, t) * out_], ["plate", _e(0.12, 0.6, t) * out_], ["trace", _e(0.0, 1.0, (t - 0.35) / 1.15)], ["heat", heat], ["shadow", (1.0 - clampf((y - 0.42) / 7.0, 0.0, 1.0)) * float(t > 1.35) * (1.0 - _e(0.0, 0.25, br))], ["shock", shock], ["ash", _e(BURST, BURST + 0.4, t)]]: floor_mat.set_shader_parameter(kv[0], kv[1])
	# --- fire
	var burner := _e(0.0, 1.0, (t - 0.95) / 0.45)
	for k in ["burner", "wave", "great", "lamp"]: _put(k, "t", t); _put(k, "heat", heat)
	_put("burner", "lit", burner); (mats["burner_node"] as Node3D).visible = t > 0.95 and t < BURST + 0.15; (mats["burner_node"] as Node3D).scale = Vector3(1, 1 + 0.5 * jump, 1)
	var power := 0.0
	for i in 3:
		var u: float = (t - TOSS[i] - 0.10) / 0.62
		if u > 0.0 and u < 1.0: power = sin(u * PI) * (0.20 + 0.10 * i)
	power = maxf(power, _e(CATCH, CATCH + 0.35, t) * (1.0 - _e(BURST - 0.05, BURST + 0.45, t)) * (1.05 + 0.08 * sin(t * 23.0))); _put("great", "power", power); (mats["great_node"] as Node3D).visible = power > 0.01
	var front := (t - ROLL) / 0.95; _put("wave", "front", front * 1.05); (mats["wave_node"] as Node3D).visible = front > 0.0 and front < 1.8
	_put("rise", "t", t); _put("rise", "heat", _e(0.1, 0.45, heat)); _put("rise", "amount", (0.25 + 0.75 * heat) * burner * out_); (mats["rise_node"] as Node3D).visible = t > 1.0
	var tb := -9.0
	for s in TOSS:
		if t >= s + 0.05: tb = s + 0.05
	for kv in [["land", LAND, 0.75, 0.45], ["toss", tb, 0.85, 0.75 + heat * 0.6], ["boom", BURST, 1.0, 1.75]]: _put(kv[0], "t", t); _put(kv[0], "born", kv[1]); _put(kv[0], "heat", kv[2]); _put(kv[0], "force", kv[3]); (mats[kv[0] + "_node"] as Node3D).visible = kv[1] > 0.0 and t >= kv[1] and t < kv[1] + 2.4
	# --- metal
	_put("copper", "t", t); _put("copper", "heat", (_e(0.5, 1.0, heat) * 0.62 + 0.38 * _e(5.1, BURST, t)) * (1.0 - _e(0.0, 0.45, br))); _put("copper", "crack", _e(4.95, BURST, t) * (1.0 - _e(0.05, 0.7, br))); _put("copper", "burst", br); _put("copper", "under", Vector3(0.10, 0.42, 1.0).lerp(Vector3(1.0, 0.36, 0.06), _e(0.30, 0.52, heat))); _put("copper", "under_power", burner * (0.9 + heat) * exp(-maxf(0.0, y - 0.5) * 0.8) * float(br <= 0.0)); _put("copper", "inner_fire", clampf(power, 0.0, 1.0) * 0.9 * float(br <= 0.0))
	(mats["whole"] as Node3D).visible = br <= 0.0; (mats["shards"] as Node3D).visible = br > 0.0; _put("copper", "floor_y", 0.06 - y); _put("copper", "eaten", _e(1.35, 2.25, br))
	_put("sauce", "t", t * (1.0 + heat)); _put("sauce", "heat", clampf(heat * 0.9 + power * 0.4, 0.0, 1.0)); (mats["sauce_node"] as Node3D).visible = br <= 0.0
	# --- light
	var fl := exp(-absf(t - LAND) * 9.0) * float(t >= LAND) * 0.35 + exp(-br * 3.0) * float(br > 0.0) * 1.0; light = clampf((burner * 0.10 + power * 0.85 + clampf(1.0 - absf(front - 0.7) * 1.1, 0.0, 1.0) * 0.5) * out_ + fl, 0.0, 1.4)
	var tint := Vector3(0.16, 0.42, 1.0).lerp(Vector3(1.0, 0.44, 0.12), _e(0.30, 0.52, heat)); _put("glow", "tint", tint); _put("glow", "amount", light * 0.42 * out_); _put("core", "tint", tint.lerp(Vector3(1, 0.8, 0.55), 0.45)); _put("core", "amount", (fl * 0.9 + power * 0.30))
	# --- lamps, smoke, and the light that falls on the plate
	var gas := _e(0.0, 1.0, (t - 0.55) / 0.5) * out_; _put("lamp", "lit", gas * _e(0.55, 1.0, out_)); _put("iron", "t", t); _put("iron", "eaten", 1.0 - _e(0.35, 0.95, t) * _e(0.25, 1.0, out_)); _put("copper", "fire", tint * 0.9); _put("iron", "under", tint); _put("iron", "under_power", light * 1.4)
	for k in ["post", "lamp"]:
		(mats[k + "_node"] as Node3D).visible = t > 0.35 and out_ > 0.02
		(mats[k + "_node"] as Node3D).position.y = 0.0
	var fire := tint * (burner * 0.22 * float(br <= 0.0) + power * 0.95 + clampf(1.0 - absf(front - 0.75) * 1.2, 0.0, 1.0) * 0.55 + fl * 1.3 + exp(-br * 0.55) * float(br > 0.0) * 0.62) * out_
	for kv in [["fire", fire], ["fire_pos", Vector3(0, 0.55 + 1.3 * clampf(power, 0.0, 1.0) + 0.6 * exp(-br * 2.0) * float(br > 0.0), 0.0)], ["gas", gas]]: floor_mat.set_shader_parameter(kv[0], kv[1])
	_put("fume", "t", t); _put("fume", "fire", fire); _put("fume", "dens", 0.42 * out_); _put("fume", "amount", _e(TOSS[0], CATCH, t) * (1.0 - _e(BURST + 0.6, BURST + 1.4, t))); (mats["fume_node"] as Node3D).visible = t > TOSS[0] and not lite
	_put("cloud", "t", t); _put("cloud", "born", BURST - 0.02); _put("cloud", "fire", fire); _put("cloud", "dens", 0.66 * out_); (mats["cloud_node"] as Node3D).visible = br > 0.0 and br < 2.4 and not lite
	# --- camera: still, but the great flame pushes it back and every blow shakes it
	cam.fov = cam.get_meta("fov") * (1.0 - 0.035 * _e(1.6, 4.4, t) * (1.0 - _e(BURST, BURST + 0.5, t)))
	# --- once
	_once(0.05, "a", func(): cue.emit("hush", 0.7, 0.8))
	for i in 3: _once(0.45 + i * 0.22, "k%d" % i, func(): cue.emit("click", 0.9, 0.9 + i * 0.12))
	_once(0.98, "gas", func(): cue.emit("charge", 0.7, 1.1)); _once(1.45, "fall", func(): cue.emit("swish_heavy", 0.9, 0.7))
	_once(LAND, "land", func(): cue.emit("slam", 1.0, 0.95); cue.emit("bell_toll", 0.55, 1.7); shake.emit(1.0))
	for i in 3:
		_once(TOSS[i], "t%d" % i, func(): cue.emit("swish_heavy", 0.8, 1.0 + 0.12 * i)); _once(TOSS[i] + 0.12, "f%d" % i, func(): cue.emit("fire_burst", 0.55 + 0.15 * i, 1.25 - 0.12 * i)); _once(TOSS[i] + 0.46, "c%d" % i, func(): cue.emit("thud", 0.9, 1.0); cue.emit("clash", 0.4, 0.8 + 0.1 * i); shake.emit(0.45 + 0.12 * i))
	_once(CATCH, "roar", func(): cue.emit("film_furnace_roar", 1.0, 1.0); shake.emit(0.8)); _once(ROLL + 0.42, "hit", func(): cue.emit("fire_burst", 1.0, 0.8); shake.emit(1.1))
	_once(BURST + 0.12, "blow", func(): hit.emit()); _once(BURST, "burst", func(): cue.emit("metal_break", 1.0, 0.8); cue.emit("quake", 1.0, 1.0); shake.emit(1.5)); _once(BURST + 0.45, "coins", func(): cue.emit("coin_ring", 0.5, 0.7))
