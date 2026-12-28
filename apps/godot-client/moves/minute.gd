extends BigMove
# MINUTE-HAND DUELIST. The rule of this move: you know exactly when it will happen.
#   the table is the face of a tower clock and the enemy stands on the twelve; the minute hand is a rapier   57. 58. 59.
#   it waits for the PLAYER (tap)   60: time stops for everybody but the blade   one thrust, and the blade is back on its place
#   tock. now it happens (with Memory a flick to the left and one to the right for his neighbours)
const FACE := 0.05
const TICKS := [0.80, 1.35, 1.90]
const HOLD := 2.55
const NOON := 2.62
const THRUST := 2.80
const FLICK := [2.98, 3.10]
const HOME := 3.24
const HIT := 3.62
var ra: Node3D
var gears := []

func build() -> void:
	length = 4.6; damage = 3; warm_at = [0.5, 1.4, 2.7, 2.85, 3.1, 3.7]; hold_at = HOLD; wait = 1.9; pics = [0.3, 0.7, 1.0, 1.6, 2.4, 2.66, 2.84, 3.0, 3.12, 3.4, 3.65, 3.9]; _halves(); _tap_ring()
	ra = Node3D.new(); add_child(ra); var k := Kit.new(); k.path([Vector3(0, 0, 0.05), Vector3(0, 0, -1.1), Vector3(0, 0, -2.2), Vector3(0, 0, -2.95)], [0.095, 0.072, 0.050, 0.004], Kit.STEEL, 4, 0.55); k.at = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, 0, 0.10)); k.lathe([Vector2(0.05, 0.16), Vector2(0.20, 0.13), Vector2(0.33, 0.03), Vector2(0.38, -0.12), Vector2(0.35, -0.12), Vector2(0.28, 0.0), Vector2(0.05, 0.08)], Kit.GOLD, 24); k.at = Transform3D.IDENTITY
	k.tube(Vector3(0, 0, 0.12), Vector3(0, 0, 0.92), 0.075, 0.065, Color(0.24, 0.05, 0.05, 0.3), 10)
	for i in 8: k.at = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.20 + 0.09 * i)); k.ring(Vector3.ZERO, 0.075, 0.016, Kit.GOLD, 12, 4)
	k.at = Transform3D.IDENTITY; k.ball(Vector3(0, 0, 1.02), Vector3(0.12, 0.12, 0.14), Kit.GOLD, 12)
	for s in [-1.0, 1.0]: k.path([Vector3(s * 0.10, 0, 0.08), Vector3(s * 0.52, 0, 0.02), Vector3(s * 0.66, 0, -0.12)], [0.045, 0.04, 0.055], Kit.GOLD, 7); k.path([Vector3(s * 0.30, 0, 0.12), Vector3(s * 0.40, 0.02, 0.45), Vector3(s * 0.22, 0.03, 0.80), Vector3(s * 0.05, 0, 0.95)], [0.03, 0.035, 0.03, 0.03], Kit.GOLD, 6)
	_solid("steel", k, ra)
	for g in [[1.15, 16], [0.78, 11], [0.95, 13]]:
		var w := Kit.new(); var R: float = g[0]; w.lathe([Vector2(R * 0.70, 0.0), Vector2(R * 0.70, 0.16), Vector2(R, 0.16), Vector2(R, 0.0)], Kit.GOLD, 36); w.lathe([Vector2(0.0, 0.18), Vector2(R * 0.20, 0.18), Vector2(R * 0.22, 0.0)], Kit.GOLD, 18)
		for i in g[1]: w.at = Transform3D(Basis(Vector3.UP, TAU * i / g[1]), Vector3.ZERO); w.box(Vector3(R + 0.07, 0.08, 0), Vector3(0.18, 0.15, TAU * R / g[1] * 0.48), Kit.GOLD)
		for i in 5: w.at = Transform3D(Basis(Vector3.UP, TAU * i / 5.0), Vector3.ZERO); w.box(Vector3(R * 0.46, 0.08, 0), Vector3(R * 0.56, 0.10, R * 0.11), Kit.GOLD)
		gears.append(_solid("brass", w))
	for i in 3: _line("cut%d" % i, 1, 7); _line("trail%d" % i, 1, 5)
	_glow("flash", 7); _embers("spark", 150, false)

