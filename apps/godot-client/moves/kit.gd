class_name Kit
# Builds the solid things of the big moves out of simple bodies. col.a is the matter (0 matte, 0.5 satin, 1 metal); g is how much it glows; g0..g1 is where it lies on the way it grows.
var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var X := PackedFloat32Array(); var at := Transform3D.IDENTITY; var g := 0.0; var g0 := 0.0; var g1 := 0.0
const IRON := Color(0.20, 0.20, 0.23, 1.0); const STEEL := Color(0.78, 0.82, 0.90, 1.0); const GOLD := Color(0.95, 0.66, 0.25, 1.0); const SILVER := Color(0.92, 0.92, 0.95, 1.0); const WOOD := Color(0.22, 0.10, 0.055, 0.3); const BONE := Color(0.78, 0.72, 0.60, 0.4)
func v(p: Vector3, n: Vector3, c: Color, k := 0.0, r := 0.0) -> void: V.append(at * p); N.append((at.basis * n).normalized()); C.append(c); X.append_array([g, lerpf(g0, g1, k), 0.0, r])
func quad(p: Array, n: Array, c: Color, k := [0.0, 0.0, 0.0, 0.0], r := [0.0, 0.0, 0.0, 0.0]) -> void:
	for i in [0, 1, 2, 0, 2, 3]: v(p[i], n[i], c, k[i], r[i])
func flat(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void: var n := (b - a).cross(c - a).normalized(); quad([a, b, c, d], [n, n, n, n], col)
func tri(a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	var n := (b - a).cross(c - a).normalized()
	for p in [a, b, c]: v(p, n, col)
func box(m: Vector3, s: Vector3, col: Color) -> Kit:
	var h: Vector3 = s * 0.5
	for d: Array in [[Vector3(h.x, 0, 0), Vector3(0, h.y, 0), Vector3(0, 0, h.z)], [Vector3(0, h.y, 0), Vector3(0, 0, h.z), Vector3(h.x, 0, 0)], [Vector3(0, 0, h.z), Vector3(h.x, 0, 0), Vector3(0, h.y, 0)]]:
		for e in [1.0, -1.0]: var n: Vector3 = d[0].normalized() * e; quad([m + d[0] * e - d[1] - d[2], m + d[0] * e + d[1] - d[2], m + d[0] * e + d[1] + d[2], m + d[0] * e - d[1] + d[2]], [n, n, n, n], col)
	return self
# a line of points with a radius at each: a finger, a thorn, a handle. `flat_` presses it
func path(P: Array, R: Array, col: Color, k := 9, flat_ := 1.0, caps := true) -> Kit:
	var S := []; var U := (P[1] - P[0] as Vector3).normalized(); var s := U.cross(Vector3.FORWARD if absf(U.z) < 0.9 else Vector3.UP).normalized(); var L := P.size()
	for i in L:
		var d := (P[mini(i + 1, L - 1)] - P[maxi(i - 1, 0)] as Vector3).normalized(); s = (s - d * s.dot(d)).normalized(); S.append([d, s, s.cross(d)])
	for i in L - 1:
		var q0 := float(i) / (L - 1); var q1 := float(i + 1) / (L - 1)
		for j in k:
			var o := []
			for e in [[i, j], [i, j + 1], [i + 1, j + 1], [i + 1, j]]: var a: float = TAU * e[1] / k; o.append((S[e[0]][1] * cos(a) + S[e[0]][2] * sin(a) * flat_) as Vector3)
			var tilt: float = (R[i] - R[i + 1]) / maxf(0.001, (P[i + 1] - P[i] as Vector3).length()); quad([P[i] + o[0] * R[i], P[i] + o[1] * R[i], P[i + 1] + o[2] * R[i + 1], P[i + 1] + o[3] * R[i + 1]], [o[0] + S[i][0] * tilt, o[1] + S[i][0] * tilt, o[2] + S[i + 1][0] * tilt, o[3] + S[i + 1][0] * tilt], col, [q0, q0, q1, q1], [R[i], R[i], R[i + 1], R[i + 1]])
	if caps:
		for e in [0, L - 1]:
			var n: Vector3 = S[e][0] * (-1.0 if e == 0 else 1.0)
			for j in k:
				var a := TAU * j / k; var b := TAU * (j + 1) / k
				for p in [P[e], P[e] + (S[e][1] * cos(a) + S[e][2] * sin(a) * flat_) * R[e], P[e] + (S[e][1] * cos(b) + S[e][2] * sin(b) * flat_) * R[e]]: v(p, n, col, float(e) / (L - 1), R[e])
	return self
func tube(a: Vector3, b: Vector3, ra: float, rb: float, col: Color, k := 10, flat_ := 1.0) -> Kit: return path([a, b], [ra, rb], col, k, flat_)
# a profile (radius, height) turned round the upright axis
func lathe(P: Array, col: Color, k := 32, turn := TAU) -> Kit:
	var nr := []
	for j in P.size() - 1: var d := (P[j + 1] - P[j] as Vector2).normalized(); nr.append(Vector2(d.y, -d.x))
	for j in P.size() - 1:
		var na: Vector2 = nr[j]; var nb: Vector2 = nr[j]
		if j > 0 and na.dot(nr[j - 1]) > 0.72: na = (na + nr[j - 1]).normalized()
		if j < nr.size() - 1 and nb.dot(nr[j + 1]) > 0.72: nb = (nb + nr[j + 1]).normalized()
		for i in k:
			var p := []; var n := []
			for e in [[j, i, na], [j + 1, i, nb], [j + 1, i + 1, nb], [j, i + 1, na]]: var a: float = turn * e[1] / k; p.append(Vector3(cos(a) * P[e[0]].x, P[e[0]].y, sin(a) * P[e[0]].x)); n.append(Vector3(cos(a) * e[2].x, e[2].y, sin(a) * e[2].x))
			var q0 := float(j) / (P.size() - 1); var q1 := float(j + 1) / (P.size() - 1); quad(p, n, col, [q0, q1, q1, q0])
	return self
func ring(m: Vector3, R: float, r: float, col: Color, k := 36, e := 8, squash := 1.0) -> Kit: # lies flat
	for i in k:
		for j in e:
			var p := []; var n := []
			for q in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]: var a: float = TAU * q[0] / k; var b: float = TAU * q[1] / e; var d := Vector3(cos(a), 0, sin(a)); n.append(d * cos(b) + Vector3(0, sin(b), 0)); p.append(m + d * (R + r * cos(b)) + Vector3(0, r * squash * sin(b), 0))
			quad(p, n, col, [float(i) / k, float(i + 1) / k, float(i + 1) / k, float(i) / k])
	return self
func ball(m: Vector3, r: Vector3, col: Color, k := 14) -> Kit:
	var h := k / 2
	for j in h:
		for i in k:
			var p := []; var n := []
			for e in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]: var a: float = TAU * e[0] / k; var b: float = PI * e[1] / h; var d := Vector3(cos(a) * sin(b), cos(b), sin(a) * sin(b)); p.append(m + d * r); n.append((d / r).normalized())
			quad(p, n, col)
	return self
