extends BigMove
# WHITE LIGHT PRISM. The rule of this move: first the light is taken away from everybody, then they get it back all at once.
#   the table goes dark, the enemies lose their colours   a prism of glass comes up   one white line goes in, nothing comes out
#   the PLAYER turns the prism (tap): seven colours open over the table, and every card is pulled apart into its three colours   dark   they close
const RISE := 0.45
const BEAM := 1.45
const HOLD := 3.0
const TURN := 3.10
const CUT := 4.42
const HIT := 4.86
const EYE_Y := 1.55
var glass: Node3D

func build() -> void:
	length = 6.1; warm_at = [0.9, 1.8, 3.4, 4.0, 4.6, 4.9]; hold_at = HOLD; wait = 2.2; pics = [0.5, 1.2, 1.7, 2.6, 2.99, 3.2, 3.5, 4.0, 4.4, 4.7, 4.88, 5.4]; _halves(); _tap_ring()
	glass = Node3D.new(); add_child(glass); var k := Kit.new(); var T := []; var top := Vector3(0, 1.75, 0)
	for i in 3: var a := TAU * i / 3.0 + PI * 0.5; T.append(Vector3(cos(a) * 1.28, -0.75, sin(a) * 1.28))
	for i in 3:
		var a: Vector3 = T[i]; var b: Vector3 = T[(i + 1) % 3]; var m := (a + b + top) / 3.0 # a face is cut into three, that is where the sparkle comes from
		for q in [[a, b, m], [b, top, m], [top, a, m]]: k.tri(q[0], q[1], q[2] + m * 0.10, Color.WHITE)
		k.tri(a, b, Vector3(0, -0.80, 0), Color.WHITE)
	k.g = 1.0
	for i in 3: k.tube(T[i], T[(i + 1) % 3], 0.022, 0.022, Color.WHITE, 5); k.tube(T[i], top, 0.024, 0.016, Color.WHITE, 5)
	var gm := MeshInstance3D.new(); gm.mesh = k.done(); gm.material_override = _mat("glass"); mats["glass"].render_priority = 4; glass.add_child(gm)
	_glow("heart", 5); _glow("flash", 7); _line("in"); _embers("dust", 160, false)
	for i in 3:
		for j in 3:
			var q := QuadMesh.new(); q.size = Vector2(1.80, 2.30); _thing("ghost", "g%d%d" % [i, j], q, 3); _put("g%d%d" % [i, j], "mask", [Vector3(1, 0.06, 0.04), Vector3(0.05, 1, 0.12), Vector3(0.08, 0.14, 1)][j]); _put("g%d%d" % [i, j], "rect", Vector4(i / 4.0, 0, 0.25, 1))
func take(list: Array, pic: Texture2D) -> void:
	super.take(list, pic)
	for i in 3:
		for j in 3: _put("g%d%d" % [i, j], "pic", pic)

