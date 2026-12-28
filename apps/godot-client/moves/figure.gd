class_name Ronin
# The wanderer of the card, built from simple solids: a wide straw hat, a torn cloak, a long blade. Seen from high above the hat does most of the work.
# Forward is +Z, feet at y = 0, about 1.8 units tall. COLOR = paint, alpha = matter (0 cloth, 0.5 straw, 1 metal). CUSTOM0 = (how much the wind moves it, phase, along, across).
var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var X := PackedFloat32Array()
const CLOTH := Color(0.115, 0.095, 0.105, 0.0); const LEATHER := Color(0.20, 0.115, 0.07, 0.0); const SKIN := Color(0.10, 0.06, 0.05, 0.0); const STRAW := Color(0.72, 0.52, 0.25, 0.5); const STEEL := Color(0.86, 0.90, 0.96, 1.0); const RED := Color(0.62, 0.05, 0.05, 0.0)

func _p(p: Vector3, n: Vector3, c: Color, w := 0.0, ph := 0.0, al := 0.0, ac := 0.0) -> void: V.append(p); N.append(n); C.append(c); X.append_array([w, ph, al, ac])
func _q(a: Vector3, b: Vector3, c: Vector3, d: Vector3, na: Vector3, nb: Vector3, nc: Vector3, nd: Vector3, col: Color) -> void:
	_p(a, na, col); _p(b, nb, col); _p(c, nc, col); _p(a, na, col); _p(c, nc, col); _p(d, nd, col)
func tube(a: Vector3, b: Vector3, ra: float, rb: float, col: Color, k := 9, flat := 1.0) -> void:
	var d := (b - a).normalized(); var s := d.cross(Vector3.FORWARD if absf(d.z) < 0.9 else Vector3.UP).normalized(); var u := s.cross(d)
	for i in k:
		var g := TAU * i / k; var h := TAU * (i + 1) / k; var o := s * cos(g) + u * sin(g) * flat; var p := s * cos(h) + u * sin(h) * flat
		_q(a + o * ra, a + p * ra, b + p * rb, b + o * rb, o, p, p, o, col); _p(b + o * rb, d, col); _p(b + p * rb, d, col); _p(b, d, col); _p(a + o * ra, -d, col); _p(a, -d, col); _p(a + p * ra, -d, col)
func hat(at: Vector3, tip: Basis) -> void:
	var P := [Vector2(0.02, 0.33), Vector2(0.12, 0.25), Vector2(0.27, 0.12), Vector2(0.45, -0.01), Vector2(0.465, -0.035), Vector2(0.27, 0.075), Vector2(0.0, 0.18)]; var K := 30
	for j in P.size() - 1:
		for i in K:
			var q := []; var nn := []
			for e in [[j, i], [j, i + 1], [j + 1, i + 1], [j + 1, i]]:
				var g: float = TAU * float(e[1]) / K; var pr: Vector2 = P[e[0]]; var r := pr.x * (1.0 + (0.045 * sin(e[1] * 7.3) + 0.03 * sin(e[1] * 3.1) if e[0] in [3, 4] else 0.0)); var d: Vector2 = (P[j + 1] - P[j] as Vector2).normalized()
				q.append(at + tip * Vector3(cos(g) * r, pr.y, sin(g) * r)); nn.append((tip * Vector3(cos(g) * -d.y, d.x, sin(g) * -d.y)).normalized())
			_q(q[0], q[1], q[2], q[3], nn[0], nn[1], nn[2], nn[3], STRAW if j < 4 else Color(0.16, 0.09, 0.05, 0.5))
	for i in 18: # the binding
		var g := TAU * i / 18.0; var h := TAU * (i + 1) / 18.0; tube(at + tip * Vector3(cos(g) * 0.28, 0.122, sin(g) * 0.28), at + tip * Vector3(cos(h) * 0.28, 0.122, sin(h) * 0.28), 0.014, 0.014, Color(0.30, 0.17, 0.07, 0.5), 4)
# a cloth that hangs: from a to b, falling along `down`, its lower end torn
func cloth(a: Vector3, b: Vector3, down: Vector3, spread: float, col: Color, w: float, nx := 9, ny := 12, ph := 0.0) -> void:
	var at := func(i: int, j: int) -> Vector3:
		var u := float(i) / nx; var v := float(j) / ny; var m := a.lerp(b, 0.5); return a.lerp(b, u) + down * v * (0.80 + 0.20 * sin(u * 17.0 + ph) * sin(u * 5.0 + 1.0)) + (a.lerp(b, u) - m) * spread * v
	for j in ny:
		for i in nx:
			for e in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var p: Vector3 = at.call(i + e[0], j + e[1]); var n: Vector3 = ((at.call(i + 1, j) - at.call(i, j)) as Vector3).cross(at.call(i, j + 1) - at.call(i, j)).normalized(); var v := float(j + e[1]) / ny; _p(p, n, Color(col.r, col.g, col.b, 0.25), w * v * v + 0.12 * w * v, ph + float(i + e[0]) / nx * 2.0, v, float(i + e[0]) / nx)
