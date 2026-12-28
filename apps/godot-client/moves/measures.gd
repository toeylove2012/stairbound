extends BigMove
# MASTER OF MEASURES. The rule of this move: nothing violent happens at all. She is only being exact.
#   a sheet of drawing paper is laid over the table, in bright lamplight; lines draw themselves round him   the brass calipers close: click. he is measured
#   the PLAYER lets the compass go round (tap): one perfect circle   and then the circle is not on the paper any more, and neither is he
#   an even Health gives two circles (5 instead of 3)
const ROLL := 0.10
const LINES := 0.55
const CALIPER := 1.00
const CLICK := 1.52
const COMPASS := 1.85
const HOLD := 2.55
const TURN := [2.62, 3.12]
const FALL := 3.42
const HIT := 4.12
var cal: Node3D
var jaw: Node3D
var com: Node3D
var legs := []
var rings := []

func build() -> void:
	length = 5.0; damage = 3; warm_at = [0.5, 1.3, 2.2, 2.9, 3.6, 4.2]; hold_at = HOLD; wait = 2.0; pics = [0.3, 0.75, 1.3, 1.6, 2.1, 2.5, 2.8, 3.05, 3.3, 3.6, 3.95, 4.15]; _halves(); _tap_ring()
	cal = Node3D.new(); add_child(cal); var k := Kit.new(); var G := Kit.GOLD; k.box(Vector3(1.6, 0, 0), Vector3(7.2, 0.10, 0.30), G)
	for i in 60: k.box(Vector3(-1.85 + 0.115 * i, 0.055, 0.09 - (0.03 if i % 5 else 0.0)), Vector3(0.016, 0.012, 0.10 if i % 5 else 0.17), Color(0.16, 0.08, 0.04, 0.2))
	_jaw(k, -1.0); _solid("brass", k, cal); jaw = Node3D.new(); cal.add_child(jaw); var j := Kit.new(); _jaw(j, 1.0); j.box(Vector3(0.35, 0.02, 0), Vector3(0.95, 0.17, 0.42), G); j.tube(Vector3(0.45, 0.10, 0), Vector3(0.45, 0.30, 0), 0.10, 0.10, G, 14); _solid("brass", j, jaw)
	com = Node3D.new(); add_child(com); var h := Kit.new(); h.tube(Vector3(0, 2.62, 0), Vector3(0, 3.25, 0), 0.075, 0.095, G, 14); h.at = Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0, 2.55, 0)); h.lathe([Vector2(0.0, -0.13), Vector2(0.20, -0.13), Vector2(0.23, -0.08), Vector2(0.23, 0.08), Vector2(0.20, 0.13), Vector2(0.0, 0.13)], G, 20); h.at = Transform3D.IDENTITY
	for i in 7: h.ring(Vector3(0, 2.78 + 0.06 * i, 0), 0.085, 0.016, G, 14, 4)
	_solid("brass", h, com)
	for s in 2:
		var l := Kit.new(); l.path([Vector3(0, 0, 0), Vector3(0, -0.9, 0), Vector3(0, -1.75, 0), Vector3(0, -2.05, 0)], [0.075, 0.095, 0.060, 0.045], G, 8, 0.7); l.path([Vector3(0, -2.0, 0), Vector3(0, -2.55, 0)], [0.032, 0.004], Kit.STEEL if s == 0 else Color(0.25, 0.04, 0.03, 0.3), 7); l.ball(Vector3(0, -1.30, 0.08), Vector3(0.10, 0.10, 0.06), G, 10); legs.append(_solid("brass", l, com))
	for i in 3: # the card in rings: outside, between, inside
		var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.80, 2.30); m.mesh = q; m.material_override = _mat("half", "ring%d" % i); m.extra_cull_margin = 20.0; (m.material_override as ShaderMaterial).render_priority = 2; add_child(m); rings.append(m); _put("ring%d" % i, "side", 0.0); _put("ring%d" % i, "size", q.size)
	_glow("flash", 7); _embers("dust", 120, false)
func _jaw(k: Kit, s: float) -> void: # the inner edge stands at x = 0
	k.path([Vector3(s * 0.20, 0, -0.10), Vector3(s * 0.20, 0, 0.75), Vector3(s * 0.13, 0, 1.45), Vector3(s * 0.05, 0, 2.05)], [0.20, 0.17, 0.11, 0.025], Kit.GOLD, 4, 0.55); k.path([Vector3(s * 0.20, 0, 0.0), Vector3(s * 0.16, 0, -0.55), Vector3(s * 0.05, 0, -0.95)], [0.16, 0.10, 0.02], Kit.GOLD, 4, 0.55)
