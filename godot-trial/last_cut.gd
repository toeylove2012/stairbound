extends BigMove
# THE LAST CUT. The rule of this move: the knife never touches anything.
#   you hear steel being honed; one lamp stays on   a chopping block slides in, the guest lies down on it, the others make room
#   a cleaver as large as the table; in its mirror stands the enemy HERO   the PLAYER lets it fall (tap): it stops a hair above, and it is taken away. Nothing.
#   then the card is a flower of nine even slices, the block is two blocks, and what stood in the mirror is cut as well
const BLOCK := 0.55
const LIE := 0.98
const COME := 1.50
const HOLD := 2.95
const DOWN := 3.12
const AWAY := 3.78
const OPEN := 4.34
const WOOD := 4.50
const HERO := 4.74
const FLOWER := 4.40
const HIT := 5.62
const BELL := 6.36
const N := 9
const TOP := 0.38
const Z := 0.16 # the block lies a little towards us, the Hero stays in sight
var target := 1
var slices := []
var knife: Node3D
var hero_px := Vector2(800, 174)

func build() -> void:
	length = 7.15; damage = 6; warm_at = [0.8, 1.2, 2.5, 3.13, 4.6, 4.9, 5.8]; hold_at = HOLD; wait = 2.4; _halves(); _tap_ring()
	for i in 2:
		var b := MeshInstance3D.new(); var m := BoxMesh.new(); m.size = Vector3(4.8, 0.36, 1.10); b.mesh = m; b.material_override = _mat("wood", "wood%d" % i); _put("wood%d" % i, "off", -0.55 if i == 0 else 0.55); add_child(b); mats["wood%d_node" % i] = b
	for i in N:
		var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.80, 2.30); m.mesh = q; m.material_override = _mat("half", "sl%d" % i); m.extra_cull_margin = 20.0; (m.material_override as ShaderMaterial).render_priority = 2; add_child(m); slices.append(m)
		_put("sl%d" % i, "side", 0.0); _put("sl%d" % i, "size", q.size); _put("sl%d" % i, "band", Vector2(-1.0 + 2.1 * i / N, -1.0 + 2.1 * (i + 1) / N))
	knife = Node3D.new(); add_child(knife); var k := MeshInstance3D.new(); k.mesh = _cleaver(); k.material_override = _mat("cleaver"); knife.add_child(k)
	var cone := MeshInstance3D.new(); var cq := QuadMesh.new(); cq.size = Vector2(7.6, 8.4); cone.mesh = cq; cone.material_override = _mat("cone"); mats["cone"].render_priority = 6; cone.position = Vector3(0, 3.2, 0.2); cone.basis = cam.basis; add_child(cone); mats["cone_node"] = cone
	var strip := PlaneMesh.new(); strip.size = Vector2(1, 1); var where := [[Vector3(0, TOP + 0.12, Z), 5.4, OPEN], [_flat(hero_px).origin + cam.basis.z * 0.3, 3.0, HERO]]
	add_child(_many("cut", 2, strip, _mat("cut"), func(i: int, r: RandomNumberGenerator) -> Array: return [where[i][0], Color(float(where[i][2]) / 10.0, 0, r.randf(), 0), Basis(Vector3.RIGHT * float(where[i][1]), cam.basis.z, -cam.basis.y)]))
	mats["cut"].render_priority = 7; _put("cut", "wait", 0.0)