func done(reach := 14.0) -> ArrayMesh:
	var a: Array = []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = V; a[Mesh.ARRAY_NORMAL] = N; a[Mesh.ARRAY_COLOR] = C; a[Mesh.ARRAY_CUSTOM0] = X
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); m.custom_aabb = AABB(Vector3.ONE * -reach, Vector3.ONE * reach * 2.0); return m
# a hand, palm down, fingers towards -z, thumb on the +x side; `curl` 0 open .. 1 a fist. One finger is a chain of three bones.
static func bones(f: int, curl: float) -> Array:
	var x: float = [-0.62, -0.21, 0.21, 0.62][f]; var l: float = [0.78, 0.95, 1.0, 0.88][f]; var p := Vector3(x, 0.10, -0.80); var a := -0.12 + 1.45 * curl; var P := [p]
	for i in 3: p += Vector3(x * 0.10 * (1.0 - curl), -sin(a), -cos(a)) * l * [0.62, 0.46, 0.34][i]; P.append(p); a += [1.65, 1.15, 0.0][i] * curl + 0.18 * (1.0 - curl)
	return P
func hand(curl: float, col: Color, claw := Color(0, 0, 0, 0), facets := 6) -> Kit:
	path([Vector3(0, 0.0, 1.9), Vector3(0, 0.02, 0.9), Vector3(0, 0.0, 0.45)], [0.62, 0.50, 0.58], col, facets + 2, 0.75); path([Vector3(0, 0, 0.55), Vector3(0, 0.02, 0.15), Vector3(0, 0.05, -0.35), Vector3(0, 0.08, -0.86)], [0.62, 0.86, 0.93, 0.84], col, facets + 2, 0.46)
	for f in 4:
		var P := bones(f, curl); path([P[0] + Vector3(0, 0, 0.12), P[1]], [0.235, 0.215], col, facets); path([P[1], P[2]], [0.222, 0.19], col, facets)
		if claw.a > 0.0: path([P[2], P[3]], [0.20, 0.15], col, facets); path([P[3], P[3] + (P[3] - P[2]).normalized() * 0.42], [0.13, 0.005], claw, facets)
		else: path([P[2], P[3]], [0.20, 0.16], col, facets)
		for i in 3: ball(P[i], Vector3.ONE * [0.255, 0.235, 0.205][i], col, facets + 2)
	var q := Vector3(0.74, -0.05, -0.10); var r := Vector3(1.12 - 0.25 * curl, -0.12 - 0.16 * curl, -0.62 - 0.22 * curl); var s_ := Vector3(1.24 - 0.92 * curl, -0.16 - 0.52 * curl, -1.12 + 0.05 * curl); path([Vector3(0.40, 0, 0.25), q, r], [0.30, 0.29, 0.235], col, facets); path([r, s_], [0.23, 0.165], col, facets); ball(r, Vector3.ONE * 0.25, col, facets + 2)
	if claw.a > 0.0: path([s_, s_ + (s_ - r).normalized() * 0.40], [0.14, 0.005], claw, facets)
	return self
