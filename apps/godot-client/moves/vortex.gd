extends BigMove
# FOUR-ELEMENT VORTEX. It strikes at random, so the rule of this move is a wheel: fire, frost, storm and gale run round, and the PLAYER stops it (tap).
#   four small suns come up   they run until they are one white ring   it stops dead; for a moment nobody knows whom it means   then each of them goes to its own
const EL := [[Vector3(0.45, 0.04, 0.0), Vector3(1.0, 0.42, 0.06), Vector3(1.0, 0.92, 0.66)], [Vector3(0.02, 0.12, 0.45), Vector3(0.25, 0.68, 1.0), Vector3(0.92, 0.99, 1.0)], [Vector3(0.14, 0.02, 0.40), Vector3(0.62, 0.32, 1.0), Vector3(1.0, 0.93, 1.0)], [Vector3(0.0, 0.22, 0.10), Vector3(0.22, 0.92, 0.48), Vector3(0.92, 1.0, 0.86)]]
const COME := 0.30
const HOLD := 2.35
const STOP := 2.44
const FIRST := 2.92
const STEP := 0.26
var n := 4

func at(k: int) -> float: return FIRST + STEP * k
func build() -> void:
	length = 6.0; warm_at = [0.8, 1.6, 2.6, 3.0, 3.3, 3.6, 3.9]; hold_at = HOLD; wait = 2.2; pics = [0.5, 0.9, 1.5, 2.1, 2.3, 2.7, 2.97, 3.23, 3.48, 3.75, 4.0, 4.5]; _halves(); _tap_ring()
	var s := SphereMesh.new(); s.radius = 0.5; s.height = 1.0; s.radial_segments = 32; s.rings = 16
	var tubem := CylinderMesh.new(); tubem.top_radius = 0.55; tubem.bottom_radius = 0.95; tubem.height = 9.0; tubem.cap_top = false; tubem.cap_bottom = false; tubem.radial_segments = 24
	for i in 4:
		_thing("orb", "orb%d" % i, s); _glow("halo%d" % i, 5); _thing("pillar", "col%d" % i, tubem, 6); _glow("hit%d" % i, 7); _embers("sp%d" % i, 90, false)
		for q in 3: _put("orb%d" % i, "c%d" % (q + 1), EL[i][q])
		_put("col%d" % i, "c1", EL[i][1]); _put("col%d" % i, "c2", EL[i][2]); _put("col%d" % i, "twist", [0.35, 0.15, 0.0, 2.6][i]); _put("col%d" % i, "fine", [1.0, 2.0, 1.0, 1.0][i])
	for j in 3: _line("bolt%d" % j, 60, 8)
	var k := Kit.new(); var R := RandomNumberGenerator.new(); R.seed = 11
	for i in 9: var a := TAU * i / 9.0; var h := 0.8 + 1.0 * R.randf(); var b := Vector3(cos(a), 0, sin(a)) * 0.42; k.path([b, b * 1.7 + Vector3(0, h * 0.75, 0), b * 2.0 + Vector3(0, h, 0)], [0.20, 0.15, 0.004], Color(0.50, 0.78, 1.0, 0.8), 6)
	mats["ice_node"] = _solid("ice", k); _put("ice", "key", Vector3(0.85, 0.95, 1.0)); _put("ice", "fill", Vector3(0.14, 0.26, 0.42)); _put("ice", "rim", Vector3(0.5, 0.8, 1.1)); _put("ice", "rough", 0.10); _put("ice", "cut_y", 0.0)
	_flames("tongue", 26, 1, func(i: int, r: RandomNumberGenerator) -> Array: var a := TAU * i / 26.0; var d := 0.35 + 0.55 * r.randf(); return [Vector3(cos(a) * d, 0, sin(a) * d * 0.7), Color(r.randf(), d * 0.4, 1.5 + 0.9 * r.randf(), r.randf())])
	_put("tongue", "heat", 1.0)
func _place(list: Array) -> void: super._place(list); n = clampi(shots.size(), 1, 8) if shots.size() else 4; length = at(n - 1) + 1.25