func apply() -> void:
	var c := t + held; var aura := _e(0.0, wait, held) * float(t < TURN); var out_ := 1.0 - _e(HIT + 0.35, 6.0, t); var on := _e(0.0, 0.55, t) * out_; dark = 0.97 * on; light = 0.0; var f := toward()
	var E := Vector3(0, EYE_Y, rz + 2.75 * f); var up := _e(RISE, RISE + 0.85, t); var turn := _back((t - HOLD) / 0.30, 2.2) * float(t > HOLD); var bye := _e(HIT + 0.05, HIT + 0.75, t)
	glass.visible = t > RISE and bye < 1.0; glass.position = E + Vector3(0, -3.0 * (1.0 - up) + 0.06 * sin(c * 1.6), 0); glass.basis = Basis(Vector3.UP, 2.6 * (1.0 - up) + 0.22 * sin(c * 0.7) * (1.0 - _e(HOLD - 0.3, HOLD, t)) + TAU / 6.0 * turn + 7.0 * bye * bye) * Basis.from_scale(Vector3(1.0 - bye, 1.0 + 0.8 * bye, 1.0 - bye) * 0.92 + Vector3.ONE * 0.001)
	var fan := _e(TURN, TURN + 0.10, t) * (1.0 - _e(CUT, CUT + 0.05, t)); var open := _e(TURN + 0.04, TURN + 0.75, t); var beam := _e(BEAM, BEAM + 0.10, t) * float(t < CUT); var full := _e(BEAM + 0.1, HOLD, t) * float(t < CUT) * (0.55 + 0.45 * aura) + fan * 0.6
	_put("glass", "t", c); _put("glass", "power", up * (0.75 + 0.35 * full) * (1.0 - 0.9 * _e(CUT, CUT + 0.05, t) * (1.0 - _e(HIT, HIT + 0.05, t)))); _put("glass", "inner", full * 0.22)
	var S := ground(from_px); S.z += 0.6 * -f; var tip := E + Vector3(0, 0.1, 0); _draw_line("in", S + Vector3(0, 0.25, 0), tip, 0.34 + 0.20 * aura, Vector3(0.8, 0.9, 1.0) * 0.55, {"head": beam, "tail": 0.0, "core": 1.0, "smoke": 0.5}); (mats["in_node"] as Node3D).visible = beam > 0.0
	_shine("heart", tip, 3.4 + 1.6 * aura + 1.4 * fan, Vector3(0.85, 0.93, 1.0), full * 0.55)
	# --- the enemies: grey, coloured by the ray that falls on them, then three of each
	var part := _e(TURN + 0.35, CUT, t) * 0.55 + 0.10 * _e(CUT, HIT - 0.08, t); var shut := _e(HIT - 0.07, HIT, t); part *= 1.0 - shut; var gh := t > TURN + 0.28 and t < HIT + 0.05
	_cards(0.30, HIT + 0.02, func(i: int, F: Transform3D) -> Transform3D: F.origin.y += 0.03 * sin(c * 2.0 + i) + 0.45 * _e(TURN, CUT, t) * (1.0 - shut); return F)
	for i in 3:
		var there: bool = i < victims.size() and victims[i].there; _paint(i, {"gray": _e(0.30, 1.2, t) * (1.0 - _e(HIT, HIT + 0.2, t)), "lit": 0.9 * on * (1.0 - fan), "sun": Vector3(0.10, 0.12, 0.18)})
		if gh: (halves[i * 2] as Node3D).visible = false
		var F: Transform3D = (halves[i * 2] as Node3D).transform; var d := F.origin - E; d.y = 0; var h := clampf(atan2(d.x, d.z * -f) / 1.12 * 0.5 + 0.5, 0.0, 1.0)
		for j in 3:
			var g: Node3D = mats["g%d%d_node" % [i, j]]; g.visible = there and gh and carry
			if g.visible:
				var a := TAU * j / 3.0 + 0.6 * i + 1.1 * part; g.transform = Transform3D(Basis(cam.basis.z, (j - 1) * 0.16 * part) * F.basis, F.origin + cam.basis * Vector3(cos(a) * part * 1.05, sin(a) * part * 0.60, 0.05 * j)); _put("g%d%d" % [i, j], "amount", (1.0 + 0.35 * part) * (0.55 if t > CUT and t < HIT - 0.07 else 1.0)); _put("g%d%d" % [i, j], "line", _e(0.0, 0.2, part)); _put("g%d%d" % [i, j], "t", c)
	var fl := exp(-maxf(0.0, t - HIT) * 5.0) * float(t >= HIT); _shine("flash", Vector3(0, 0.5, rz), 15.0, Vector3(1.0, 0.98, 0.94), fl * 1.1); _spark("dust", HIT, Vector3(0, 0.2, rz), 0.5, 1.0)
	light = fl * 0.8; tint_ = Vector3(0.9, 0.95, 1.0)
	_floor({"t": c, "dim": on, "src": Vector2(S.x, S.z), "eye": Vector2(E.x, E.z), "beam": beam, "glow": full + fl, "open": open, "fan": fan * (1.0 + 0.25 * sin(t * 31.0) * 0.2), "reach": 14.0 * _e(TURN, TURN + 0.28, t), "dir": -f, "veil": 0.965, "flood": 0.0}); _show_ring(E + Vector3(0, 0.1, 1.5))
	cam.fov = cam.get_meta("fov") * (1.0 - 0.04 * _pull(BEAM, TURN) - 0.03 * aura + 0.03 * _e(TURN, TURN + 0.3, t) * (1.0 - _e(CUT, HIT, t)))
	_once(0.05, "in", func(): cue.emit("ronin_domain", 0.6, 0.9)); _once(BEAM - 0.02, "beam", func(): cue.emit("slash_ring", 0.55, 1.5)); _once(HOLD + 0.02, "turn", func(): cue.emit("ronin_click", 0.8, 0.9))
	_once(TURN, "fan", func(): cue.emit("cut_ring", 1.0, 1.25); cue.emit("slash_wind", 0.8, 1.3); shake.emit(0.5))
	for j in 3: _once(TURN + 0.40 + j * 0.22, "s%d" % j, func(): cue.emit("coin_ring", 0.35, 1.1 + 0.2 * j))
	_once(CUT, "cut", func(): cue.emit("ronin_click", 0.4, 1.4)); _once(HIT - 0.12, "shut", func(): cue.emit("slash_quick", 0.7, 1.2)); _once(HIT, "hit", func(): cue.emit("blade_ground", 0.9, 1.15); cue.emit("metal_break", 0.8, 1.35); cue.emit("shock_debris", 0.6, 1.1); shake.emit(1.3); land.emit(); hit.emit())