func take(list: Array, pic: Texture2D) -> void:
	super.take(list, pic)
	for i in 3: _put("ring%d" % i, "pic", pic); _put("ring%d" % i, "rect", Vector4(cell / 4.0, 0, 0.25, 1))

func apply() -> void:
	var c := t + held; var aura := _e(0.0, wait, held) * float(t < TURN[0]); var f := toward(); var out_ := 1.0 - _e(HIT + 0.30, 4.95, t); var even := amt >= 5; dark = 0.35 * _e(0.0, 0.4, t) * out_; light = 0.0; alone = _pull(0.1, HIT - 0.3); var F := _flat(victims[1].px) if victims.size() > 1 else Transform3D.IDENTITY; var O := F.origin; var L := Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), O + Vector3(0, 0.06, 0)) # he lies on the paper
	# --- calipers: from the side, over him, and shut
	var ci := _e(CALIPER - 0.25, CALIPER + 0.22, t); var co := _e(COMPASS - 0.22, COMPASS + 0.20, t); cal.visible = t > CALIPER - 0.25 and co < 1.0; var gap := 0.94 if t > CLICK else lerpf(1.75, 0.94, _e(CALIPER + 0.22, CLICK, t)); var jog := 0.02 * exp(-maxf(0.0, t - CLICK) * 14.0) * sin((t - CLICK) * 90.0) * float(t > CLICK)
	cal.position = O + Vector3(-gap + jog + 11.0 * pow(1.0 - ci, 2.0) + 12.0 * co * co, 0.24, -1.28 + 0.2 * (1.0 - ci)); jaw.position = Vector3(gap * 2.0, 0.0, 0)
	# --- the compass: one leg stands in his middle, the other goes round
	var RAD := [0.98, 0.52]; var up := _e(COMPASS, COMPASS + 0.50, t); var s0 := _e(0.0, 1.0, (t - TURN[0]) / 0.42); var s1 := _e(0.0, 1.0, (t - TURN[1]) / 0.26) if even else 0.0; var gone := _e(FALL - 0.10, FALL + 0.35, t); var R0: float = lerpf(RAD[0], RAD[1], _e(TURN[1] - 0.09, TURN[1], t)) if even else RAD[0]; var turn := 0.85 + TAU * (s0 + s1) + 0.10 * sin(c * 2.0) * (1.0 - _e(HOLD - 0.1, HOLD, t)); var lift := 0.10 * _pull(TURN[1] - 0.12, TURN[1] - 0.02) if even else 0.0
	com.visible = t > COMPASS and gone < 1.0; com.position = O + Vector3(0, 0.10 + 7.0 * (1.0 - up) * (1.0 - up) + 8.0 * gone * gone + 0.06 * aura * sin(c * 20.0) * 0.2, 0); com.basis = Basis(Vector3.UP, -turn); var th := asin(clampf(R0 / 2.55, 0.0, 1.0)); var tilt := Basis(Vector3.RIGHT, -th * 0.5) # the two feet: the middle, and north of it at the distance R0
	var apex := Vector3(0, 2.55 * cos(th), 0) + Vector3(0, 0, 0); com.basis = Basis(Vector3.UP, -turn); (legs[0] as Node3D).position = Vector3(0, 2.55, 0); (legs[0] as Node3D).basis = Basis.IDENTITY; (legs[1] as Node3D).position = Vector3(0, 2.55, 0); (legs[1] as Node3D).basis = Basis(Vector3.RIGHT, atan2(R0, 2.55)) * Basis.from_scale(Vector3(1, sqrt(2.55 * 2.55 + R0 * R0) / 2.55, 1))
	# --- he
	var cutting := t >= FALL and t < HIT; var lie := _e(LINES - 0.25, LINES + 0.10, t)
	_cards(ROLL + 0.12, HIT, func(_i: int, X: Transform3D) -> Transform3D: return _mix(X, L, lie, 0.18), true); _paint(1, {"lit": 0.12, "sun": Vector3(1.0, 0.85, 0.6), "edge": 0.0})
	if cutting: (halves[2] as Node3D).visible = false
	for i in 3:
		var q: MeshInstance3D = rings[i]; q.visible = cutting and victims.size() > 1 and (even or i != 1); var u: float = t - FALL - [0.0, 0.05, 0.10][i]; u = maxf(u, 0.0); var X := L; var key := "ring%d" % i; var inner: float = (RAD[1] if even else RAD[0]) * 0.98; _put(key, "disc", Vector4(0, 0, RAD[0], 1.0) if i == 0 else (Vector4(0, 0, inner, -1.0) if i == 2 else Vector4(0, 0, RAD[0], -1.0))); _put(key, "lit", 0.2); _put(key, "sun", Vector3(1.0, 0.8, 0.5))
		var w := clampf((t - FALL - 0.22) / (HIT - FALL - 0.22), 0.0, 1.0); var hop := Vector3(0, [1.4, 2.4, 3.4][i] * 4.0 * w * (1.0 - w) if w > 0.0 else 0.0, 0)
		if i == 0: X.origin += Vector3(0, 0.22 * sin(minf(u / 0.2, 1.0) * PI), 0)
		else: X.origin.y -= 0.55 * _e(0.0, 0.20, u) * (1.0 - _e(0.0, 0.2, w)) # it sinks into the hole
		X = _mix(X, F, _e(0.25, 1.0, w)); X.origin += hop; X.basis = Basis(cam.basis.x, TAU * [1.0, 2.0, 3.0][i] * w) * X.basis; q.transform = X
	(rings[1] as MeshInstance3D).sorting_offset = 0.1; (rings[2] as MeshInstance3D).sorting_offset = 0.2
	var key_c := Vector3(1.0, 0.90, 0.72); _put("brass", "key", key_c); _put("brass", "key_dir", Vector3(-0.5, 0.75, 0.35)); _put("brass", "fill", Vector3(0.30, 0.24, 0.17)); _put("brass", "rim", Vector3(0.7, 0.55, 0.35)); _put("brass", "lamp", 1.0); _put("brass", "rough", 0.10)
	var pen := com.position + com.basis * Vector3(0, 0, -R0); var drawing := float((s0 > 0.0 and s0 < 1.0) or (s1 > 0.0 and s1 < 1.0)); var fl := exp(-maxf(0.0, t - FALL) * 5.0) * float(t >= FALL) * 0.6 + exp(-maxf(0.0, t - HIT) * 6.0) * float(t >= HIT); _shine("flash", pen if t < FALL else O + Vector3(0, 0.3, 0), 1.6 if t < FALL else 7.0, Vector3(1.0, 0.66, 0.28), drawing * 0.9 if t < FALL else fl * 0.7); _spark("dust", HIT, O, 0.8, 0.7)
	_floor({"t": c, "dim": _e(0.0, 0.08, t) * (1.0 if t < HIT + 0.9 else 0.0), "who": Vector2(O.x, O.z), "roll": -11.0 + 23.0 * _e(ROLL, ROLL + 0.42, t), "draw": _e(LINES, CALIPER + 0.35, t), "start": 0.85 / TAU, "sweep": s0, "rad": Vector2(RAD[0], RAD[1]), "two": float(even and s1 > 0.05), "cut": _e(0.0, 0.2, s0) * (1.0 + aura), "hole": _e(FALL, FALL + 0.06, t) * (1.0 - _e(HIT - 0.12, HIT, t)), "burn": _e(HIT + 0.12, 4.95, t), "lamp": 1.0 + 0.25 * aura}); _show_ring(O + Vector3(1.5, 0.6, 1.0))
	cam.fov = cam.get_meta("fov") * (1.0 - 0.06 * _pull(CALIPER, FALL) - 0.03 * aura)
	_once(ROLL, "roll", func(): cue.emit("swing_air", 0.6, 1.2)); _once(ROLL + 0.40, "flat", func(): cue.emit("hit_body3", 0.4, 1.4)); _once(CALIPER - 0.1, "cal", func(): cue.emit("steel_scrape", 0.45, 1.3)); _once(CLICK, "click", func(): cue.emit("ronin_click", 0.9, 1.0)); _once(COMPASS + 0.42, "stand", func(): cue.emit("clash_far_1", 0.6, 1.2))
	_once(TURN[0], "t0", func(): cue.emit("slash_metal", 0.55, 0.85)); _once(TURN[1], "t1", func():
		if even: cue.emit("slash_metal", 0.55, 1.2))
	_once(FALL, "fall", func(): cue.emit("ronin_click", 0.7, 0.7); cue.emit("slash_ring", 0.6, 1.3)); _once(HIT, "hit", func(): cue.emit("coin_ring", 1.0, 0.8); cue.emit("hit_big", 0.9, 1.1); shake.emit(0.8); land.emit(); hit.emit())
