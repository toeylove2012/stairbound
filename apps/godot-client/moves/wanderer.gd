class_name Wanderer
# The Ronin's body: one solid with seventeen bones, moved here (two bones to a limb, bent by where hand and foot shall be), so that he goes from pose to pose without a jump.
# Measures of the model sheet: tools/godot-engine/ronin_model.py. Forward is +Z, his left is +X, feet at y = 0.
const S := 0.000863
static func j(px: float, py: float, side: float) -> Vector3: return Vector3((px - 875.5) * S, (2222.0 - py) * S, (930.0 - side) * S)
static var HIP := j(875.5, 1130, 890); static var WAIST := j(875.5, 1010, 890); static var NECK := j(875.5, 470, 880)
static var ARM := [j(652, 600, 965), j(490, 915, 985), j(338, 1165, 965)]; static var LEG := [j(775, 1180, 905), j(702, 1610, 938), j(675, 2105, 955)] # his right side; the left one is the mirror
const MOUTH := Vector3(0.165, 1.03, 0.155); const AX := Vector3(0.519, -0.329, -0.788) # the scabbard at rest ...
const MOUTH2 := Vector3(0.27, 1.03, 0.13); const AX2 := Vector3(0.935, -0.12, -0.334) # ... and turned out to take the blade back: only so can an arm reach
const GRIP := 0.15 # from the guard to the middle of the hand
const KEYS := ["hold", "grab", "saya", "out", "s", "dir", "hip", "back", "lean", "head", "tilt", "twist", "turn", "lf", "rf", "lh", "rh", "ltoe", "rtoe"]
static func pose(o: Dictionary) -> Dictionary: # what is not said is at rest
	var d := {"hip": 0.94, "back": 0.0, "lean": 0.0, "head": 0.0, "tilt": 0.0, "twist": 0.0, "turn": 0.0, "lf": Vector3(0.17, 0, 0.0), "rf": Vector3(-0.17, 0, 0.0), "lh": Vector3(0.36, 0.86, 0.06), "rh": Vector3(-0.36, 0.86, 0.06), "ltoe": 0.0, "rtoe": 0.0, "hold": 0.0, "grab": 0.0, "saya": 0.0, "out": 0.0, "s": 0.0, "dir": Vector3(0, 0, 1)}
	return d.merged(o, true)
