extends BigMove
# MIDNIGHT SYMPHONY. The rule of this move: nobody touches them, they are music.
#   the moon lies down on the stone   five strings are drawn through the enemies, who now hang on them as notes   the orchestra rises out of the mist, only its hands and bows
#   they are played, low, again, higher   the baton goes up and everything holds its breath   the PLAYER gives the last beat (tap)
#   one chord goes through all five strings; it is so loud that nothing is heard; then the strings tear from the left to the right and the notes fall
const MOON := 0.10
const STRING := 0.70
const NOTES := [1.55, 1.87, 2.19, 2.51]
const HOLD := 3.05
const DOWN := 3.24
const SNAP := 3.95
const HIT := 4.40
var baton: Node3D
var ys := [0.0, 0.0, 0.0, 0.0, 0.0]

func build() -> void:
	length = 5.7; damage = 2; warm_at = [0.5, 1.2, 2.0, 3.3, 4.0, 4.5]; hold_at = HOLD; wait = 2.4; pics = [0.5, 0.95, 1.4, 1.6, 2.2, 2.7, 3.0, 3.28, 3.6, 4.05, 4.42, 5.0]; _halves(); _tap_ring()
	for i in 5: _line("s%d" % i, 40, 3); _line("h%d" % i, 40, 5)
	baton = Node3D.new(); add_child(baton); var k := Kit.new(); k.path([Vector3(0, -0.34, 0), Vector3(0, -0.22, 0), Vector3(0, -0.05, 0), Vector3(0, 0.02, 0)], [0.05, 0.14, 0.11, 0.045], Color(0.10, 0.05, 0.07, 0.6), 12); k.ring(Vector3(0, 0.03, 0), 0.055, 0.018, Kit.GOLD, 14, 5); k.g = 0.6; k.tube(Vector3(0, 0.03, 0), Vector3(0, 2.5, 0), 0.042, 0.012, Color(0.95, 0.96, 0.92, 0.3), 8)
	_solid("stick", k, baton); _glow("tip", 6); _glow("flash", 7); _embers("motes", 150, true); _embers("tear", 160, false); _smoke("mist", 16, true, 4.0)
	# the orchestra: eight ghosts with violins, made of light; only what is needed to see that they play
	var gk := Kit.new(); gk.g = 0.5
	gk.path([Vector3(0, 0.0, 0), Vector3(0, 0.55, 0), Vector3(0, 1.05, 0), Vector3(0, 1.25, 0)], [0.02, 0.26, 0.22, 0.09], Color.WHITE, 10); gk.ball(Vector3(0, 1.42, 0.02), Vector3(0.13, 0.17, 0.14), Color.WHITE, 10); gk.path([Vector3(0.20, 1.10, 0), Vector3(0.36, 0.95, 0.20), Vector3(0.26, 1.16, 0.42)], [0.07, 0.05, 0.035], Color.WHITE, 6); gk.g = 0.70; gk.path([Vector3(0.05, 1.22, 0.10), Vector3(0.14, 1.20, 0.24), Vector3(0.21, 1.18, 0.33), Vector3(0.30, 1.16, 0.46)], [0.07, 0.11, 0.09, 0.12], Color.WHITE, 8, 0.4); gk.tube(Vector3(0.30, 1.17, 0.46), Vector3(0.50, 1.15, 0.80), 0.02, 0.015, Color.WHITE, 5)
	var bow := Kit.new(); bow.g = 1.0; bow.tube(Vector3(-0.55, 0, 0), Vector3(0.45, 0, 0), 0.014, 0.014, Color.WHITE, 5); bow.path([Vector3(-0.55, 0, 0), Vector3(-0.62, -0.20, -0.05), Vector3(-0.34, -0.42, -0.30)], [0.05, 0.05, 0.07], Color.WHITE, 6)
	var gm := gk.done(3.0); var bm := bow.done(3.0); _mat("glass", "soul"); mats["soul"].render_priority = 4
	for i in 8:
		var n := Node3D.new(); add_child(n); mats["ghost%d" % i] = n; var a := MeshInstance3D.new(); a.mesh = gm; a.material_override = mats["soul"]; n.add_child(a); var b := MeshInstance3D.new(); b.mesh = bm; b.material_override = mats["soul"]; n.add_child(b); mats["bow%d" % i] = b
	_put("soul", "tint", Vector3(0.25, 0.95, 0.78)); _put("soul", "spread", 0.0)

func _beat() -> float: # how loud it is now
	var v := 0.0
	for i in 4: v = maxf(v, exp(-maxf(0.0, t - NOTES[i]) * 4.5) * float(t >= NOTES[i]) * (0.35 + 0.13 * i))
	if t >= DOWN: v = maxf(v, exp(-(t - DOWN) * 1.1) * 1.5 * (1.0 - _e(SNAP, SNAP + 0.1, t)))
	return v

