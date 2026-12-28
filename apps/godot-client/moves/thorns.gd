extends BigMove
# THE THORN LICH. The rule of this move: it is a garden. It grows slowly, and it is beautiful until it is not.
#   from the Lich's own card thorns creep over the table, one to every enemy it wants, and close round him   white buds open over their heads
#   the PLAYER lets it drink (tap): one after another a thorn goes through the ground, and the white rose turns red   then everything withers back to where it came from
const CREEP := 0.40
const BUD := 1.65
const HOLD := 2.65
const FIRST := 2.98
const STEP := 0.30
var n := 4
var where_ := [] # the different places, and which strike goes to which
var to_ := []

func at(k: int) -> float: return FIRST + STEP * k
func build() -> void:
	length = 6.0; warm_at = [0.8, 1.9, 3.1, 3.4, 3.7, 4.4]; hold_at = HOLD; wait = 2.2; pics = [0.6, 1.0, 1.5, 2.0, 2.6, 3.0, 3.1, 3.35, 3.65, 3.95, 4.3, 4.8]; _halves(); _tap_ring(); var R := RandomNumberGenerator.new(); R.seed = 21; var T := Color(0.115, 0.135, 0.085, 0.35); var SP := Color(0.42, 0.36, 0.22, 0.55)
	var k := Kit.new(); var K := 46
	for s in 2: # two canes twisted round each other
		var P := []; var Q := []
		for i in K + 1: var u := float(i) / K; var a := u * 26.0 + s * PI; P.append(Vector3(cos(a) * 0.085, 0.10 + sin(a) * 0.07, u)); Q.append(0.078 * (1.0 - 0.45 * u))
		_cane(k, P, Q, T); 
		for i in 24: var u := (i + R.randf()) / 24.0; var a := u * 26.0 + s * PI; var o := Vector3(cos(a + 0.5), sin(a + 0.5) * 0.9 + 0.25, 0).normalized(); _spike(k, Vector3(cos(a) * 0.085, 0.10 + sin(a) * 0.07, u) + o * 0.05, o, 0.17 + 0.10 * R.randf(), 0.036, u, SP)
	var vine := k.done()
	var w := Kit.new(); var W := []; var Z := []
	for i in 34: var u := i / 33.0; var a := u * TAU * 1.62; W.append(Vector3(cos(a) * (1.02 - 0.05 * u), 0.10 + 0.30 * u, sin(a) * (0.78 - 0.05 * u))); Z.append(0.082 * (1.0 - 0.6 * u))
	w.path(W, Z, T, 7)
	for i in 22: var u := (i + 0.5) / 22.0; var a := u * TAU * 1.62; var o := Vector3(cos(a), 0.45 if i % 2 else 0.05, sin(a)); w.g0 = u; w.g1 = u; w.path([Vector3(cos(a) * 1.0, 0.10 + 0.30 * u, sin(a) * 0.76), Vector3(cos(a) * 1.0, 0.10 + 0.30 * u, sin(a) * 0.76) + o.normalized() * (0.24 + 0.10 * R.randf())], [0.042, 0.003], SP, 5, 1.0, false)
	var wreath := w.done()
	var r := Kit.new() # a rose: three rings of petals round a heart
	for j in 3:
		for i in 5: var a := TAU * (i + 0.5 * j) / 5.0 + 0.3 * j; r.at = Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, [-0.35, -0.75, -1.12][j]), Vector3(0, 0.05 * (2 - j), 0)); _petal(r, [0.30, 0.42, 0.52][j], [0.25, 0.34, 0.42][j])
	r.at = Transform3D.IDENTITY; r.ball(Vector3(0, 0.10, 0), Vector3(0.12, 0.16, 0.12), Color(0.80, 0.78, 0.68, 0.2), 8); var rose := r.done(4.0)
	var th := Kit.new(); th.path([Vector3(0, 0, 0), Vector3(0.05, 0.9, 0), Vector3(-0.03, 1.8, 0), Vector3(0.02, 2.7, 0)], [0.26, 0.20, 0.11, 0.003], T, 8)
	for i in 9: var a := i * 2.4; th.path([Vector3(cos(a) * 0.16, 0.25 + 0.20 * i, sin(a) * 0.16), Vector3(cos(a) * 0.42, 0.42 + 0.20 * i, sin(a) * 0.42)], [0.055, 0.003], SP, 5, 1.0, false)
	var thorn := th.done(5.0)
	for i in 8:
		for e in [["vine", vine], ["wreath", wreath], ["rose", rose], ["thorn", thorn]]: var q := MeshInstance3D.new(); q.mesh = e[1]; q.material_override = _mat("solid", "%s%d" % [e[0], i]); add_child(q); mats["%s%d_node" % [e[0], i]] = q
		_put("vine%d" % i, "creep", true); _put("vine%d" % i, "seed", i * 2.3); _put("vine%d" % i, "wind", 0.55); _put("vine%d" % i, "arch", 0.35); _put("vine%d" % i, "tip", 0.12); _put("wreath%d" % i, "tip", 0.15); _put("thorn%d" % i, "cut_y", 0.0); _put("rose%d" % i, "rough", 0.10)
	for i in 4: _embers("blood%d" % i, 90, false); _glow("red%d" % i, 7)
	_glow("lich", 4); _embers("spores", 90, true)
