extends BigMove
# FLAMBE FOR EVERYONE. The rule of this move: the enemies are the dish.
#   the plate under them is a stove, and it is lit   the pan scoops them up, tosses them twice   the PLAYER flings them (tap): up, out of the picture
#   nothing. a drop of sauce.   they come down burning, the whole pan takes fire   and they are served, one plate after another
const LEN := 8.3
const GAS := 0.50
const SCOOP := 1.50
const TOSS := [2.30, 3.02]
const AIRTIME := 0.56
const FLING := 3.95
const BACK := 5.02
const CATCH := 5.30
const SERVE := 6.32
const DOWN := [6.80, 6.94, 7.08]
const LEAVE := 7.12
var pan: Node3D
var heat := 0.0

func build() -> void:
	length = LEN; damage = 5; warm_at = [0.9, 1.2, 1.8, 2.5, 5.2, 5.6, 6.0, 6.6]; hold_at = FLING - 0.02; wait = 1.8; _halves(); _tap_ring()
	for i in 3: _put("half%d" % (i * 2), "side", 0.0)
	floor_mat.set_shader_parameter("plate_n", load("res://art/plate.png")); floor_mat.set_shader_parameter("plate_p", load("res://art/plate_p.png"))
	pan = Node3D.new(); add_child(pan); mats["pan"] = pan
	var body := MeshInstance3D.new(); body.mesh = _pan_mesh(); body.material_override = _mat("copper"); pan.add_child(body); mats["whole"] = body
	var iron := _mat("copper", "iron"); iron.set_shader_parameter("outer_c", Vector3(0.34, 0.33, 0.36)); iron.set_shader_parameter("inner_c", Vector3(0.2, 0.2, 0.22))
	add_child(_many("post", 8, _post_mesh(), iron, func(i: int, _r: RandomNumberGenerator) -> Array: return [_lamp(i), Color(0, 0, 0, 0)]))
	_flames("lamp", 24, 0, func(i: int, r: RandomNumberGenerator) -> Array:
		var a := TAU * (i % 3) / 3.0 + 0.5
		return [_lamp(i / 3) + Vector3(cos(a) * 0.05, 0.74, sin(a) * 0.05), Color(float(i / 3) / 9.0, 1.0, 0.62 + 0.2 * r.randf(), r.randf())])
	_put("lamp", "lean_k", 0.0)
	_smoke("fume", 9, true, 1.0); _smoke("cloud", 12, false, 1.5)
	for i in 3:
		var n := Node3D.new(); add_child(n); mats["tail%d_at" % i] = n
		var tm := _mat("flame_body", "tail%d" % i); tm.set_shader_parameter("mode", 2); tm.render_priority = 3
		n.add_child(_many("tail%d" % i, 4, _quad(true), tm, func(k: int, r: RandomNumberGenerator) -> Array: return [Vector3((k - 1.5) * 0.28, -0.1, 0), Color(k * 0.27 + i * 0.1, 0, 1.5 + 0.9 * r.randf(), r.randf())]))
	var sauce := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(3.9, 3.9); sauce.mesh = q; sauce.position.y = 0.30; sauce.material_override = _mat("sauce"); pan.add_child(sauce); mats["sauce_node"] = sauce
	_flames("burner", 64, 0, func(i: int, r: RandomNumberGenerator) -> Array:
		var a := TAU * i / 64.0; var rad := 1.80 + 0.10 * (i % 2)
		return [Vector3(cos(a) * rad, 0.02, sin(a) * rad), Color(fposmod(a / TAU + 0.5, 1.0), rad / 4.0, 1.05 + 0.40 * r.randf(), r.randf())])
	_flames("wave", 170, 1, func(_i: int, r: RandomNumberGenerator) -> Array:
		var a := r.randf() * TAU; var k := sqrt(r.randf()); var p := Vector3(cos(a) * k * 4.9, 0.0, sin(a) * k * 2.7 - 0.25)
		return [p, Color(r.randf(), k, 1.8 + 1.4 * r.randf(), r.randf())])
	_flames("great", 9, 2, func(i: int, r: RandomNumberGenerator) -> Array:
		var a := TAU * i / 8.0; var rad := 0.0 if i == 8 else 0.85
		return [Vector3(cos(a) * rad, 0.30, sin(a) * rad * 0.8), Color(i * 0.137, 0.0, 4.4 if i == 8 else 2.5 + 0.8 * r.randf(), r.randf())], true)
	_embers("rise", 130, true); _embers("land", 150, false); _embers("toss", 150, false); _embers("boom", 260, false)
	for k in ["glow", "core"]:
		var g := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(1, 1); g.mesh = qm; g.material_override = _mat("ring", k); g.position = Vector3(0, 0.9, 0); g.scale = Vector3.ONE * (13.0 if k == "glow" else 5.0); g.extra_cull_margin = 50.0; add_child(g)

