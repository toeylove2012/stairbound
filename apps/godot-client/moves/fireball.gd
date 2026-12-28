extends BigMove
# FIRE BALL. A cheap card, so it is short. The rule of this move: it is the smallest fire in the world.
#   the daylight is drawn into one spark that comes rolling over the table   it stops in the middle of them, as large as a marble. it goes out.
#   the PLAYER lets it breathe (tap): dark for a blink, then a sun stands there and everybody is thrown back by it   it closes again to a marble, and the marble falls: tick
const ROLL := 0.15
const REST := 1.15
const HOLD := 1.75
const OUT := 1.84
const BLAST := 2.16
const HIT := 2.42
const SHUT := 2.95

func build() -> void:
	length = 4.0; damage = 2; warm_at = [0.6, 1.5, 2.2, 2.5, 3.1]; hold_at = HOLD; wait = 1.5; pics = [0.4, 0.8, 1.2, 1.7, 2.0, 2.18, 2.26, 2.4, 2.6, 2.95, 3.15, 3.5]; _halves(); _tap_ring()
	var s := SphereMesh.new(); s.radius = 0.5; s.height = 1.0; s.radial_segments = 40; s.rings = 20; _thing("orb", "ball", s, 0); _glow("halo", 5); _glow("sun", 6); _embers("boom", 300, false); _embers("suck", 60, true); _smoke("smoke", 14, false, 1.2)
	_flames("wall", 150, 1, func(_i: int, r: RandomNumberGenerator) -> Array: var a := r.randf() * TAU; var k := sqrt(r.randf()); return [Vector3(cos(a) * k * 5.4, 0.0, sin(a) * k * 3.1), Color(r.randf(), k, 1.5 + 1.2 * r.randf(), r.randf())])
	_put("wall", "heat", 1.0)