func _cleaver() -> ArrayMesh: # the edge lies on y = 0, the flat looks to +z
	var V := PackedVector3Array(); var N_ := PackedVector3Array(); var C := PackedColorArray(); var X := PackedFloat32Array(); var K := 18
	var quad := func(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
		for p: Vector3 in [a, b, c, a, c, d]: V.append(p); N_.append(n); C.append(col); X.append_array([0, 0, 0, 0])
	var xs := []
	for i in K + 1: xs.append(-2.16 + 3.86 * i / K)
	var lo := func(x: float) -> float: return 0.055 * pow((x + 0.2) / 1.9, 2.0) + 0.30 * pow(clampf((-1.86 - x) / 0.30, 0.0, 1.0), 2.0) * 0.5
	var hi := func(x: float) -> float: return 2.02 - 0.05 * (x + 2.16) / 3.86 - 0.16 * pow(clampf((-1.96 - x) / 0.20, 0.0, 1.0), 2.0)
	for i in K:
		var a: float = xs[i]; var b: float = xs[i + 1]; var S := Color(0, 0, 0)
		for z in [1.0, -1.0]:
			quad.call(Vector3(a, lo.call(a), 0), Vector3(b, lo.call(b), 0), Vector3(b, 0.32, 0.034 * z), Vector3(a, maxf(0.32, lo.call(a)), 0.034 * z), Vector3(0, -0.10, z).normalized(), S); quad.call(Vector3(a, maxf(0.32, lo.call(a)), 0.034 * z), Vector3(b, 0.32, 0.034 * z), Vector3(b, hi.call(b), 0.045 * z), Vector3(a, hi.call(a), 0.045 * z), Vector3(0, 0, z), S)
		quad.call(Vector3(a, hi.call(a), 0.045), Vector3(b, hi.call(b), 0.045), Vector3(b, hi.call(b), -0.045), Vector3(a, hi.call(a), -0.045), Vector3.UP, S)
	var h := Ronin.new(); h.tube(Vector3(1.62, 1.62, 0), Vector3(1.98, 1.62, 0), 0.19, 0.15, Color(0.5, 0, 0), 14, 0.55); h.tube(Vector3(1.96, 1.62, 0), Vector3(2.9, 1.60, 0), 0.16, 0.21, Color(1, 0, 0), 14, 0.62); h.tube(Vector3(2.9, 1.60, 0), Vector3(3.75, 1.52, 0), 0.21, 0.17, Color(1, 0, 0), 14, 0.62); h.tube(Vector3(3.74, 1.52, 0), Vector3(3.92, 1.50, 0), 0.19, 0.13, Color(0.5, 0, 0), 14, 0.7)
	for x in [2.25, 2.85, 3.45]: h.tube(Vector3(x, 1.60, 0.05), Vector3(x, 1.60, 0.155), 0.055, 0.050, Color(0.5, 0, 0), 10)
	V.append_array(h.V); N_.append_array(h.N); C.append_array(h.C); X.append_array(h.X); return _mesh(V, N_, C, X)

func take(list: Array, pic: Texture2D) -> void:
	super.take(list, pic); target = -1
	for i in [1, 2, 0]:
		if list[i].there and target < 0: target = i
	for i in N: _put("sl%d" % i, "pic", pic); _put("sl%d" % i, "rect", Vector4(maxi(target, 0) / 4.0, 0, 0.25, 1))
	_put("cleaver", "pic", pic)
func holds(slot: int) -> bool: return slot == target and t >= LIE - 0.05
func holds_hero() -> bool: return t >= HERO - 0.02 and t < HIT

func apply() -> void:
	var clock := t + held; var aura := _e(0.0, wait, held) * float(t < DOWN); var out_ := 1.0 - _e(BELL, BELL + 0.6, t); var on := _e(0.0, 0.45, t) * out_; dark = 0.62 * on; light = 0.0; var stark := (1.0 - _e(DOWN + 0.05, DOWN + 0.13, t)) * float(t >= DOWN)
	# --- the block slides in, and later it is two
	var b := t - BLOCK; var bx := 9.0 * pow(1.0 - clampf(b / 0.34, 0.0, 1.0), 2.4) + (0.10 * exp(-(b - 0.34) * 9.0) * sin((b - 0.34) * 34.0) if b > 0.34 else 0.0); var go := _e(BELL + 0.05, BELL + 0.50, t); var part := 0.17 * (1.0 - exp(-maxf(0.0, t - WOOD) * 5.0)) * float(t > WOOD); var dip := 0.05 * exp(-maxf(0.0, t - HIT) * 9.0) * float(t > HIT)
	for i in 2:
		var s := -1.0 if i == 0 else 1.0; var n: Node3D = mats["wood%d_node" % i]; n.visible = b > 0.0 and go < 1.0; n.position = Vector3(bx + s * 11.0 * go * go, 0.20 - dip, Z + s * (0.55 + part)); n.basis = Basis(Vector3.RIGHT, s * 0.05 * minf(part * 6.0, 1.0)); _put("wood%d" % i, "lamp", on * (1.0 + 0.25 * aura)); _put("wood%d" % i, "stark", stark); _put("wood%d" % i, "hot", exp(-maxf(0.0, t - WOOD) * 3.0) * float(t > WOOD))
	for i in 3: nudge[i] = Vector2.ZERO if i == target else Vector2([-196.0, 0.0, 196.0][i] if target == 1 else (-150.0 if i < target else 150.0), 0) * (_e(BLOCK + 0.02, BLOCK + 0.30, t) * (1.0 - _e(BELL + 0.35, BELL + 0.7, t)) + 0.0001)
	# --- the guest
	var seen := target >= 0 and t >= LIE - 0.05 and t < HIT + 0.9
	if target >= 0:
		var F := _flat(victims[target].px); var L := Transform3D(Basis(Vector3.RIGHT, -PI * 0.5) * Basis.from_scale(Vector3.ONE * 1.06), Vector3(0, TOP + 0.05, Z + 0.06)); var u := clampf((t - LIE) / 0.38, 0.0, 1.0); var X := F
		if u > 0.0: X = Transform3D(Basis(F.basis.get_rotation_quaternion().slerp(L.basis.get_rotation_quaternion(), _e(0.0, 1.0, u))) * Basis.from_scale(F.basis.get_scale().lerp(L.basis.get_scale(), u)), F.origin.lerp(L.origin, u) + Vector3(0, 1.1 * 4.0 * u * (1.0 - u), 0))
		X.origin += Vector3(sin(clock * 67.0), 0, cos(clock * 59.0)) * (0.010 * _e(COME + 0.3, HOLD, t) + 0.022 * aura) * float(t < DOWN)
		for i in N:
			var q: MeshInstance3D = slices[i]; q.visible = seen; var cy := 1.0 - 2.1 * (i + 0.5) / N; var k := _e(0.0, 1.0, (t - FLOWER - 0.035 * i) / 0.50); var key := "sl%d" % i; var gap := -0.055 * (i - 4) * _e(OPEN, OPEN + 0.10, t)
			var A := X * Transform3D(Basis.IDENTITY, Vector3(0, gap, 0)); var th := TAU * (i * 1.0 / N) - PI * 0.5 + 0.5 * (1.0 - k); var d := Vector3(cos(th), 0, sin(th)); var lift := maxf(0.0, t - HIT - 0.05 * i)
			var P := Transform3D(Basis(Vector3.UP, -th) * Basis(Vector3.RIGHT, -PI * 0.5 + 0.22) * Basis.from_scale(Vector3(0.60, 2.75, 1.0)), Vector3(0, TOP + 0.16 + 0.012 * i, Z) + d * 0.58) # a petal: its middle lies 0.72 from the heart of the flower
			P = P * Transform3D(Basis.IDENTITY, Vector3(0, -cy, 0))
			if k > 0.0:
				var ca := A * Vector3(0, cy, 0); var cp := P * Vector3(0, cy, 0); var bs := Basis(A.basis.get_rotation_quaternion().slerp(P.basis.get_rotation_quaternion(), k)) * Basis.from_scale(A.basis.get_scale().lerp(P.basis.get_scale(), k)); var c := ca.lerp(cp, k) + Vector3(0, 0.55 * sin(k * PI), 0); A = Transform3D(bs, c - bs * Vector3(0, cy, 0))
			if lift > 0.0: A = Transform3D(Basis(Vector3.UP, lift * 1.6), Vector3(0, lift * lift * 3.2, 0) + d * lift * 0.9) * A
			q.transform = A; _put(key, "lit", 0.30 * _e(LIE, LIE + 0.4, t)); _put(key, "sun", Vector3(1.0, 0.72, 0.42)); _put(key, "edge", exp(-maxf(0.0, t - OPEN) * 1.3) * float(t >= OPEN) * 1.3 + 0.25 * k); _put(key, "petal", k); _put(key, "burn", _e(0.10, 0.75, lift)); _put(key, "stark", stark)
	else:
		for q in slices: q.visible = false
	# --- the cleaver: it takes its time; one drop; it is taken away
	var c0 := _e(COME, COME + 1.05, t); var rock := sin(clock * 1.3) * 0.03; var y := lerpf(8.5, 1.02, 1.0 - pow(1.0 - c0, 2.4)); var lean := lerpf(-1.25, -0.42, c0); var roll := lerpf(0.55, 0.0, c0) + rock; var x := 0.55 + 1.6 * (1.0 - c0)
	y += 0.12 * sin(clock * 1.9) * c0 * float(t < HOLD) + 0.30 * aura
	if t > HOLD: # up a little, then down
		var u := _e(HOLD, HOLD + 0.11, t); y = lerpf(1.02 + 0.30 * _e(0.0, wait, held), 1.75, u); var f := clampf((t - HOLD - 0.12) / (DOWN - HOLD - 0.12), 0.0, 1.0); y = lerpf(y, TOP + 0.13, f * f); lean = lerpf(-0.42, -0.30, f); roll *= 1.0 - f
	if t > AWAY:
		var u := _e(AWAY, AWAY + 0.62, t); y = TOP + 0.13 + 0.25 * _e(AWAY, AWAY + 0.2, t) + 9.0 * u * u; roll = -0.40 * u; lean = -0.30 - 0.5 * u; x += 1.8 * u
	knife.visible = t > COME and t < AWAY + 0.62; knife.position = Vector3(x, y, Z); knife.basis = Basis(Vector3.RIGHT, lean) * Basis(Vector3.BACK, roll) * Basis.from_scale(Vector3.ONE * 1.12)
	_put("cleaver", "who", _e(COME + 0.75, COME + 1.25, t)); _put("cleaver", "grow", 0.80 + 0.14 * aura); _put("cleaver", "sweep", -4.0 + 8.0 * fposmod(clock - COME - 0.9, 2.2) / 0.9 if t < HOLD else (-4.0 + 9.0 * (t - DOWN - 0.12) / 0.5 if t > DOWN else 9.0)); _put("cleaver", "lamp", on); _put("cleaver", "aura", aura); _put("cleaver", "stark", stark)
	# --- the Hero: what stood in the mirror
	var F2 := _flat(hero_px); var hs := t - HERO; var up := clampf((t - HIT + 0.10) / 0.10, 0.0, 1.0); var sl := (0.05 * _e(0.0, 0.03, hs) + 0.34 * (1.0 - exp(-maxf(0.0, hs) * 4.0))) * (1.0 - up * up)
	for h in 2:
		var q: MeshInstance3D = halves[6 + h]; var s := 1.0 if h else -1.0; var key := "half%d" % (6 + h); q.visible = holds_hero(); q.transform = Transform3D(Basis(cam.basis.z, -s * 0.10 * sl) * F2.basis, F2.origin + cam.basis * Vector3(s * sl, -s * sl * 0.14, 0.05 + 0.02 * h)); _put(key, "n", Vector2(0.06, 0.998).normalized()); _put(key, "hot", exp(-maxf(0.0, hs) * 2.2)); _put(key, "lit", 0.0); _put(key, "stark", (1.0 - _e(0.04, 0.12, hs)) * float(hs >= 0.0))
	# --- light
	var l2 := _e(OPEN + 0.10, HERO - 0.05, t) * out_; var ring := 9.0
	for s in [BLOCK + 0.32, HIT]:
		if t >= s: ring = 1.2 + (t - s) * 7.0
	for kv in [["t", clock], ["dim", on], ["plate", float(b > 0.0) * (1.0 - go)], ["lamp", Vector4(0, 0.1, 3.7 - 0.7 * aura, on)], ["lamp2", Vector4(F2.origin.x, F2.origin.z, 1.25, l2)], ["block", Vector4(bx, Z, 2.4, 1.10 + part)], ["ring", ring]]: floor_mat.set_shader_parameter(kv[0], kv[1])
	_put("cone", "t", clock); _put("cone", "amount", on * (0.75 + 0.5 * aura) * (1.0 - stark)); _put("cut", "t", t); (mats["cut_node"] as Node3D).visible = t > OPEN and t < HERO + 0.6
	back.set_shader_parameter("grey", stark); _show_ring(knife.position + Vector3(2.9, 0.75, 1.1))
	cam.fov = cam.get_meta("fov") * (1.0 - 0.07 * _e(COME, HOLD, t) * (1.0 - _e(AWAY, AWAY + 0.6, t)) - 0.03 * aura - 0.02 * _e(FLOWER, HIT, t) * out_)
	# --- once
	_once(0.03, "hone", func(): cue.emit("steel_scrape", 0.9, 1.0)) # steel being honed, somewhere in the dark
	_once(BLOCK, "slide", func(): cue.emit("card_brush", 0.9, 0.6)); _once(BLOCK + 0.32, "wood", func(): cue.emit("thud", 1.0, 0.85); shake.emit(0.5)); _once(LIE + 0.36, "lie", func(): cue.emit("card_brush", 0.8, 1.0); cue.emit("thud", 0.4, 1.4))
	_once(COME + 0.05, "come", func(): cue.emit("hush", 0.8, 0.6); cue.emit("sub_drop", 0.45, 0.8)); _once(COME + 0.95, "gl", func(): cue.emit("glint", 0.6, 0.85)); _once(HOLD - 0.02, "hum", func(): cue.emit("cast_hum", 0.4, 0.55))
	_once(HOLD + 0.03, "fall", func(): cue.emit("slash_cleave", 1.0, 1.1)); _once(DOWN, "tok", func(): cue.emit("latch", 0.55, 0.8)); _once(AWAY, "away", func(): cue.emit("sheath", 0.5, 0.7))
	_once(OPEN - 0.10, "open", func(): cue.emit("slash_sharp", 0.8, 1.05)); _once(WOOD, "split", func(): cue.emit("crunch", 0.5, 0.8); cue.emit("thud", 0.6, 1.2)); _once(HERO - 0.12, "hero", func(): cue.emit("slash_crisp", 1.0, 0.9)); _once(HERO, "hero2", func(): cue.emit("cut_ring", 0.45, 0.95); shake.emit(0.25))
	for i in 3: _once(FLOWER + 0.10 + i * 0.16, "fan%d" % i, func(): cue.emit("card_brush", 0.35, 1.5 + 0.15 * i))
	_once(HIT, "hit", func(): cue.emit("blade_ground", 1.0, 0.95); cue.emit("slam", 0.55, 0.95); cue.emit("shock_debris", 0.6, 1.0); shake.emit(1.2); land.emit(); hit_hero.emit(6); destroy.emit(target)); _once(BELL, "bell", func(): cue.emit("coin_ring", 0.9, 1.5))