func apply() -> void:
	var c := t + held; var aura := _e(0.0, wait, held) * float(t < DOWN); var out_ := 1.0 - _e(HIT + 0.35, 5.65, t); var on := _e(0.0, 0.6, t) * out_; dark = 0.88 * on; light = 0.0; alone = _pull(STRING, HIT - 0.4); var f := toward(); var loud := _beat(); var W := 8.6
	# --- five strings through the enemies
	for i in 5:
		var z := rz + 0.10 + (i - 2) * 0.52 * f; var y := 0.62; var go := _e(STRING + 0.05 * i, STRING + 0.40 + 0.05 * i, t); var tear := clampf((t - SNAP - 0.07 * i) / 0.42, 0.0, 1.0); var a := Vector3(-W, y, z); var b := Vector3(W, y, z); var amp := loud * (0.10 + 0.05 * absf(i - 2.0)); var fr: float = [2.0, 3.0, 4.0, 5.0, 6.0][i]
		var tint := Vector3(0.28, 1.0, 0.80) * (0.42 + 1.2 * loud + 0.35 * aura) * (1.0 - tear * 0.6) * on; var kv := {"head": go, "tail": tear, "core": 0.75, "wave": amp + 0.006 * aura, "freq": fr, "sag": -0.5 * tear * (1.0 - tear)}; _draw_line("s%d" % i, a, b, 0.11 + 0.10 * loud, tint if tear < 1.0 and go > 0.0 else Vector3.ZERO, kv); kv.core = 0.0; _draw_line("h%d" % i, a, b, 0.6 + 1.1 * loud, tint * (0.08 + 0.20 * float(t > DOWN)) if tear < 1.0 and go > 0.0 else Vector3.ZERO, kv)
	# --- the enemies hang on the strings, each at its own height; a note that is played jumps
	_cards(STRING + 0.05, HIT, func(i: int, F: Transform3D) -> Transform3D:
		var line: int = [3, 1, 2][i]; var up := _back((t - STRING - 0.15 - 0.10 * i) / 0.45, 1.6); var X := F; var hang := F; hang.origin = Vector3(F.origin.x * 1.75, 0.95, rz + 0.1 + (line - 2) * 0.52 * f) + cam.basis.z * 0.25; hang.basis = Basis(cam.basis.z, 0.10 * sin(c * 1.7 + i * 2.0) + 0.25 * loud * sin(t * 40.0 + i)) * F.basis
		for k in 4:
			var u: float = t - NOTES[k]
			if (k % 3 == i or k == 3) and u > 0.0: hang.origin.y += 0.75 * exp(-u * 3.5) * absf(sin(u * 11.0))
		if t > DOWN: hang.origin += Vector3(sin(t * 91.0 + i), cos(t * 83.0 + i * 2.0), 0) * 0.07 * _e(DOWN, DOWN + 0.1, t) * (1.0 - _e(SNAP - 0.05, SNAP + 0.05, t))
		X = _mix(F, hang, up)
		if t > SNAP + 0.05: var u := clampf((t - SNAP - 0.05) / (HIT - SNAP - 0.05), 0.0, 1.0); X = _mix(hang, F, u * u, 0.35 * (1.0 - u)); X.basis = Basis(cam.basis.z, sin(u * PI) * (0.9 if i % 2 else -0.9)) * X.basis
		return X)
	for i in 3: _paint(i, {"lit": 0.6 * on, "sun": Vector3(0.12, 0.55, 0.45) * (0.5 + loud), "stark": 0.0, "ink": Vector3(0.10, 0.75, 0.55) * minf(loud, 0.8) * 0.35})
	# --- the orchestra in a half circle behind them
	for i in 8:
		var n: Node3D = mats["ghost%d" % i]; var a := lerpf(-1.18, 1.18, i / 7.0); var up := _e(STRING + 0.35 + 0.06 * absf(i - 3.5), STRING + 1.0 + 0.06 * absf(i - 3.5), t); var gone := _e(SNAP + 0.1, HIT + 0.4, t); n.visible = up > 0.0 and gone < 1.0
		n.position = Vector3(sin(a) * 7.0, -1.9 + 1.9 * up - 1.4 * gone, rz - 0.2 - cos(a) * 2.6 * f * f); n.basis = Basis(Vector3.UP, -a * 0.8) * Basis(Vector3.RIGHT, 0.10 + 0.10 * loud * sin(c * 9.0)) * Basis.from_scale(Vector3.ONE * 1.35); var b: Node3D = mats["bow%d" % i]
		var stroke := sin(c * 2.0 + 0.2 * i) * 0.10; var dir := -1.0
		for k in 4:
			if t > NOTES[k]: dir = -dir; stroke = dir * (0.34 - 0.68 * exp(-(t - NOTES[k]) * 7.0))
		if t > HOLD - 0.35 and t < DOWN: stroke = 0.42
		if t >= DOWN: stroke = -0.42 + 0.84 * exp(-(t - DOWN) * 5.0)
		b.position = Vector3(0.20 + stroke * 0.7, 1.27, 0.33 + stroke * 0.30); b.basis = Basis(Vector3.UP, -0.45)
	_put("soul", "t", c); _put("soul", "power", on * (0.62 + 0.6 * loud + 0.4 * aura) * (1.0 - _e(SNAP, HIT + 0.3, t)))
	# --- the baton: in front, on our side; up, and down
	var P := Vector3(0, 1.0, rz + 2.6 * f); var ang := -0.35; var lift := 0.0; var bu := _e(STRING, STRING + 0.5, t)
	for k in 4:
		var u: float = t - NOTES[k]
		if u > -0.16 and u < 0.4: ang = lerpf(ang, 0.55 if k % 2 else -0.75, _e(-0.16, 0.0, u) * (1.0 - _e(0.05, 0.4, u) * 0.4)); lift -= 0.22 * exp(-absf(u) * 9.0)
	var rise := _e(NOTES[3] + 0.12, HOLD - 0.05, t); ang = lerpf(ang, 0.12, rise); lift += 1.3 * rise + 0.12 * aura
	if t > HOLD: var u := clampf((t - HOLD) / (DOWN - HOLD), 0.0, 1.0); lift += 0.35 * sin(minf(u * 2.2, 1.0) * PI * 0.5) * (1.0 - u) - 1.9 * u * u * u; ang = lerpf(ang, -0.5, u * u)
	var bye := _e(HIT, HIT + 0.4, t); baton.visible = t > STRING and bye < 1.0; baton.position = P + Vector3(0.9, lift - 2.2 * (1.0 - bu), 0); baton.basis = cam.basis * Basis(Vector3.BACK, -ang + 0.25) * Basis(Vector3.RIGHT, -0.35); _put("stick", "eaten", bye); _put("stick", "eat_c", Vector3(0.3, 1.0, 0.8)); _put("stick", "glow", Vector3(0.55, 1.0, 0.88)); _put("stick", "glowing", 0.5 + 0.8 * aura + loud); _put("stick", "key", Vector3(0.6, 0.95, 0.9))
	var tipp := baton.position + baton.basis * Vector3(0, 2.5, 0); _shine("tip", tipp, 1.5 + 1.6 * aura + 3.0 * loud, Vector3(0.45, 1.0, 0.85), on * bu * (0.55 + 0.4 * aura) * (1.0 - bye))
	var fl := exp(-maxf(0.0, t - DOWN) * 4.0) * float(t >= DOWN); _shine("flash", Vector3(0, 0.6, rz), 16.0, Vector3(0.45, 1.0, 0.85), fl * 0.5); light = 0.4 * fl + 0.15 * loud; tint_ = Vector3(0.35, 1.0, 0.8)
	_put("motes", "t", c); _put("motes", "heat", 0.0); _put("motes", "amount", on * 0.45); (mats["motes_node"] as Node3D).visible = t > MOON; (mats["motes_node"] as Node3D).scale = Vector3(3.4, 1, 1.6); _spark("tear", SNAP + 0.1, Vector3(0, 0.6, rz), 0.05, 0.9)
	(mats["mist_node"] as Node3D).visible = on > 0.02 and not lite; (mats["mist_node"] as Node3D).position = Vector3(0, -0.9, rz - 2.0); (mats["mist_node"] as Node3D).scale = Vector3(1.8, 1, 0.5); _put("mist", "t", c * 0.5); _put("mist", "fire", Vector3(0.10, 0.42, 0.36)); _put("mist", "dens", 0.20 * on)
	var B := NOTES + [DOWN, HIT]; _floor({"t": t, "dim": on, "rz": rz, "moon": _e(MOON, MOON + 1.1, t) * (0.75 + 0.35 * loud + 0.25 * aura) * out_, "beat": PackedFloat32Array(B), "power": float(t >= DOWN), "who": Vector2(0.9, P.z), "dir": f}); _show_ring(baton.position + cam.basis * Vector3(0.0, -0.1, 0.8))
	cam.fov = cam.get_meta("fov") * (1.0 - 0.045 * _pull(STRING, DOWN) - 0.03 * aura + 0.03 * fl)
	# --- once
	_once(MOON, "moon", func(): cue.emit("ronin_domain", 0.6, 0.7))
	for i in 5: _once(STRING + 0.05 * i, "str%d" % i, func(): cue.emit("slash_ring", 0.16, 1.2 + 0.18 * i))
	for i in 4: _once(NOTES[i], "n%d" % i, func(): cue.emit("cut_ring", 0.45 + 0.12 * i, [0.67, 0.80, 0.89, 1.0][i]); cue.emit("coin_ring", 0.35, [0.67, 0.80, 0.89, 1.0][i] * 1.3))
	_once(HOLD + 0.03, "up", func(): cue.emit("swing_air", 0.8, 1.0))
	_once(DOWN, "chord", func(): cue.emit("cut_ring", 1.0, 0.5); cue.emit("cut_ring", 0.8, 0.75); cue.emit("slash_ring", 0.9, 0.6); cue.emit("blade_ground", 0.8, 0.8); cue.emit("hit_big", 0.8, 0.7); shake.emit(0.9))
	for i in 5: _once(SNAP + 0.07 * i, "tear%d" % i, func(): cue.emit("slash_short", 0.6, 1.5 - 0.12 * i))
	_once(HIT, "hit", func(): cue.emit("hit_big", 1.0, 0.9); cue.emit("shock_debris", 0.7, 1.0); shake.emit(1.0); land.emit(); hit.emit())
