extends BigMove
# EIGHTFOLD SLASH. The rule of this move: the thief never comes near him. He robs him of his shadow.
#   a low moon behind us, and the enemy's shadow grows long   eight knives come out of the dark, and all of them miss: they stand in the shadow   he cannot move any more
#   every knife has a thread, and all the threads end in our hand   the PLAYER pulls (tap): the shadow is cut into eight, and then so is he
const GROW := 0.25
const K := [0.98, 1.18, 1.36, 1.52, 1.66, 1.78, 1.88, 1.96]
const HOLD := 2.70
const PULL := 2.80
const CUT := 3.04
const HIT := 3.86
const N := 9
var slices := []

func build() -> void:
	length = 4.75; damage = 7; warm_at = [0.6, 1.3, 2.4, 2.9, 3.2, 3.9]; hold_at = HOLD; wait = 2.2; pics = [0.5, 0.9, 1.05, 1.5, 1.9, 2.5, 2.69, 2.86, 3.08, 3.3, 3.7, 3.9]; _halves(); _tap_ring()
	for i in 8:
		var k := Kit.new(); k.lathe([Vector2(0.0, 0.0), Vector2(0.115, 0.42), Vector2(0.055, 0.68)], Color(0.95, 0.95, 1.0, 0.9), 4); k.tube(Vector3(0, 0.66, 0), Vector3(0, 1.06, 0), 0.040, 0.040, Color(0.16, 0.05, 0.22, 0.2), 8)
		for j in 4: k.ring(Vector3(0, 0.72 + 0.09 * j, 0), 0.040, 0.014, Color(0.34, 0.12, 0.42, 0.2), 10, 4)
		k.at = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 1.15, 0)); k.ring(Vector3.ZERO, 0.095, 0.022, Kit.STEEL, 14, 5); mats["knife%d" % i] = _solid("steel", k); _line("thread%d" % i, 12, 6)
	for i in N:
		var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.80, 2.30); m.mesh = q; m.material_override = _mat("half", "sl%d" % i); m.extra_cull_margin = 20.0; (m.material_override as ShaderMaterial).render_priority = 2; add_child(m); slices.append(m); _put("sl%d" % i, "side", 0.0); _put("sl%d" % i, "size", q.size); _put("sl%d" % i, "band", Vector2(-1.15 + 2.3 * i / N, -1.15 + 2.3 * (i + 1) / N)); _put("sl%d" % i, "sun", Vector3(0.62, 0.45, 1.0))
	_glow("flash", 7); _embers("bits", 150, false); _put("steel", "lamp", 1.7); _put("steel", "key_dir", Vector3(0.1, 0.75, 0.75)); _put("steel", "key", Vector3(0.86, 0.82, 1.0)); _put("steel", "rim", Vector3(0.55, 0.35, 1.0)); _put("steel", "fill", Vector3(0.10, 0.08, 0.18))
func take(list: Array, pic: Texture2D) -> void:
	super.take(list, pic)
	for i in N: _put("sl%d" % i, "pic", pic); _put("sl%d" % i, "rect", Vector4(cell / 4.0, 0, 0.25, 1))

