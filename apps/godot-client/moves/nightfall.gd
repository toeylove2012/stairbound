extends BigMove
# BLADE OF NIGHTFALL. The rule of this move: the sword stands still. It is the day that ends.
#   low red sun; a sword as tall as a house falls out of the sky and stands there, half of it fire, half of it frost   its shadow is the hand of a sundial
#   the shadow goes over the enemies, one after another, and nothing happens to them   the PLAYER lets the sun set (tap)
#   night, and stars on the floor   and wherever the shadow has been, they come apart   what was in them runs back into the sword (Lifesteal)
const FALL := 0.42
const STAND := 0.66
const SWEEP := [1.05, 2.45]
const HOLD := 2.78
const NIGHT := 2.90
const CUT := 3.36
const HIT := 4.10
const DRINK := 4.02
const X3 := [-2.55, 0.85, 2.55] # the sword stands between the first and the second
const SX := -0.85
var sword: Node3D

func build() -> void:
	length = 5.3; damage = 4; warm_at = [0.5, 0.9, 1.8, 3.1, 3.6, 4.2]; hold_at = HOLD; wait = 2.4; pics = [0.4, 0.62, 0.9, 1.4, 1.8, 2.3, 2.85, 3.2, 3.42, 3.8, 4.15, 4.5]; _halves(); _tap_ring()
	sword = Node3D.new(); add_child(sword)
	for s in 2: # two halves of one blade: point down, the hilt up; each half its own matter
		var e := 1.0 if s else -1.0; var k := Kit.new(); var P := [[0.0, 0.0], [0.30, 0.55], [0.36, 1.2], [0.33, 2.2], [0.38, 3.2], [0.42, 3.75]]; var C := Color(0.80, 0.30, 0.20, 0.8) if s == 0 else Color(0.55, 0.78, 1.0, 0.8)
		for i in P.size() - 1:
			for z in [1.0, -1.0]:
				var a: Array = P[i]; var b: Array = P[i + 1]; var nn := Vector3(e * 0.55, 0, z).normalized(); k.g = 0.0; k.quad([Vector3(0, a[1], z * 0.13 * minf(1.0, a[1] * 2.0 + 0.05)), Vector3(e * a[0] * 0.72, a[1], z * 0.09 * minf(1.0, a[1] * 2.0 + 0.05)), Vector3(e * b[0] * 0.72, b[1], z * 0.09), Vector3(0, b[1], z * 0.13)], [nn, nn, nn, nn], C); k.g = 0.75; k.quad([Vector3(e * a[0] * 0.72, a[1], z * 0.09 * minf(1.0, a[1] * 2.0 + 0.05)), Vector3(e * a[0], a[1] + 0.05, 0), Vector3(e * b[0], b[1] + (0.12 if i % 2 else -0.05), 0), Vector3(e * b[0] * 0.72, b[1], z * 0.09)], [nn, nn, nn, nn], C)
		_solid("half_a" if s == 0 else "half_b", k, sword)
	var h := Kit.new()
	var D := Color(0.17, 0.15, 0.17, 0.9)
	for e in [-1.0, 1.0]:
		h.path([Vector3(0, 3.8, 0), Vector3(e * 0.55, 3.86, 0), Vector3(e * 1.0, 3.72, 0), Vector3(e * 1.32, 3.36, 0)], [0.19, 0.17, 0.12, 0.01], D, 8, 0.8)
		h.path([Vector3(e * 0.55, 3.86, 0), Vector3(e * 0.78, 4.15, 0), Vector3(e * 0.80, 4.48, 0)], [0.10, 0.07, 0.005], D, 7)
	h.ball(Vector3(0, 3.82, 0.0), Vector3(0.27, 0.25, 0.24), D, 12); h.tube(Vector3(0, 3.95, 0), Vector3(0, 5.35, 0), 0.095, 0.085, Color(0.26, 0.06, 0.06, 0.3), 10)
	for i in 9: h.ring(Vector3(0, 4.10 + 0.14 * i, 0), 0.095, 0.022, Color(0.36, 0.10, 0.08, 0.3), 12, 4)
	h.lathe([Vector2(0.0, 5.30), Vector2(0.17, 5.42), Vector2(0.17, 5.52), Vector2(0.0, 5.72)], D, 8); h.g = 1.0; h.ball(Vector3(0, 3.82, 0.20), Vector3(0.12, 0.12, 0.09), Color(0.5, 0.02, 0.05, 0.6), 10); _solid("hilt", h, sword)
	_glow("sun", 1); _glow("gem", 7); _embers("dirt", 160, false); _embers("bits", 200, false); _smoke("dust", 12, false, 0.8)
	for i in 5: _line("drink%d" % i, 30, 6)
	var R := RandomNumberGenerator.new(); R.seed = 8
	for i in 9: var c := Kit.new(); var w := 0.14 + 0.2 * R.randf(); c.at = Transform3D(Basis.from_euler(Vector3(R.randf(), R.randf(), R.randf()) * 3.0), Vector3.ZERO); c.box(Vector3.ZERO, Vector3(w * 1.6, w, w * 1.2), Color(0.34, 0.29, 0.27, 0.1)); mats["slab%d" % i] = _solid("stone", c)

