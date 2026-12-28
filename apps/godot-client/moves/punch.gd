extends BigMove
# ALL-IN PUNCH. The rule of this move: the blow does not come from in front, and it does not stop at the table.
#   the enemy stands alone on raked sand   the Mana that was bet comes over, stone by stone, and each stone locks into a fist   the fist goes into the ground
#   nothing. he looks round. the sand under him begins to tremble   the PLAYER lets it go (tap)
#   it comes up from below, through the table, and throws him against the glass of the player's own screen   the glass cracks; he slides down, and falls
const COINS := 0.55
const N := 6
const FIST := 1.62
const DIVE := 2.05
const HOLD := 3.05
const UP := 3.14
const GLASS := 3.62
const SLIDE := 4.25
const HIT := 5.02
var fist: Node3D
var arm: Node3D

func build() -> void:
	length = 5.9; damage = 8; warm_at = [0.9, 1.7, 2.2, 3.2, 3.8, 5.1]; hold_at = HOLD; wait = 2.0; pics = [0.5, 0.95, 1.45, 1.85, 2.15, 2.9, 3.2, 3.32, 3.68, 4.1, 4.75, 5.05]; _halves(); _tap_ring()
	fist = Node3D.new(); add_child(fist); var S := Color(0.10, 0.30, 0.86, 0.85); var k := Kit.new(); k.hand(1.0, S, Color(0, 0, 0, 0), 6); _solid("gem", k, fist)
	var b := Kit.new(); b.at = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 1.5)); b.lathe([Vector2(0.70, -0.4), Vector2(0.78, -0.3), Vector2(0.78, 0.0), Vector2(0.86, 0.06), Vector2(0.86, 0.22), Vector2(0.72, 0.28)], Kit.GOLD, 24); b.at = Transform3D.IDENTITY; b.path([Vector3(0, 0, 1.7), Vector3(0, 0, 9.5), Vector3(0, 0, 26.0)], [0.62, 1.30, 1.6], Color(0.36, 0.16, 0.07, 0.3), 12, 0.9)
	for i in 14: b.at = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 2.1 + 0.42 * i)); b.ring(Vector3.ZERO, 0.67 + 0.040 * i, 0.06, Color(0.62, 0.50, 0.36, 0.2), 20, 6)
	_solid("wrist", b, fist)
	for i in N:
		var c := Kit.new(); c.lathe([Vector2(0.0, -0.42), Vector2(0.26, -0.10), Vector2(0.26, 0.10), Vector2(0.0, 0.42)], S, 6); var n := _solid("gem", c); mats["stone%d" % i] = n; _glow("shine%d" % i, 6)
	_glow("flash", 7); _embers("dirt", 260, false); _smoke("dust", 14, false, 1.0)
	var q := QuadMesh.new(); q.size = Vector2(9.0, 4.5); _thing("screen_crack", "glass", q, 8)
	var R := RandomNumberGenerator.new(); R.seed = 3
	for i in 14: # slabs of the ground
		var c := Kit.new(); var w := 0.16 + 0.30 * R.randf(); c.at = Transform3D(Basis.from_euler(Vector3(R.randf(), R.randf(), R.randf()) * 3.0), Vector3.ZERO); c.box(Vector3.ZERO, Vector3(w * 1.5, w * 0.7, w), Color(0.30, 0.19, 0.13, 0.1)); mats["slab%d" % i] = _solid("earth", c)