func _cane(k: Kit, P: Array, R: Array, c: Color) -> void: k.path(P, R, c, 6)
func _spike(k: Kit, p: Vector3, o: Vector3, l: float, r: float, u: float, c: Color) -> void: # a thorn on the creeper: its way along the cane is not stretched
	k.g0 = u; k.g1 = u; var s := Vector3(-o.y, o.x, 0); var z := 0.012
	for q in [[p - s * r, p + s * r, p + o * l + Vector3(0, 0, z)], [p - Vector3(0, 0, z), p + Vector3(0, 0, z), p + o * l + Vector3(0, 0, z)]]: k.tri(q[0], q[1], q[2], c)
	k.g0 = 0.0; k.g1 = 1.0
func _petal(k: Kit, l: float, w: float) -> void:
	var C := Color(0.86, 0.84, 0.76, 0.3); var f := func(a: float, b: float) -> Vector3: var s := sin(minf(b * 1.15, 1.0) * PI * 0.62) * w; return Vector3(a * s, 0.10 * a * a + 0.18 * b * b * l, -b * l * (1.0 - 0.10 * a * a))
	for i in 4:
		for j in 4:
			var p := []
			for e in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]: p.append(f.call(e[0] / 2.0 - 1.0, e[1] / 4.0))
			var nn := []
			for q in p: nn.append(Vector3(q.x * 0.9, 0.75, q.z * 0.5 + 0.35).normalized())
			k.quad(p, nn, C)
func _place(list: Array) -> void:
	super._place(list); n = clampi(shots.size(), 1, 8) if shots.size() else 4; length = at(n - 1) + 1.70; where_ = []; to_ = []
	for k in n:
		var p: Vector2 = shots[k] if shots.size() else [Vector2(642, 364), Vector2(800, 174), Vector2(958, 364), Vector2(642, 364)][k]; var i := where_.find(p)
		if i < 0: i = where_.size(); where_.append(p)
		to_.append(i)

