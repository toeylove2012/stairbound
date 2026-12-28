extends BigMove
# IFRIT. The rule of this move: he is so large that only his hand fits on the table.
#   the ground breaks into black plates with fire under them   a hand of rock comes up under the enemies and lifts them out of the row
#   the fingers close, slowly   the PLAYER makes the fist (tap): fire comes out between the fingers   it opens again, and they fall down burning; the hand goes home
const CRACK := 0.15
const RISE := 0.95
const CLOSE := 1.65
const HOLD := 2.72
const CRUSH := 2.86
const OPEN := 3.42
const HIT := 4.10
const SINK := 3.54
const S := 1.62
var hand: Node3D
var parts := []

func build() -> void:
	length = 5.0; damage = 3; warm_at = [0.5, 1.2, 2.2, 3.0, 3.6, 4.1]; hold_at = HOLD; wait = 2.2; pics = [0.5, 0.9, 1.15, 1.6, 2.1, 2.7, 2.9, 3.1, 3.5, 3.75, 3.95, 4.14]; _halves(); _tap_ring()
	hand = Node3D.new(); add_child(hand); var R := Color(0.125, 0.095, 0.095, 0.25); var k := Kit.new(); k.path([Vector3(0, 0.0, 5.0), Vector3(0, 0.0, 2.4), Vector3(0, 0.02, 0.9), Vector3(0, 0.0, 0.45)], [1.0, 0.78, 0.52, 0.60], R, 8, 0.8); k.path([Vector3(0, 0, 0.60), Vector3(0, 0.02, 0.15), Vector3(0, 0.05, -0.35), Vector3(0, 0.08, -0.90)], [0.62, 0.88, 0.95, 0.88], R, 9, 0.44)
	for i in 4: k.ball(Vector3([-0.62, -0.21, 0.21, 0.62][i], 0.16, -0.86), Vector3(0.27, 0.27, 0.27), R, 7)
	for i in 3: k.path([Vector3(-0.25 + 0.25 * i, 0.35, 0.3 + 0.75 * i), Vector3(-0.28 + 0.28 * i, 0.85, 0.75 + 0.75 * i)], [0.20, 0.01], R, 5) # spikes on the back of the hand
	_solid("rock", k, hand)
	for f in 5:
		for i in 3 if f < 4 else 2: # bones along -z, each as long as 1
			var b := Kit.new(); var r0: float = [0.245, 0.215, 0.185][i] if f < 4 else [0.29, 0.23][i]; b.path([Vector3(0, 0, 0.06), Vector3(0, 0.02, -0.5), Vector3(0, 0, -1.0)], [r0, r0 * 0.88, r0 * 0.92], R, 7); b.ball(Vector3.ZERO, Vector3(r0, r0, r0 * 1.0) * 1.12, R, 7)
			if (f < 4 and i == 2) or (f == 4 and i == 1): b.path([Vector3(0, 0, -0.95), Vector3(0, -0.06, -1.45), Vector3(0, -0.22, -1.95)], [r0 * 0.75, r0 * 0.45, 0.005], Color(0.55, 0.42, 0.34, 0.6), 6)
			var n := _solid("rock", b, hand); parts.append([f, i, n])
	_glow("under", 1); _glow("flash", 7); _embers("rise", 150, true); _embers("boom", 280, false); _embers("dirt", 160, false); _smoke("smoke", 14, false, 1.4)
	_flames("spit", 11, 2, func(i: int, r: RandomNumberGenerator) -> Array: var a := TAU * i / 11.0; return [Vector3(cos(a) * 1.3, 0, sin(a) * 0.8), Color(i * 0.137, 0, 2.2 + 1.2 * r.randf(), r.randf())])
	_put("spit", "heat", 1.0)

func _pose(curl: float) -> void:
	for p in parts:
		var f: int = p[0]; var i: int = p[1]; var a := Vector3.ZERO; var b := Vector3.ZERO
		if f < 4: var B := Kit.bones(f, curl); a = B[i]; b = B[i + 1]
		else: var q := Vector3(0.62, -0.05, 0.10); var r := Vector3(1.28 - 0.30 * curl, -0.12 - 0.28 * curl, -0.50 - 0.20 * curl); var e := Vector3(1.62 - 1.15 * curl, -0.20 - 0.80 * curl, -1.12 + 0.10 * curl); a = [q, r][i]; b = [r, e][i]
		var d := b - a; var z := -d.normalized(); var x := Vector3.UP.cross(z).normalized() if absf(z.y) < 0.98 else Vector3.RIGHT; (p[2] as Node3D).transform = Transform3D(Basis(x, z.cross(x), z) * Basis.from_scale(Vector3(1, 1, d.length())), a)