static func mix(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var o := {}
	for q in KEYS: o[q] = lerp(a[q], b[q], k)
	return o
static func _frame(d: Vector3, f: Vector3) -> Basis: var y := d.normalized(); var x := y.cross(f).normalized(); return Basis(x, y, x.cross(y))
static func _limb(a: Vector3, to: Vector3, r: Array, pole: Vector3, toward: bool, out: Array, i: int) -> Basis: # bones i and i + 1
	var l1: float = (r[1] - r[0]).length(); var l2: float = (r[2] - r[1]).length(); var v := to - a; var n := clampf(v.length(), absf(l1 - l2) + 0.02, l1 + l2 - 0.003); var u := v.normalized(); var c := (l1 * l1 + n * n - l2 * l2) / (2.0 * l1 * n); var p := (pole - u * pole.dot(u)).normalized(); var m := a + (u * c + p * sqrt(maxf(0.0, 1.0 - c * c))) * l1; var e := a + u * n
	var f := -p if toward else p; var b1 := _frame(m - a, f) * _frame(r[1] - r[0], Vector3.BACK).inverse(); var b2 := _frame(e - m, f) * _frame(r[2] - r[1], Vector3.BACK).inverse()
	out[i] = Transform3D(b1, a - b1 * r[0]); out[i + 1] = Transform3D(b2, m - b2 * r[1]); return b2
static func bones(o: Dictionary) -> Array:
	var out := []; out.resize(17); var hip := Basis(Vector3.UP, o.turn) * Basis(Vector3.RIGHT, o.lean * 0.30); var h := Vector3(0, o.hip, o.back); out[0] = Transform3D(hip, h - hip * HIP)
	var ch := Basis(Vector3.UP, o.turn + o.twist) * Basis(Vector3.RIGHT, o.lean); var w: Vector3 = out[0] * WAIST; out[1] = Transform3D(ch, w - ch * WAIST)
	var hd := Basis(Vector3.UP, o.turn * 0.5) * Basis(Vector3.RIGHT, o.head) * Basis(Vector3.BACK, o.tilt); var nk: Vector3 = out[1] * NECK; out[2] = Transform3D(hd, nk - hd * NECK)
	var sd := AX.slerp(AX2, o.saya); out[16] = out[0] * Transform3D(_along(sd), MOUTH.lerp(MOUTH2, o.saya)) * Transform3D(_along(AX), MOUTH).affine_inverse(); var ax: Vector3 = (out[16].basis * AX).normalized(); var mo: Vector3 = out[16] * MOUTH
	for s in 2: # left, right; hold: the left hand is on the scabbard; grab: the right one on the hilt, s = how far the blade is out
		var k := Vector3(-1 if s == 0 else 1, 1, 1); var A := ARM.map(func(q): return q * k); var L := LEG.map(func(q): return q * k); var hand: Vector3 = o.lh if s == 0 else o.rh; var sh: Vector3 = out[1] * A[0]; var on: Vector3 = mo + ax * 0.05 if s == 0 else mo - ax * (o.s + GRIP); hand = hand.lerp(on - (on - sh).normalized() * 0.075, o.hold if s == 0 else o.grab); var foot: Vector3 = o.lf if s == 0 else o.rf; var toe: float = o.ltoe if s == 0 else o.rtoe; var sg := 1.0 if s == 0 else -1.0
		var b := _limb(sh, hand, A, ch * Vector3(sg * 0.85, -0.45, -0.45), true, out, 3 if s == 0 else 6); var wr: Vector3 = out[4 if s == 0 else 7] * A[2]; out[5 if s == 0 else 8] = Transform3D(b, wr - b * A[2])
		var an := foot + Vector3(0, L[2].y, 0) + Vector3(0, 0, -0.02); _limb(out[0] * L[0], an, L, hip * Vector3(sg * 0.22, 0.0, 1.0), false, out, 9 if s == 0 else 12); var fb := Basis(Vector3.UP, o.turn * 0.4 + sg * 0.05) * Basis(Vector3.RIGHT, toe); var ak: Vector3 = out[10 if s == 0 else 13] * L[2]; out[11 if s == 0 else 14] = Transform3D(fb, ak - fb * L[2])
	var hang := Basis(Vector3.UP, o.turn + o.twist * 0.5) * Basis(Vector3.RIGHT, o.lean * 0.55); var top: Vector3 = out[1] * NECK; out[15] = Transform3D(hang, top - hang * NECK); return out
static func _along(d: Vector3) -> Basis: return Basis.looking_at(-d, Vector3.UP)
static func sword(b: Array, o: Dictionary) -> Transform3D: # in the scabbard's line, or in the hand
	var h: Vector3 = b[8] * j(335, 1245, 965); var ax: Vector3 = (b[16].basis * AX).normalized(); var at: Vector3 = b[16] * MOUTH - ax * o.s; var d := (o.dir as Vector3).normalized(); d = ax.slerp(d, o.out).normalized(); return Transform3D(_along(d), at.lerp(h + d * GRIP, o.out))
static func rows(b: Array) -> PackedVector4Array:
	var r := PackedVector4Array()
	for q: Transform3D in b:
		for i in 3: r.append(Vector4(q.basis.x[i], q.basis.y[i], q.basis.z[i], q.origin[i]))
	return r
static func paint(m: ShaderMaterial) -> void: # the sheet
	for k in [["front", "front"], ["rear", "back"], ["legs", "legs"], ["cloak", "cloak"], ["hat", "hat"], ["katana", "katana"]]: m.set_shader_parameter(k[0], load("res://art/ronin/%s.webp" % k[1]))
	m.set_shader_parameter("bone", rows(bones(pose({}))))
static func bake() -> void: # (custom data as floats: the web renderer reads only the first of four bytes) the raw files of ronin_model.py -> meshes that Godot packs
	for n in ["body", "body_low", "sword"]:
		var f := FileAccess.open("res://art/ronin/%s.raw" % n, FileAccess.READ); var c := f.get_32(); var k := f.get_32(); var r := f.get_buffer(c * 64).to_float32_array(); var ix := f.get_buffer(k * 4).to_int32_array(); var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var C := PackedColorArray(); var X := PackedFloat32Array()
		for i in c: var o := i * 16; V.append(Vector3(r[o], r[o + 1], r[o + 2])); N.append(Vector3(r[o + 3], r[o + 4], r[o + 5]).normalized()); U.append(Vector2(r[o + 6], r[o + 7])); C.append(Color(r[o + 8], r[o + 9], r[o + 10], r[o + 11])); X.append_array([r[o + 12] / 17.0, r[o + 13] / 17.0, r[o + 14], r[o + 15]])
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = V; a[Mesh.ARRAY_NORMAL] = N; a[Mesh.ARRAY_TEX_UV] = U; a[Mesh.ARRAY_COLOR] = C; a[Mesh.ARRAY_CUSTOM0] = X; a[Mesh.ARRAY_INDEX] = ix
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); m.custom_aabb = AABB(Vector3(-4, -2, -4), Vector3(8, 6, 8)); print(n, " ", c, " ", ResourceSaver.save(m, "res://art/ronin/%s.res" % n, ResourceSaver.FLAG_COMPRESS))