func apply() -> void:
	var c := t + held; var aura := _e(0.0, wait, held) * float(t < PULL); var out_ := 1.0 - _e(HIT + 0.25, 4.7, t); var on := _e(0.0, 0.45, t) * out_; dark = 0.90 * on; light = 0.0; alone = _pull(0.15, HIT - 0.3); var f := toward()
	var F := _flat(victims[1].px) if victims.size() > 1 else Transform3D.IDENTITY; var O := F.origin; var way := Vector3(1.0, 0, -0.62 * f).normalized(); var across := Vector3(-way.z, 0, way.x); var L := 5.4 * _e(GROW, 0.95, t) * (1.0 - _e(HIT, HIT + 0.3, t)); var hand := O + Vector3(1.2 * f, 2.2, 6.5 * f); var tight := _e(HOLD, PULL, t); var gone := _e(CUT, CUT + 0.22, t); var pins := []
	for i in 8:
		var n: Node3D = mats["knife%d" % i]; var s: float = K[i]; var p := O + way * (1.15 + 0.52 * i) + across * ((0.36 + 0.03 * i) * (1.0 if i % 2 else -1.0)); var u := clampf((t - s + 0.15) / 0.15, 0.0, 1.0); var from := hand + Vector3((i - 3.5) * 0.9, 3.0, 0); var P := from.lerp(p, u); var dir := (from - p).normalized(); var up := Vector3(dir.x * 0.35 + 0.10, 0.75, -0.42).normalized(); var q := t - s
		if q > 0.0: up = (up + across * 0.22 * exp(-q * 9.0) * sin(q * 60.0) + dir * 0.18 * tight).normalized(); P = p - up * 0.10
		if gone > 0.0: P = P.lerp(hand + Vector3(0, 0.5, 2.0 * f), gone * gone) + Vector3(0, 1.4 * sin(gone * PI), 0)
		n.visible = u > 0.0 and gone < 1.0; var x := up.cross(Vector3.BACK).normalized(); n.transform = Transform3D(Basis(x, up, x.cross(up)) * Basis(Vector3.UP, 0.78 + (30.0 * (1.0 - u) if u < 1.0 else 0.0)) * Basis.from_scale(Vector3.ONE * 1.75), P); var eye := P + up * 1.15 * 1.75
		_draw_line("thread%d" % i, eye, hand + Vector3((i - 3.5) * 0.12, 0, 0), (0.030 + 0.05 * tight + 0.02 * aura) * float(n.visible), Vector3(0.70, 0.46, 1.0) * (0.35 + 0.75 * aura + 1.8 * tight), {"sag": 0.55 * (1.0 - tight) * (1.0 - 0.75 * aura), "wave": 0.05 * tight * (1.0 - gone) + 0.012 * aura, "freq": 7.0, "core": 0.5 + tight}); pins.append(Vector3(p.x, p.z, q if gone < 0.2 else 0.0))
	_put("steel", "stark", 0.0)
	# --- he tries to get away, and cannot
	var cutting := t >= CUT and t < HIT; var sl := (0.035 * _e(CUT, CUT + 0.03, t) + 0.30 * _e(CUT + 0.12, HIT - 0.15, t)) * (1.0 - _e(HIT - 0.08, HIT, t))
	_cards(GROW, HIT, func(_i: int, X: Transform3D) -> Transform3D:
		var pinned := 0.0
		for s in K: pinned += exp(-maxf(0.0, t - s) * 10.0) * float(t > s)
		X.origin += across * (0.10 * sin(c * 9.0) * _pull(K[7], HOLD) + 0.05 * pinned * sin(t * 70.0)) + Vector3(sin(c * 77.0), 0, 0) * (0.025 * aura + 0.06 * tight * float(t < CUT)); X.basis = Basis(cam.basis.z, 0.05 * sin(c * 7.0) * _pull(K[7], HOLD) + 0.06 * pinned * sin(t * 50.0)) * X.basis; return X, true)
	_paint(1, {"lit": 0.65 * on, "sun": Vector3(0.62, 0.48, 1.0)}); var base := (halves[2] as Node3D).transform
	for i in N:
		var q: MeshInstance3D = slices[i]; q.visible = cutting and victims.size() > 1; var e := 1.0 if i % 2 else -1.0; q.transform = Transform3D(Basis(cam.basis.z, 0.33) * base.basis, base.origin + cam.basis.z * 0.02 * i + (Basis(cam.basis.z, 0.33) * cam.basis.x) * e * sl + cam.basis.y * (4 - i) * 0.05 * _e(CUT + 0.12, HIT - 0.15, t) * (1.0 - _e(HIT - 0.08, HIT, t))); _put("sl%d" % i, "lit", 0.5 * on); _put("sl%d" % i, "edge", 1.6 * exp(-maxf(0.0, t - CUT) * 2.2)); _put("sl%d" % i, "stark", 1.0 - _e(CUT + 0.05, CUT + 0.11, t))
	if cutting: (halves[2] as Node3D).visible = false
	var st := (1.0 - _e(CUT + 0.05, CUT + 0.11, t)) * float(t >= CUT); back.set_shader_parameter("grey", st); var fl := exp(-maxf(0.0, t - HIT) * 6.0) * float(t >= HIT); _shine("flash", O + Vector3(0, 0.5, 0), 8.0, Vector3(0.72, 0.48, 1.0), fl * 0.9 + 0.18 * aura); light = 0.5 * fl; tint_ = Vector3(0.7, 0.5, 1.0); _spark("bits", CUT + 0.02, O + Vector3(0, 0.4, 0), 0.25, 0.9)
	_floor({"t": c, "dim": on, "who": Vector2(O.x, O.z), "way": Vector2(way.x, way.z), "long_": L, "pins": pins, "cut": _e(CUT - 0.12, CUT - 0.06, t) * (1.0 - _e(HIT - 0.08, HIT, t)), "shiver": 0.4 * aura + tight * float(t < CUT)}); _show_ring(O + Vector3(1.0, 0.6, 2.4 * f))
	cam.fov = cam.get_meta("fov") * (1.0 - 0.055 * _pull(K[0], CUT) - 0.03 * aura)
	_once(GROW, "in", func(): cue.emit("ronin_domain", 0.45, 1.1))
	for i in 8:
		_once(K[i] - 0.14, "f%d" % i, func(): cue.emit("swish_quick", 0.30, 1.2 + 0.05 * i)); _once(K[i], "k%d" % i, func(): cue.emit("clash_far_1", 0.55, 1.0 + 0.05 * i); cue.emit("hit_body3", 0.35, 1.5))
	_once(HOLD + 0.02, "pull", func(): cue.emit("steel_scrape", 0.6, 1.8)); _once(CUT - 0.02, "cut", func(): cue.emit("cut_many", 1.0, 1.0); cue.emit("slash_cleave", 0.8, 1.2); shake.emit(0.5)); _once(HIT, "hit", func(): cue.emit("ronin_tear", 0.8, 1.2); cue.emit("hit_big", 0.9, 1.0); shake.emit(1.0); land.emit(); hit.emit())
