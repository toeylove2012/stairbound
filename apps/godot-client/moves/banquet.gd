extends BigMove
# GRAND BANQUET. The rule of this move: nobody sees who eats.
#   the hall grows dark and the candles are lit   a cloth runs under the enemies, each lands on a plate   a silver cover falls over each of them
#   it is quiet, and something under the covers is chewing   the PLAYER has them lifted (tap): a bite is missing   then the cloth is pulled away from under it all
const CLOTH := 0.45
const PLATE := 1.15
const COVER := [1.95, 2.13, 2.31]
const CHEW := [2.95, 3.22, 3.42, 3.75]
const LIFT := 4.05
const PULL := 5.02
const HIT := 5.62
const LEAVE := 6.45
const X3 := [-3.35, 0.0, 3.35]
const CAN := [-5.1, -1.72, 1.72, 5.1]

func build() -> void:
	length = 7.0; warm_at = [0.8, 1.6, 2.2, 4.2, 5.2, 5.7]; hold_at = LIFT; wait = 2.2; pics = [0.7, 1.4, 1.85, 2.35, 3.24, 4.0, 4.25, 4.6, 5.1, 5.35, 5.66, 6.2]; _halves(); _tap_ring()
	for i in 4:
		var b := Node3D.new(); add_child(b); mats["can%d" % i] = b; var k := Kit.new(); k.lathe([Vector2(0.46, 0.0), Vector2(0.44, 0.06), Vector2(0.20, 0.12), Vector2(0.075, 0.22), Vector2(0.06, 0.55), Vector2(0.13, 0.62), Vector2(0.06, 0.70), Vector2(0.05, 1.12), Vector2(0.11, 1.18), Vector2(0.0, 1.22)], Kit.GOLD, 16)
		for s in [-1.0, 1.0]: k.path([Vector3(0, 0.66, 0), Vector3(0.22 * s, 0.60, 0), Vector3(0.42 * s, 0.70, 0), Vector3(0.48 * s, 0.92, 0)], [0.045, 0.04, 0.04, 0.05], Kit.GOLD, 7)
		for x in [-0.48, 0.0, 0.48]: var h := 0.92 if x != 0.0 else 1.18; k.at = Transform3D(Basis.IDENTITY, Vector3(x, h, 0)); k.lathe([Vector2(0.0, 0.0), Vector2(0.15, 0.02), Vector2(0.16, 0.05), Vector2(0.05, 0.05)], Kit.GOLD, 12); k.tube(Vector3(0, 0.03, 0), Vector3(0, 0.46, 0), 0.062, 0.055, Color(0.88, 0.80, 0.64, 0.2), 8)
		k.at = Transform3D.IDENTITY; _solid("gold", k, b)
	_wicks("wick", 12, func(i: int, r: RandomNumberGenerator) -> Array: var x: float = [-0.48, 0.0, 0.48][i % 3]; return [Vector3(CAN[i / 3] + x, (0.92 if x != 0.0 else 1.18) + 0.46, 0), Color(i / 13.0, 9.0, 0.62 + 0.1 * r.randf(), r.randf())])
	for i in 3:
		var p := Node3D.new(); add_child(p); mats["dish%d" % i] = p; var k := Kit.new(); k.lathe([Vector2(0.0, 0.06), Vector2(1.10, 0.06), Vector2(1.22, 0.10), Vector2(1.62, 0.17), Vector2(1.64, 0.15), Vector2(1.10, 0.0), Vector2(0.0, 0.0)], Color(0.50, 0.50, 0.54, 0.45), 40); k.ring(Vector3(0, 0.165, 0), 1.58, 0.028, Kit.GOLD, 40, 6)
		for s in [-1.0, 1.0]: # a fork and a knife that wait beside the plate
			if s < 0: k.tube(Vector3(-1.86, 0.05, 0.85), Vector3(-1.86, 0.05, -0.25), 0.05, 0.03, Kit.SILVER, 6, 0.5); k.box(Vector3(-1.86, 0.05, -0.33), Vector3(0.17, 0.03, 0.16), Kit.SILVER)
			if s < 0:
				for x in [-0.07, 0.0, 0.07]: k.tube(Vector3(-1.86 + x, 0.05, -0.38), Vector3(-1.86 + x, 0.05, -0.78), 0.017, 0.010, Kit.SILVER, 5)
			else: k.tube(Vector3(1.80, 0.05, 0.85), Vector3(1.80, 0.05, 0.1), 0.055, 0.045, Kit.GOLD, 6, 0.6); k.box(Vector3(1.80, 0.05, -0.38), Vector3(0.13, 0.02, 0.92), Kit.SILVER)
		_solid("silver", k, p)
		var c := Node3D.new(); add_child(c); mats["cover%d" % i] = c; var D := []
		for j in 11: var a := PI * 0.5 * j / 10.0; D.append(Vector2(1.46 * cos(a), 0.10 + 1.12 * sin(a)))
		var q := Kit.new(); q.lathe([Vector2(1.42, 0.0), Vector2(1.56, 0.0), Vector2(1.57, 0.05), Vector2(1.47, 0.09)] + D, Kit.SILVER, 48); q.lathe([Vector2(0.20, 1.20), Vector2(0.13, 1.26), Vector2(0.06, 1.34), Vector2(0.11, 1.42), Vector2(0.17, 1.52), Vector2(0.13, 1.63), Vector2(0.0, 1.68)], Kit.GOLD, 16); q.ring(Vector3(0, 0.30, 0), 1.44, 0.022, Kit.GOLD, 40, 5); _solid("silver", q, c)
	_smoke("steam", 14, false, 1.6); _embers("spark", 120, false); _glow("gleam", 7)