func apply() -> void:
	var c := t + held; var aura := _e(0.0, wait, held) * float(t < STOP); var last := at(n - 1); var out_ := 1.0 - _e(last + 0.55, length - 0.05, t); var on := _e(0.0, 0.5, t) * out_; dark = 0.80 * on; light = 0.0; var f := toward(); var M := Vector3(0, 0, rz + 1.6 * f); var S := ground(from_px)
	# --- the wheel
	var x := maxf(0.0, minf(t, HOLD) - 0.9); var ang := 1.1 * x + 5.5 * x * x * x / 3.0 + held * 26.0; var speed_ := 1.1 + 5.5 * x * x
	if t > HOLD: ang += 26.0 * 0.05; ang = roundf(ang / (PI * 0.5)) * PI * 0.5 + PI * 0.25 + 0.10 * exp(-(t - HOLD) * 9.0) * sin((t - HOLD) * 45.0); speed_ = 0.0
	var blur := _e(5.0, 11.0, speed_) if t <= HOLD else 0.0; var marks := []
	for i in 4:
		var u := clampf((t - COME - 0.12 * i) / 0.45, 0.0, 1.0); var a := -ang + PI * 0.5 * i; var ringp := M + Vector3(cos(a) * 3.0, 1.7 + 0.12 * sin(c * 3.0 + i), sin(a) * 2.5); var P := S.lerp(ringp, _e(0.0, 1.0, u)) + Vector3(0, 1.8 * sin(u * PI), 0); var r := 0.36 * _e(0.0, 0.3, u) * (1.0 + 0.35 * aura)
		var mine := -1 # the strike this one is at
		for k in n:
			if k % 4 == i and t > at(k) - 0.34: mine = k
		var o: Node3D = mats["orb%d_node" % i]; var hl := 0.7; var fx := -1.0; var T := Vector3.ZERO
		if mine >= 0:
			T = ground(shots[mine] if mine < shots.size() else victims[i % 3].px); var w := t - at(mine); fx = w
			if w < 0.0: var v := clampf((w + 0.34) / 0.34, 0.0, 1.0); P = (ringp.lerp(Vector3(T.x, 6.5, T.z), _e(0.0, 0.6, v)) if v < 0.6 else Vector3(T.x, 6.5 * (1.0 - pow((v - 0.6) / 0.4, 2.0)), T.z)); r *= 1.0 + 0.5 * v
			else: r = 0.0
		o.visible = r > 0.01 and u > 0.0; o.position = P; o.basis = Basis.from_scale(Vector3.ONE * 2.0 * r); _put("orb%d" % i, "t", c * 1.6 + i); _put("orb%d" % i, "hot", 0.5 + 0.4 * aura); _shine("halo%d" % i, P, 2.4 + 1.6 * aura + 2.4 * blur, EL[i][1], hl * float(o.visible) * on)
		# --- the strike
		var cn: Node3D = mats["col%d_node" % i]; var live := fx >= -0.02 and fx < 0.7; cn.visible = live; cn.position = T + Vector3(0, 4.4, 0); var wide := 0.75 + 0.9 * _e(0.0, 0.5, fx); cn.basis = Basis.from_scale(Vector3(wide, 1.0, wide)); _put("col%d" % i, "t", c); _put("col%d" % i, "amount", (1.0 - _e(0.12, 0.62, fx)) * 1.5); var hf := exp(-maxf(0.0, fx) * 6.0) * float(fx >= 0.0); _shine("hit%d" % i, T + Vector3(0, 0.5, 0), 6.5, EL[i][1], hf * 1.1); _spark("sp%d" % i, at(mine) if mine >= 0 else 99.0, T + Vector3(0, 0.1, 0), 1.0 if i == 0 else 0.15, 0.9)
		if live: light = maxf(light, hf * 0.8); tint_ = EL[i][1]
		if i == 1: var ice: Node3D = mats["ice_node"]; ice.visible = fx >= 0.0 and fx < 1.0; ice.position = T + Vector3(0, -1.6 * (1.0 - _back(fx / 0.14, 1.4)), 0.25); _put("ice", "eaten", _e(0.45, 0.95, fx)); _put("ice", "eat_c", Vector3(0.5, 0.85, 1.0))
		if i == 0: var tn: Node3D = mats["tongue_node"]; tn.visible = fx >= 0.0 and fx < 0.9; tn.position = T; _put("tongue", "t", c); _put("tongue", "front", fx * 1.9)
		if i == 2:
			for j in 3: var z := T + Vector3(sin(j * 2.1 + floorf(t * 24.0) * 1.7) * 0.5, 0, 0.2 * j); _draw_line("bolt%d" % j, z + Vector3(sin(floorf(t * 24.0) + j) * 1.4, 8.5, 0), z, (0.34 if j == 0 else 0.16) * float(live and fx >= 0.0 and fx < 0.38), EL[2][1] * (1.0 + 0.5 * sin(t * 90.0 + j)), {"wave": 0.30, "freq": 9.0 + 4.0 * j, "core": 1.0})
	for k in 8:
		if k < n and t > at(k) and k < shots.size(): var T := ground(shots[k]); marks.append(Vector4(T.x, T.z, t - at(k), k % 4))
		else: marks.append(Vector4(0, 0, -1, 0))
	_floor({"t": c, "dim": on, "mid": Vector2(M.x, M.z), "ang": ang, "blur": blur, "on": _e(COME, COME + 0.8, t) * out_ * (0.6 + 0.5 * blur + 0.5 * aura) * (1.0 - 0.45 * _e(FIRST - 0.2, last, t)), "marks": marks}); _show_ring(M + Vector3(0, 0.5, 0.3))
	cam.fov = cam.get_meta("fov") * (1.0 - 0.04 * _pull(1.0, STOP) - 0.03 * aura)
	for i in 4: _once(COME + 0.12 * i, "c%d" % i, func(): cue.emit("coin_ring", 0.4, 0.8 + 0.2 * i))
	for i in 5: _once([0.95, 1.40, 1.74, 2.0, 2.2][i], "w%d" % i, func(): cue.emit("swing_air", 0.30 + 0.08 * i, 0.8 + 0.16 * i))
	_once(HOLD + 0.01, "stop", func(): cue.emit("ronin_click", 1.0, 0.7); cue.emit("clash_heavy", 0.5, 0.9); shake.emit(0.4))
	for k in n:
		_once(at(k), "h%d" % k, func(): cue.emit(["blade_ground", "metal_break", "slash_impact", "slash_wind"][k % 4], [0.8, 0.8, 1.0, 1.0][k % 4], [0.8, 1.35, 1.0, 0.9][k % 4]); cue.emit(["fire_burst", "ward_break", "slash_metal", "wind_cut"][k % 4], 0.6, [1.0, 1.0, 1.2, 0.9][k % 4]); cue.emit("hit_body", 0.7, 0.9 + 0.05 * k); shake.emit(0.6); hit_one.emit(k))