func blade(at: Vector3, dir: Vector3, up: Vector3, long_: float, sheath_ := false) -> void: # hilt behind `at`, blade in front
	var s := dir.cross(up).normalized(); var K := 10; tube(at - dir * 0.30, at, 0.024, 0.026, Color(0.09, 0.05, 0.06, 0.0), 6); tube(at - dir * 0.005, at + dir * 0.018, 0.062, 0.062, Color(0.45, 0.30, 0.12, 0.0), 10)
	if sheath_: return
	for i in K:
		var f := float(i) / K; var g := float(i + 1) / K; var c0 := at + dir * long_ * f + up * 0.13 * f * f; var c1 := at + dir * long_ * g + up * 0.13 * g * g; var h0 := 0.046 * (1.0 - 0.15 * f); var h1 := 0.046 * (1.0 - 0.15 * g) if i < K - 1 else 0.002; var t0 := 0.010
		for z in [-1.0, 1.0]: _q(c0 + up * h0, c1 + up * h1, c1 - up * h1 + s * 0.0, c0 - up * h0, (s * z + up * 0.5).normalized(), (s * z + up * 0.5).normalized(), (s * z - up * 0.7).normalized(), (s * z - up * 0.7).normalized(), STEEL)
		_q(c0 + up * h0 + s * t0, c1 + up * h1 + s * t0, c1 + up * h1 - s * t0, c0 + up * h0 - s * t0, up, up, up, up, STEEL)

# pose: hip (height), lean (radians, forward), head (radians), feet and hands in figure space, wind behind him
func body(o: Dictionary) -> Ronin:
	var hip := Vector3(0, o.hip, o.get("back", 0.0)); var L := Basis(Vector3.RIGHT, o.lean); var chest := hip + L * Vector3(0, 0.50, 0); var neck := hip + L * Vector3(0, 0.66, 0.01); var H := Basis(Vector3.RIGHT, o.head) * Basis(Vector3.BACK, o.get("tilt", 0.0))
	for i in 2:
		var x := 0.10 if i == 0 else -0.10; var f: Vector3 = o.feet[i]; var h := hip + Vector3(x, 0, 0); var k := (h + f) * 0.5 + Vector3(x * 0.4, 0.05, 0.10 + 0.25 * maxf(0.0, 0.62 - (h - f).length())); tube(h, k, 0.115, 0.085, CLOTH); tube(k, f + Vector3(0, 0.10, 0), 0.080, 0.055, Color(0.11, 0.075, 0.07, 0.0)); tube(f + Vector3(0, 0.05, -0.06), f + Vector3(0, 0.04, 0.15), 0.055, 0.045, Color(0.11, 0.075, 0.07, 0.0))
	tube(hip - L * Vector3(0, 0.05, 0), chest, 0.18, 0.25, CLOTH, 10, 0.75); tube(hip + L * Vector3(0, 0.02, 0), hip + L * Vector3(0, 0.10, 0), 0.185, 0.185, LEATHER, 10, 0.8)
	tube(chest + L * Vector3(-0.29, 0.07, 0), chest + L * Vector3(0.29, 0.07, 0), 0.115, 0.115, CLOTH); tube(chest + L * Vector3(-0.21, 0.17, 0), chest + L * Vector3(-0.40, 0.03, 0), 0.10, 0.15, LEATHER, 9, 0.8); tube(neck, neck + H * Vector3(0, 0.19, 0.01), 0.075, 0.095, SKIN); tube(neck - Vector3(0, 0.06, 0), neck + Vector3(0, 0.05, 0), 0.17, 0.12, RED, 10)
	for i in 2:
		var s := chest + L * Vector3(0.31 if i == 0 else -0.31, 0.05, 0); var h: Vector3 = o.hands[i]; var e := (s + h) * 0.5 + Vector3(0.09 if i == 0 else -0.09, -0.05, -0.08); tube(s, e, 0.075, 0.058, CLOTH); tube(e, h, 0.058, 0.040, LEATHER); tube(h - Vector3(0, 0.035, 0), h + Vector3(0, 0.035, 0), 0.045, 0.045, SKIN, 6)
	var back := L * Vector3(0, 0, -0.15); cloth(chest + L * Vector3(-0.32, 0.15, 0) + back, chest + L * Vector3(0.32, 0.15, 0) + back, Vector3(0, -1.08, -0.30), 0.65, Color(0.25, 0.135, 0.125), 1.0, 10, 13)
	for i in 5: # the skirt of the coat
		var g := TAU * i / 5.0 + 0.3; var g2 := TAU * (i + 1.15) / 5.0 + 0.3; cloth(hip + Vector3(cos(g) * 0.17, 0.02, sin(g) * 0.14), hip + Vector3(cos(g2) * 0.17, 0.02, sin(g2) * 0.14), Vector3((cos(g) + cos(g2)) * 0.14, -o.hip * 1.12, (sin(g) + sin(g2)) * 0.12 - 0.05), 0.7, CLOTH, 0.28, 3, 5, i * 1.7)
	for i in 2: cloth(neck + Vector3(-0.05 + 0.08 * i, 0.02, -0.12), neck + Vector3(0.01 + 0.08 * i, 0.02, -0.12), Vector3(0.05 * i, -0.75 - 0.15 * i, -0.25), 0.15, RED, 1.7, 1, 13, 3.0 + i * 1.3)
	hat(neck + H * Vector3(0, 0.12, 0.0), H); return self
func done() -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = V; a[Mesh.ARRAY_NORMAL] = N; a[Mesh.ARRAY_COLOR] = C; a[Mesh.ARRAY_CUSTOM0] = X
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); m.custom_aabb = AABB(Vector3(-4, -2, -4), Vector3(8, 6, 8)); return m
