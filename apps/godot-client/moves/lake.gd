extends BigMove
# QUEEN OF THE STOPPED LAKE. The rule of this move: she does not strike. She lets things happen, and then she lets them not happen.
#   the table is a lake; she walks over it, you see only the rings of her steps, and hear them   behind the enemies a wave gets up, higher and higher
#   it is about to fall   the PLAYER says stop (tap)   water, rings, wave, enemies: everything is ice
#   and if she remembers three things (Memory), the wave breaks after all, as glass
const STEPS := [0.75, 1.15, 1.55]
const RISE := 1.35
const HOLD := 2.75
const STOP := 2.84
const HIT := 3.86
const OUT := [Vector2(-1.5, -0.2), Vector2(-1.25, 0.9), Vector2(-1.0, 1.9), Vector2(-0.55, 2.8), Vector2(0.15, 3.3), Vector2(0.85, 3.25), Vector2(1.35, 2.8), Vector2(1.5, 2.3)]
var wave: Node3D

func build() -> void:
	length = 5.1; damage = 0; warm_at = [0.6, 1.6, 2.4, 3.0, 3.9]; hold_at = HOLD; wait = 2.0; pics = [0.45, 0.85, 1.3, 1.9, 2.4, 2.74, 2.9, 3.1, 3.7, 3.92, 4.15, 4.5]; _halves(); _tap_ring()
	wave = Node3D.new(); add_child(wave); var k := Kit.new(); var U := 64; var W := 16; var P := []
	for i in U + 1:
		var row := []; var x := (float(i) / U - 0.5) * 17.0; var h := 1.0 + 0.16 * sin(x * 1.3) + 0.12 * sin(x * 2.9 + 1.0) - 0.0085 * x * x
		for j in W + 1: # the outline of a wave that is about to fall towards us
			var v := float(j) / W; var q := v * (OUT.size() - 1.001); var i0 := int(q); var o: Vector2 = OUT[i0].cubic_interpolate(OUT[mini(i0 + 1, OUT.size() - 1)], OUT[maxi(i0 - 1, 0)], OUT[mini(i0 + 2, OUT.size() - 1)], q - i0); var lip := pow(v, 6.0) * (0.55 * absf(sin(x * 3.1)) + 0.28 * absf(sin(x * 7.7))); row.append(Vector3(x + 0.14 * sin(v * 9.0 + x), o.y * h - lip, o.x * (0.7 + 0.3 * h) + 0.10 * sin(v * 14.0 + x * 2.0)))
		P.append(row)
	for i in U:
		for j in W:
			var p := [P[i][j], P[i + 1][j], P[i + 1][j + 1], P[i][j + 1]]; var nn := []
			for e in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]: var a: Vector3 = P[mini(e[0] + 1, U)][e[1]] - P[maxi(e[0] - 1, 0)][e[1]]; var b: Vector3 = P[e[0]][mini(e[1] + 1, W)] - P[e[0]][maxi(e[1] - 1, 0)]; nn.append(b.cross(a).normalized())
			var v := float(j) / W; k.g = pow(v, 4.0) * 0.7; k.quad(p, nn, Color(0.05, 0.22, 0.34, 0.8).lerp(Color(0.42, 0.74, 0.88, 0.6), pow(v, 3.0)))
	_solid("water", k, wave); var R := RandomNumberGenerator.new(); R.seed = 5
	for i in 30: var c := Kit.new(); var s := 0.18 + 0.36 * R.randf(); c.path([Vector3(0, -s, 0), Vector3(0.05, -s * 0.1, 0), Vector3(-0.02, s * 1.2, 0)], [0.02, s * 0.42, 0.004], Color(0.55, 0.82, 0.95, 0.8), 5); mats["shard%d" % i] = _solid("ice", c)
	for i in 3: var q := QuadMesh.new(); q.size = Vector2(1.80, 2.30); _thing("ghost", "mir%d" % i, q, 1); _put("mir%d" % i, "mask", Vector3(0.35, 0.70, 1.0)); _put("mir%d" % i, "rect", Vector4(i / 4.0, 0, 0.25, 1))
	_glow("flash", 7); _embers("snow", 170, true); _embers("burst", 260, false); _smoke("mist", 12, true, 3.2)