func apply() -> void:
	var c := t + held; var aura := _e(0.0, wait, held) * float(t < NIGHT); var out_ := 1.0 - _e(HIT + 0.55, 5.25, t); var on := _e(0.0, 0.4, t) * out_; dark = 0.55 * on; light = 0.0; var f := toward(); var O := Vector3(SX, 0, rz + 1.75 * f); var night := _e(HOLD + 0.02, NIGHT, t); alone = _pull(0.3, HIT - 0.36)
	# --- the sword
	var u := clampf((t - FALL) / (STAND - FALL), 0.0, 1.0); var b := t - STAND; sword.visible = t > FALL and out_ > 0.02; var wob := 0.05 * exp(-maxf(0.0, b) * 6.0) * sin(b * 38.0) * float(b > 0.0); sword.position = O + Vector3(0, 16.0 * (1.0 - u) * (1.0 - u * 0.2) - 0.75, 0); sword.basis = Basis(Vector3.RIGHT, -0.16) * Basis(Vector3.BACK, 0.10 + wob) * Basis.from_scale(Vector3.ONE * 0.80)
	var pulse := 0.25 + 0.75 * night + 0.35 * aura + 1.0 * _e(DRINK, HIT + 0.3, t) * (1.0 - _e(HIT + 0.4, 5.2, t))
	for k in ["half_a", "half_b", "hilt", "stone"]: _put(k, "key", Vector3(1.0, 0.55, 0.28).lerp(Vector3(0.42, 0.52, 0.95), night)); _put(k, "key_dir", Vector3(0.45 * cos(c * 0.3), 0.42, 0.80)); _put(k, "lamp", 1.9 - 0.9 * night); _put(k, "fill", Vector3(0.11, 0.09, 0.13)); _put(k, "cut_y", 0.0); _put(k, "t", c); _put(k, "eaten", _e(HIT + 0.45, 5.15, t)); _put(k, "stark", 0.0)
	_put("half_a", "glow", Vector3(1.0, 0.32, 0.06)); _put("half_a", "glowing", pulse * 1.2); _put("half_a", "veins", 0.55 * pulse); _put("half_b", "glow", Vector3(0.25, 0.68, 1.0)); _put("half_b", "glowing", pulse); _put("half_b", "veins", 0.40 * pulse); _put("half_b", "eat_c", Vector3(0.3, 0.7, 1.0)); _put("hilt", "glow", Vector3(1.0, 0.06, 0.12)); _put("hilt", "glowing", 0.4 + pulse)
	for i in 9:
		var n: Node3D = mats["slab%d" % i]; var a := TAU * i / 9.0; var v := 3.0 + 2.5 * fposmod(sin(i * 12.9) * 43.7, 1.0); var y := v * b - 9.0 * b * b; var fly := b if y > 0.05 else v / 9.0; n.visible = b > 0.0 and b < 1.1; n.position = O + Vector3(cos(a) * (0.35 + 1.0 * fly), maxf(0.05, y), sin(a) * (0.35 + 0.7 * fly)); n.basis = Basis.from_euler(Vector3(3, 2, 5) * fly) * Basis.from_scale(Vector3.ONE * (1.001 - _e(0.7, 1.1, b)))
	_spark("dirt", STAND, O, 0.9, 0.9); (mats["dust_node"] as Node3D).visible = not lite and b > 0.0 and b < 2.0; (mats["dust_node"] as Node3D).position = O; _put("dust", "t", t); _put("dust", "born", STAND); _put("dust", "fire", Vector3(0.7, 0.36, 0.2)); _put("dust", "dens", 0.32)
	# --- its shadow: over the first, the second, the third
	var w0 := atan2(X3[0] - SX, 1.75)
	var w1 := atan2(X3[2] - SX, 1.75)
	var s := clampf((t - SWEEP[0]) / (SWEEP[1] - SWEEP[0]), 0.0, 1.0)
	var ang := lerpf(w0 - 0.70, w1 + 0.50, s * s * (3.0 - 2.0 * s) * 0.6 + s * 0.4) + 0.02 * sin(c * 3.0) * aura
	if t > HOLD:
		ang += 1.5 * _e(HOLD, NIGHT, t)
	var shade := _e(STAND, STAND + 0.12, t) * (1.0 - night)
	# --- the enemies: they are whole until it is night
	var cutting := t >= CUT and t < HIT; var open := (0.04 * _e(CUT, CUT + 0.03, t) + 0.42 * (1.0 - exp(-maxf(0.0, t - CUT - 0.10) * 3.2))) * (1.0 - _e(HIT - 0.13, HIT, t))
	_cards(0.45, HIT, func(i: int, F: Transform3D) -> Transform3D: F.origin.x = lerpf(F.origin.x, X3[i], _e(0.35, 0.75, t) * (1.0 - _e(HIT - 0.20, HIT, t))); F.origin.y += 0.16 * exp(-maxf(0.0, b) * 7.0) * absf(sin(b * 20.0)) * float(b > 0.0); return F)
	for i in 3:
		var a := atan2(X3[i] - SX, 1.75); var under := exp(-pow((ang - a) * 5.0, 2.0)) * shade; var passed := _e(a, a + 0.25, ang); var there: bool = i < victims.size() and victims[i].there; var F := (halves[i * 2] as Node3D).transform; var dir := Vector2(sin(a + PI * 0.5 + 0.25), cos(a + PI * 0.5 + 0.25)); _paint(i, {"lit": on * (0.7 + 0.3 * night), "sun": Vector3(1.0, 0.45, 0.2).lerp(Vector3(0.25, 0.32, 0.75), night) * (1.0 - 0.8 * under), "ink": Vector3(-0.22, -0.24, -0.16) * under - Vector3(0.10, 0.10, 0.04) * night, "gray": 0.65 * passed * float(t < HIT)})
		if cutting and there:
			for h in 2:
				var q: MeshInstance3D = halves[i * 2 + h]; var key := "half%d" % (i * 2 + h); var e := 1.0 if h else -1.0; q.visible = true; _put(key, "side", e); _put(key, "n", dir); _put(key, "hot", exp(-maxf(0.0, t - CUT) * 1.6) * 1.2); _put(key, "gray", 0.65); _put(key, "lit", 1.0); _put(key, "sun", Vector3(0.25, 0.32, 0.75)); _put(key, "stark", 1.0 - _e(CUT + 0.05, CUT + 0.12, t)); q.transform = Transform3D(Basis(cam.basis.z, -e * 0.16 * open) * F.basis, F.origin + (cam.basis.x * dir.x - cam.basis.y * -dir.y) * e * open * 0.75 + cam.basis.z * 0.03 * h)
		else: _put("half%d" % (i * 2), "hot", 0.0); _put("half%d" % (i * 2), "stark", 0.0)
	# --- what was in them runs back
	var gem := sword.transform * Vector3(0, 3.82, 0.2); var H := ground(from_px)
	for i in 5:
		var kk := t - DRINK - 0.05 * i
		var src: Vector3 = _flat(victims[i % 3].px).origin if i < 3 and i < victims.size() else gem
		var dst := gem if i < 3 else H
		if i >= 3:
			kk -= 0.30
		var go: bool = i >= 3 or (i < victims.size() and victims[i].there); _draw_line("drink%d" % i, src + Vector3(0, 0.3, 0), dst, 0.24 * float(go and kk > 0.0 and kk < 0.75), Vector3(1.0, 0.10, 0.14), {"head": _e(0.0, 0.32, kk), "tail": _e(0.30, 0.70, kk), "core": 0.6, "bend": Vector3((i % 3 - 1) * 0.8, 1.4, 0), "smoke": 0.4})
	_shine("gem", gem, 2.6 + 2.5 * _e(DRINK + 0.2, HIT + 0.2, t), Vector3(1.0, 0.15, 0.18), (0.25 * night + 0.9 * _e(DRINK + 0.2, HIT + 0.2, t)) * out_); _shine("sun", Vector3(0, 0.3, O.z + 7.0 * f), 22.0, Vector3(1.0, 0.42, 0.14), 0.30 * on * (1.0 - night) + 0.15 * aura); _spark("bits", CUT, Vector3(0, 0.3, rz), 0.8, 0.9)
	var st := (1.0 - _e(CUT + 0.05, CUT + 0.12, t)) * float(t >= CUT); back.set_shader_parameter("grey", st); light = 0.35 * exp(-maxf(0.0, t - HIT) * 4.0) * float(t > HIT); tint_ = Vector3(1.0, 0.35, 0.35)
	_floor({"t": c, "dim": on, "who": Vector2(O.x, O.z), "ang": ang, "shade": shade, "night": night, "marks": _e(STAND + 0.1, SWEEP[0] + 0.2, t), "front": b * 8.0 if t < CUT and b > 0.0 else ((t - HIT) * 8.0 if t > HIT else -1.0), "glow": pulse * night, "dir": f}); _show_ring(O + Vector3(1.4, 0.6, 0.4))
	cam.fov = cam.get_meta("fov") * (1.0 - 0.04 * _pull(SWEEP[0], NIGHT) - 0.03 * aura)
	_once(FALL - 0.05, "fall", func(): cue.emit("swish_heavy", 0.9, 0.7)); _once(STAND, "stand", func(): cue.emit("blade_ground", 1.0, 0.75); cue.emit("hit_big", 1.0, 0.8); cue.emit("fall_debris", 0.6, 0.9); shake.emit(1.3))
	for i in 3: _once(lerpf(SWEEP[0], SWEEP[1], [0.30, 0.53, 0.76][i]), "p%d" % i, func(): cue.emit("ronin_click", 0.30, 0.8 + 0.1 * i))
	_once(HOLD + 0.01, "set", func(): cue.emit("ronin_domain", 0.5, 1.5)); _once(CUT - 0.05, "cut", func(): cue.emit("slash_cleave", 1.0, 0.9); cue.emit("cut_many", 0.6, 0.9); shake.emit(0.5)); _once(HIT, "hit", func(): cue.emit("ronin_tear", 0.8, 0.95); cue.emit("hit_big", 1.0, 0.9); shake.emit(1.1); land.emit(); hit.emit()); _once(DRINK + 0.1, "drink", func(): cue.emit("slash_wind", 0.45, 0.7))