func apply() -> void:
	var c := t + held; var aura := _e(0.0, wait, held) * float(t < HOLD + 0.1); var last := at(n - 1); var out_ := 1.0 - _e(length - 0.55, length - 0.03, t); var on := _e(0.0, 0.5, t) * out_; dark = 0.62 * on; light = 0.0; var S := ground(from_px); var marks := []; var back_ := _e(last + 0.45, length - 0.25, t); var green := Vector3(0.22, 0.95, 0.38)
	for i in 8:
		var here: bool = i < where_.size()
		for e in ["vine", "wreath", "rose", "thorn"]: (mats["%s%d_node" % [e, i]] as Node3D).visible = here and t > CREEP and back_ < 1.0
		if not here: marks.append(Vector4(0, 0, 0, 0)); continue
		var T := ground(where_[i]); var hits := 0.0; var fresh := 9.0; var s := CREEP + 0.13 * i
		for k in n:
			if to_[k] == i and t >= at(k): hits += 1.0; fresh = t - at(k)
		# --- the creeper stops in front of him, and goes on as a wreath round him
		var d := (T - S); d.y = 0; var goal := T + Vector3(1.02, 0, 0.0) if d.x < 0 else T + Vector3(-1.02, 0, 0); goal = T + Vector3(1.02, 0.06, 0); var g := _e(s, s + 1.0, t) * (1.0 - back_); var gw := _e(s + 0.95, s + 1.5, t) * (1.0 - _e(0.0, 0.4, back_)); var tight := 0.10 * aura + 0.13 * exp(-fresh * 5.0) + 0.06 * _e(HOLD, FIRST, t)
		_put("vine%d" % i, "a", S + Vector3(0, 0.05, 0)); _put("vine%d" % i, "b", goal); _put("vine%d" % i, "grow", g * 1.08 if g < 1.0 else 9.0); (mats["vine%d_node" % i] as Node3D).visible = g > 0.01 and t > s
		var wn: Node3D = mats["wreath%d_node" % i]; wn.position = T; wn.basis = Basis.from_scale(Vector3(1.0 - tight, 1.0, 1.0 - tight)); wn.visible = gw > 0.01; _put("wreath%d" % i, "grow", gw * 1.08 if gw < 1.0 else 9.0)
		# --- the rose
		var bud := _e(BUD + 0.08 * i, BUD + 0.55 + 0.08 * i, t); var bloom := 0.55 * _e(BUD + 0.3 + 0.08 * i, HOLD, t) + 0.10 * aura + 0.35 * minf(hits, 1.0) * _e(0.0, 0.14, fresh) + 0.12 * maxf(0.0, hits - 1.0); var rn: Node3D = mats["rose%d_node" % i]; rn.visible = bud > 0.0 and back_ < 0.6
		rn.position = T + cam.basis * Vector3(0.72, 0.78, 0.55); rn.basis = Basis(cam.basis.z, 0.3 * sin(i * 2.0)) * cam.basis * Basis(Vector3.RIGHT, PI * 0.5 - 0.25) * Basis(Vector3.UP, 0.4 * sin(c * 0.7 + i)) * Basis.from_scale(Vector3(0.45 + 0.95 * bloom, 1.5 - 0.5 * bloom, 0.45 + 0.95 * bloom) * bud * 1.05); _put("rose%d" % i, "dye", Vector4(0.62, 0.012, 0.045, _e(0.0, 0.22, fresh) if hits > 0.0 else 0.0)); _put("rose%d" % i, "eaten", _e(0.0, 0.55, back_))
		# --- the thorn through the ground
		var up := _back(fresh / 0.10, 1.0) * (1.0 - _e(0.30, 0.60, fresh)) if hits > 0.0 else 0.0; var tn: Node3D = mats["thorn%d_node" % i]; tn.visible = up > 0.01; tn.position = T + Vector3(-0.35 + 0.35 * fposmod(hits, 3.0), -2.8 * (1.0 - up), 0.55); tn.basis = Basis(Vector3.RIGHT, -0.22) * Basis(Vector3.BACK, 0.20 * (1.0 if int(hits) % 2 else -1.0))
		marks.append(Vector4(T.x, T.z, gw, fresh if hits > 0.0 else 0.0))
		for e in ["vine", "wreath", "rose", "thorn"]: var m := "%s%d" % [e, i]; _put(m, "t", c); _put(m, "key", Vector3(0.80, 1.0, 0.82)); _put(m, "lamp", 1.25 * on); _put(m, "fill", Vector3(0.08, 0.13, 0.10)); _put(m, "rim", Vector3(0.20, 0.75, 0.32)); _put(m, "fire", green * (0.8 + aura)); _put(m, "fire_pos", S + Vector3(0, 1.2, 0)); _put(m, "glow", green * 0.8); _put(m, "veins", 0.0 if e == "rose" else 0.28 + 0.5 * aura + 0.5 * back_)
	for i in 4:
		var mine := -1
		for k in n:
			if k % 4 == i and t >= at(k): mine = k
		var T := ground(where_[to_[mine]]) if mine >= 0 else Vector3.ZERO; _spark("blood%d" % i, at(mine) if mine >= 0 else 99.0, T + Vector3(0, 0.4, 0.3), 1.0, 0.7); var fl := exp(-maxf(0.0, t - at(mine)) * 6.0) if mine >= 0 else 0.0; _shine("red%d" % i, T + Vector3(0, 0.6, 0.4), 5.0, Vector3(1.0, 0.10, 0.16), fl * 0.9)
	_shine("lich", S + Vector3(0, 0.6, 0), 4.5, green, on * (0.30 + 0.35 * aura + 0.5 * back_)); (mats["spores_node"] as Node3D).visible = on > 0.02; (mats["spores_node"] as Node3D).position = Vector3(0, 0, rz + 1.0); (mats["spores_node"] as Node3D).scale = Vector3(2.6, 1, 1.4); _put("spores", "t", c * 0.6); _put("spores", "heat", 0.25); _put("spores", "amount", 0.5 * on)
	_floor({"t": c, "dim": on, "src": Vector2(S.x, S.z), "marks": marks, "pulse": aura + 0.3, "front": maxf(0.0, t - CREEP + 0.2) * 8.0 * (1.0 - back_) - 0.5}); _show_ring(S + cam.basis * Vector3(1.4, 0.9, 0.8))
	cam.fov = cam.get_meta("fov") * (1.0 - 0.04 * _pull(CREEP, FIRST) - 0.03 * aura)
	_once(0.05, "in", func(): cue.emit("ronin_domain", 0.55, 0.65)); _once(CREEP, "creep", func(): cue.emit("fall_debris", 0.35, 0.7)); _once(CREEP + 0.6, "creep2", func(): cue.emit("steel_scrape", 0.35, 0.55)); _once(BUD, "bud", func(): cue.emit("slash_ring", 0.25, 1.6)); _once(HOLD + 0.02, "squeeze", func(): cue.emit("steel_scrape", 0.6, 0.8))
	for k in n: _once(at(k), "h%d" % k, func(): cue.emit("slash_impact", 0.9, 0.85 + 0.06 * k); cue.emit("crunch", 0.7, 0.8 + 0.05 * k); cue.emit("hit_body2", 0.7, 0.9); shake.emit(0.55); hit_one.emit(k))
	_once(last + 0.5, "back", func(): cue.emit("slash_wind", 0.4, 0.6))