func _lamp(i: int) -> Vector3: var a := TAU * (i + 0.5) / 8.0; return Vector3(cos(a) * 4.13, 0.05, sin(a) * 4.13)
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

func _seat(i: int, at = null) -> Transform3D: # lying in the pan
	var a: float = [2.5, 0.35, -1.75][i]; return (pan.transform if at == null else at as Transform3D) * Transform3D(Basis(Vector3.UP, [0.5, -0.4, 0.15][i]) * Basis(Vector3.RIGHT, -PI * 0.5) * Basis.from_scale(Vector3.ONE * 0.90), Vector3(cos(a) * 0.88, 0.66 + 0.07 * i, sin(a) * 0.80))
static func _fly(a: Transform3D, b: Transform3D, u: float, h: float, turns: float) -> Transform3D:
	var p := a.origin.lerp(b.origin, u) + Vector3(0, h * 4.0 * u * (1.0 - u), 0); var q := a.basis.get_rotation_quaternion().slerp(b.basis.get_rotation_quaternion(), u); return Transform3D(Basis(Vector3.RIGHT, turns * TAU * u) * Basis(q) * Basis.from_scale(a.basis.get_scale().lerp(b.basis.get_scale(), u)), p)

func apply() -> void:
	var clock := t + held; var aura := _e(0.0, wait, held) * float(t < FLING); var out_ := 1.0 - _e(LEAVE + 0.25, LEN, t); dark = _e(0.0, 0.5, t) * out_
	# --- the pan: it comes along its handle, under them; a small dip and a flick of the wrist does the rest
	var dir := Vector3(0.50, 0.0, 0.866); var come := clampf((t - SCOOP) / 0.34, 0.0, 1.0); var pos := dir * 10.0 * pow(1.0 - come, 2.2) + Vector3(0, 0.42, 0); var tilt := Vector3.ZERO
	if t > SCOOP + 0.34:
		var b := t - SCOOP - 0.34; tilt.x -= 0.16 * exp(-b * 7.0) * cos(b * 17.0); pos -= dir * 0.35 * exp(-b * 8.0) * sin(b * 20.0)
	for q in [[TOSS[0], 1.0], [TOSS[1], 1.25], [FLING, 1.45], [SERVE, 1.15]]:
		var b: float = t - q[0]; var f: float = q[1]
		if b > -0.22 and b < 0.0:
			var k := _e(-0.22, -0.03, b); pos += Vector3(0, -0.10, 0) * k * f + dir * 0.40 * k * f; tilt.x += 0.13 * k * f
		if b >= 0.0: pos += (dir * 0.40 * (1.0 - _e(0.0, 0.10, b)) - dir * 0.45 * sin(minf(b / 0.42, 1.0) * PI) + Vector3(0, 0.55 * sin(minf(b / 0.36, 1.0) * PI), 0)) * f; tilt.x += (0.13 * (1.0 - _e(0.0, 0.06, b)) - 0.42 * sin(minf(b / 0.40, 1.0) * PI)) * f
	for q in [TOSS[0] + AIRTIME, TOSS[1] + AIRTIME, CATCH]:
		var b: float = t - q
		if b > 0.0: pos.y -= 0.24 * exp(-b * 9.0) * cos(b * 24.0) * sin(minf(b * 40.0, 1.57))
	pos += Vector3(sin(clock * 61.0), 0, cos(clock * 53.0)) * 0.022 * aura; pos.y += 0.10 * aura
	pos += dir * 6.9 * _e(SERVE + 0.16, SERVE + 0.56, t)
	var burn := _e(CATCH, CATCH + 0.10, t) * (1.0 - _e(SERVE - 0.05, SERVE + 0.35, t)); pos += Vector3(sin(t * 47.0), cos(t * 41.0), 0) * 0.02 * burn
	var go := maxf(0.0, t - LEAVE); pos += Vector3(0, 0.35 * sin(minf(go / 0.18, 1.0) * PI), 0) + dir * 26.0 * maxf(0.0, go - 0.24) * maxf(0.0, go - 0.24) + Vector3(0, 3.0 * maxf(0.0, go - 0.24), 0); var spin := TAU * _e(0.0, 0.40, go)
	# away from the stove it is carried high: over the lamps, never through them
	var away_ := Vector2(pos.x, pos.z).length(); pos.y += 1.45 * smoothstep(1.3, 2.7, away_); var over := _e(3.4, 1.0, away_) * float(t > SCOOP and go < 0.95)
	pan.position = pos; pan.basis = Basis(Vector3.UP, spin) * Basis.from_euler(tilt); pan.visible = t > SCOOP and go < 0.95
	# --- the dish
	carry = t >= GAS + 0.25 and t < DOWN[2] and victims.size() > 0
	for i in 3:
		var q: MeshInstance3D = halves[i * 2]; (halves[i * 2 + 1] as Node3D).visible = false; var tail: Node3D = mats["tail%d_at" % i]; var tl := 0.0; var toast := 0.12 * _e(TOSS[0], TOSS[0] + 0.5, t) + 0.18 * _e(TOSS[1], TOSS[1] + 0.5, t) + 0.6 * _e(BACK, CATCH + 0.4, t)
		q.visible = i < victims.size() and victims[i].there and (carry or (victims[i].dies and t >= DOWN[2] and t < DOWN[i] + 0.75)); tail.visible = false
		if not q.visible: continue
		var F := _flat(victims[i].px); var X := F; var seat := _seat(i); var into: float = SCOOP - 0.15 + 0.03 * (2 - i); var key := "half%d" % (i * 2)
		if t < into: # hot feet
			var a := (t - GAS - 0.35 - 0.06 * i) * 6.5
			if a > 0.0:
				var hop := absf(sin(a * PI * 0.5)); X.origin += Vector3(0.05 * sin(a * PI), hop * 0.34 * _e(0.0, 2.0, a), 0); X.basis = Basis(cam.basis.z, 0.13 * sin(a * PI * 0.5 + i)) * X.basis
		elif t < into + 0.46: X = _fly(F, _seat(i, Transform3D(Basis.IDENTITY, Vector3(0, 0.42, 0))).interpolate_with(seat, _e(0.7, 1.0, (t - into) / 0.46)), (t - into) / 0.46, 3.1, -1.0) # up where they stood; the pan comes in under them
		elif t < FLING:
			X = seat
			for k in 2:
				var u: float = (t - TOSS[k] - 0.05 - 0.02 * i) / (AIRTIME - 0.05)
				if u > 0.0 and u < 1.0: X = _fly(seat, seat, u, 1.9 + 0.7 * k + 0.35 * i, -(1.0 + k)); X.basis = Basis(Vector3.UP, sin(u * PI) * (0.6 if i % 2 else -0.6)) * X.basis; X.origin += Vector3([-0.5, 0.0, 0.6][i], 0, 0) * sin(u * PI)
		elif t < BACK: # gone
			var u := t - FLING - 0.05; X = seat; X.origin += Vector3([-2.0, 0.1, 2.2][i] * u, maxf(0.0, u) * 21.0, -1.2 * u); X.basis = Basis(Vector3.RIGHT, -u * 17.0) * X.basis; q.visible = u < 0.7
		elif t < SERVE + 0.06: # and back
			var u := clampf((t - BACK - 0.03 * i) / (CATCH - BACK - 0.02), 0.0, 1.0); var v := 1.0 - u; X = seat; X.origin += Vector3([-1.0, 0.2, 1.2][i] * v, 7.5 * v * (1.0 + 0.4 * v), -0.5 * v); X.basis = Basis(Vector3.RIGHT, -v * 6.0) * X.basis; tl = float(u > 0.0 and u < 1.0) * 1.0
			if t > CATCH: X.origin.y += 0.16 + 0.06 * sin(t * 37.0 + i * 2.0)
		else:
			var a: float = SERVE + 0.06 + 0.05 * i; var u := clampf((t - a) / (DOWN[i] - a), 0.0, 1.0); X = _fly(_seat(i, Transform3D(Basis.IDENTITY, Vector3(0, 0.6, 0))).interpolate_with(seat, 1.0 - _e(0.0, 0.10, u)), F, u, 2.7, -1.0) # thrown out of the pan where it stood, and it draws back under them; tl = 0.5 * (1.0 - u)
		q.transform = X; tail.position = X.origin; tail.visible = tl > 0.02; _put("tail%d" % i, "t", clock); _put("tail%d" % i, "heat", 1.0); _put("tail%d" % i, "power", tl)
		_put(key, "lit", 0.6 * _e(GAS, SCOOP, t)); _put(key, "sun", tint_ * 0.8); _put(key, "toast", toast); _put(key, "t", clock); _put(key, "burn", _e(DOWN[i] + 0.12, DOWN[i] + 0.75, t) * float(victims[i].dies))
	# --- heat, floor
	heat = 0.10 * _e(SCOOP, SCOOP + 0.4, t) + 0.16 * _e(TOSS[0], TOSS[0] + 0.5, t) + 0.20 * _e(TOSS[1], TOSS[1] + 0.5, t) + 0.10 * aura; heat = heat * (1.0 - 0.75 * _e(FLING + 0.25, FLING + 0.7, t) * (1.0 - _e(BACK, CATCH, t))) + (0.62) * _e(CATCH - 0.03, CATCH + 0.10, t); heat = clampf(heat, 0.0, 1.0)
	var y := pan.position.y; var shock := 9.0
	for s in [SCOOP + 0.34, TOSS[0] + AIRTIME, TOSS[1] + AIRTIME, CATCH, DOWN[0], DOWN[1], DOWN[2]]:
		if t >= s: shock = 1.6 + (t - s) * 7.5
	var here := _e(3.0, 0.0, Vector2(pan.position.x, pan.position.z).length()) * float(pan.visible)
	for kv in [["t", clock], ["dim", _e(0.0, 0.5, t) * out_], ["plate", _e(0.08, 0.5, t) * out_], ["trace", _e(0.0, 1.0, (t - 0.18) / 1.0)], ["heat", heat], ["shadow", here * clampf(1.15 - y * 0.35, 0.0, 1.0)], ["shock", shock], ["ash", 0.0]]: floor_mat.set_shader_parameter(kv[0], kv[1])
	# --- fire: quiet blue while the pan is empty, then one great flame
	var burner := _e(0.0, 1.0, (t - GAS) / 0.45) * (1.0 - _e(SERVE + 0.05, SERVE + 0.40, t)); var low := _e(FLING + 0.1, FLING + 0.5, t) * (1.0 - _e(BACK, CATCH, t))
	for k in ["burner", "wave", "great", "lamp"]: _put(k, "t", clock); _put(k, "heat", heat)
	_put("burner", "lit", burner); (mats["burner_node"] as Node3D).visible = burner > 0.0; (mats["burner_node"] as Node3D).scale = Vector3(1.0 + 0.36 * over, 1, 1.0 + 0.36 * over); _put("burner", "squat", over)
	for k in ["burner", "wave", "lamp"]: _put(k, "pan", Vector4(pan.position.x, pan.position.y, pan.position.z, float(pan.visible))); _put(k, "pan_n", pan.basis.y)
	var power := 0.0
	for i in 2:
		var u: float = (t - TOSS[i] - 0.06) / 0.62
		if u > 0.0 and u < 1.0: power = sin(u * PI) * (0.26 + 0.14 * i)
	power = maxf(power, 0.32 * aura); power = maxf(power, burn * (1.18 + 0.07 * sin(t * 23.0)) * (1.0 + 0.25 * exp(-maxf(0.0, t - CATCH) * 5.0))); _put("great", "power", power); (mats["great_node"] as Node3D).visible = power > 0.01; _put("great", "lift", 0.78 * burn) # over the cards that lie in the pan, not through them
	var front := (t - CATCH - 0.10) / 0.95; _put("wave", "front", front * 1.05); (mats["wave_node"] as Node3D).visible = front > 0.0 and front < 1.8
	_put("rise", "t", clock); _put("rise", "heat", _e(0.1, 0.45, heat)); _put("rise", "amount", (0.25 + 0.75 * heat) * burner * out_ * (1.0 - low)); (mats["rise_node"] as Node3D).visible = t > SCOOP
	var tb := -9.0
	for s in TOSS + [FLING]:
		if t >= s + 0.05: tb = s + 0.05
	var dn := -9.0
	for s in DOWN:
		if t >= s: dn = s
	for kv in [["land", SCOOP + 0.3, 0.6, 0.45], ["toss", dn if dn > 0.0 else tb, 0.85, 0.6 if dn > 0.0 else 0.75 + heat * 0.6], ["boom", CATCH, 1.0, 1.5]]: _put(kv[0], "t", t); _put(kv[0], "born", kv[1]); _put(kv[0], "heat", kv[2]); _put(kv[0], "force", kv[3]); (mats[kv[0] + "_node"] as Node3D).visible = kv[1] > 0.0 and t >= kv[1] and t < kv[1] + 2.4
	# --- metal
	var warm := _e(0.30, 0.52, heat); var under := Vector3(0.10, 0.42, 1.0).lerp(Vector3(1.0, 0.36, 0.06), warm)
	_put("copper", "t", clock); _put("copper", "heat", _e(0.5, 1.0, heat) * 0.55); _put("copper", "under", under); _put("copper", "under_power", burner * here * (0.9 + heat) * (1.0 - 0.6 * low) * exp(-maxf(0.0, y - 0.5) * 0.8)); _put("copper", "inner_fire", clampf(power, 0.0, 1.0) * 0.9)
	_put("sauce", "t", clock * (1.0 + heat)); _put("sauce", "heat", clampf(heat * 0.9 + power * 0.4, 0.0, 1.0))
	# --- light: the one bright moment is the catch
	var fl := exp(-maxf(0.0, t - CATCH) * 5.0) * float(t >= CATCH) * 1.1; light = clampf((burner * 0.10 + power * 0.75 + clampf(1.0 - absf(front - 0.7) * 1.1, 0.0, 1.0) * 0.4) * out_ + fl * 0.6, 0.0, 1.3)
	var tint := Vector3(0.16, 0.42, 1.0).lerp(Vector3(1.0, 0.44, 0.12), warm); tint_ = Vector3(0.25, 0.45, 1.0).lerp(Vector3(1.0, 0.52, 0.18), warm); _put("glow", "tint", tint); _put("glow", "amount", light * 0.42 * out_); _put("core", "tint", tint.lerp(Vector3(1, 0.8, 0.55), 0.45)); _put("core", "amount", fl * 0.9 + power * 0.26)
	var gas := _e(0.0, 1.0, (t - 0.30) / 0.5) * out_; _put("lamp", "lit", gas * _e(0.55, 1.0, out_) * (1.0 - 0.5 * low)); _put("iron", "t", t); _put("iron", "under", tint); _put("iron", "under_power", light * 1.4); _put("iron", "eaten", 1.0 - _e(0.12, 0.60, t) * _e(0.25, 1.0, out_))
	for k in ["post", "lamp"]: (mats[k + "_node"] as Node3D).visible = t > 0.12 and out_ > 0.02
	var fire := tint * (burner * (0.30 + 0.25 * float(t < SCOOP)) * (1.0 - 0.6 * low) + power * 0.95 + clampf(1.0 - absf(front - 0.75) * 1.2, 0.0, 1.0) * 0.5 + fl * 1.1) * out_
	for kv in [["fire", fire], ["fire_pos", Vector3(0, 0.55 + 1.3 * clampf(power, 0.0, 1.0), 0.0)], ["gas", gas]]: floor_mat.set_shader_parameter(kv[0], kv[1])
	_put("fume", "t", clock); _put("fume", "fire", fire); _put("fume", "dens", 0.42 * out_); _put("fume", "amount", maxf(_e(TOSS[0], TOSS[1], t) * 0.6 * (1.0 - low), 0.0)); (mats["fume_node"] as Node3D).visible = t > TOSS[0] and out_ > 0.02 and not lite
	_put("cloud", "t", t); _put("cloud", "born", SERVE); _put("cloud", "fire", fire * 0.6); _put("cloud", "dens", 0.50 * out_); (mats["cloud_node"] as Node3D).visible = t > SERVE and t < SERVE + 2.0 and not lite
	_show_ring(pan.position + Vector3(1.55, 0.95, 2.7))
	cam.fov = cam.get_meta("fov") * (1.0 - 0.03 * _e(SCOOP, TOSS[1], t) * (1.0 - _e(FLING, FLING + 0.25, t)) - 0.03 * aura + 0.05 * _e(FLING, FLING + 0.3, t) * (1.0 - _e(BACK, CATCH, t)) - 0.05 * exp(-maxf(0.0, t - CATCH) * 3.0) * float(t > CATCH))
	# --- once
	_once(0.02, "a", func(): cue.emit("hush", 0.6, 0.8))
	for i in 3: _once(0.22 + i * 0.09, "k%d" % i, func(): cue.emit("click", 0.8, 0.9 + i * 0.12))
	_once(GAS, "gas", func(): cue.emit("charge", 0.6, 1.2)); _once(SCOOP - 0.02, "in", func(): cue.emit("swish_heavy", 1.0, 0.85)); _once(SCOOP + 0.32, "land", func(): cue.emit("clash", 0.7, 0.7); cue.emit("thud", 1.0, 0.8); shake.emit(0.8))
	for i in 3: _once(GAS + 0.6 + i * 0.13, "hot%d" % i, func(): cue.emit("card_brush", 0.5, 1.4 + i * 0.1))
	for i in 2:
		_once(TOSS[i], "t%d" % i, func(): cue.emit("swish_heavy", 0.8, 1.05 + 0.12 * i)); _once(TOSS[i] + 0.10, "f%d" % i, func(): cue.emit("fire_burst", 0.45 + 0.15 * i, 1.3 - 0.12 * i)); _once(TOSS[i] + AIRTIME, "c%d" % i, func(): cue.emit("thud", 0.9, 1.0); cue.emit("clash", 0.35, 0.8 + 0.1 * i); shake.emit(0.45))
	_once(FLING - 0.03, "hum", func(): cue.emit("cast_hum", 0.45, 0.8)); _once(FLING, "fling", func(): cue.emit("swish_heavy", 1.0, 0.7); cue.emit("gale", 0.8, 1.3); shake.emit(0.5)); _once(FLING + 0.74, "drip", func(): cue.emit("glint", 0.35, 1.5))
	_once(BACK - 0.02, "down", func(): cue.emit("swish_heavy", 0.7, 0.55)); _once(CATCH, "roar", func(): cue.emit("film_furnace_roar", 1.0, 1.0); cue.emit("fire_burst", 1.0, 0.75); cue.emit("quake", 0.8, 1.1); shake.emit(1.4))
	_once(SERVE, "serve", func(): cue.emit("swish_heavy", 0.9, 1.1))
	for i in 3: _once(DOWN[i], "d%d" % i, func(): cue.emit("slam", 0.8, 1.05 + 0.12 * i); shake.emit(0.8); land.emit(); hit_one.emit(i))
	_once(LEAVE + 0.02, "ting", func(): cue.emit("clash", 0.4, 1.5)); _once(LEAVE + 0.24, "bye", func(): cue.emit("swish_heavy", 0.6, 1.2))
