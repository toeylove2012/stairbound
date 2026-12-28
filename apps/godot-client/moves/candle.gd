extends BigMove
# LORD OF THE LAST CANDLE. The rule of this move: the light is on their side, and it is not much.
#   candles come up round the enemies, and the world is as large as their light   between them and us stands a shadow with horns
#   the PLAYER breathes out (tap): one flame after another goes, until only one is left   he looks at it. it goes out too
#   dark. two eyes.   all of them burn again at once, violet
const RISE := 0.15
const LORD := 1.15
const HOLD := 2.45
const BLOW := 2.52
const LAST := 3.72
const EYES := 3.98
const HIT := 4.42
const N := 9

func pos_(i: int) -> Vector3: # an arc behind them and one in front; the last one stands in the middle, before them
	var P: Vector2 = [Vector2(-4.6, 0.6), Vector2(-3.5, -1.35), Vector2(-1.75, -1.75), Vector2(-2.3, 1.75), Vector2(2.3, 1.75), Vector2(1.75, -1.75), Vector2(3.5, -1.35), Vector2(4.6, 0.6), Vector2(0, 1.62)][i]
	return Vector3(P.x, 0, rz + P.y * toward())
func build() -> void:
	length = 5.5; damage = 3; warm_at = [0.6, 1.8, 2.7, 3.4, 4.1, 4.5]; hold_at = HOLD; wait = 2.4; pics = [0.45, 0.95, 1.5, 2.4, 2.62, 2.8, 3.1, 3.6, 3.85, 4.15, 4.45, 4.8]; _halves(); _tap_ring()
	for i in N:
		var k := Kit.new(); var h := (0.85 + 0.35 * fposmod(i * 0.618, 1.0)) if i < 8 else 1.25; var W := Color(0.74, 0.66, 0.54, 0.3); k.lathe([Vector2(0.46, 0.0), Vector2(0.44, 0.05), Vector2(0.27, 0.08), Vector2(0.215, 0.16), Vector2(0.20, h - 0.04), Vector2(0.185, h), Vector2(0.13, h - 0.03), Vector2(0.0, h - 0.05)], W, 14)
		for j in 6: var a := TAU * j / 6.0 + i; var l := 0.18 + 0.40 * fposmod(j * 0.37 + i * 0.21, 1.0); var d := Vector3(cos(a), 0, sin(a)); k.path([d * 0.185 + Vector3(0, h - 0.01, 0), d * 0.205 + Vector3(0, h - l * 0.6, 0), d * 0.205 + Vector3(0, h - l, 0)], [0.028, 0.034, 0.048], W, 5)
		k.tube(Vector3(0, h - 0.05, 0), Vector3(0.01, h + 0.08, 0), 0.014, 0.012, Color(0.03, 0.02, 0.02, 0.0), 5); mats["c%d" % i] = _solid("wax", k); mats["c%d" % i].set_meta("h", h); _glow("g%d" % i, 4)
		_wicks("w%d" % i, 1, func(_j: int, r: RandomNumberGenerator) -> Array: return [Vector3.ZERO, Color(0, 9, 0.95 if i < 8 else 1.2, r.randf())]); _smoke("s%d" % i, 3, true, 0.05)
	_put("wax", "rough", 0.08); _put("wax", "cut_y", 0.0); _glow("flash", 7); _embers("souls", 220, false)

func out(i: int) -> float: # when this flame goes
	return LAST if i == 8 else BLOW + 0.10 + 0.105 * [0, 3, 5, 7, 6, 4, 2, 1][i]