func take(list: Array, pic: Texture2D) -> void:
	super.take(list, pic)
	for i in 3: _put("mir%d" % i, "pic", pic)

func apply() -> void:
	var stopped := t >= STOP; var c := (t + held) if not stopped else STOP + held; var aura := _e(0.0, wait, held) * float(t < STOP); var f := toward(); var out_ := 1.0 - _e(HIT + 0.45, 5.05, t); var on := _e(0.0, 0.45, t) * out_; dark = 0.62 * on; light = 0.0; var S := ground(from_px); var frz := _e(STOP, STOP + 0.30, t); var fall := maxf(0.0, t - HIT) if bites else 0.0; var steps := []; var E := Vector3(0, 0, rz + 1.5 * f)
	for i in 3:
		var p := S.lerp(Vector3(0.25 * (1.0 if i % 2 else -1.0), 0, rz + 1.45 * f), (i + 1) / 3.0); steps.append(Vector3(p.x, p.z, maxf(0.0, c - STEPS[i]) if t > STEPS[i] else 0.0))
	steps.append(Vector3(0, rz - 1.6 * f, maxf(0.0, c - RISE) if t > RISE else 0.0))
	# --- the wave: behind them, seen from us it bends over their heads
	var up := _e(RISE, HOLD, t); up = up * 0.88 + 0.12 * aura; var y := -3.6 * (1.0 - up); wave.visible = t > RISE and t < HIT + (0.05 if bites else 1.0); wave.position = Vector3(0.25 * sin(c * 1.1), y, rz - 1.35 * f); wave.basis = Basis(Vector3.UP, 0.0 if f > 0 else PI) * Basis(Vector3.RIGHT, 0.06 * sin(c * 2.0) * (1.0 - frz) + 0.12 * up) * Basis.from_scale(Vector3(1.0, 0.80 + 0.12 * up, 1.0))
	_put("water", "t", c); _put("water", "cut_y", 0.0); _put("water", "rough", lerpf(0.35, 0.75, frz)); _put("water", "grain", lerpf(0.9, 2.2, frz)); _put("water", "dye", Vector4(0.62, 0.86, 0.96, 0.62 * frz)); _put("water", "key", Vector3(0.72, 0.90, 1.0)); _put("water", "key_dir", Vector3(-0.35, 0.75, 0.55 * f)); _put("water", "fill", Vector3(0.07, 0.14, 0.21)); _put("water", "rim", Vector3(0.35, 0.72, 1.0)); _put("water", "glow", Vector3(0.75, 0.94, 1.0)); _put("water", "glowing", 0.35 + 0.35 * frz + 0.25 * aura); _put("water", "lamp", 0.85 * on + 0.5 * frz); _put("water", "eaten", 0.0 if bites else _e(HIT, HIT + 0.85, t)); _put("water", "eat_c", Vector3(0.7, 0.95, 1.0))
	for i in 30:
		var n: Node3D = mats["shard%d" % i]; var a := fposmod(sin(i * 12.9) * 43.7, 1.0); var b := fposmod(sin(i * 78.2) * 43.7, 1.0); var d := fposmod(sin(i * 37.7) * 43.7, 1.0); n.visible = fall > 0.0 and out_ > 0.02; var yy := 2.6 * b + 0.6 + 1.6 * d * fall - 7.0 * fall * fall; var land_ := yy < 0.12; n.position = Vector3((a - 0.5) * 9.0 * (1.0 + 0.25 * minf(fall, 0.7)), maxf(0.12, yy), rz + (-0.9 + 2.2 * d * minf(fall * 1.8, 1.0)) * f); n.basis = Basis.from_euler(Vector3(5.0 * d, 3.0, 4.0 * a) * (minf(fall, 0.7) + a)) * (Basis(Vector3.RIGHT, 1.4) if land_ else Basis.IDENTITY)
	_put("ice", "key", Vector3(0.88, 0.96, 1.0)); _put("ice", "fill", Vector3(0.14, 0.26, 0.40)); _put("ice", "rim", Vector3(0.5, 0.85, 1.2)); _put("ice", "eaten", 1.0 - out_); _put("ice", "eat_c", Vector3(0.7, 0.95, 1.0)); _put("ice", "lamp", 1.3)
	# --- the enemies and their mirror images
	_cards(0.35, HIT, func(i: int, F: Transform3D) -> Transform3D: var k := (1.0 - frz) * _e(0.4, 0.9, t); F.origin += Vector3(0, 0.05 * sin(c * 2.3 + i * 1.7) * k, 0); F.basis = Basis(cam.basis.z, 0.045 * sin(c * 1.9 + i * 2.0) * k) * F.basis; return F)
	for i in 3:
		_paint(i, {"lit": 0.6 * on, "sun": Vector3(0.35, 0.65, 1.0) * 0.7, "frost": _e(STOP + 0.10 + 0.05 * i, STOP + 0.55, t) * out_}); var mn: Node3D = mats["mir%d_node" % i]; mn.visible = carry and i < victims.size() and victims[i].there; var F := _flat(victims[i].px) if i < victims.size() else Transform3D.IDENTITY
		mn.transform = Transform3D(Basis(cam.basis.z, 0.05 * sin(c * 2.1 + i)) * F.basis * Basis.from_scale(Vector3(1, -0.85, 1)), F.origin - cam.basis.y * 1.95 + cam.basis.x * 0.05 * sin(c * 3.0 + i)); _put("mir%d" % i, "amount", 0.24 * on); _put("mir%d" % i, "line", 0.0)
	var fl := exp(-maxf(0.0, t - STOP) * 5.0) * float(stopped) + (exp(-fall * 5.0) if fall > 0.0 else 0.0); _shine("flash", Vector3(0, 0.5, rz), 15.0, Vector3(0.62, 0.88, 1.0), fl * 0.75); light = fl * 0.5; tint_ = Vector3(0.5, 0.8, 1.0); _spark("burst", HIT if bites else STOP, Vector3(0, 0.8 if bites else 0.2, rz), 0.0, 1.3 if bites else 0.7)
	(mats["snow_node"] as Node3D).visible = stopped and out_ > 0.02; (mats["snow_node"] as Node3D).position = Vector3(0, 0, rz); (mats["snow_node"] as Node3D).scale = Vector3(3.0, 1, 1.5); _put("snow", "t", t * 0.45); _put("snow", "heat", 0.0); _put("snow", "amount", 0.7 * out_); (mats["mist_node"] as Node3D).visible = not lite and t > 0.4 and out_ > 0.02; (mats["mist_node"] as Node3D).position = Vector3(0, -1.0, rz - 1.2 * f); (mats["mist_node"] as Node3D).scale = Vector3(2.0, 1, 0.5); _put("mist", "t", c * 0.4 if not stopped else STOP * 0.4); _put("mist", "fire", Vector3(0.22, 0.42, 0.55)); _put("mist", "dens", 0.18 * on)
	_floor({"t": c, "dim": on, "steps": steps, "flood": _e(0.0, 0.9, t), "src": Vector2(S.x, S.z), "ice": (t - STOP) * 26.0 if stopped else -1.0, "eye": Vector2(E.x, E.z), "crack": _e(0.0, 0.12, fall), "still": frz}); _show_ring(E + Vector3(1.2, 0.4, 0.8 * f))
	cam.fov = cam.get_meta("fov") * (1.0 - 0.045 * _pull(RISE, STOP) - 0.035 * aura)
	_once(0.02, "in", func(): cue.emit("slash_wind", 0.45, 0.6))
	for i in 3: _once(STEPS[i], "s%d" % i, func(): cue.emit("coin_ring", 0.5, 1.0 + 0.12 * i); cue.emit("ronin_click", 0.35, 1.2))
	_once(RISE, "rise", func(): cue.emit("quake_far", 0.75, 1.3)); _once(HOLD - 1.0, "rise2", func(): cue.emit("gale", 0.45, 0.6)); _once(STOP, "stop", func(): cue.emit("cut_ring", 1.0, 1.5); cue.emit("ronin_click", 0.9, 0.6); shake.emit(0.4))
	_once(HIT, "hit", func():
		if bites: cue.emit("metal_break", 1.0, 1.2); cue.emit("ward_break", 0.9, 0.7); cue.emit("shock_debris", 0.9, 1.1); shake.emit(1.3); land.emit()
		else: cue.emit("ward_break", 0.6, 1.0); shake.emit(0.3)
		hit.emit())