func apply() -> void:
	var c := t + held; var aura := _e(0.0, wait, held) * float(t < UP); var out_ := 1.0 - _e(HIT + 0.30, 5.85, t); var on := _e(0.0, 0.45, t) * out_; dark = 0.85 * on; light = 0.0; alone = _pull(0.2, HIT - 0.3); var f := toward()
	var px: Vector2 = victims[1].px if victims.size() > 1 else Vector2(800, 364); var O := ground(px) + Vector3(0, 0, 0.35); var blue := Vector3(0.22, 0.55, 1.0)
	# --- the stones of Mana
	var at := O + Vector3(0, 2.7, 2.7 * f); var S := ground(from_px)
	for i in N:
		var n: Node3D = mats["stone%d" % i]; var s: float = COINS + 0.13 * i; var u := clampf((t - s) / 0.42, 0.0, 1.0); var a := TAU * i / N + c * 1.3; var ringp := at + cam.basis * Vector3(cos(a) * 1.7, sin(a) * 1.7, 0.0); var lock := _e(FIST - 0.40 + 0.05 * i, FIST - 0.05 + 0.03 * i, t); var knuckle := at + cam.basis * Vector3([-0.62, -0.21, 0.21, 0.62, 0.9, 0.0][i], [0.3, 0.35, 0.35, 0.3, -0.3, -0.6][i], 0.5)
		n.visible = t > s and lock < 1.0; n.position = S.lerp(ringp, _e(0.0, 1.0, u)).lerp(knuckle, lock) + Vector3(0, 1.5 * sin(u * PI), 0); n.basis = cam.basis * Basis(Vector3.BACK, a - PI * 0.5 + 6.0 * (1.0 - u)) * Basis(Vector3.UP, c * 3.0) * Basis.from_scale(Vector3.ONE * (0.75 + 0.35 * u)); _shine("shine%d" % i, n.position, 1.7, blue, 0.40 * float(n.visible))
	# --- the fist: closes in the air, turns, goes into the ground; later out of it
	var born := _e(FIST - 0.12, FIST + 0.12, t); var d := clampf((t - DIVE) / 0.24, 0.0, 1.0); var rise := t - UP; var vis := t > FIST - 0.12 and t < DIVE + 0.24; var X := Transform3D.IDENTITY
	if rise < 0.0:
		var point := Basis(Vector3.RIGHT, -PI * 0.5 * 0.80 * f) if f > 0 else Basis(Vector3.RIGHT, -PI * 0.5 * 0.80) * Basis(Vector3.UP, PI)
		var wind := _e(FIST + 0.12, DIVE, t); X = Transform3D(point * Basis.from_scale(Vector3.ONE * lerpf(0.5, 0.98, born)), at + Vector3(0, 0.9 * wind, 0.0)); X.origin += (O + Vector3(0, -3.6, 1.9 * f) - X.origin) * d * d # fingers first, straight into the sand on our side
	else:
		vis = t < HIT + 0.2; var h := 1.0 - pow(1.0 - clampf(rise / 0.17, 0.0, 1.0), 2.0); var sink := _e(GLASS + 0.25, HIT - 0.15, t); X = Transform3D(Basis(Vector3.RIGHT, PI * 0.5) * Basis(Vector3.BACK, 0.25 * sin(rise * 2.0) + 0.3) * Basis.from_scale(Vector3.ONE * 1.12), O + Vector3(0, -3.2 + 4.9 * h - 5.2 * sink * sink, 0.1)) # knuckles up
	fist.visible = vis; fist.transform = X
	var hot := 0.35 * aura + exp(-maxf(0.0, t - UP) * 2.0) * float(rise >= 0.0)
	_put("gem", "key", Vector3(0.75, 0.88, 1.0)); _put("gem", "rim", Vector3(0.25, 0.65, 1.3)); _put("gem", "fill", Vector3(0.10, 0.16, 0.34)); _put("gem", "rough", 0.05); _put("gem", "glow", blue); _put("gem", "veins", 0.55 + 0.5 * hot); _put("gem", "t", c); _put("gem", "fire", blue * 1.4); _put("gem", "fire_pos", O + Vector3(0, 0.6, 1.2)); _put("wrist", "fire", blue * (0.5 + hot)); _put("wrist", "fire_pos", O + Vector3(0, 1.0, 1.0)); _put("wrist", "lamp", 0.7); _put("wrist", "cut_y", 0.0); _put("gem", "cut_y", 0.0)
	# --- the ground
	var hole := clampf(rise / 0.10, 0.0, 1.0)
	for i in 14:
		var n: Node3D = mats["slab%d" % i]; var a := TAU * i / 14.0 + 0.3 * sin(i * 7.0); var v := 5.0 + 3.2 * fposmod(sin(i * 12.9) * 43.7, 1.0); var w := 1.3 + 2.4 * fposmod(sin(i * 78.2) * 43.7, 1.0); var y := maxf(0.05, v * rise - 9.0 * rise * rise); var fly := rise if y > 0.05 else v / 9.0; n.visible = rise > 0.0 and out_ > 0.02; n.position = O + Vector3(cos(a) * (0.7 + w * fly), y, sin(a) * (0.7 + w * fly) * 0.8); n.basis = Basis.from_euler(Vector3(3.0, 2.0, 5.0) * fly * (1.0 if i % 2 else -1.0)); _put("earth", "eaten", 1.0 - out_)
	_spark("dirt", UP, O, 0.75, 1.5); (mats["dust_node"] as Node3D).visible = not lite and ((t > UP and t < UP + 2.2) or (t > DIVE + 0.1 and t < DIVE + 1.4)); (mats["dust_node"] as Node3D).position = O + (Vector3(0, 0, 1.6 * f) if t < UP else Vector3.ZERO); _put("dust", "t", t); _put("dust", "born", DIVE + 0.12 if t < UP else UP + 0.02); _put("dust", "fire", Vector3(0.50, 0.33, 0.22)); _put("dust", "dens", 0.42)
	# --- the enemy
	var scr := cam.position - cam.basis.z * 6.2 + cam.basis.y * 0.35 # a point close in front of the screen
	_cards(0.35, HIT, func(_i: int, F: Transform3D) -> Transform3D:
		var X_ := F
		if t < UP: # he feels it
			X_.origin.y += 0.10 * exp(-maxf(0.0, t - DIVE - 0.2) * 4.0) * absf(sin((t - DIVE) * 25.0)) * float(t > DIVE + 0.2); X_.basis = Basis(cam.basis.z, 0.10 * sin((c - DIVE) * 5.0) * _pull(DIVE + 0.3, HOLD) + sin(c * 61.0) * 0.02 * aura) * X_.basis; X_.origin += Vector3(sin(c * 57.0), 0, 0) * 0.03 * aura; return X_
		var g := Transform3D(cam.basis * Basis(Vector3.BACK, 0.22) * Basis.from_scale(Vector3.ONE * 1.12), scr)
		if t < UP + 0.12: X_.origin.y += 1.4 * clampf(rise / 0.12, 0.0, 1.0); X_.basis = Basis(cam.basis.x, -0.5 * rise / 0.12) * X_.basis; return X_
		if t < GLASS: var u := (t - UP - 0.12) / (GLASS - UP - 0.12); var a := F; a.origin.y += 1.4; X_ = _mix(a, g, u * u * 0.6 + u * 0.4); X_.basis = X_.basis * Basis(Vector3.BACK, TAU * u) * Basis(Vector3.RIGHT, 0.5 * (1.0 - u)); return X_
		if t < SLIDE + 0.35: var u := maxf(0.0, t - SLIDE); X_ = g; X_.origin -= cam.basis.y * (0.05 * (t - GLASS) + 1.1 * u * u); X_.basis = X_.basis * Basis(Vector3.BACK, 0.10 * (t - GLASS)); return X_
		var w := clampf((t - SLIDE - 0.35) / (HIT - SLIDE - 0.35), 0.0, 1.0); var e := g; e.origin -= cam.basis.y * 0.17; X_ = _mix(e, F, w * w); X_.basis = X_.basis * Basis(Vector3.RIGHT, -TAU * _e(0.0, 1.0, w)); return X_, true)
	_paint(1, {"lit": 0.4 * on, "sun": Vector3(1.0, 0.62, 0.35), "flash": exp(-maxf(0.0, t - UP) * 14.0) * float(rise >= 0.0)}); (mats["half2"] as ShaderMaterial).render_priority = 7 if t > UP + 0.2 else 2
	var gn: Node3D = mats["glass_node"]; gn.visible = t >= GLASS and out_ > 0.0; gn.transform = Transform3D(cam.basis * Basis.from_scale(Vector3.ONE * 0.95), scr - cam.basis.z * 0.02); _put("glass", "k", 0.55 * _e(GLASS, GLASS + 0.05, t) + 0.45 * _e(GLASS + 0.05, GLASS + 0.5, t)); _put("glass", "fade", _e(HIT + 0.1, HIT + 0.6, t))
	var fl := exp(-maxf(0.0, t - UP) * 8.0) * float(rise >= 0.0); _shine("flash", O + Vector3(0, 0.8, 0), 12.0, Vector3(0.65, 0.82, 1.0), fl * 1.1 + 0.20 * aura); light = fl * 0.7; tint_ = blue
	var shock := 99.0
	for s in [DIVE + 0.10, UP, HIT]:
		if t >= s: shock = 0.6 + (t - s) * 9.0
	_floor({"t": c, "dim": on, "who": Vector2(O.x, O.z), "load": _e(DIVE + 0.15, HOLD, t) * (0.45 + 0.75 * aura) * out_ if t < UP else (1.0 - _e(GLASS, HIT, t)), "crack": hole, "shock": shock, "shade": float(t < UP + 0.1) * 0.6, "aura": blue}); _show_ring(O + Vector3(1.6, 0.4, 1.5))
	cam.fov = cam.get_meta("fov") * (1.0 - 0.05 * _pull(FIST, UP - 0.1) - 0.03 * aura + 0.06 * fl)
	# --- once
	_once(0.05, "in", func(): cue.emit("swing_air", 0.5, 0.7))
	for i in N: _once(COINS + 0.13 * i + 0.36, "s%d" % i, func(): cue.emit("coin_ring", 0.45, 0.8 + 0.09 * i))
	_once(FIST - 0.05, "lock", func(): cue.emit("clash_heavy", 0.9, 0.8); cue.emit("ronin_click", 0.6, 0.7); shake.emit(0.35)); _once(DIVE + 0.02, "dive", func(): cue.emit("swish_heavy", 0.9, 0.8)); _once(DIVE + 0.13, "in2", func(): cue.emit("hit_big", 0.8, 0.8); cue.emit("fall_debris", 0.5, 0.9); shake.emit(0.6)); _once(DIVE + 0.40, "rumble", func(): cue.emit("ronin_domain", 0.55, 0.65))
	_once(UP, "up", func(): cue.emit("blade_ground", 1.0, 0.7); cue.emit("hit_big", 1.0, 0.75); cue.emit("quake", 0.8, 1.0); shake.emit(1.6)); _once(GLASS, "glass", func(): cue.emit("hit_body2", 1.0, 0.8); cue.emit("metal_break", 1.0, 1.4); cue.emit("ward_break", 0.9, 0.8); shake.emit(0.9)); _once(SLIDE, "slide", func(): cue.emit("steel_scrape", 0.35, 1.6))
	_once(HIT, "hit", func(): cue.emit("hit_big", 1.0, 1.0); cue.emit("shock_debris", 0.7, 1.0); shake.emit(1.0); land.emit(); hit.emit())