func apply() -> void:
	var c := t + held; var aura := _e(0.0, wait, held) * float(t < BLOW); var out_ := 1.0 - _e(HIT + 0.45, 5.45, t); var on := _e(0.0, 0.5, t) * out_; dark = 0.92 * on; light = 0.0; alone = _pull(LAST - 0.5, HIT - 0.38); var f := toward(); var again := _e(HIT - 0.02, HIT + 0.05, t); var L := []; var sum := 0.0; var warm := Vector3(1.0, 0.62, 0.30).lerp(Vector3(0.62, 0.26, 1.0), again)
	for i in N:
		var n: Node3D = mats["c%d" % i]
		var s := RISE + 0.07 * i
		var u := _back((t - s) / 0.40, 1.3)
		var P := pos_(i)
		n.visible = t > s and out_ > 0.02
		n.position = P + Vector3(0, -1.5 * (1.0 - u), 0)
		var o := out(i)
		var lit := _e(s + 0.36, s + 0.50, t) * (1.0 - _e(o, o + 0.06, t))
		var wind := _e(BLOW, BLOW + 0.12, t) * float(t < LAST) * (0.6 if i == 8 else 1.0) + 0.18 * aura * sin(c * 7.0 + i)
		if i == 8 and t > LAST - 0.45:
			wind *= 1.0 - _e(LAST - 0.45, LAST - 0.3, t)
		var tall := 1.0 + 0.25 * aura
		if i == 8:
			tall *= 1.0 - 0.45 * _e(BLOW + 0.9, LAST - 0.1, t)
		if again > 0.0: lit = again * (1.0 - _e(HIT + 0.35, HIT + 0.85, t)); tall = 1.0 + 1.5 * exp(-(t - HIT) * 3.0); wind = 0.0
		var top := n.position + Vector3(0, float(n.get_meta("h")) + 0.05, 0); var w: Node3D = mats["w%d_node" % i]; w.position = top; w.visible = lit > 0.01; _put("w%d" % i, "t", c + i); _put("w%d" % i, "lit", lit * 1.1); _put("w%d" % i, "tall", tall); _put("w%d" % i, "blow", Vector2(0.25 * wind, -1.1 * f * wind)); _put("w%d" % i, "c1", Vector3(1.0, 0.34, 0.05).lerp(Vector3(0.45, 0.08, 1.0), again)); _put("w%d" % i, "c2", Vector3(1.0, 0.80, 0.42).lerp(Vector3(0.82, 0.55, 1.0), again))
		var pw := lit * (1.0 - 0.35 * absf(wind)) * minf(tall, 1.5); _shine("g%d" % i, top + Vector3(0, 0.25, 0), 2.6, warm, pw * 0.34 * out_); L.append(Vector4(P.x, P.z, pw * out_ * (1.25 if i == 8 else 0.85), 0)); sum += pw / N
		var sm: Node3D = mats["s%d_node" % i]; sm.visible = not lite and t > o and t < HIT; sm.position = top - Vector3(0, 0.95, 0); sm.scale = Vector3.ONE * 0.3; _put("s%d" % i, "t", c); _put("s%d" % i, "dens", 0.16 * _e(o, o + 0.1, t) * (1.0 - _e(o + 0.4, o + 1.2, t))); _put("s%d" % i, "fire", Vector3(0.10, 0.09, 0.12))
	_put("wax", "key", warm); _put("wax", "key_dir", Vector3(0.0, 0.9, 0.35)); _put("wax", "lamp", 0.10 + 1.3 * sum); _put("wax", "fill", Vector3(0.05, 0.04, 0.08) + warm * 0.10 * sum); _put("wax", "rim", Vector3(0.12, 0.06, 0.25)); _put("wax", "fire", warm * sum * 1.2); _put("wax", "fire_pos", Vector3(0, 1.6, rz)); _put("wax", "eaten", 1.0 - out_)
	# --- the enemies move together, towards the light that is left
	_cards(0.4, HIT, func(i: int, F: Transform3D) -> Transform3D:
		var fear := _e(BLOW + 0.3, LAST, t) * (1.0 - _e(EYES, HIT - 0.02, t)); F.origin += Vector3(-(i - 1) * 0.26, 0, 0.10 * f) * fear + Vector3(sin(c * 47.0 + i), 0, 0) * 0.016 * fear; F.basis = Basis(cam.basis.z, (i - 1) * 0.08 * fear) * F.basis; return F)
	var near := clampf(sum * 1.6, 0.0, 1.0) if t < LAST else 0.0; near = maxf(near, 0.32 * float(t < LAST) * _e(BLOW, BLOW + 0.5, t))
	for i in 3: _paint(i, {"lit": on, "sun": warm * (0.15 + 1.1 * near), "ink": Vector3(-0.35, -0.35, -0.33) * (1.0 - near) * on * (1.0 - again)})
	var fl := exp(-maxf(0.0, t - HIT) * 4.0) * float(t >= HIT); _shine("flash", Vector3(0, 0.6, rz), 14.0, Vector3(0.62, 0.26, 1.0), fl * 1.1); light = 0.9 * fl; tint_ = Vector3(0.65, 0.32, 1.0); _spark("souls", HIT, Vector3(0, 0.2, rz), 0.15, 1.3)
	_floor({"t": c, "dim": on, "rz": rz, "dir": f, "lights": L, "tint": warm, "lord": _e(LORD, LORD + 0.8, t) * (0.62 + 0.38 * aura) * (1.0 - _e(LAST, LAST + 0.05, t)), "eyes": _e(EYES, EYES + 0.05, t) * (1.0 - _e(HIT, HIT + 0.2, t)) + 0.16 * aura, "front": (t - HIT) * 9.0 if t > HIT else -1.0, "veil": 0.965}); _show_ring(pos_(8) + Vector3(0.9, 0.9, 0.9))
	cam.fov = cam.get_meta("fov") * (1.0 - 0.10 * _pull(BLOW + 0.5, EYES) - 0.03 * aura - 0.03 * _pull(LORD, BLOW))
	for i in 4: _once(RISE + 0.36 + 0.15 * i, "l%d" % i, func(): cue.emit("ronin_click", 0.22, 1.5 + 0.1 * i))
	_once(LORD, "lord", func(): cue.emit("ronin_domain", 0.6, 0.6)); _once(BLOW, "blow", func(): cue.emit("gale", 0.8, 0.8)); _once(LAST, "last", func(): cue.emit("swish_quick", 0.35, 0.7)); _once(EYES, "eyes", func(): cue.emit("steel_scrape", 0.5, 0.6))
	_once(HIT, "hit", func(): cue.emit("blade_ground", 1.0, 0.7); cue.emit("quake", 0.9, 0.85); cue.emit("fire_burst", 0.6, 0.7); shake.emit(1.4); land.emit(); hit.emit())