func apply() -> void:
	var c := t + held; var aura := _e(0.0, wait, held) * float(t < CRUSH); var out_ := 1.0 - _e(HIT + 0.35, 4.95, t); var on := _e(0.0, 0.5, t) * out_; dark = 0.86 * on; light = 0.0; alone = _pull(RISE - 0.1, HIT - 0.35); var f := toward(); var O := Vector3(0, 0, rz + 0.25)
	# --- the hand, palm up; its arm stands in the hole and leans to our side
	var up := clampf((t - RISE) / 0.42, 0.0, 1.0); var rise := 1.0 - pow(1.0 - up, 3.0); var sink := _e(SINK, SINK + 0.42, t); var y := -6.0 + 6.9 * rise + 0.10 * sin(c * 2.0) * up - 8.0 * sink * sink + 0.5 * exp(-absf(t - OPEN) * 12.0) * float(t > CRUSH); var curl := 0.02 + 0.10 * rise + 0.46 * _e(CLOSE, HOLD, t) + 0.07 * aura; curl = lerpf(curl, 1.0, _e(HOLD, CRUSH, t)); curl = lerpf(curl, 0.05, _back((t - OPEN) / 0.30, 1.2)) if t > OPEN else curl
	var B := Basis(Vector3.UP, 0.0 if f > 0 else 0.0) * Basis(Vector3.RIGHT, 0.55) * Basis(Vector3.BACK, PI); hand.visible = t > RISE and sink < 1.0; hand.transform = Transform3D(B * Basis.from_scale(Vector3.ONE * S), O + Vector3(0, y, 1.15) + Vector3(sin(c * 51.0), 0, cos(c * 43.0)) * (0.02 * aura + 0.05 * exp(-maxf(0.0, t - CRUSH) * 4.0) * float(t > CRUSH))); _pose(curl)
	var hot := 0.55 + 0.35 * aura + 1.2 * exp(-maxf(0.0, t - CRUSH) * 2.2) * float(t > CRUSH); _put("rock", "t", c); _put("rock", "cut_y", 0.0); _put("rock", "veins", 1.0); _put("rock", "glow", Vector3(1.0, 0.34, 0.05) * hot); _put("rock", "grain", 1.7); _put("rock", "rough", 0.55); _put("rock", "key", Vector3(1.0, 0.72, 0.50)); _put("rock", "lamp", 1.15); _put("rock", "fill", Vector3(0.10, 0.07, 0.08)); _put("rock", "rim", Vector3(1.0, 0.32, 0.08)); _put("rock", "fire", Vector3(1.0, 0.36, 0.07) * (1.0 + hot)); _put("rock", "fire_pos", O + Vector3(0, 0.1, 0.4))
	# --- who lies in it
	var palm := hand.transform * Transform3D(Basis(Vector3.BACK, PI), Vector3(0, -0.56, -0.40)); var closed := _e(0.62, 0.95, curl)
	_cards(RISE - 0.30, HIT, func(i: int, F: Transform3D) -> Transform3D:
		var sh := _e(RISE - 0.3, RISE, t); var X := F; var take_ := RISE + 0.15
		if t < take_: X.origin += Vector3(sin(t * 61.0 + i), 0, cos(t * 53.0 + i)) * 0.035 * sh; return X
		var lie := palm * Transform3D(Basis(Vector3.UP, [0.35, -0.08, -0.4][i]) * Basis(Vector3.RIGHT, -PI * 0.5 + 0.25), Vector3((i - 1) * 0.50, 0.10 + 0.05 * i, 0.10 * absf(i - 1))); lie.basis = lie.basis.orthonormalized() * Basis.from_scale(Vector3.ONE * lerpf(0.92, 0.62, closed))
		var u := _e(take_, take_ + 0.30, t); X = _mix(F, lie, u, 0.25)
		if t > OPEN + 0.02: var w := clampf((t - OPEN - 0.02) / (HIT - OPEN - 0.02), 0.0, 1.0); X = _mix(lie, F, w, 2.6 * (1.0 - 0.3 * w)); X.basis = Basis(cam.basis.x, -TAU * w) * X.basis
		return X)
	for i in 3: _paint(i, {"lit": 0.7 * on, "sun": Vector3(1.0, 0.40, 0.12) * (0.6 + 0.5 * hot), "toast": 0.85 * _e(CRUSH, CRUSH + 0.3, t)}); (halves[i * 2] as Node3D).visible = (halves[i * 2] as Node3D).visible and not (t > CRUSH and t < OPEN + 0.04)
	var b := t - CRUSH; var fire := exp(-maxf(0.0, b) * 2.6) * float(b > 0.0); var P := O + Vector3(0, maxf(y, 0.0) + 1.1, -0.5); (mats["spit_node"] as Node3D).visible = fire > 0.03; (mats["spit_node"] as Node3D).position = P + Vector3(0, -0.5, 0.2); _put("spit", "t", c); _put("spit", "power", minf(fire * 1.5, 1.15))
	_shine("flash", P, 13.0, Vector3(1.0, 0.45, 0.12), fire * 0.95); _shine("under", O + Vector3(0, 0.2, 0), 9.0, Vector3(1.0, 0.30, 0.05), _e(CRACK, RISE, t) * out_ * (0.40 + 0.25 * aura) * (1.0 - 0.6 * sink)); light = fire * 0.8 + 0.12 * _e(CRACK, RISE, t) * out_; tint_ = Vector3(1.0, 0.48, 0.16)
	(mats["rise_node"] as Node3D).visible = t > CRACK + 0.2 and out_ > 0.02; (mats["rise_node"] as Node3D).position = O; (mats["rise_node"] as Node3D).scale = Vector3(1.7, 1, 1.3); _put("rise", "t", c); _put("rise", "heat", 1.0); _put("rise", "amount", (0.35 + 0.65 * aura) * out_); _spark("boom", CRUSH, P, 1.0, 1.3); _spark("dirt", RISE, O, 0.9, 1.2)
	(mats["smoke_node"] as Node3D).visible = not lite and t > RISE and t < RISE + 2.2; (mats["smoke_node"] as Node3D).position = O; _put("smoke", "t", t); _put("smoke", "born", RISE); _put("smoke", "fire", Vector3(0.9, 0.30, 0.08)); _put("smoke", "dens", 0.35)
	_floor({"t": c, "dim": on, "who": Vector2(O.x, O.z + 0.3), "crack": _e(CRACK, RISE + 0.1, t), "hole": _e(RISE - 0.05, RISE + 0.18, t) * (1.0 - _e(SINK + 0.25, SINK + 0.60, t)), "heat": 0.4 * aura + fire, "front": (t - RISE) * 8.0 if t < HIT else (t - HIT) * 8.0, "seal": _e(HIT + 0.2, HIT + 0.9, t)}); _show_ring(O + Vector3(2.1, 1.2, 1.6))
	cam.fov = cam.get_meta("fov") * (1.0 - 0.04 * _pull(CLOSE, CRUSH) - 0.03 * aura + 0.05 * fire)
	_once(CRACK, "crack", func(): cue.emit("quake_far", 0.7, 1.0); cue.emit("fall_debris", 0.5, 0.8)); _once(RISE, "rise", func(): cue.emit("quake", 1.0, 0.8); cue.emit("shock_debris", 0.9, 0.8); shake.emit(1.2)); _once(CLOSE, "close", func(): cue.emit("ronin_domain", 0.55, 0.7)); _once(CRUSH - 0.03, "crush", func(): cue.emit("blade_ground", 1.0, 0.65); cue.emit("fire_burst", 0.7, 0.7); cue.emit("crunch", 0.9, 0.7); shake.emit(1.3)); _once(OPEN, "open", func(): cue.emit("swing_air", 0.6, 0.8)); _once(HIT, "hit", func(): cue.emit("hit_big", 1.0, 0.95); cue.emit("fall_debris", 0.6, 1.0); shake.emit(0.9); land.emit(); hit.emit())
