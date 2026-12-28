class_name Solids
# Simple round solids for the big moves. COLOR = paint, alpha = matter; CUSTOM0 = (how much the wind moves it, phase, along, across).
var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var X := PackedFloat32Array()

func _p(p: Vector3, n: Vector3, c: Color, w := 0.0, ph := 0.0, al := 0.0, ac := 0.0) -> void: V.append(p); N.append(n); C.append(c); X.append_array([w, ph, al, ac])
func _q(a: Vector3, b: Vector3, c: Vector3, d: Vector3, na: Vector3, nb: Vector3, nc: Vector3, nd: Vector3, col: Color) -> void:
	_p(a, na, col); _p(b, nb, col); _p(c, nc, col); _p(a, na, col); _p(c, nc, col); _p(d, nd, col)
func tube(a: Vector3, b: Vector3, ra: float, rb: float, col: Color, k := 9, flat := 1.0) -> void:
	var d := (b - a).normalized(); var s := d.cross(Vector3.FORWARD if absf(d.z) < 0.9 else Vector3.UP).normalized(); var u := s.cross(d)
	for i in k:
		var g := TAU * i / k; var h := TAU * (i + 1) / k; var o := s * cos(g) + u * sin(g) * flat; var p := s * cos(h) + u * sin(h) * flat
		_q(a + o * ra, a + p * ra, b + p * rb, b + o * rb, o, p, p, o, col); _p(b + o * rb, d, col); _p(b + p * rb, d, col); _p(b, d, col); _p(a + o * ra, -d, col); _p(a, -d, col); _p(a + p * ra, -d, col)
func done() -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = V; a[Mesh.ARRAY_NORMAL] = N; a[Mesh.ARRAY_COLOR] = C; a[Mesh.ARRAY_CUSTOM0] = X
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); m.custom_aabb = AABB(Vector3(-4, -2, -4), Vector3(8, 6, 8)); return m