func apply() -> void:
	var c := t + held; var aura := _e(0.0, wait, held) * float(t < NOON); var f := toward(); var out_ := 1.0 - _e(HIT + 0.30, 4.55, t); var on := _e(0.0, 0.35, t) * out_; dark = 0.55 * on; light = 0.0; var F := _flat(victims[1].px) if victims.size() > 1 else Transform3D.IDENTITY; var O := F.origin; var R := 3.0; var M := O + Vector3(0, 0, R * f); alone = _pull(0.1, NOON - 0.5) if shots.size() > 1 else _pull(0.1, HIT - 0.3); var sixth := TAU / 60.0
	# --- the hand: every tick goes a little too far and comes back
	var m := 56.0; var beat := 0.0
	for s in TICKS:
		if t >= s: m += 1.0; beat = t - s
	var jump := 0.0
	if t >= TICKS[0] and t < NOON: m += 0.55 * exp(-beat * 16.0) * sin(beat * 60.0 + 0.4); jump = exp(-beat * 9.0)
	if t < TICKS[0]: m = 56.0
	if t >= NOON: m = 60.0
	m += 0.05 * sin(c * 47.0) * aura; var ang := (m - 60.0) * sixth; var out3 := 0.0
	if t >= THRUST - 0.10: out3 = -0.55 * _e(THRUST - 0.10, THRUST - 0.02, t) if t < THRUST else 1.75 * _e(THRUST, THRUST + 0.035, t)
	var side_a := []
	for j in 2: # the neighbours
		var P: Vector2 = shots[j + 1] if shots.size() > j + 1 else Vector2.ZERO; side_a.append(P)
		if P != Vector2.ZERO and t >= FLICK[j] - 0.03: var d := ground(P) - M; ang = lerp_angle(ang, atan2(d.x, -d.z * f), _e(FLICK[j] - 0.03, FLICK[j] + 0.02, t))
	if t >= HOME: ang = 0.0; out3 = lerpf(1.75, 0.0, _e(HOME, HOME + 0.10, t))
	var come := _e(FACE + 0.25, FACE + 0.65, t); ra.visible = t > FACE + 0.25 and out_ > 0.02; var D := Vector3(sin(ang), 0, -cos(ang) * f); ra.position = M + D * (0.35 + out3) + Vector3(0, 0.42 + 5.0 * (1.0 - come) * (1.0 - come), 0); ra.basis = Basis.looking_at(D, Vector3.UP) * Basis(Vector3.BACK, 0.5 * sin(c * 2.0) * (1.0 - come)) * Basis.from_scale(Vector3(1.8, 1.5, 0.92))
	var stop := _e(NOON, NOON + 0.03, t) * (1.0 - _e(HIT - 0.03, HIT, t)); var gt := minf(c, NOON + held) + maxf(0.0, t - HIT) # the wheels stand still with everybody
	var turn := floorf(gt / 0.55) * 0.30 + 0.30 * _back(fposmod(gt, 0.55) / 0.16, 2.0)
	for i in 3: var n: Node3D = gears[i]; n.visible = come > 0.0 and out_ > 0.02; n.position = M + Vector3([-5.55, -4.35, 5.6][i], 0.10 - 2.0 * (1.0 - come), [-0.6, 1.15, 0.2][i] * f); n.basis = Basis(Vector3.UP, turn * [1.0, -1.47, 1.2][i])
	_put("brass", "cut_y", 0.0)
	for q in ["steel", "brass"]: _put(q, "key", Vector3(1.0, 0.84, 0.58).lerp(Vector3(0.75, 0.86, 1.0), stop)); _put(q, "lamp", 1.15); _put(q, "key_dir", Vector3(-0.4, 0.75, 0.45)); _put(q, "fill", Vector3(0.17, 0.13, 0.10)); _put(q, "rim", Vector3(0.6, 0.42, 0.2)); _put(q, "eaten", 1.0 - out_); _put(q, "eat_c", Vector3(1.0, 0.7, 0.3))
	# --- the cuts: they are there before anybody feels them
	var T := [O, ground(side_a[0]) if side_a[0] != Vector2.ZERO else Vector3.ZERO, ground(side_a[1]) if side_a[1] != Vector2.ZERO else Vector3.ZERO]; var when := [THRUST, FLICK[0], FLICK[1]]
	for i in 3:
		var u: float = t - when[i]; var lit := float(u >= 0.0 and T[i] != Vector3.ZERO) * (exp(-maxf(0.0, u) * 5.0) + 0.30 * float(t < HIT)); var d: Vector3 = (T[i] - M); d.y = 0; d = d.normalized(); var a: Vector3 = T[i] - d * 1.4 + Vector3(0, 0.5, 0); var b: Vector3 = T[i] + d * 1.9 + Vector3(0, 0.5, 0)
		if i > 0: var x := Vector3(-d.z, 0, d.x) * (1.0 if i == 1 else -1.0); a = T[i] - x * 1.2 + d * 0.3 + Vector3(0, 0.5, 0); b = T[i] + x * 1.2 - d * 0.3 + Vector3(0, 0.5, 0)
		_draw_line("cut%d" % i, a, b, 0.30 * lit * (1.0 - _e(HIT, HIT + 0.25, t)), Vector3(0.75, 0.88, 1.0), {"head": _e(0.0, 0.04, u), "core": 1.0}); _draw_line("trail%d" % i, M + Vector3(0, 0.45, 0), T[i] + Vector3(0, 0.45, 0), 0.9 * exp(-maxf(0.0, u) * 9.0) * float(u >= 0.0 and T[i] != Vector3.ZERO), Vector3(0.45, 0.6, 0.85), {"core": 0.0, "smoke": 0.8})
	_cards(0.2, HIT, func(_i: int, X: Transform3D) -> Transform3D:
		var u := clampf((t - THRUST) / 0.05, 0.0, 1.0)
		if t < NOON:
			X.origin.y += 0.10 * jump
			X.basis = Basis(cam.basis.z, 0.05 * jump * sin(beat * 50.0)) * X.basis
			return X
		X.origin += D * 0.0 + Vector3(0, 0.16, -0.22 * f) * u; X.basis = Basis(cam.basis.x, -0.16 * f * u) * X.basis; return X, true)
	_paint(1, {"lit": 0.35 * on, "sun": Vector3(1.0, 0.75, 0.45), "gray": stop}); back.set_shader_parameter("grey", 0.0)
	var fl := exp(-maxf(0.0, t - THRUST) * 9.0) * float(t >= THRUST) * 0.6 + exp(-maxf(0.0, t - HIT) * 6.0) * float(t >= HIT); _shine("flash", O + Vector3(0, 0.6, 0), 7.5, Vector3(1.0, 0.82, 0.52) if t >= HIT else Vector3(0.7, 0.85, 1.0), fl); light = 0.4 * fl; tint_ = Vector3(1.0, 0.8, 0.5); _spark("spark", HIT, O + Vector3(0, 0.3, 0), 0.8, 0.9)
	_floor({"t": c, "dim": on, "mid": Vector2(M.x, M.z), "R": R, "dir": f, "draw": _e(FACE, FACE + 0.55, t), "hand": ang / TAU, "tick": jump, "stop": stop, "front": (t - NOON) * 14.0 if t > NOON and t < HIT else ((t - HIT) * 9.0 if t >= HIT else -1.0), "lit": (1.0 + 0.3 * aura)}); _show_ring(M + Vector3(0.9, 0.6, 0.2 * f))
	cam.fov = cam.get_meta("fov") * (1.0 - 0.05 * _pull(TICKS[0], HIT) - 0.03 * aura)
	_once(FACE, "in", func(): cue.emit("ronin_domain", 0.4, 0.9)); _once(FACE + 0.62, "set", func(): cue.emit("clash_far_1", 0.6, 0.8))
	for i in 3: _once(TICKS[i], "t%d" % i, func(): cue.emit("ronin_click", 0.75, 0.9 if i % 2 == 0 else 0.8))
	_once(NOON, "noon", func(): cue.emit("ronin_click", 1.0, 0.6)); _once(THRUST - 0.02, "thrust", func(): cue.emit("slash_quick", 1.0, 1.1); shake.emit(0.3))
	for j in 2: _once(FLICK[j], "f%d" % j, func():
		if shots.size() > j + 1: cue.emit("slash_short", 0.8, 1.1 + 0.15 * j))
	_once(HOME + 0.08, "home", func(): cue.emit("clash_far_1", 0.6, 1.1)); _once(HIT, "hit", func(): cue.emit("ronin_click", 0.9, 0.8); cue.emit("slash_impact", 0.9, 1.0); cue.emit("hit_big", 0.9, 1.05); shake.emit(0.9); land.emit(); hit.emit())