func _dish(i: int) -> Vector3: return Vector3(X3[i], 0, rz + 0.05)
func _lie(i: int) -> Transform3D: return Transform3D(Basis(Vector3.UP, [0.10, -0.05, -0.12][i]) * Basis(Vector3.RIGHT, -PI * 0.5) * Basis.from_scale(Vector3.ONE * 1.18), _dish(i) + Vector3(0, 0.24, 0))

func apply() -> void:
	var c := t + held; var aura := _e(0.0, wait, held) * float(t < LIFT); var out_ := 1.0 - _e(LEAVE, 6.95, t); var on := _e(0.0, 0.45, t) * out_; dark = 0.85 * on; light = 0.0; alone = _pull(CLOTH, HIT - 0.35); var pulled := maxf(0.0, t - PULL); var yank := 60.0 * pulled * pulled; var fall := clampf((t - PULL - 0.36) / (HIT - PULL - 0.36), 0.0, 1.0)
	var lamps := []; var spots := []; var hush_ := 1.0 - 0.55 * _e(COVER[2] + 0.2, CHEW[0], t) * (1.0 - _e(LIFT, LIFT + 0.15, t)); var draught := exp(-pulled * 2.5) * float(pulled > 0.0)
	for i in 4:
		var n: Node3D = mats["can%d" % i]; var up := _back((t - 0.10 - 0.08 * i) / 0.4, 1.2); n.visible = t > 0.10 + 0.08 * i and out_ > 0.02; n.position = Vector3(CAN[i], -1.7 * (1.0 - up), rz - 2.25); lamps.append(Vector4(CAN[i], rz - 2.0, 0, on * _e(0.3 + 0.1 * i, 0.55 + 0.1 * i, t) * 0.55 * hush_ * (1.0 - 0.5 * draught) * (1.0 + 0.3 * aura)))
	(mats["wick_node"] as Node3D).position = Vector3(0, 0, rz - 2.25); (mats["wick_node"] as Node3D).visible = out_ > 0.02; _put("wick", "t", c); _put("wick", "lit", _e(0.25, 0.75, t) * (1.0 - _e(LEAVE, LEAVE + 0.35, t))); (mats["wick_node"] as Node3D).scale = Vector3(1, 1, 1)
	for i in 3:
		# --- plate, then cover
		var p: Node3D = mats["dish%d" % i]; var there: bool = i < victims.size() and victims[i].there; var s := t - PLATE - 0.07 * i; p.visible = s > 0.0 and out_ > 0.02 and there; var D := _dish(i); var drop := 0.28 * exp(-pulled * 7.0) * sin(minf(pulled * 22.0, PI)) * float(pulled > 0.0)
		p.position = D + Vector3(0, drop + 0.02, toward() * 9.0 * pow(1.0 - clampf(s / 0.30, 0.0, 1.0), 2.2)); p.basis = Basis(Vector3.UP, 0.16 * exp(-pulled * 4.0) * sin(pulled * 30.0) * float(pulled > 0.0)); _put("silver", "eaten", _e(HIT + 0.05, HIT + 0.45, t)); _put("silver", "rough", 0.06); _put("silver", "eat_c", Vector3(0.9, 0.35, 0.08))
		var h: Node3D = mats["cover%d" % i]; var f: float = t - COVER[i]; var y := 0.0; var tip := Vector3.ZERO; h.visible = f > -0.30 and there
		if f < 0.0: var u := clampf((f + 0.30) / 0.30, 0.0, 1.0); y = 9.0 * (1.0 - u * u); tip = Vector3(0.5 * (1.0 - u), 0, 0.3 * (1.0 - u))
		else: y = 0.34 * absf(sin(f * 13.0)) * exp(-f * 9.0); tip = Vector3(0, 0, 0.07 * exp(-f * 7.0) * sin(f * 31.0))
		for k in 4: # what happens under it
			var a: float = t - CHEW[k] - 0.05 * ((i * 2) % 3)
			if a > 0.0 and a < 0.4: y += 0.10 * exp(-a * 9.0) * absf(sin(a * 34.0)); tip += Vector3(sin(a * 41.0 + i), 0, cos(a * 37.0 + i * 2.0)) * 0.075 * exp(-a * 9.0)
		tip += Vector3(sin(c * 43.0 + i), 0, cos(c * 39.0 + i)) * 0.014 * aura; h.position = D + Vector3(0, 0.13 + y, 0); h.basis = Basis.from_euler(tip)
		var up := maxf(0.0, t - LIFT - 0.05 * absf(i - 1.0))
		if up > 0.0: h.position += Vector3([-2.5, 0.0, 2.5][i] * up, 26.0 * up * up + 5.0 * up, -2.0 * up); h.basis = Basis.from_euler(Vector3(-1.4 * up, 2.0 * up, [2.2, 0.0, -2.2][i] * up)); h.visible = there and up < 0.8
		spots.append(Vector4(D.x, D.z + 0.15, 1.6, float(p.visible) * (1.0 - _e(LEAVE - 0.1, LEAVE + 0.2, t)) * clampf(1.0 - p.position.distance_to(D) * 0.5, 0.0, 1.0)))
	# the last cover comes down on the Hero
	var H := _flat(hero_px).origin; var hc: Node3D = mats["cover1"]; var hf := t - HIT
	if t > HIT - 0.32: # it leaves again when the candles go out
		var u := clampf((hf + 0.32) / 0.32, 0.0, 1.0); var go := maxf(0.0, t - LEAVE); hc.visible = go < 0.5; hc.position = H + cam.basis * Vector3(0, -0.62, 1.5) + Vector3(0, 8.0 * (1.0 - u * u) + (0.25 * absf(sin(hf * 13.0)) * exp(-hf * 8.0) if hf > 0.0 else 0.0) + 40.0 * go * go, 0); hc.basis = Basis.from_euler(Vector3(0.3, 0, (1.0 - u) * 0.5 + (0.06 * exp(-hf * 7.0) * sin(hf * 29.0) if hf > 0.0 else 0.0))) * Basis.from_scale(Vector3.ONE * 0.74)
	spots.append(Vector4(0, 0, 1, 0))
	_cards(CLOTH + 0.1, HIT, func(i: int, F: Transform3D) -> Transform3D:
		var a := t - CLOTH - 0.16 - 0.09 * i; var X := F; var P := PLATE + 0.10 + 0.07 * i; var L := _lie(i)
		if t < P:
			if a > 0.0: X.origin.y += 0.45 * sin(minf(a / 0.26, 1.0) * PI); X.basis = Basis(cam.basis.z, 0.18 * sin(minf(a / 0.26, 1.0) * TAU)) * X.basis
		elif t < PULL + 0.36: X = _mix(F, L, _e(0.0, 1.0, (t - P) / 0.42), 0.55); X.origin.y += 0.34 * exp(-pulled * 6.0) * sin(minf(pulled * 20.0, PI)) * float(pulled > 0.0)
		else: X = _mix(L, F, fall * fall, 0.45)
		return X)
	for i in 3: _paint(i, {"bite": 0.62 * _e(CHEW[0], CHEW[0] + 0.05, t) + 0.38 * _e(CHEW[3], CHEW[3] + 0.05, t), "lit": 0.55 * on * _e(CLOTH, PLATE, t), "sun": Vector3(1.0, 0.62, 0.30)})
	# --- light: the one bright moment is the covers leaving
	var fl := exp(-maxf(0.0, t - LIFT) * 3.2) * float(t >= LIFT); _shine("gleam", Vector3(0, 1.2, rz), 13.0, Vector3(1.0, 0.66, 0.34), fl * 0.75 + 0.10 * on * hush_); var warm := Vector3(1.0, 0.72, 0.42)
	_all(["gold", "silver"], {"t": c, "lamp": on * (0.75 * hush_ + 1.0 * fl + 0.15), "key": warm, "key_dir": Vector3(0.1, 0.62, -0.75), "fire": Vector3(1.0, 0.5, 0.2) * (0.9 * on * hush_ + fl), "fire_pos": Vector3(0, 1.6, rz - 2.0), "fill": Vector3(0.10, 0.075, 0.10), "rim": Vector3(0.45, 0.20, 0.16)}); _put("gold", "eaten", 1.0 - out_)
	(mats["steam_node"] as Node3D).visible = t > LIFT and t < LIFT + 2.0 and not lite; (mats["steam_node"] as Node3D).position.z = rz; _put("steam", "t", t); _put("steam", "born", LIFT + 0.05); _put("steam", "fire", Vector3(0.75, 0.48, 0.30)); _put("steam", "dens", 0.38); _spark("spark", HIT, Vector3(0, 0, rz), 0.9, 0.6)
	_floor({"t": c, "dim": on, "roll": -11.0 + 21.0 * _e(CLOTH, CLOTH + 0.62, t), "yank": yank, "who": Vector3(H.x, H.z, _e(LIFT + 0.3, PULL, t)), "speed": float(pulled > 0.0) * 1.0, "rz": rz, "lamps": lamps, "spots": spots, "hit": 1.0 + (t - HIT) * 8.0 if t > HIT else 9.0}); _show_ring(Vector3(1.35, 1.5, rz + 1.2))
	cam.fov = cam.get_meta("fov") * (1.0 - 0.055 * _pull(COVER[2], LIFT - 0.1) - 0.035 * aura)
	# --- once
	_once(0.12, "in", func(): cue.emit("ronin_domain", 0.45, 0.75)); _once(CLOTH, "cloth", func(): cue.emit("swing_air", 0.8, 0.75); cue.emit("slash_wind", 0.4, 0.7))
	for i in 3:
		_once(PLATE + 0.26 + 0.07 * i, "p%d" % i, func(): cue.emit("coin_ring", 0.35, 0.75 + 0.05 * i)); _once(COVER[i], "c%d" % i, func(): cue.emit("clash_heavy", 0.75, 0.8 + 0.07 * i); cue.emit("hit_body", 0.7, 0.9); shake.emit(0.4))
	for k in 4: _once(CHEW[k], "e%d" % k, func(): cue.emit("crunch", [0.5, 0.35, 0.45, 0.8][k], [0.9, 1.1, 1.0, 0.75][k]); cue.emit("clash_far_1", 0.18, 1.3))
	_once(LIFT + 0.01, "lift", func(): cue.emit("slash_ring", 0.9, 0.85); cue.emit("swing_air", 0.8, 0.8); shake.emit(0.5)); _once(PULL, "pull", func(): cue.emit("wind_cut", 1.0, 0.85))
	_once(HIT, "hit", func(): cue.emit("hit_big", 1.0, 0.95); cue.emit("metal_break", 0.8, 1.0); cue.emit("clash_heavy", 0.8, 0.6); shake.emit(1.2); land.emit(); hit.emit()); _once(LEAVE, "bye", func(): cue.emit("gale", 0.35, 1.2))
