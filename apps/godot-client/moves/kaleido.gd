extends BigMove
# GRAND KALEIDOSCOPE. The rule of this move: nothing is added, only the way you look at it changes.
#   a tube of brass closes round the table   its mirrors fold everything there is, board, Heroes and minions, into one flower
#   the PLAYER turns the tube (tap): three notches, three patterns   it stops dead: the flower is glass, the glass is ice   the mirrors open, and they stay frozen
const CLOSE := 0.10
const FOLD := 0.70
const HOLD := 2.75
const NOTCH := [2.86, 3.26, 3.66]
const STOP := 3.90
const HIT := 4.62
var tube: Node3D
const FAR := 3.0 # the tube stands this far in front of the table's middle

func build() -> void:
	length = 5.7; damage = 0; warm_at = [0.6, 1.4, 3.0, 4.2, 4.7]; hold_at = HOLD; wait = 2.6; pics = [0.3, 0.8, 1.3, 2.0, 2.7, 2.9, 3.35, 3.75, 4.2, 4.6, 4.8, 5.2]; _tap_ring()
	tube = Node3D.new(); add_child(tube); var k := Kit.new(); var R := 3.55
	k.lathe([Vector2(R + 0.62, -0.30), Vector2(R + 0.62, 0.10), Vector2(R + 0.50, 0.24), Vector2(R + 0.34, 0.26), Vector2(R + 0.30, 0.16), Vector2(R + 0.10, 0.14), Vector2(R + 0.06, 0.24), Vector2(R, 0.22), Vector2(R - 0.06, -0.10), Vector2(R - 0.06, -2.2)], Kit.GOLD, 72)
	for i in 48: var a := TAU * i / 48.0; k.at = Transform3D(Basis(Vector3.UP, -a), Vector3.ZERO); k.box(Vector3(R + 0.68, -0.08, 0), Vector3(0.16, 0.34, 0.20), Kit.GOLD if i % 8 else Kit.SILVER)
	for i in 6: # little lenses set into the rim, in the colours of the glass
		var a := TAU * (i + 0.5) / 6.0; k.at = Transform3D(Basis(Vector3.UP, -a), Vector3.ZERO); k.g = 0.0; k.ring(Vector3(R + 0.20, 0.20, 0), 0.17, 0.035, Kit.SILVER, 16, 5); k.g = 0.55; k.ball(Vector3(R + 0.20, 0.17, 0), Vector3(0.15, 0.08, 0.15), [Color(0.7, 0.05, 0.10, 0.5), Color(0.05, 0.20, 0.75, 0.5), Color(0.75, 0.48, 0.04, 0.5)][i % 3], 10)
	k.at = Transform3D.IDENTITY; k.g = 0.0; _solid("brass", k, tube); _glow("flash", 7); _embers("frost", 180, false); _halves()

func apply() -> void:
	var c := t + held; var aura := _e(0.0, wait, held) * float(t < NOTCH[0]); var out_ := 1.0 - _e(HIT, HIT + 0.55, t); var on := _e(CLOSE, FOLD, t) * out_; dark = 0.0; light = 0.0; var turn := 0.0; var k := 0.0
	for i in 3:
		var u: float = t - NOTCH[i]
		if u > 0.0: turn += _back(u / 0.20, 2.6); k = i + 1.0
	var slow := (minf(c, HOLD + held) - FOLD) * 0.20 if c > FOLD else 0.0; var ang := slow + turn * TAU / 9.0 + 0.10 * aura; var stopped := _e(STOP, STOP + 0.10, t); var vp := get_viewport().get_visible_rect().size; var asp := vp.x / vp.y
	var kal := _e(CLOSE + 0.25, FOLD + 0.55, t) * (1.0 - _e(HIT - 0.02, HIT + 0.40, t))
	var close := _e(0.0, 1.0, (t - CLOSE) / 0.62); var go := _e(HIT + 0.02, HIT + 0.50, t); var s := lerpf(2.5, 1.0, close) + 1.7 * go * go; tube.visible = t > CLOSE and go < 1.0
	tube.position = cam.position - cam.basis.z * (15.0 - FAR); tube.basis = Basis(cam.basis.z, ang * 0.9 + 0.8 * (1.0 - close)) * cam.basis * Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3.ONE * s); var R := 3.52 * s / (15.0 - FAR) * 1679.0 / vp.y
	for kv in [["kal", kal if t > CLOSE else 0.0], ["asp", asp], ["at", Vector2(asp * 0.5, 0.5)], ["mid", Vector2(asp * 0.5, 0.54 if side_ == 0 else 0.46)], ["seg", [6.0, 8.0, 10.0, 12.0][int(k)]], ["ang", ang], ["zoom", 1.0 + 0.10 * sin(c * 0.8) + 0.22 * k], ["tube", maxf(R, 0.01)], ["pane", _e(FOLD + 0.2, FOLD + 1.0, t) * 0.62 + 0.38 * _e(NOTCH[2], STOP, t)], ["ice", stopped], ["glow", 0.35 * aura + 0.8 * exp(-fposmod(maxf(0.0, t - NOTCH[0]), 0.40) * 7.0) * float(t > NOTCH[0] and t < STOP)], ["noise", noise]]: back.set_shader_parameter(kv[0], kv[1])
	_put("brass", "key_dir", Vector3(-0.5, 0.75, 0.55)); _put("brass", "lamp", 0.85 + 0.5 * aura); _put("brass", "glow", Vector3(1.0, 0.95, 0.9)); _put("brass", "glowing", 0.3 + 0.7 * aura + stopped); _put("brass", "fire", Vector3(0.4, 0.7, 1.0) * stopped); _put("brass", "fire_pos", tube.position)
	var fl := exp(-maxf(0.0, t - HIT) * 4.5) * float(t >= HIT); _shine("flash", Vector3(0, 0.4, 0.4), 15.0, Vector3(0.62, 0.86, 1.0), fl * 0.95 + 0.35 * exp(-maxf(0.0, t - STOP) * 6.0) * float(t >= STOP)); _spark("frost", HIT, Vector3(0, 0.3, rz), 0.0, 1.2); light = fl * 0.6; tint_ = Vector3(0.5, 0.8, 1.0)
	_show_ring(tube.position + cam.basis * Vector3(2.75, -2.55, 0.6)); cam.fov = cam.get_meta("fov")
	_once(CLOSE, "in", func(): cue.emit("steel_scrape", 0.55, 0.75)); _once(CLOSE + 0.60, "shut", func(): cue.emit("clash_heavy", 0.7, 0.7); cue.emit("hit_body", 0.7, 0.8); shake.emit(0.4)); _once(FOLD + 0.15, "hum", func(): cue.emit("ronin_domain", 0.55, 0.9))
	for i in 3: _once(NOTCH[i], "n%d" % i, func(): cue.emit("ronin_click", 0.9, 0.85 + 0.12 * i); cue.emit("coin_ring", 0.7, 0.8 + 0.25 * i); shake.emit(0.25))
	_once(STOP, "stop", func(): cue.emit("cut_ring", 0.9, 1.5); cue.emit("ronin_click", 0.6, 0.6)); _once(HIT, "hit", func(): cue.emit("metal_break", 1.0, 1.25); cue.emit("ward_break", 0.8, 0.9); cue.emit("shock_debris", 0.5, 1.2); shake.emit(1.0); land.emit(); hit.emit())