func apply() -> void:
	var c := t + held; var aura := _e(0.0, wait, held) * float(t < OUT); var out_ := 1.0 - _e(SHUT + 0.35, 3.95, t); var on := _e(0.0, 0.65, t) * out_; dark = 0.88 * on * (1.0 - _e(BLAST, BLAST + 0.05, t) * (1.0 - _e(HIT + 0.1, SHUT, t))); light = 0.0; var f := toward(); var O := Vector3(0, 0, rz + 0.55 * f); var S := ground(from_px)
	var u := clampf((t - ROLL) / (REST - ROLL), 0.0, 1.0); var way := 1.0 - pow(1.0 - u, 1.7); var P := S.lerp(O, way) + Vector3(0.5 * sin(u * PI * 1.5) * (1.0 - u), 0, 0); var r := 0.20 + 0.025 * sin(c * 9.0) + 0.16 * aura; var lit := 1.0
	if t > HOLD: r = lerpf(r, 0.05, _e(HOLD, OUT, t)); lit = 1.0 - _e(HOLD, OUT, t)
	var b := t - BLAST
	if b >= 0.0: var g := 1.0 - pow(1.0 - clampf(b / 0.42, 0.0, 1.0), 3.0); r = lerpf(0.05, 1.75, g) + 0.05 * sin(t * 40.0) * (1.0 - g); lit = 1.0; var s := _e(SHUT - 0.30, SHUT, t); r = lerpf(r, 0.17, s * s)
	var tick := t - SHUT; var drop := 0.0
	if tick > 0.0: drop = 0.55 * absf(cos(tick * 9.0)) * exp(-tick * 5.0); lit = 1.0 - _e(0.25, 0.75, tick)
	P.y = r + drop + (1.0 * _e(0.0, 0.3, b) * (1.0 - _e(SHUT - 0.25, SHUT, t)) if b > 0.0 else 0.0); var n: Node3D = mats["ball_node"]; n.visible = lit > 0.02; n.position = P; n.basis = Basis(Vector3.RIGHT, -way * 22.0 * f + c * 0.4) * Basis.from_scale(Vector3.ONE * 2.0 * r)
	_put("ball", "t", c * (1.0 + 2.0 * float(b > 0.0))); _put("ball", "hot", 0.35 + 0.45 * float(b > 0.0) + 0.3 * aura - 0.7 * (1.0 - lit)); _put("ball", "fine", clampf(r, 0.4, 1.0)); _put("ball", "boil", 0.03 * float(b > 0.0)); _put("ball", "eaten", 0.75 * (1.0 - lit) if tick > 0.0 else 0.0)
	var big := (exp(-maxf(0.0, b) * 3.0) + 0.55 * (1.0 - _e(HIT, SHUT, t))) * float(b >= 0.0); _shine("halo", P, r * 7.0 + 1.0 + 1.5 * aura, Vector3(1.0, 0.45, 0.12), lit * (0.65 + 0.5 * aura)); _shine("sun", P, 17.0, Vector3(1.0, 0.62, 0.26), big * 0.85)
	# --- the enemies: lit from the marble, then blown back; they come down where they stood
	_cards(0.35, HIT, func(i: int, F: Transform3D) -> Transform3D:
		if t < BLAST: var w := _e(REST, HOLD, t) * (1.0 - _e(HOLD, OUT, t)); F.origin += (P - F.origin) * 0.05 * (w + 1.6 * aura); F.basis = Basis(cam.basis.z, -signf(P.x - F.origin.x) * 0.06 * w) * F.basis; return F
		var k := clampf(b / (HIT - BLAST), 0.0, 1.0); var d := Vector3([-1.0, 0.0, 1.0][i], 0, -0.55 * f).normalized(); F.origin += d * 1.7 * sin(k * PI) + Vector3(0, 1.9 * sin(k * PI), 0); F.basis = Basis(cam.basis.x, -0.9 * f * sin(k * PI)) * Basis(cam.basis.z, [0.7, 0.0, -0.7][i] * sin(k * PI)) * F.basis; return F)
	for i in 3: _paint(i, {"lit": on * (1.0 - 0.75 * float(b > 0.0)), "sun": Vector3(1.0, 0.45, 0.16) * (0.9 * lit * way + 1.3 * big), "toast": 0.75 * _e(0.0, 0.2, b)})
	var fr := b / 0.62; _put("wall", "t", c); _put("wall", "front", fr * 1.25 - 0.1); _put("wall", "power", 1.0); (mats["wall_node"] as Node3D).visible = b > 0.0 and fr < 1.7; (mats["wall_node"] as Node3D).position = O
	_spark("boom", BLAST, O, 1.0, 1.7); (mats["suck_node"] as Node3D).visible = t > REST and t < OUT; (mats["suck_node"] as Node3D).position = O; _put("suck", "t", -c * 1.4); _put("suck", "heat", 1.0); _put("suck", "amount", 0.4 + 0.6 * aura)
	(mats["smoke_node"] as Node3D).visible = not lite and t > SHUT - 0.2 and t < 4.0; (mats["smoke_node"] as Node3D).position = O; _put("smoke", "t", t); _put("smoke", "born", SHUT - 0.2); _put("smoke", "fire", Vector3(0.9, 0.35, 0.1) * lit); _put("smoke", "dens", 0.35 * out_)
	light = big; tint_ = Vector3(1.0, 0.55, 0.2)
	_floor({"t": c, "dim": on, "sun": Vector4(P.x, P.y, P.z, lit * (0.9 + 1.0 * aura) + 6.0 * big), "ash": _e(0.05, 0.3, b) * float(b > 0.0), "front": b * 9.5 if b > 0.0 else -1.0, "pull": _e(REST, HOLD, t) * float(t < OUT) * (0.5 + aura)}); _show_ring(P + Vector3(1.3, 0.5, 1.2 * f))
	cam.fov = cam.get_meta("fov") * (1.0 - 0.05 * _pull(REST - 0.3, OUT) - 0.035 * aura + 0.05 * exp(-maxf(0.0, b) * 5.0) * float(b > 0.0))
	_once(ROLL, "roll", func(): cue.emit("ronin_slide", 0.5, 0.8)); _once(REST, "rest", func(): cue.emit("ronin_click", 0.4, 1.5)); _once(REST + 0.1, "pull", func(): cue.emit("ronin_domain", 0.45, 1.1)); _once(HOLD, "out", func(): cue.emit("swish_quick", 0.4, 0.7))
	_once(BLAST, "blast", func(): cue.emit("fire_burst", 0.8, 0.75); cue.emit("quake", 1.0, 0.95); cue.emit("blade_ground", 0.7, 0.65); shake.emit(1.3)); _once(HIT, "hit", func(): cue.emit("hit_big", 0.9, 0.9); cue.emit("shock_debris", 0.6, 1.1); shake.emit(0.9); land.emit(); hit.emit()); _once(SHUT - 0.28, "shut", func(): cue.emit("swing_air", 0.6, 1.3)); _once(SHUT + 0.17, "tick", func(): cue.emit("ronin_click", 0.55, 1.7)); _once(SHUT + 0.52, "tick2", func(): cue.emit("ronin_click", 0.3, 1.8))
